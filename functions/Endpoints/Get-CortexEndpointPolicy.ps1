function Get-CortexEndpointPolicy {
    <#
    .SYNOPSIS
        POST /public_api/v1/endpoints/get_policy - policy name for one endpoint.

    .DESCRIPTION
        Returns the policy name currently assigned to a specific endpoint id.
        Requires Cortex XDR Prevent or Pro per Endpoint.

    .PARAMETER CortexAPI
        Connection object from Connect-Cortex. Defaults to $Global:CortexInfo.

    .PARAMETER endpoint_id
        Endpoint identifier (agent_id from Get-CortexEndpoint*).

    .OUTPUTS
        Object with a policy_name property.

    .EXAMPLE
        Get-CortexEndpointPolicy -endpoint_id '8d8a0b2f4f1c4b9a8e6f3c2b1a0d9e8f'

    .LINK
        https://docs-cortex.paloaltonetworks.com/r/Cortex-XDR-REST-API/Get-Policy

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
        [string]$endpoint_id
    )
    Begin {
        $hArguments = Get-FunctionParameters -Simple -RemoveParam "CortexAPI"
    }
    Process {
        return Invoke-CortexAPI -CortexAPI $CortexAPI -Endpoint "/v1/endpoints/get_policy" -Arguments $hArguments
    }
}
