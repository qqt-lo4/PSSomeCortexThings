function Get-CortexAlert {
    <#
    .SYNOPSIS
        POST /public_api/v1/alerts/get_alerts - filtered alerts list.

    .DESCRIPTION
        Returns alerts matching -filters. Filter fields: alert_id_list,
        alert_source, severity, creation_time, server_creation_time. Operators:
        in, gte, lte. Max 100 results per call; use -All to follow
        search_from/search_to pagination. Requires Cortex XDR Prevent, Pro per
        Endpoint, or Pro per GB.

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
        reply object on a single call, array of alert records with -All.

    .EXAMPLE
        Get-CortexAlert -filters @(@{ field='severity'; operator='in'; value=@('high','critical') }) -All

    .LINK
        https://docs-cortex.paloaltonetworks.com/r/Cortex-XDR-REST-API/Get-all-Alerts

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
        return Invoke-CortexAPI -CortexAPI $CortexAPI -Endpoint "/v1/alerts/get_alerts" -Arguments $hArguments -DataPath 'reply.alerts' -MaxResults $MaxResults -All:$All
    }
}
