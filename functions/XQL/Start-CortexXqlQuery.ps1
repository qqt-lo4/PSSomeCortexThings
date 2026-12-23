function Start-CortexXqlQuery {
    <#
    .SYNOPSIS
        POST /public_api/v1/xql/start_xql_query - kick off an XQL query.

    .DESCRIPTION
        Submits an XQL query and returns an execution id. Poll
        Get-CortexXqlQueryResult on that id until status is SUCCESS or FAIL.
        Max 4 parallel queries per tenant. Requires Cortex XDR Pro per Endpoint
        or Pro per GB.

    .PARAMETER CortexAPI
        Connection object from Connect-Cortex. Defaults to $Global:CortexInfo.

    .PARAMETER query
        XQL query string.

    .PARAMETER tenants
        Tenant ids for MSSP multi-tenant runs. Omit on a single-tenant Cortex.

    .PARAMETER timeframe
        Hashtable with absolute or relative bounds:
        @{ from = <epoch_ms>; to = <epoch_ms> } or @{ relativeTime = <ms> }.

    .OUTPUTS
        reply string (query execution id).

    .EXAMPLE
        Start-CortexXqlQuery -query 'dataset = xdr_data | head 100' `
                             -timeframe @{ relativeTime = 86400000 }

    .LINK
        https://docs-cortex.paloaltonetworks.com/r/Cortex-XDR-REST-API/Start-an-XQL-Query

    .NOTES
        Author  : Loïc Ade
        Version : 1.0.0

        1.0.0 (2026-06-24) - Initial version.
    #>
    [CmdletBinding()]
    Param(
        [AllowNull()]
        [object]$CortexAPI,

        [Parameter(Mandatory)]
        [string]$query,

        [string[]]$tenants,

        [hashtable]$timeframe
    )
    Begin {
        $hArguments = Get-FunctionParameters -Simple -RemoveParam "CortexAPI"
    }
    Process {
        return Invoke-CortexAPI -CortexAPI $CortexAPI -Endpoint "/v1/xql/start_xql_query" -Arguments $hArguments
    }
}
