function Remove-CortexDisablePreventionRule {
    <#
    .SYNOPSIS
        POST /public_api/v1/disable_prevention/delete - delete Disable Prevention rules.

    .DESCRIPTION
        Deletes the listed Disable Prevention rules. Returns the outcome message
        from the API.

    .PARAMETER CortexAPI
        Connection object from Connect-Cortex. Defaults to $Global:CortexInfo.

    .PARAMETER rule_ids
        Array of rule ids to delete.

    .OUTPUTS
        reply string with the outcome message.

    .EXAMPLE
        Remove-CortexDisablePreventionRule -rule_ids @($sId)

    .LINK
        https://docs-cortex.paloaltonetworks.com/r/Cortex-XDR-REST-API/Delete-Disable-Prevention-Rules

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
        [string[]]$rule_ids
    )
    Begin {
        $hArguments = Get-FunctionParameters -Simple -RemoveParam "CortexAPI"
    }
    Process {
        if (-not $PSCmdlet.ShouldProcess(($rule_ids -join ', '), "Delete Cortex disable prevention rule(s)")) { return }
        return Invoke-CortexAPI -CortexAPI $CortexAPI -Endpoint "/v1/disable_prevention/delete" -Arguments $hArguments
    }
}
