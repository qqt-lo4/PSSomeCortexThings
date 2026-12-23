function Get-CortexXqlQueryResult {
    <#
    .SYNOPSIS
        POST /public_api/v1/xql/get_query_results - fetch XQL query results.

    .DESCRIPTION
        Polls or fetches the result of an XQL query identified by -query_id.
        Returns up to 1000 rows in 'data'; if more rows exist, the response
        carries a stream_id - feed it to Get-CortexXqlQueryResultStream to
        retrieve the rest. Requires Cortex XDR Pro per Endpoint or Pro per GB.

    .PARAMETER CortexAPI
        Connection object from Connect-Cortex. Defaults to $Global:CortexInfo.

    .PARAMETER query_id
        Execution id from Start-CortexXqlQuery or the Query Center UI.

    .PARAMETER pending_flag
        Async (true) or sync (false) mode. Default true (async, returns PENDING
        until ready).

    .PARAMETER limit
        Max rows returned inline (1..1000000, server hard-cap 1000 per response).

    .PARAMETER format
        Result encoding. json or csv.

    .OUTPUTS
        reply with status, number_of_results, query_cost, remaining_quota, and
        results (data array or stream_id).

    .EXAMPLE
        Get-CortexXqlQueryResult -query_id $sExecutionId -pending_flag $false -format json

    .LINK
        https://docs-cortex.paloaltonetworks.com/r/Cortex-XDR-REST-API/Get-XQL-Query-Results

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
        [string]$query_id,

        [bool]$pending_flag,

        [ValidateRange(1, 1000000)]
        [int]$limit,

        [ValidateSet('json', 'csv')]
        [string]$format
    )
    Begin {
        $hArguments = Get-FunctionParameters -Simple -RemoveParam "CortexAPI"
    }
    Process {
        return Invoke-CortexAPI -CortexAPI $CortexAPI -Endpoint "/v1/xql/get_query_results" -Arguments $hArguments
    }
}
