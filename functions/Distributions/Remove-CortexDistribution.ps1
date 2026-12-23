function Remove-CortexDistribution {
    <#
    .SYNOPSIS
        POST /public_api/v1/distributions/delete - delete an installation package.

    .DESCRIPTION
        Deletes an installation package by id. New agents using the package -
        including VDI clones - lose their ability to register. Requires Cortex
        XDR Prevent or Pro per Endpoint.

    .PARAMETER CortexAPI
        Connection object from Connect-Cortex. Defaults to $Global:CortexInfo.

    .PARAMETER distribution_id
        Installation package identifier returned by New-CortexDistribution.

    .OUTPUTS
        Boolean.

    .EXAMPLE
        Remove-CortexDistribution -distribution_id 'abc123'

    .LINK
        https://docs-cortex.paloaltonetworks.com/r/Cortex-XDR-REST-API/Delete-agent-installation-packages

    .NOTES
        Author  : Loïc Ade
        Version : 1.0.0

        1.0.0 (2026-06-24) - Initial version.
    #>
    [CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'High')]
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
        if (-not $PSCmdlet.ShouldProcess($distribution_id, "Delete Cortex installation package")) { return }
        return Invoke-CortexAPI -CortexAPI $CortexAPI -Endpoint "/v1/distributions/delete" -Arguments $hArguments
    }
}
