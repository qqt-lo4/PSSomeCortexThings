function Set-CortexEndpointAlias {
    <#
    .SYNOPSIS
        POST /public_api/v1/endpoints/update_agent_name - set or clear an endpoint Alias.

    .DESCRIPTION
        Sets or modifies the Alias field on every endpoint matched by -filters.
        Passing an empty -alias clears the alias. Requires Cortex XDR Prevent or
        Pro per Endpoint.

    .PARAMETER CortexAPI
        Connection object from Connect-Cortex. Defaults to $Global:CortexInfo.

    .PARAMETER filters
        Array of filter objects identifying the target endpoints.

    .PARAMETER alias
        New alias value. Empty string clears it.

    .OUTPUTS
        Boolean.

    .EXAMPLE
        Set-CortexEndpointAlias -filters @(@{ field='endpoint_id_list'; operator='in'; value=@('agent-id-1') }) -alias 'lab-ws-1'

    .LINK
        https://docs-cortex.paloaltonetworks.com/r/Cortex-XDR-REST-API/Set-an-Endpoint-Alias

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
        [AllowEmptyString()]
        [string]$alias
    )
    Begin {
        $hArguments = Get-FunctionParameters -Simple -RemoveParam "CortexAPI"
    }
    Process {
        return Invoke-CortexAPI -CortexAPI $CortexAPI -Endpoint "/v1/endpoints/update_agent_name" -Arguments $hArguments
    }
}
