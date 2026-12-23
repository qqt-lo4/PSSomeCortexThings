function Update-CortexAuthenticationSetting {
    <#
    .SYNOPSIS
        POST /public_api/v1/authentication-settings/update - update IdP SSO settings.

    .DESCRIPTION
        Updates an existing authentication setting. To rename the domain, pass
        both -current_domain_value and -new_domain_value. To update the default
        domain, pass empty strings for both. Requires Instance Administrator
        permissions.

    .PARAMETER CortexAPI
        Connection object from Connect-Cortex. Defaults to $Global:CortexInfo.

    .PARAMETER name
        SSO integration name.

    .PARAMETER default_role
        Default role auto-assigned to every user authenticated via SAML.

    .PARAMETER is_account_role
        $true when the default_role was created in Cortex Gateway rather than the tenant.

    .PARAMETER current_domain_value
        Domain whose settings you want to update.

    .PARAMETER new_domain_value
        New domain value if you want to rename it.

    .PARAMETER mappings
        IdP attribute mappings hashtable.

    .PARAMETER advanced_settings
        IdP advanced settings hashtable.

    .PARAMETER idp_sso_url
        IdP SSO URL. When provided, -idp_certificate and -idp_issuer must be too.

    .PARAMETER idp_certificate
        IdP X.509 PEM certificate.

    .PARAMETER idp_issuer
        IdP issuer identifier.

    .PARAMETER metadata_url
        IdP metadata URL.

    .OUTPUTS
        reply boolean.

    .EXAMPLE
        Update-CortexAuthenticationSetting -name 'IdP configuration' `
            -current_domain_value 'my-test-domain.com' -new_domain_value 'my-test-domain.org'

    .LINK
        https://docs-cortex.paloaltonetworks.com/r/Cortex-XDR-REST-API/Update-authentication-settings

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
        [string]$name,

        [string]$default_role,

        [bool]$is_account_role,

        [string]$current_domain_value,

        [string]$new_domain_value,

        [hashtable]$mappings,

        [hashtable]$advanced_settings,

        [string]$idp_sso_url,

        [string]$idp_certificate,

        [string]$idp_issuer,

        [string]$metadata_url
    )
    Begin {
        $hArguments = Get-FunctionParameters -Simple -RemoveParam "CortexAPI"
    }
    Process {
        return Invoke-CortexAPI -CortexAPI $CortexAPI -Endpoint "/v1/authentication-settings/update" -Arguments $hArguments
    }
}
