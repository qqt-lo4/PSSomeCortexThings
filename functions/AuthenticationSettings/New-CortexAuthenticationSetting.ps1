function New-CortexAuthenticationSetting {
    <#
    .SYNOPSIS
        POST /public_api/v1/authentication-settings/create - create IdP SSO settings.

    .DESCRIPTION
        Creates an authentication setting for IdP SSO. You must provide either
        -metadata_url or the trio -idp_sso_url / -idp_issuer / -idp_certificate.
        Requires Instance Administrator permissions.

    .PARAMETER CortexAPI
        Connection object from Connect-Cortex. Defaults to $Global:CortexInfo.

    .PARAMETER name
        Display name for the SSO integration.

    .PARAMETER default_role
        Role auto-assigned to every user authenticated via this SAML integration.

    .PARAMETER is_account_role
        $true when the default_role was created in Cortex Gateway rather than the tenant.

    .PARAMETER domain
        Email domain associated with this SSO. Leave empty for the default SSO entry.

    .PARAMETER mappings
        IdP attribute mappings (email/firstname/lastname/group_name).

    .PARAMETER advanced_settings
        Optional advanced settings hashtable, IdP-specific.

    .PARAMETER idp_sso_url
        Login URL of the IdP. Required when -metadata_url is not used.

    .PARAMETER idp_certificate
        IdP X.509 PEM certificate. Required when -metadata_url is not used.

    .PARAMETER idp_issuer
        IdP issuer identifier. Required when -metadata_url is not used.

    .PARAMETER metadata_url
        IdP metadata URL. When provided, idp_sso_url/idp_certificate/idp_issuer are not needed.

    .OUTPUTS
        reply boolean.

    .EXAMPLE
        New-CortexAuthenticationSetting -name 'IdP configuration' -domain 'corp.com' `
            -default_role 'Analyst' -mappings @{ email = 'user@company.com' } `
            -idp_sso_url 'https://idp/sso' -idp_certificate $sCert -idp_issuer 'https://idp'

    .LINK
        https://docs-cortex.paloaltonetworks.com/r/Cortex-XDR-REST-API/Create-authentication-settings-for-IdP-SSO-or-metadata-URL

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

        [string]$domain,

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
        return Invoke-CortexAPI -CortexAPI $CortexAPI -Endpoint "/v1/authentication-settings/create" -Arguments $hArguments
    }
}
