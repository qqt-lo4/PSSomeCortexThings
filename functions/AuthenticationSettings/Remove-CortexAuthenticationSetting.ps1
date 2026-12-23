function Remove-CortexAuthenticationSetting {
    <#
    .SYNOPSIS
        POST /public_api/v1/authentication-settings/delete - delete settings for a domain.

    .DESCRIPTION
        Deletes every authentication setting tied to the specified domain. The
        first (default) tenant configuration cannot be deleted. Requires Instance
        Administrator permissions.

    .PARAMETER CortexAPI
        Connection object from Connect-Cortex. Defaults to $Global:CortexInfo.

    .PARAMETER domain
        Domain whose authentication settings you want to delete.

    .OUTPUTS
        reply boolean.

    .EXAMPLE
        Remove-CortexAuthenticationSetting -domain 'my-test-domain.org'

    .LINK
        https://docs-cortex.paloaltonetworks.com/r/Cortex-XDR-REST-API/Delete-authentication-settings-by-domain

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
        [string]$domain
    )
    Begin {
        $hArguments = Get-FunctionParameters -Simple -RemoveParam "CortexAPI"
    }
    Process {
        return Invoke-CortexAPI -CortexAPI $CortexAPI -Endpoint "/v1/authentication-settings/delete" -Arguments $hArguments
    }
}
