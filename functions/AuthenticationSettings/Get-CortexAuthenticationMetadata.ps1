function Get-CortexAuthenticationMetadata {
    <#
    .SYNOPSIS
        POST /public_api/v1/authentication-settings/get/metadata - tenant SP metadata.

    .DESCRIPTION
        Returns the service-provider metadata (sp_entity_id, sp_url, sp_logout_url,
        tenant_id) used to configure the IdP side. Requires Instance Administrator
        permissions.

    .PARAMETER CortexAPI
        Connection object from Connect-Cortex. Defaults to $Global:CortexInfo.

    .OUTPUTS
        reply object containing sp_entity_id, sp_logout_url, sp_url and tenant_id.

    .EXAMPLE
        Get-CortexAuthenticationMetadata

    .LINK
        https://docs-cortex.paloaltonetworks.com/r/Cortex-XDR-REST-API/Get-IdP-metadata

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
        return Invoke-CortexAPI -CortexAPI $CortexAPI -Endpoint "/v1/authentication-settings/get/metadata" -Arguments @{}
    }
}
