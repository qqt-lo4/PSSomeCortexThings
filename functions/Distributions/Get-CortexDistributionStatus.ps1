function Get-CortexDistributionStatus {
    <#
    .SYNOPSIS
        POST /public_api/v1/distributions/get_status - status of one installation package.

    .DESCRIPTION
        Returns the current status of an installation package by id. Requires
        Cortex XDR Prevent or Pro per Endpoint.

    .PARAMETER CortexAPI
        Connection object from Connect-Cortex. Defaults to $Global:CortexInfo.

    .PARAMETER distribution_id
        Installation package identifier returned by New-CortexDistribution.

    .OUTPUTS
        reply object with a status string.

    .EXAMPLE
        Get-CortexDistributionStatus -distribution_id 'abc123'

    .LINK
        https://docs-cortex.paloaltonetworks.com/r/Cortex-XDR-REST-API/Get-Distribution-status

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
        [string]$distribution_id
    )
    Begin {
        $hArguments = Get-FunctionParameters -Simple -RemoveParam "CortexAPI"
    }
    Process {
        return Invoke-CortexAPI -CortexAPI $CortexAPI -Endpoint "/v1/distributions/get_status" -Arguments $hArguments
    }
}
