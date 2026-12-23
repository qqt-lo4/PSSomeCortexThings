function Get-CortexDistributionUrl {
    <#
    .SYNOPSIS
        POST /public_api/v1/distributions/get_dist_url - download URL for a package.

    .DESCRIPTION
        Returns the download URL of an installation package for the requested
        target -package_type. Requires Cortex XDR Prevent or Pro per Endpoint.

    .PARAMETER CortexAPI
        Connection object from Connect-Cortex. Defaults to $Global:CortexInfo.

    .PARAMETER distribution_id
        Installation package identifier returned by New-CortexDistribution.

    .PARAMETER package_type
        Output package format. upgrade, sh, rpm, deb, aarch64_sh, aarch64_rpm,
        aarch64_deb, pkg, x86, x64, or arm.

    .OUTPUTS
        reply object with a distribution_url string.

    .EXAMPLE
        Get-CortexDistributionUrl -distribution_id 'abc123' -package_type x64

    .LINK
        https://docs-cortex.paloaltonetworks.com/r/Cortex-XDR-REST-API/Get-Distribution-URL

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
        [string]$distribution_id,

        [Parameter(Mandatory)]
        [ValidateSet('upgrade', 'sh', 'rpm', 'deb', 'aarch64_sh', 'aarch64_rpm', 'aarch64_deb', 'pkg', 'x86', 'x64', 'arm')]
        [string]$package_type
    )
    Begin {
        $hArguments = Get-FunctionParameters -Simple -RemoveParam "CortexAPI"
    }
    Process {
        return Invoke-CortexAPI -CortexAPI $CortexAPI -Endpoint "/v1/distributions/get_dist_url" -Arguments $hArguments
    }
}
