function Get-CortexRiskyHost {
    <#
    .SYNOPSIS
        POST /public_api/v1/get_risky_hosts - all risky hosts.

    .DESCRIPTION
        Returns every endpoint with a non-zero risk score and the incidents
        driving it. Requires the Identity Threat Module license.

    .PARAMETER CortexAPI
        Connection object from Connect-Cortex. Defaults to $Global:CortexInfo.

    .OUTPUTS
        reply array of risky-host records.

    .EXAMPLE
        Get-CortexRiskyHost

    .LINK
        https://docs-cortex.paloaltonetworks.com/r/Cortex-XDR-REST-API/Get-Risky-Hosts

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
        return Invoke-CortexAPI -CortexAPI $CortexAPI -Endpoint "/v1/get_risky_hosts" -Body @{}
    }
}
