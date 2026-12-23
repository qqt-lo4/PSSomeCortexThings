function Get-CortexTenantInfo {
    <#
    .SYNOPSIS
        POST /public_api/v1/system/get_tenant_info - tenant licensing details.

    .DESCRIPTION
        Returns the tenant's license expiration dates, purchased quantities,
        installed/enabled counts, and data-enabled agent counts per product tier.
        Requires Cortex XDR Prevent, Pro per Endpoint, or Pro per GB.

    .PARAMETER CortexAPI
        Connection object from Connect-Cortex. Defaults to $Global:CortexInfo.

    .OUTPUTS
        Licensing summary object.

    .EXAMPLE
        Get-CortexTenantInfo

    .LINK
        https://docs-cortex.paloaltonetworks.com/r/Cortex-XDR-REST-API/Get-Tenant-Info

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
        return Invoke-CortexAPI -CortexAPI $CortexAPI -Endpoint "/v1/system/get_tenant_info" -Arguments @{}
    }
}
