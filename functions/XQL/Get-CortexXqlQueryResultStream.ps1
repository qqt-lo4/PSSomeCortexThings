function Get-CortexXqlQueryResultStream {
    <#
    .SYNOPSIS
        POST /public_api/v1/xql/get_query_results_stream - download a result stream.

    .DESCRIPTION
        Downloads the chunked stream of an XQL result set whose row count exceeds
        the 1000-row inline limit. The -stream_id comes from a previous
        Get-CortexXqlQueryResult call. Requires Cortex XDR Pro per Endpoint or
        Pro per GB.

    .PARAMETER CortexAPI
        Connection object from Connect-Cortex. Defaults to $Global:CortexInfo.

    .PARAMETER stream_id
        Stream identifier returned by Get-CortexXqlQueryResult.

    .PARAMETER is_gzip_compressed
        Request a gzipped response body (the dispatcher returns raw text).

    .OUTPUTS
        Chunked stream content from the server.

    .EXAMPLE
        Get-CortexXqlQueryResultStream -stream_id $sStreamId

    .LINK
        https://docs-cortex.paloaltonetworks.com/r/Cortex-XDR-REST-API/Get-XQL-Query-Results-Stream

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
        [string]$stream_id,

        [bool]$is_gzip_compressed
    )
    Begin {
        $hArguments = Get-FunctionParameters -Simple -RemoveParam "CortexAPI"
    }
    Process {
        return Invoke-CortexAPI -CortexAPI $CortexAPI -Endpoint "/v1/xql/get_query_results_stream" -Arguments $hArguments
    }
}
