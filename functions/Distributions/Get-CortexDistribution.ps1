function Get-CortexDistribution {
    <#
    .SYNOPSIS
        POST /public_api/v1/distributions/get_distributions - list installation packages.

    .DESCRIPTION
        Returns installation packages with metadata (status, agent version,
        creation/modification times, supported sub-packages). Max 100 results
        per call. Filter and sort fields: distribution_id, name, description,
        package_type, platform, agent_version, status. Operators: eq, neq,
        contains, not_contains (the contains pair is not supported on enum
        fields). Use -All to follow search_from/search_to pagination. Requires
        Cortex XDR Prevent or Pro per Endpoint.

    .PARAMETER CortexAPI
        Connection object from Connect-Cortex. Defaults to $Global:CortexInfo.

    .PARAMETER filters
        Array of filter objects (field/operator/value).

    .PARAMETER search_from
        Zero-based start offset in the result set.

    .PARAMETER search_to
        End offset (exclusive).

    .PARAMETER sort
        Sort hashtable, e.g. @{ field='name'; keyword='asc' }. Valid sort fields:
        distribution_id, name, description, package_type, platform, agent_version,
        status. creation_time / modification_time appear in the response shape but
        the server rejects them as sort/filter keys with HTTP 500
        'Invalid parameter names: creation_time'.

    .PARAMETER All
        Page through every result via search_from/search_to.

    .OUTPUTS
        reply object on a single call, array of distribution records with -All.

    .EXAMPLE
        Get-CortexDistribution -sort @{ field='creation_time'; keyword='desc' } -All

    .LINK
        https://docs-cortex.paloaltonetworks.com/r/Cortex-XDR-REST-API/Get-Distributions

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
        return Invoke-CortexAPI -CortexAPI $CortexAPI -Endpoint "/v1/distributions/get_distributions" -Arguments $hArguments -DataPath 'reply.data' -All:$All
    }
}
