function Get-CortexAuditManagementLog {
    <#
    .SYNOPSIS
        POST /public_api/v1/audits/management_logs - management audit log entries.

    .DESCRIPTION
        Returns audit entries for management actions. Filters are AND-combined
        server-side. Server caps each call at 100 results; use -All to paginate
        via the dispatcher's search_from/search_to loop.

    .PARAMETER CortexAPI
        Connection object from Connect-Cortex. Defaults to $Global:CortexInfo.

    .PARAMETER filters
        Array of filter objects (field/operator/value). AND-combined.

    .PARAMETER search_from
        Zero-based start offset in the result set.

    .PARAMETER search_to
        End offset (exclusive). Defaults server-side to 100.

    .PARAMETER sort
        Sort hashtable, e.g. @{ field = 'timestamp'; keyword = 'desc' }.

    .PARAMETER All
        Page through every result via search_from/search_to.

    .OUTPUTS
        reply object on a single call, array of audit entries with -All.

    .EXAMPLE
        Get-CortexAuditManagementLog -sort @{ field = 'timestamp'; keyword = 'asc' } -All

    .LINK
        https://docs-cortex.paloaltonetworks.com/r/Cortex-XDR-REST-API/Get-Audit-Management-Log

    .NOTES
        Author  : Loïc Ade
        Version : 1.0.0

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

        [int]$MaxResults,

        [switch]$All
    )
    Begin {
        $hArguments = Get-FunctionParameters -Simple -RemoveParam "CortexAPI", "All", "MaxResults"
    }
    Process {
        return Invoke-CortexAPI -CortexAPI $CortexAPI -Endpoint "/v1/audits/management_logs" -Arguments $hArguments -DataPath 'reply.data' -MaxResults $MaxResults -All:$All
    }
}
