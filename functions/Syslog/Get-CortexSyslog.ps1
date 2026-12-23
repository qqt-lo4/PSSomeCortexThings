function Get-CortexSyslog {
    <#
    .SYNOPSIS
        POST /public_api/v1/integrations/syslog/get - list syslog integrations.

    .DESCRIPTION
        Returns syslog server integrations, optionally narrowed by -filters
        (field in name/id/address/status, operator 'EQ'). Requires the View
        Alert Notification permission.

        When -filters is omitted, the wrapper issues two calls (status EQ
        ENABLED + status EQ DISABLED) and merges the result. Reason: Cortex's
        public_api rejects an empty filters array with HTTP 500
        'request_data must contain filters', even though the doc lists the
        field as optional and the only documented operator is EQ - so there
        is no documented "match-all" filter.

    .PARAMETER CortexAPI
        Connection object from Connect-Cortex. Defaults to $Global:CortexInfo.

    .PARAMETER filters
        Array of filter objects (field/operator/value). Omit for the
        match-all 2-call fallback described above.

    .OUTPUTS
        Array of syslog integration records (deduplicated by id when -filters
        is omitted).

    .EXAMPLE
        Get-CortexSyslog

    .EXAMPLE
        Get-CortexSyslog -filters @(@{ field='status'; operator='EQ'; value='ENABLED' })

    .LINK
        https://docs-cortex.paloaltonetworks.com/r/Cortex-XDR-REST-API/Get-all-or-filtered-syslog-servers

    .NOTES
        Author  : Loïc Ade
        Version : 1.1.0

        1.1.0 (2026-06-26) - When -filters is empty, issue two calls
                             (ENABLED + DISABLED) and merge. The empty-array
                             body is rejected by the API server (the doc says
                             optional but the implementation enforces a
                             non-empty filters list).
        1.0.0 (2026-06-24) - Initial version.
    #>
    [CmdletBinding()]
    Param(
        [AllowNull()]
        [object]$CortexAPI,

        [array]$filters
    )
    Process {
        # Caller passed an explicit filter -> single call, pass through.
        if ($filters -and $filters.Count -gt 0) {
            return Invoke-CortexAPI -CortexAPI $CortexAPI `
                -Endpoint "/v1/integrations/syslog/get" `
                -Arguments @{ filters = $filters } -DataPath 'objects'
        }

        # No filter -> two calls covering every known status, merged by id.
        $aMerged  = @()
        $hSeenIds = @{}
        foreach ($sStatus in 'ENABLED', 'DISABLED') {
            $hParams = @{
                filters = @(@{ field = 'status'; operator = 'EQ'; value = $sStatus })
            }
            try {
                $aPage = @(Invoke-CortexAPI -CortexAPI $CortexAPI `
                    -Endpoint "/v1/integrations/syslog/get" `
                    -Arguments $hParams -DataPath 'objects')
            } catch {
                Write-Warning "Get-CortexSyslog ($sStatus) : $_"
                continue
            }
            foreach ($oItem in $aPage) {
                $oId = $oItem.SYSLOG_INTEGRATION_ID
                if ($null -ne $oId -and -not $hSeenIds.ContainsKey($oId)) {
                    $hSeenIds[$oId] = $true
                    $aMerged += $oItem
                }
            }
        }
        return $aMerged
    }
}
