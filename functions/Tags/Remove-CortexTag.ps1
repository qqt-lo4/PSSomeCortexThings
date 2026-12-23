function Remove-CortexTag {
    <#
    .SYNOPSIS
        POST /public_api/v1/tags/agents/remove - unassign a tag from filtered endpoints.

    .DESCRIPTION
        Removes a tag from every endpoint matched by -filters. Filters are
        AND-combined server-side. The tag itself is not deleted; use
        Remove-CortexTagPermanently for that. Requires Cortex XDR Prevent or
        Pro per Endpoint.

    .PARAMETER CortexAPI
        Connection object from Connect-Cortex. Defaults to $Global:CortexInfo.

    .PARAMETER filters
        Array of filter objects (field/operator/value).
        Allowed fields: endpoint_id_list, endpoint_status, dist_name, ip_list,
        group_name, platform, alias, isolate, hostname. Operators: in, gte, lte.

    .PARAMETER tag
        Tag identifier to unassign.

    .OUTPUTS
        Boolean.

    .EXAMPLE
        Remove-CortexTag -filters @(@{ field='hostname'; operator='in'; value=@('host1') }) -tag 'PCI'

    .LINK
        https://docs-cortex.paloaltonetworks.com/r/Cortex-XDR-REST-API/Remove-Tags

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
        [array]$filters,

        [Parameter(Mandatory)]
        [string]$tag
    )
    Begin {
        $hArguments = Get-FunctionParameters -Simple -RemoveParam "CortexAPI"
    }
    Process {
        return Invoke-CortexAPI -CortexAPI $CortexAPI -Endpoint "/v1/tags/agents/remove" -Arguments $hArguments
    }
}
