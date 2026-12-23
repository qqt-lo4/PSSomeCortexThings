function Get-CortexEndpoint {
    <#
    .SYNOPSIS
        POST /public_api/v1/endpoints/get_endpoint - filtered, paginated endpoint list.

    .DESCRIPTION
        Returns the rich endpoint payload (os, AD context, content version, isolation
        state, policies, etc.) under server-side filters. Filters are AND-combined,
        page size is capped at 100; use -All to follow search_from/search_to
        pagination. For a quick agent-id-only enumeration of every endpoint, use
        Get-CortexEndpointList. Requires Cortex XDR Prevent or Pro per Endpoint.

    .PARAMETER CortexAPI
        Connection object from Connect-Cortex. Defaults to $Global:CortexInfo.

    .PARAMETER filters
        Array of filter objects (field/operator/value). AND-combined.

    .PARAMETER search_from
        Zero-based start offset in the result set.

    .PARAMETER search_to
        End offset (exclusive). Defaults server-side to 100.

    .PARAMETER sort
        Sort hashtable, e.g. @{ field = 'endpoint_id'; keyword = 'asc' }.

    .PARAMETER All
        Page through every result via search_from/search_to.

    .OUTPUTS
        Endpoint records (single page or full set with -All) with epoch ms
        timestamps converted to [datetime] and the operational_status_* fields
        flattened so the renderer sees plain values, not arrays of named
        ordered-dictionaries that V2 would wrongly chip-link.

    .EXAMPLE
        Get-CortexEndpoint -filters @(@{ field='endpoint_status'; operator='eq'; value='disconnected' }) -All

    .LINK
        https://docs-cortex.paloaltonetworks.com/r/Cortex-XDR-REST-API/Get-Endpoint

    .NOTES
        Author  : Loïc Ade
        Version : 1.1.0

        1.1.0 (2026-06-25) - Transform epoch ms timestamps to [datetime] and
                             flatten operational_status_description /
                             operational_status_details before returning, so
                             consumers (HTML renderer, scripts) get
                             presentation-ready values rather than raw API
                             shapes.
        1.0.0 (2026-06-24) - Initial version.
    #>
    [CmdletBinding()]
    Param(
        [AllowNull()]
        [object]$CortexAPI,

        [array]$filters,

        [int]$search_from,

        [int]$search_to,

        [hashtable]$sort,

        [switch]$All
    )
    Begin {
        $hArguments = Get-FunctionParameters -Simple -RemoveParam "CortexAPI", "All"

        # Cortex returns epoch milliseconds for timestamps and arrays of named
        # ordered-dictionaries for the two operational_status_* columns. Declare
        # per-column transforms; the dispatcher applies them page by page.
        $fnEpoch = {
            Param($oV)
            if ($oV -and ($oV -as [int64]) -gt 0) { Convert-EpochDateTime ([int64]$oV) } else { $oV }
        }
        $hTransforms = @{
            first_seen                = $fnEpoch
            last_seen                 = $fnEpoch
            install_date              = $fnEpoch
            isolated_date             = $fnEpoch
            content_release_timestamp = $fnEpoch
            last_content_update_time  = $fnEpoch
            operational_status_description = {
                Param($oV)
                if ($oV -is [System.Collections.IEnumerable] -and $oV -isnot [string]) {
                    $aNames = @($oV | ForEach-Object {
                        if ($null -eq $_) { return }
                        if ($_ -is [System.Collections.IDictionary] -and $_.Contains('name')) { $_['name'] }
                        elseif ($_.PSObject.Properties['name']) { $_.name }
                        else { "$_" }
                    })
                    return ($aNames -join ', ')
                }
                return $oV
            }
            operational_status_details = {
                Param($oV)
                if ($null -ne $oV -and $oV -isnot [string] -and
                    ($oV -is [System.Collections.IDictionary] -or
                     $oV -is [System.Collections.IEnumerable] -or
                     $oV -is [PSCustomObject])) {
                    try { return ($oV | ConvertTo-Json -Depth 6 -Compress) }
                    catch { return "$oV" }
                }
                return $oV
            }
        }
    }
    Process {
        return Invoke-CortexAPI -CortexAPI $CortexAPI -Endpoint "/v1/endpoints/get_endpoint" `
            -Arguments $hArguments -DataPath 'reply.endpoints' -ColumnTransforms $hTransforms -All:$All
    }
}
