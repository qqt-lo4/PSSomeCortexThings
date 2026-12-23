function Get-CortexInjectionPreventionRule {
    <#
    .SYNOPSIS
        POST /public_api/v1/disable_injection_prevention_rules/fetch - paginated rules list.

    .DESCRIPTION
        Returns Disable Injection and Prevention rules matching -filters with
        the standard search_from/search_to/sort triplet. Filter operators: eq,
        neq, gte, lte, contains, not_contains.

    .PARAMETER CortexAPI
        Connection object from Connect-Cortex. Defaults to $Global:CortexInfo.

    .PARAMETER filters
        Array of filter objects (field/operator/value).

    .PARAMETER search_from
        Zero-based start offset.

    .PARAMETER search_to
        End offset (exclusive).

    .PARAMETER sort
        Sort hashtable, e.g. @{ field='rule_name'; keyword='asc' }.

    .OUTPUTS
        reply with data array, filter_count, total_count.

    .EXAMPLE
        Get-CortexInjectionPreventionRule -sort @{ field='rule_name'; keyword='asc' }

    .LINK
        https://docs-cortex.paloaltonetworks.com/r/Cortex-XDR-REST-API/Get-Disable-Injection-and-Prevention-rules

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
        return Invoke-CortexAPI -CortexAPI $CortexAPI -Endpoint "/v1/disable_injection_prevention_rules/fetch" -Arguments $hArguments -DataPath 'reply.data' -All:$All
    }
}
