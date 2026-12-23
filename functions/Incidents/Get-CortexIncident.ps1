function Get-CortexIncident {
    <#
    .SYNOPSIS
        POST /public_api/v1/incidents/get_incidents - filtered incidents list.

    .DESCRIPTION
        Returns incidents matching -filters. Filter fields: modification_time,
        creation_time, incident_id, incident_id_list, description, alert_sources,
        status, starred. Operators: in, contains, gte, lte, eq, neq. Max 100
        results per call; use -All to follow search_from/search_to pagination.

    .PARAMETER CortexAPI
        Connection object from Connect-Cortex. Defaults to $Global:CortexInfo.

    .PARAMETER filters
        Array of filter objects (field/operator/value).

    .PARAMETER search_from
        Zero-based start offset.

    .PARAMETER search_to
        End offset (exclusive).

    .PARAMETER sort
        Sort hashtable, e.g. @{ field='creation_time'; keyword='desc' }.

    .PARAMETER All
        Page through every result via search_from/search_to.

    .OUTPUTS
        reply object on a single call, array of incident records with -All.

    .EXAMPLE
        Get-CortexIncident -filters @(@{ field='status'; operator='eq'; value='new' }) -All

    .LINK
        https://docs-cortex.paloaltonetworks.com/r/Cortex-XDR-REST-API/Get-all-Incidents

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
        return Invoke-CortexAPI -CortexAPI $CortexAPI -Endpoint "/v1/incidents/get_incidents" -Arguments $hArguments -DataPath 'reply.incidents' -MaxResults $MaxResults -All:$All
    }
}
