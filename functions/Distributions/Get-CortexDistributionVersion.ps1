function Get-CortexDistributionVersion {
    <#
    .SYNOPSIS
        POST /public_api/v1/distributions/get_versions - available agent versions.

    .DESCRIPTION
        Returns the agent versions available per platform (windows, linux, macos).
        Requires Cortex XDR Prevent or Pro per Endpoint.

    .PARAMETER CortexAPI
        Connection object from Connect-Cortex. Defaults to $Global:CortexInfo.

    .OUTPUTS
        reply object with windows / linux / macos arrays.

    .EXAMPLE
        Get-CortexDistributionVersion

    .LINK
        https://docs-cortex.paloaltonetworks.com/r/Cortex-XDR-REST-API/Get-Distribution-version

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
        return Invoke-CortexAPI -CortexAPI $CortexAPI -Endpoint "/v1/distributions/get_versions" -Body @{}
    }
}
