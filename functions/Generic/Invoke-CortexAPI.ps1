function Invoke-CortexAPI {
    <#
    .SYNOPSIS
        Single entry point for every Cortex XDR public_api/v1 call.

    .DESCRIPTION
        Resolves the URL template, builds the JSON body (Cortex wraps every input
        in a top-level request_data object), refreshes the auth headers via the
        connection's GetHeaders() ScriptMethod, and runs the HTTP POST.

        On -All, follows Cortex's search_from / search_to pagination convention
        (max 100 items per page) and concatenates every reply.data array until
        either the page returns fewer than 100 items or total_count is reached.
        A 110 ms inter-page pause keeps the loop under the documented 10 req/sec
        tenant limit on its own; concurrent workloads must throttle separately.

        Every call rebuilds its headers from scratch. For Standard auth this is a
        no-op; for Advanced auth it is mandatory because the Authorization header
        is a SHA-256 of (key || nonce || epoch_ms) that must be unique per request.

    .PARAMETER CortexAPI
        Connection object returned by Connect-Cortex. Defaults to $Global:CortexInfo.

    .PARAMETER Endpoint
        URL fragment relative to /public_api, e.g. "/v1/endpoints/get_endpoints"
        or "/v2/xql/delete_dataset". The version segment is carried by the
        endpoint itself so we don't need a separate -ApiVersion parameter and
        don't have to chase a v3 if Cortex introduces one.
        {placeholder} tokens are resolved against the matching keys of
        -Arguments (the consumed keys are stripped from the body before it is sent).

    .PARAMETER Arguments
        Hashtable of arguments. Keys matching {placeholders} in -Endpoint are
        injected in the path; the remainder is placed under the request_data
        object of the JSON body.

    .PARAMETER Body
        Caller-supplied body, used when the endpoint expects a shape that does
        not fit the Arguments -> request_data convention (for example a body
        whose root is request and not request_data, or a body whose root holds
        sibling keys alongside request_data). Strings are sent as-is and are
        expected to already be JSON; objects are ConvertTo-Json'd here.
        When provided, -Arguments is ignored as a body source (path placeholders
        are still resolved from it).

    .PARAMETER Method
        HTTP verb. Defaults to Post because almost every Cortex endpoint is POST.
        The only currently documented exception is /v1/healthcheck which is GET
        with no body.

    .PARAMETER DataPath
        Dot-separated path navigated in the parsed JSON before the result is
        returned to the wrapper. Most Cortex endpoints stash their payload under
        'reply' (the default); some go deeper (e.g. 'reply.endpoints' on
        get_endpoint, 'reply.data' on the audit and rule fetch endpoints, 'reply.
        incidents' on get_incidents, 'reply.alerts' on get_alerts). Pass '' to
        receive the raw parsed body unchanged (a few endpoints like
        /v1/integrations/syslog/get and /v1/healthcheck have no 'reply' wrapper).
        The -All paginated loop uses the same path to find the per-page array and
        concatenate it.

    .PARAMETER All
        Follow search_from / search_to pagination and concatenate every page's
        reply.data array. Only meaningful on list endpoints that honor this
        pagination model (most /get_* endpoints do).

    .PARAMETER MaxResults
        Hard cap on the number of rows accumulated by -All. The pagination loop
        stops as soon as the running total reaches this value; any overshoot
        from the last page is sliced off. 0 (default) means no cap - the loop
        runs until total_count or a short page. Use this to bound time-windowed
        pulls (incidents, alerts, audit logs) instead of fetching every row in
        the window and trimming client-side.

    .PARAMETER ColumnTransforms
        Optional hashtable mapping column name -> ScriptBlock. Each scriptblock
        is invoked once per row that carries the column, receives the raw value
        as $args[0] / $_, and returns the transformed value the dispatcher then
        assigns back. Applied page by page during -All pagination so transforms
        run incrementally and the caller never has to walk the result set twice.
        Each Cortex wrapper that needs presentation-ready data declares its own
        per-column transforms (epoch ms -> DateTime, named-dict array -> joined
        scalar, etc.) and passes them here.

    .OUTPUTS
        Parsed response object on a single call, or the concatenated data array
        with -All.

    .EXAMPLE
        Invoke-CortexAPI -Endpoint "/v1/endpoints/get_endpoints" -Arguments @{}

    .EXAMPLE
        Invoke-CortexAPI -Endpoint "/v1/audits/management_logs" -All `
                         -Arguments @{ sort = @{ field = 'timestamp'; keyword = 'asc' } }

    .EXAMPLE
        Invoke-CortexAPI -Endpoint "/v2/xql/delete_dataset" `
                         -Arguments @{ dataset_name = 'users'; force = $true }

    .NOTES
        Author  : Loïc Ade
        Version : 1.0.0

        1.0.0 (2026-06-24) - Initial version. Same dispatcher pattern as
                             Invoke-BeyondTrustPAMAPI, adapted to Cortex's
                             POST-only verb, request_data envelope, and
                             search_from/search_to pagination.
    #>
    [CmdletBinding()]
    Param(
        [AllowNull()]
        [object]$CortexAPI,

        [Parameter(Mandatory)]
        [string]$Endpoint,

        [AllowNull()]
        [hashtable]$Arguments,

        [AllowNull()]
        [object]$Body,

        [Microsoft.PowerShell.Commands.WebRequestMethod]$Method = 'Post',

        [AllowEmptyString()]
        [string]$DataPath = 'reply',

        [int]$MaxResults = 0,

        [AllowNull()]
        [hashtable]$ColumnTransforms,

        [switch]$All
    )

    $oCortexInfo = if ($CortexAPI) { $CortexAPI } else { $Global:CortexInfo }
    if (-not $oCortexInfo) {
        throw "No Cortex XDR connection available. Use Connect-Cortex first."
    }

    # ===== URL resolution =====
    $oAPIParams     = Resolve-URLTemplate -Endpoint $Endpoint -Arguments $Arguments
    $sBaseEndpoint  = $oAPIParams.Endpoint
    $hRemainingArgs = $oAPIParams.Arguments

    $sFullBase = "https://api-$($oCortexInfo.fqdn)/public_api"
    $sURL      = "${sFullBase}${sBaseEndpoint}"

    # ===== Body construction =====
    # If the caller passed -Body, they own the shape. Otherwise we follow Cortex's
    # convention and place every non-path argument under request_data.
    if ($null -ne $Body) {
        $oBodyTemplate = $Body
    } else {
        $hInner = if ($hRemainingArgs) { $hRemainingArgs } else { @{} }
        $oBodyTemplate = @{ request_data = $hInner }
    }

    $fnSerializeBody = {
        Param($oRaw)
        if ($oRaw -is [string]) { return $oRaw }
        return ($oRaw | ConvertTo-Json -Depth 20 -Compress)
    }

    $fnInvokeOnce = {
        Param([string]$sUri, [object]$oBodyObj)
        $hHeaders = $oCortexInfo.GetHeaders()
        $hIWRParams = @{
            Uri             = $sUri
            Method          = $Method
            Headers         = $hHeaders
            UseBasicParsing = $true
        }
        # GET requests get no Content-Type / Body (Cortex's GET /healthcheck rejects a body).
        if ($Method -ne 'Get') {
            $hIWRParams['ContentType'] = 'application/json'
            $hIWRParams['Body']        = & $fnSerializeBody $oBodyObj
        }
        if ($VerbosePreference -ne 'SilentlyContinue') {
            $hSafeHeaders = @{}
            foreach ($k in $hHeaders.Keys) {
                $hSafeHeaders[$k] = if ($k -eq 'Authorization') { "$($hHeaders[$k].Substring(0, [Math]::Min(12, $hHeaders[$k].Length)))..." } else { $hHeaders[$k] }
            }
            Write-Verbose ("Invoke-CortexAPI: $($hIWRParams.Method.ToString().ToUpper()) $sUri")
            Write-Verbose ("Invoke-CortexAPI: Headers $(($hSafeHeaders | ConvertTo-Json -Compress -Depth 3))")
            if ($hIWRParams.Body) { Write-Verbose ("Invoke-CortexAPI: Body $($hIWRParams.Body)") }
        }
        Invoke-WebRequest @hIWRParams
    }

    # Navigates a dot-separated JSON path. Empty path returns the input as-is.
    $fnGetPath = {
        Param($oContent, [string]$sPath)
        if ([string]::IsNullOrEmpty($sPath)) { return $oContent }
        $oCurrent = $oContent
        foreach ($sSegment in $sPath -split '\.') {
            if ($null -eq $oCurrent) { return $null }
            $oCurrent = $oCurrent.$sSegment
        }
        return $oCurrent
    }

    # Applies the per-column transforms to a single row in place. Skips columns
    # that the row doesn't carry, so a wrapper can declare its transforms once
    # without worrying about which page returns which subset of columns.
    $fnApplyTransforms = {
        Param($oRow)
        if (-not $ColumnTransforms -or $null -eq $oRow) { return }
        foreach ($sCol in $ColumnTransforms.Keys) {
            $oProp = $oRow.PSObject.Properties[$sCol]
            if ($null -eq $oProp) { continue }
            $oRow.$sCol = & $ColumnTransforms[$sCol] $oProp.Value
        }
    }

    # ===== Single-shot =====
    if (-not $All) {
        $oResponse = & $fnInvokeOnce $sURL $oBodyTemplate
        $oContent  = $oResponse.Content | ConvertFrom-Json
        $oResult   = & $fnGetPath $oContent $DataPath
        if ($ColumnTransforms) {
            if ($oResult -is [System.Array]) {
                foreach ($oRow in $oResult) { & $fnApplyTransforms $oRow }
            } else {
                & $fnApplyTransforms $oResult
            }
        }
        return $oResult
    }

    # ===== Paginated -All =====
    # Cortex caps results at 100 per call; mutate request_data.search_from/_to
    # between calls. Stop when the page is short or we've reached total_count.
    # Bail if the body cannot be paginated this way (caller passed a non-hashtable
    # Body, or request_data is not a hashtable).
    if ($oBodyTemplate -isnot [hashtable]) {
        throw "Invoke-CortexAPI : -All requires the body to be a hashtable so request_data.search_from/_to can be set per page."
    }
    $oInner = $oBodyTemplate['request_data']
    if ($oInner -isnot [hashtable]) {
        throw "Invoke-CortexAPI : -All requires request_data to be a hashtable so search_from/_to can be set per page."
    }

    $aResults    = @()
    $iPageSize   = 100
    $iSearchFrom = 0
    while ($true) {
        $hRequestData = @{} + $oInner
        $hRequestData['search_from'] = $iSearchFrom
        $hRequestData['search_to']   = $iSearchFrom + $iPageSize

        $hBodyPage = @{} + $oBodyTemplate
        $hBodyPage['request_data'] = $hRequestData

        $oResponse = & $fnInvokeOnce $sURL $hBodyPage
        $oContent  = $oResponse.Content | ConvertFrom-Json

        # The wrapper tells us where the per-page array lives via -DataPath.
        $oPageData = & $fnGetPath $oContent $DataPath
        $aPageData = @()
        if ($oPageData -is [System.Array]) { $aPageData = @($oPageData) }
        elseif ($null -ne $oPageData)      { $aPageData = @($oPageData) }
        # Apply per-row transforms before accumulating so the caller never has
        # to walk the full result set a second time.
        if ($ColumnTransforms -and $aPageData.Count -gt 0) {
            foreach ($oRow in $aPageData) { & $fnApplyTransforms $oRow }
        }
        $aResults += $aPageData

        $iReturned = $aPageData.Count
        $iTotal    = if ($oContent.reply -and $null -ne $oContent.reply.total_count) { [int]$oContent.reply.total_count } else { -1 }

        if ($iReturned -lt $iPageSize) { break }
        if ($iTotal -ge 0 -and ($iSearchFrom + $iReturned) -ge $iTotal) { break }
        if ($MaxResults -gt 0 -and $aResults.Count -ge $MaxResults) {
            if ($aResults.Count -gt $MaxResults) { $aResults = $aResults[0..($MaxResults - 1)] }
            break
        }

        $iSearchFrom += $iPageSize
        # Stay under the documented 10 req/sec tenant limit.
        Start-Sleep -Milliseconds 110
    }
    return $aResults
}
