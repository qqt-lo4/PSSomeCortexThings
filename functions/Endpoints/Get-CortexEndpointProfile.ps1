function Get-CortexEndpointProfile {
    <#
    .SYNOPSIS
        POST /public_api/v1/endpoints/get_profiles - endpoint security profiles.

    .DESCRIPTION
        Returns endpoint security profiles of the requested -type (prevention or
        extension), optionally restricted to specific profile_ids. File Integrity
        Monitoring extension profiles are omitted when FIM is disabled for the
        profile's OS. The is_in_user_scope and at_risk fields are stripped from
        the response server-side. Requires the profiles_view permission.

    .PARAMETER CortexAPI
        Connection object from Connect-Cortex. Defaults to $Global:CortexInfo.

    .PARAMETER type
        Profile category. 'prevention' for standard endpoint profiles, 'extension'
        for device-control and host-firewall profiles.

    .PARAMETER profile_ids
        Optional integer ids to restrict the result set.

    .OUTPUTS
        Array of profile objects.

    .EXAMPLE
        Get-CortexEndpointProfile -type prevention

    .EXAMPLE
        Get-CortexEndpointProfile -type extension -profile_ids 1, 2

    .LINK
        https://docs-cortex.paloaltonetworks.com/r/Cortex-XDR-REST-API/Get-endpoint-security-profiles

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
        [ValidateSet('prevention', 'extension')]
        [string]$type,

        [int[]]$profile_ids
    )
    Begin {
        $hArguments = Get-FunctionParameters -Simple -RemoveParam "CortexAPI"
    }
    Process {
        return Invoke-CortexAPI -CortexAPI $CortexAPI -Endpoint "/v1/endpoints/get_profiles" -Arguments $hArguments
    }
}
