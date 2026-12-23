function Get-CortexDisablePreventionRule {
    <#
    .SYNOPSIS
        POST /public_api/v1/disable_prevention/fetch - paginated Disable Prevention rules.

    .DESCRIPTION
        Returns Disable Prevention rules matching -filters with the standard
        search_from/search_to/sort triplet. Filter operators: eq, neq, gte, lte,
        contains, not_contains.

    .PARAMETER CortexAPI
        Connection object from Connect-Cortex. Defaults to $Global:CortexInfo.

    .PARAMETER filters
        Array of filter objects (field/operator/value).

    .PARAMETER search_from
        Zero-based start offset.

    .PARAMETER search_to
        End offset (exclusive).

    .PARAMETER sort
        Sort hashtable, e.g. @{ field='modification_time'; keyword='desc' }.

    .PARAMETER All
        Page through every result via search_from/search_to.

    .OUTPUTS
        Rule records plus filter_count and total_count.

    .EXAMPLE
        Get-CortexDisablePreventionRule -sort @{ field='modification_time'; keyword='desc' }

    .LINK
        https://docs-cortex.paloaltonetworks.com/r/Cortex-XDR-REST-API/Get-Disable-Prevention-Rules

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

        [switch]$All
    )
    Begin {
        $hArguments = Get-FunctionParameters -Simple -RemoveParam "CortexAPI", "All"
    }
    Process {
        return Invoke-CortexAPI -CortexAPI $CortexAPI -Endpoint "/v1/disable_prevention/fetch" -Arguments $hArguments -DataPath 'reply.data' -All:$All
    }
}
