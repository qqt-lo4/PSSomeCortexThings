function Export-CortexConfiguration {
    <#
    .SYNOPSIS
        Exports a Cortex XDR tenant configuration into a navigable HTML report.

    .DESCRIPTION
        Collects inventory, baselines, RBAC, audit trail and recent operational
        state from the Cortex XDR public_api and renders a single HTML file via
        the PSSomeWebUIThings module (ConvertTo-HTMLSectionV2, New-HTMLReport).

        The default scope is intended for CMMC audit:
        - Inventory : endpoints (paginated), endpoint security profiles
                      (prevention + extension), agent installation packages.
        - Policies  : disable-prevention rules, disable-injection-prevention
                      rules, legacy exception rules + modules.
        - Identity  : users, roles, user groups, authentication settings,
                      tenant SSO metadata.
        - Network   : syslog integrations.
        - Monitoring: incidents and alerts within -LastDaysIncidents /
                      -LastDaysAlerts; risky users and hosts (ITM license).
        - Audit     : management audit logs within -LastDaysAuditLogs;
                      agent audit reports when -IncludeAuditAgentReports.
        - Tenant    : licensing summary and health check.

        Heavy / license-gated sections (agent audit reports, ITM Risky*)
        are opt-in or skipped silently when the API answers 403.

    .PARAMETER Connection
        Cortex connection object from Connect-Cortex. Falls back to
        $Global:CortexInfo when omitted.

    .PARAMETER FolderPath
        Local destination folder for the HTML report. Must exist.

    .PARAMETER LastDaysIncidents
        How far back to fetch incidents. Default 30.

    .PARAMETER LastDaysAlerts
        How far back to fetch alerts. Default 30.

    .PARAMETER LastDaysAuditLogs
        How far back to fetch management / agent audit logs. Default 30.

    .PARAMETER MaxIncidents
        Hard cap on the number of paginated incidents pulled. Default 1000.

    .PARAMETER MaxAlerts
        Hard cap on the number of paginated alerts pulled. Default 1000.

    .PARAMETER MaxAuditLogs
        Hard cap on the number of paginated audit log entries pulled. Default 1000.

    .PARAMETER IncludeAuditAgentReports
        Add the per-agent audit report section. Off by default because the
        endpoint can return very large datasets on big tenants.

    .PARAMETER SkipSections
        Section titles to skip entirely - the API call is NOT made and the
        section is omitted from the report. Use to avoid 403s on endpoints
        that require permissions the API key doesn't have (Instance Admin for
        Authentication Settings / SAML SP Metadata) or licenses the tenant
        doesn't carry (Identity Threat Module for Risky Users / Risky Hosts).
        When every section in a tab is skipped, the tab itself is dropped from
        the navigation bar so the report shows no empty tabs.

    .PARAMETER Hostname
        Hashtable mapping population name to a list of hostnames. When provided,
        the Endpoints section runs once per population: a server-side filter
        ('hostname' IN <list>) returns the matching endpoints for that
        perimeter, and a second 'Missing in Cortex - <Population>' section
        lists the input hostnames Cortex couldn't find (so the auditor sees
        which assets aren't onboarded). Match is short-name + case-insensitive
        so 'host1' matches 'host1.corp.local' on either side.
        Omit / pass an empty hashtable to keep the original tenant-wide
        Endpoints behavior.

    .OUTPUTS
        [System.IO.FileInfo] The generated HTML file.

    .EXAMPLE
        Export-CortexConfiguration -FolderPath "C:\Exports"

    .EXAMPLE
        Export-CortexConfiguration -FolderPath "C:\Exports" `
            -LastDaysIncidents 60 -LastDaysAlerts 60 -LastDaysAuditLogs 90 `
            -IncludeAuditAgentReports

    .NOTES
        Author  : Loïc Ade
        Version : 1.0.0

        1.0.0 (2026-06-24) - Initial version. CMMC snapshot of the Cortex XDR
                             tenant covering inventory, baselines, RBAC, audit
                             trail and recent operational state. ITM Risky
                             sections degrade gracefully on tenants without the
                             Identity Threat module license.
    #>
    [CmdletBinding()]
    Param(
        [object]$Connection,

        [Parameter(Mandatory)]
        [string]$FolderPath,

        [int]$LastDaysIncidents  = 30,
        [int]$LastDaysAlerts     = 30,
        [int]$LastDaysAuditLogs  = 30,

        [int]$MaxIncidents       = 1000,
        [int]$MaxAlerts          = 1000,
        [int]$MaxAuditLogs       = 1000,

        [switch]$IncludeAuditAgentReports,

        [string[]]$SkipSections = @(),

        [hashtable]$Hostname
    )

    Begin {
        if (-not (Test-Path $FolderPath -PathType Container)) {
            throw "Folder does not exist: $FolderPath"
        }
    }

    Process {
        $sCallerName = "Exporting Cortex XDR Configuration"

        # Connection: explicit -Connection wins, otherwise rely on the Cortex
        # wrappers' own $Global:CortexInfo fallback (we just leave -CortexAPI null).
        $hConn = if ($Connection) { @{ CortexAPI = $Connection } } else { @{} }

        # Each Cortex wrapper declares its own -DataPath so the dispatcher hands
        # back just the payload (array of rows, single object, or $null). The
        # shared Invoke-SafeExportQuery centralises try/catch + Write-Progress
        # and always returns an array - ConvertTo-HTMLSectionV2 tolerates an
        # array, single object, or empty/null, so no further wrapping is needed.

        # ===== TENANT INFO (used to title the report file) =====
        $aTenantInfo = if ($SkipSections -contains 'Tenant Info') { @() } else { Invoke-SafeExportQuery -Title "Tenant Info" -FunctionName "Get-CortexTenantInfo" -Params $hConn -CallerName $sCallerName }

        # Cortex tenant_info has no human-friendly tenant name field; pull what
        # we can from the connection object for the report title.
        $oCortex = if ($Connection) { $Connection } else { $Global:CortexInfo }
        $sTenant = if ($oCortex -and $oCortex.fqdn) { ($oCortex.fqdn -split '\.')[0] } else { "Cortex" }
        $sSafeTenant = ($sTenant -replace '[^\w\-]', '_')

        $sTimestamp = Get-Date -Format "yyyy-MM-dd_HH-mm-ss"
        $sFileName  = "Export_Cortex_${sSafeTenant}_${sTimestamp}.html"
        $sFilePath  = Join-Path $FolderPath $sFileName

        $iTotal        = 0
        $iTocIndex     = 0
        $aSectionFiles = @()
        $aHiddenCols   = @('@odata.id', '_links')
        $sAccentColor  = "#ff6b00"

        # Cortex filter for a time-based 'gte' is epoch milliseconds.
        $iNowMs   = [int64]([Math]::Floor(([datetime]::UtcNow - [datetime]'1970-01-01').TotalMilliseconds))
        $fnSinceMs = { Param([int]$iDays) $iNowMs - ([int64]$iDays * 86400000) }

        # Builds the filters/sort hash for time-windowed paginated calls.
        # MaxResults bounds the pagination so we don't download tens of thousands
        # of rows just to truncate to N client-side.
        $fnTimeWindowParams = {
            Param([int64]$iSinceMs, [string]$sTimeField, [int]$iMax)
            return @{
                filters    = @(@{ field = $sTimeField; operator = 'gte'; value = $iSinceMs })
                sort       = @{ field = $sTimeField; keyword = 'desc' }
                All        = $true
                MaxResults = $iMax
            }
        }

        # ===== Inventory ===========================================================
        # Reduces a host name to its leading label (short name), lowercased, so
        # the input list and Cortex's host_name / endpoint_name / alias match
        # regardless of FQDN suffix differences.
        $fnShortName = {
            Param([string]$s)
            if ([string]::IsNullOrWhiteSpace($s)) { return '' }
            return ($s -split '\.', 2)[0].ToLowerInvariant()
        }

        if ($SkipSections -notcontains 'Endpoints') {
            Write-Progress -Activity $sCallerName -Status "Endpoints inventory..." -PercentComplete 5

            if ($Hostname -and $Hostname.Count -gt 0) {
                # Per-population mode: one Endpoints + one Missing-in-Cortex
                # table per population. Server-side filter narrows the pull to
                # the perimeter so we don't drag the whole tenant down.
                foreach ($sPopName in $Hostname.Keys) {
                    $aPopNames = @($Hostname[$sPopName] | Where-Object { $_ })
                    if ($aPopNames.Count -eq 0) { continue }

                    $sEpTitle = "Endpoints - $sPopName"
                    $aPopEndpoints = Invoke-SafeExportQuery -Title $sEpTitle -FunctionName "Get-CortexEndpoint" `
                        -Params (@{} + $hConn + @{
                            filters = @(@{ field = 'hostname'; operator = 'in'; value = $aPopNames })
                            All     = $true
                        }) -CallerName $sCallerName

                    if ($aPopEndpoints) {
                        $sId = "sec_$iTocIndex"; $iTocIndex++
                        $aSectionFiles += ConvertTo-HTMLSectionV2 -Title $sEpTitle -Id $sId -Data $aPopEndpoints `
                            -Tab "Inventory" -HiddenCols $aHiddenCols `
                            -NameProperty 'endpoint_name' -DetectAllColumns `
                            -SortProperty 'endpoint_name'
                        $iTotal += $aPopEndpoints.Count
                    }

                    # Hosts requested but not returned by Cortex - explicitly
                    # surfaced so an auditor sees which assets aren't onboarded.
                    $hKnownShort = @{}
                    foreach ($oEp in @($aPopEndpoints)) {
                        foreach ($sField in 'endpoint_name', 'host_name', 'alias') {
                            $sV = $oEp.$sField
                            if ($sV) { $hKnownShort[(& $fnShortName $sV)] = $true }
                        }
                    }
                    $aMissing = @($aPopNames | Where-Object {
                        -not $hKnownShort.ContainsKey((& $fnShortName $_))
                    })
                    if ($aMissing.Count -gt 0) {
                        $aMissingRows = @($aMissing | Sort-Object | ForEach-Object {
                            [PSCustomObject]@{ hostname = $_ }
                        })
                        $sId = "sec_$iTocIndex"; $iTocIndex++
                        $aSectionFiles += ConvertTo-HTMLSectionV2 -Title "Missing in Cortex - $sPopName" -Id $sId -Data $aMissingRows `
                            -Tab "Inventory" -NameProperty 'hostname' -DetectAllColumns `
                            -SortProperty 'hostname'
                        $iTotal += $aMissingRows.Count
                    }
                }
            } else {
                $aEndpoints = Invoke-SafeExportQuery -Title "Endpoints" -FunctionName "Get-CortexEndpoint" `
                    -Params (@{} + $hConn + @{ All = $true }) -CallerName $sCallerName
                if ($aEndpoints) {
                    $sId = "sec_$iTocIndex"; $iTocIndex++
                    $aSectionFiles += ConvertTo-HTMLSectionV2 -Title "Endpoints" -Id $sId -Data $aEndpoints `
                        -Tab "Inventory" -HiddenCols $aHiddenCols `
                        -NameProperty 'endpoint_name' -DetectAllColumns -EmptyMessage "No endpoint registered on this tenant." `
                        -SortProperty 'endpoint_name'
                    $iTotal += $aEndpoints.Count
                }
            }
        }

        Write-Progress -Activity $sCallerName -Status "Prevention profiles..." -PercentComplete 12
        $aPrevention = if ($SkipSections -contains 'Prevention Profiles') { @() } else { Invoke-SafeExportQuery -Title "Prevention Profiles" -FunctionName "Get-CortexEndpointProfile" -Params (@{} + $hConn + @{ type = 'prevention' }) -CallerName $sCallerName }
        if ($SkipSections -notcontains 'Prevention Profiles') {
            $sId = "sec_$iTocIndex"; $iTocIndex++
            $aSectionFiles += ConvertTo-HTMLSectionV2 -Title "Prevention Profiles" -Id $sId -Data $aPrevention `
                -Tab "Inventory" -HiddenCols $aHiddenCols `
                -NameProperty 'name' -DetectAllColumns -EmptyMessage "No prevention profile defined." `
                -SortProperty 'name'
            $iTotal += $aPrevention.Count
        }

        Write-Progress -Activity $sCallerName -Status "Extension profiles..." -PercentComplete 15
        $aExtension = if ($SkipSections -contains 'Extension Profiles') { @() } else { Invoke-SafeExportQuery -Title "Extension Profiles" -FunctionName "Get-CortexEndpointProfile" -Params (@{} + $hConn + @{ type = 'extension' }) -CallerName $sCallerName }
        if ($SkipSections -notcontains 'Extension Profiles') {
            $sId = "sec_$iTocIndex"; $iTocIndex++
            $aSectionFiles += ConvertTo-HTMLSectionV2 -Title "Extension Profiles" -Id $sId -Data $aExtension `
                -Tab "Inventory" -HiddenCols $aHiddenCols `
                -NameProperty 'name' -DetectAllColumns -EmptyMessage "No extension profile defined." `
                -SortProperty 'name'
            $iTotal += $aExtension.Count
        }

        Write-Progress -Activity $sCallerName -Status "Installation packages..." -PercentComplete 18
        $aDistributions = if ($SkipSections -contains 'Distributions') { @() } else { Invoke-SafeExportQuery -Title "Distributions" -FunctionName "Get-CortexDistribution" -Params (@{} + $hConn + @{
            sort = @{ field = 'name'; keyword = 'asc' }
            All  = $true
        }) -CallerName $sCallerName }
        if ($SkipSections -notcontains 'Distributions') {
            $sId = "sec_$iTocIndex"; $iTocIndex++
            $aSectionFiles += ConvertTo-HTMLSectionV2 -Title "Installation Packages" -Id $sId -Data $aDistributions `
                -Tab "Inventory" -HiddenCols $aHiddenCols `
                -NameProperty 'name' -DetectAllColumns -EmptyMessage "No installation package available." `
                -SortProperty 'creation_time'
            $iTotal += $aDistributions.Count
        }

        # ===== Policies ============================================================
        Write-Progress -Activity $sCallerName -Status "Disable-prevention rules..." -PercentComplete 22
        $aDisablePrev = if ($SkipSections -contains 'Disable Prevention Rules') { @() } else { Invoke-SafeExportQuery -Title "Disable Prevention Rules" -FunctionName "Get-CortexDisablePreventionRule" -Params (@{} + $hConn + @{
            sort = @{ field = 'modification_time'; keyword = 'desc' }
            All  = $true
        }) -CallerName $sCallerName }
        if ($SkipSections -notcontains 'Disable Prevention Rules') {
            $sId = "sec_$iTocIndex"; $iTocIndex++
            $aSectionFiles += ConvertTo-HTMLSectionV2 -Title "Disable Prevention Rules" -Id $sId -Data $aDisablePrev `
                -Tab "Policies" -HiddenCols $aHiddenCols `
                -NameProperty 'rule_name' -DetectAllColumns -EmptyMessage "No disable-prevention rule defined." `
                -SortProperty 'rule_name'
            $iTotal += $aDisablePrev.Count
        }

        Write-Progress -Activity $sCallerName -Status "Disable-injection-prevention rules..." -PercentComplete 25
        $aDisableInj = if ($SkipSections -contains 'Disable Injection Prevention Rules') { @() } else { Invoke-SafeExportQuery -Title "Disable Injection Prevention Rules" -FunctionName "Get-CortexInjectionPreventionRule" -Params (@{} + $hConn + @{
            sort = @{ field = 'rule_name'; keyword = 'asc' }
            All  = $true
        }) -CallerName $sCallerName }
        if ($SkipSections -notcontains 'Disable Injection Prevention Rules') {
            $sId = "sec_$iTocIndex"; $iTocIndex++
            $aSectionFiles += ConvertTo-HTMLSectionV2 -Title "Disable Injection Prevention Rules" -Id $sId -Data $aDisableInj `
                -Tab "Policies" -HiddenCols $aHiddenCols `
                -NameProperty 'rule_name' -DetectAllColumns -EmptyMessage "No disable-injection-prevention rule defined." `
                -SortProperty 'rule_name'
            $iTotal += $aDisableInj.Count
        }

        Write-Progress -Activity $sCallerName -Status "Legacy exception rules..." -PercentComplete 28
        $aLegacy = if ($SkipSections -contains 'Legacy Exception Rules') { @() } else { Invoke-SafeExportQuery -Title "Legacy Exception Rules" -FunctionName "Get-CortexLegacyExceptionRule" -Params (@{} + $hConn + @{ All = $true }) -CallerName $sCallerName }
        if ($SkipSections -notcontains 'Legacy Exception Rules') {
            $sId = "sec_$iTocIndex"; $iTocIndex++
            $aSectionFiles += ConvertTo-HTMLSectionV2 -Title "Legacy Exception Rules" -Id $sId -Data $aLegacy `
                -Tab "Policies" -HiddenCols $aHiddenCols `
                -NameProperty 'rule_name' -DetectAllColumns -EmptyMessage "No legacy exception rule defined."
            $iTotal += $aLegacy.Count
        }

        # ===== Identity ============================================================
        Write-Progress -Activity $sCallerName -Status "Users..." -PercentComplete 32
        $aUsers = if ($SkipSections -contains 'Users') { @() } else { Invoke-SafeExportQuery -Title "Users" -FunctionName "Get-CortexUser" -Params $hConn -CallerName $sCallerName }
        if ($SkipSections -notcontains 'Users') {
            $sId = "sec_$iTocIndex"; $iTocIndex++
            $aSectionFiles += ConvertTo-HTMLSectionV2 -Title "Users" -Id $sId -Data $aUsers `
                -Tab "Identity" -HiddenCols $aHiddenCols `
                -NameProperty 'user_email' -DetectAllColumns -EmptyMessage "No user on this tenant." `
                -SortProperty 'user_email'
            $iTotal += $aUsers.Count
        }

        # Roles : -role_names is mandatory; fetch all roles by enumerating role_name
        # values seen on users. Skip silently if no name.
        Write-Progress -Activity $sCallerName -Status "Roles..." -PercentComplete 36
        $aRoleNames = @()
        if ($SkipSections -notcontains 'Users') { $aRoleNames += @($aUsers | Where-Object { $_.role_name } | Select-Object -ExpandProperty role_name -Unique) }
        $aRoleNames = @($aRoleNames | Sort-Object -Unique)
        if ($aRoleNames) {
            $aRoles = if ($SkipSections -contains 'Roles') { @() } else { Invoke-SafeExportQuery -Title "Roles" -FunctionName "Get-CortexRole" -Params (@{} + $hConn + @{ role_names = $aRoleNames }) -CallerName $sCallerName }
            if ($SkipSections -notcontains 'Roles') {
                $sId = "sec_$iTocIndex"; $iTocIndex++
                $aSectionFiles += ConvertTo-HTMLSectionV2 -Title "Roles" -Id $sId -Data $aRoles `
                    -Tab "Identity" -HiddenCols $aHiddenCols `
                    -NameProperty 'pretty_name' -DetectAllColumns -EmptyMessage "No role assigned to any user." `
                    -SortProperty 'pretty_name'
                $iTotal += $aRoles.Count
            }
        }

        # User groups : same deal, -group_names is mandatory. Derive from users.
        Write-Progress -Activity $sCallerName -Status "User Groups..." -PercentComplete 40
        $aGroupNames = @()
        if ($SkipSections -notcontains 'Users') {
            foreach ($oU in $aUsers) {
                if ($oU.groups) { $aGroupNames += @($oU.groups) }
            }
        }
        $aGroupNames = @($aGroupNames | Where-Object { $_ } | Sort-Object -Unique)
        if ($aGroupNames) {
            $aGroups = if ($SkipSections -contains 'User Groups') { @() } else { Invoke-SafeExportQuery -Title "User Groups" -FunctionName "Get-CortexUserGroup" -Params (@{} + $hConn + @{ group_names = $aGroupNames }) -CallerName $sCallerName }
            if ($SkipSections -notcontains 'User Groups') {
                $sId = "sec_$iTocIndex"; $iTocIndex++
                $aSectionFiles += ConvertTo-HTMLSectionV2 -Title "User Groups" -Id $sId -Data $aGroups `
                    -Tab "Identity" -HiddenCols $aHiddenCols `
                    -NameProperty 'group_name' -DetectAllColumns -EmptyMessage "No user group with assigned users." `
                    -SortProperty 'group_name'
                $iTotal += $aGroups.Count
            }
        }

        Write-Progress -Activity $sCallerName -Status "Authentication settings..." -PercentComplete 43
        $aAuthSet = if ($SkipSections -contains 'Authentication Settings') { @() } else { Invoke-SafeExportQuery -Title "Authentication Settings" -FunctionName "Get-CortexAuthenticationSetting" -Params $hConn -CallerName $sCallerName }
        if ($SkipSections -notcontains 'Authentication Settings') {
            $sId = "sec_$iTocIndex"; $iTocIndex++
            $aSectionFiles += ConvertTo-HTMLSectionV2 -Title "Authentication Settings (SAML)" -Id $sId -Data $aAuthSet `
                -Tab "Identity" -HiddenCols $aHiddenCols `
                -NameProperty 'name' -DetectAllColumns -EmptyMessage "No SAML authentication setting configured."
            $iTotal += $aAuthSet.Count
        }

        Write-Progress -Activity $sCallerName -Status "SAML SP metadata..." -PercentComplete 45
        $aSpMeta = if ($SkipSections -contains 'SAML SP Metadata') { @() } else { Invoke-SafeExportQuery -Title "SAML SP Metadata" -FunctionName "Get-CortexAuthenticationMetadata" -Params $hConn -CallerName $sCallerName }
        if ($SkipSections -notcontains 'SAML SP Metadata') {
            $sId = "sec_$iTocIndex"; $iTocIndex++
            $aSectionFiles += ConvertTo-HTMLSectionV2 -Title "SAML SP Metadata" -Id $sId -Data $aSpMeta `
                -Tab "Identity" -HiddenCols $aHiddenCols `
                -NameProperty 'tenant_id' -DetectAllColumns -EmptyMessage "No SAML SP metadata available."
            $iTotal += $aSpMeta.Count
        }

        # ===== Network =============================================================
        Write-Progress -Activity $sCallerName -Status "Syslog integrations..." -PercentComplete 48
        $aSyslog = if ($SkipSections -contains 'Syslog Integrations') { @() } else { Invoke-SafeExportQuery -Title "Syslog Integrations" -FunctionName "Get-CortexSyslog" -Params $hConn -CallerName $sCallerName }
        if ($SkipSections -notcontains 'Syslog Integrations') {
            $sId = "sec_$iTocIndex"; $iTocIndex++
            $aSectionFiles += ConvertTo-HTMLSectionV2 -Title "Syslog Integrations" -Id $sId -Data $aSyslog `
                -Tab "Network" -HiddenCols $aHiddenCols `
                -NameProperty 'SYSLOG_INTEGRATION_NAME' -DetectAllColumns -EmptyMessage "No syslog integration configured on this tenant."
            $iTotal += $aSyslog.Count
        }

        # ===== Monitoring ==========================================================
        Write-Progress -Activity $sCallerName -Status "Incidents (last $LastDaysIncidents d)..." -PercentComplete 55
        $aIncidents = if ($SkipSections -contains 'Incidents') { @() } else { Invoke-SafeExportQuery -Title "Incidents" -FunctionName "Get-CortexIncident" -Params (@{} + $hConn + (& $fnTimeWindowParams (& $fnSinceMs $LastDaysIncidents) 'creation_time' $MaxIncidents)) -CallerName $sCallerName }
        if ($SkipSections -notcontains 'Incidents') {
            $sId = "sec_$iTocIndex"; $iTocIndex++
            $aSectionFiles += ConvertTo-HTMLSectionV2 -Title "Incidents (last $LastDaysIncidents days)" -Id $sId -Data $aIncidents `
                -Tab "Monitoring" -HiddenCols $aHiddenCols `
                -NameProperty 'incident_id' -DetectAllColumns -EmptyMessage "No incident in the selected time window." `
                -SortProperty 'creation_time'
            $iTotal += $aIncidents.Count
        }

        Write-Progress -Activity $sCallerName -Status "Alerts (last $LastDaysAlerts d)..." -PercentComplete 65
        $aAlerts = if ($SkipSections -contains 'Alerts') { @() } else { Invoke-SafeExportQuery -Title "Alerts" -FunctionName "Get-CortexAlert" -Params (@{} + $hConn + (& $fnTimeWindowParams (& $fnSinceMs $LastDaysAlerts) 'creation_time' $MaxAlerts)) -CallerName $sCallerName }
        if ($SkipSections -notcontains 'Alerts') {
            $sId = "sec_$iTocIndex"; $iTocIndex++
            $aSectionFiles += ConvertTo-HTMLSectionV2 -Title "Alerts (last $LastDaysAlerts days)" -Id $sId -Data $aAlerts `
                -Tab "Monitoring" -HiddenCols $aHiddenCols `
                -NameProperty 'alert_id' -DetectAllColumns -EmptyMessage "No alert in the selected time window." `
                -SortProperty 'creation_time'
            $iTotal += $aAlerts.Count
        }

        # ITM (Identity Threat) sections: degrade gracefully if the tenant lacks the license.
        Write-Progress -Activity $sCallerName -Status "Risky users (ITM)..." -PercentComplete 72
        $aRiskyU = if ($SkipSections -contains 'Risky Users') { @() } else { Invoke-SafeExportQuery -Title "Risky Users" -FunctionName "Get-CortexRiskyUser" -Params $hConn -CallerName $sCallerName }
        if ($SkipSections -notcontains 'Risky Users') {
            $sId = "sec_$iTocIndex"; $iTocIndex++
            $aSectionFiles += ConvertTo-HTMLSectionV2 -Title "Risky Users" -Id $sId -Data $aRiskyU `
                -Tab "Monitoring" -HiddenCols $aHiddenCols `
                -NameProperty 'id' -DetectAllColumns -EmptyMessage "No risky user reported (or ITM not licensed)." `
                -SortProperty 'score'
            $iTotal += $aRiskyU.Count
        }

        Write-Progress -Activity $sCallerName -Status "Risky hosts (ITM)..." -PercentComplete 75
        $aRiskyH = if ($SkipSections -contains 'Risky Hosts') { @() } else { Invoke-SafeExportQuery -Title "Risky Hosts" -FunctionName "Get-CortexRiskyHost" -Params $hConn -CallerName $sCallerName }
        if ($SkipSections -notcontains 'Risky Hosts') {
            $sId = "sec_$iTocIndex"; $iTocIndex++
            $aSectionFiles += ConvertTo-HTMLSectionV2 -Title "Risky Hosts" -Id $sId -Data $aRiskyH `
                -Tab "Monitoring" -HiddenCols $aHiddenCols `
                -NameProperty 'id' -DetectAllColumns -EmptyMessage "No risky host reported (or ITM not licensed)." `
                -SortProperty 'score'
            $iTotal += $aRiskyH.Count
        }

        # ===== Audit ===============================================================
        Write-Progress -Activity $sCallerName -Status "Management audit logs (last $LastDaysAuditLogs d)..." -PercentComplete 82
        $aMgmtAudit = if ($SkipSections -contains 'Management Audit Logs') { @() } else { Invoke-SafeExportQuery -Title "Management Audit Logs" -FunctionName "Get-CortexAuditManagementLog" -Params (@{} + $hConn + (& $fnTimeWindowParams (& $fnSinceMs $LastDaysAuditLogs) 'timestamp' $MaxAuditLogs)) -CallerName $sCallerName }
        if ($SkipSections -notcontains 'Management Audit Logs') {
            $sId = "sec_$iTocIndex"; $iTocIndex++
            $aSectionFiles += ConvertTo-HTMLSectionV2 -Title "Management Audit Logs (last $LastDaysAuditLogs days)" -Id $sId -Data $aMgmtAudit `
                -Tab "Audit" -HiddenCols $aHiddenCols `
                -NameProperty 'AUDIT_OWNER_NAME' -DetectAllColumns -EmptyMessage "No management audit log in the selected time window." `
                -SortProperty 'AUDIT_INSERT_TIME'
            $iTotal += $aMgmtAudit.Count
        }

        if ($IncludeAuditAgentReports) {
            Write-Progress -Activity $sCallerName -Status "Agent audit reports (last $LastDaysAuditLogs d)..." -PercentComplete 88
            $aAgentAudit = if ($SkipSections -contains 'Agent Audit Reports') { @() } else { Invoke-SafeExportQuery -Title "Agent Audit Reports" -FunctionName "Get-CortexAuditAgentReport" -Params (@{} + $hConn + (& $fnTimeWindowParams (& $fnSinceMs $LastDaysAuditLogs) 'TIMESTAMP' $MaxAuditLogs)) -CallerName $sCallerName }
            if ($SkipSections -notcontains 'Agent Audit Reports') {
                $sId = "sec_$iTocIndex"; $iTocIndex++
                $aSectionFiles += ConvertTo-HTMLSectionV2 -Title "Agent Audit Reports (last $LastDaysAuditLogs days)" -Id $sId -Data $aAgentAudit `
                    -Tab "Audit" -HiddenCols $aHiddenCols `
                    -NameProperty 'ENDPOINTNAME' -DetectAllColumns -EmptyMessage "No agent audit report in the selected time window." `
                    -SortProperty 'TIMESTAMP'
                $iTotal += $aAgentAudit.Count
            }
        }

        # ===== Tenant ==============================================================
        if ($SkipSections -notcontains 'Tenant Info') {
            $sId = "sec_$iTocIndex"; $iTocIndex++
            $aSectionFiles += ConvertTo-HTMLSectionV2 -Title "Tenant Info" -Id $sId -Data $aTenantInfo `
                -Tab "Tenant" -HiddenCols $aHiddenCols `
                -NameProperty 'tenant_id' -DetectAllColumns -EmptyMessage "No tenant info available."
            $iTotal += $aTenantInfo.Count
        }

        Write-Progress -Activity $sCallerName -Status "Health check..." -PercentComplete 93
        $oHealth = if ($SkipSections -contains 'Health Check') { @() } else { Invoke-SafeExportQuery -Title "Health Check" -FunctionName "Get-CortexHealthCheck" -Params $hConn -CallerName $sCallerName }
        if ($oHealth) {
            $sId = "sec_$iTocIndex"; $iTocIndex++
            $aSectionFiles += ConvertTo-HTMLSectionV2 -Title "Health Check" -Id $sId -Data $oHealth `
                -Tab "Tenant" -HiddenCols $aHiddenCols `
                -NameProperty 'status' -DetectAllColumns -EmptyMessage "No health-check info available."
            $iTotal += $oHealth.Count
        }

        # ===== Build the report ====================================================
        Write-Progress -Activity $sCallerName -Status "Generating HTML report..." -PercentComplete 96

        # A tab is kept only if at least one of its sections isn't in -SkipSections.
        # An empty tab (sections fetched but returned no data) still shows; a tab
        # whose every section was explicitly skipped is dropped from the nav.
        $hTabSections = [ordered]@{
            Inventory  = @('Endpoints', 'Prevention Profiles', 'Extension Profiles', 'Installation Packages')
            Policies   = @('Disable Prevention Rules', 'Disable Injection Prevention Rules', 'Legacy Exception Rules')
            Identity   = @('Users', 'Roles', 'User Groups', 'Authentication Settings', 'SAML SP Metadata')
            Network    = @('Syslog Integrations')
            Monitoring = @('Incidents', 'Alerts', 'Risky Users', 'Risky Hosts')
            Audit      = @('Management Audit Logs', 'Agent Audit Reports')
            Tenant     = @('Tenant Info', 'Health Check')
        }
        $aTabs = @($hTabSections.Keys | Where-Object {
            @($hTabSections[$_] | Where-Object { $SkipSections -notcontains $_ }).Count -gt 0
        })

        $oReport = New-HTMLReport -Title "Cortex XDR Export - $sTimestamp" `
            -Brand "Cortex XDR Export" `
            -DeviceInfo "Palo Alto Cortex XDR / $sTenant" `
            -SectionFiles $aSectionFiles `
            -Tabs $aTabs `
            -AccentColor $sAccentColor `
            -FilePath $sFilePath `
            -ObjectCount $iTotal

        Write-Progress -Activity $sCallerName -Completed
        Write-Host "Cortex XDR configuration exported: $sFilePath ($iTotal objects)" -ForegroundColor Green

        return $oReport
    }
}
