function Get-CortexAuthenticationSetting {
    <#
    .SYNOPSIS
        POST /public_api/v1/authentication-settings/get/settings - all SSO domains.

    .DESCRIPTION
        Returns every authentication setting configured on the tenant. Requires
        Instance Administrator permissions.

    .PARAMETER CortexAPI
        Connection object from Connect-Cortex. Defaults to $Global:CortexInfo.

    .OUTPUTS
        Array of authentication-setting objects.

    .EXAMPLE
        Get-CortexAuthenticationSetting

    .LINK
        https://docs-cortex.paloaltonetworks.com/r/Cortex-XDR-REST-API/Get-authentication-settings-for-all-configured-domains

    .NOTES
        Author  : Loïc Ade
        Version : 1.0.0

        1.0.0 (2026-06-24) - Initial version.
    #>
    [CmdletBinding()]
    Param(
        [AllowNull()]
        [object]$CortexAPI
    )
    Process {
        return Invoke-CortexAPI -CortexAPI $CortexAPI -Endpoint "/v1/authentication-settings/get/settings" -Arguments @{}
    }
}
