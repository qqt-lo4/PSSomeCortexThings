function Remove-CortexLegacyExceptionRule {
    <#
    .SYNOPSIS
        POST /public_api/v1/legacy_exceptions/delete - delete legacy exception rules.

    .DESCRIPTION
        Deletes the legacy exception rules whose ids are in -exception_ids.
        Returns the number of rules that were actually deleted.

    .PARAMETER CortexAPI
        Connection object from Connect-Cortex. Defaults to $Global:CortexInfo.

    .PARAMETER exception_ids
        Array of legacy exception rule ids to delete.

    .OUTPUTS
        Integer count of deleted rules.

    .EXAMPLE
        Remove-CortexLegacyExceptionRule -exception_ids @($sId1, $sId2)

    .LINK
        https://docs-cortex.paloaltonetworks.com/r/Cortex-XDR-REST-API/Delete-Legacy-Exception-Rules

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
        [string[]]$exception_ids
    )
    Begin {
        $hArguments = Get-FunctionParameters -Simple -RemoveParam "CortexAPI"
    }
    Process {
        if (-not $PSCmdlet.ShouldProcess(($exception_ids -join ', '), "Delete Cortex legacy exception rule(s)")) { return }
        return Invoke-CortexAPI -CortexAPI $CortexAPI -Endpoint "/v1/legacy_exceptions/delete" -Arguments $hArguments
    }
}
