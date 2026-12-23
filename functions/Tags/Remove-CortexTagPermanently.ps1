function Remove-CortexTagPermanently {
    <#
    .SYNOPSIS
        POST /public_api/v1/tags/agents/delete_permanently - delete tags from the system.

    .DESCRIPTION
        Permanently deletes up to 10 tags from the tenant. Fails if any tag is
        still assigned to endpoints. Requires the Admin role. Use Remove-CortexTag
        first to clear assignments.

    .PARAMETER CortexAPI
        Connection object from Connect-Cortex. Defaults to $Global:CortexInfo.

    .PARAMETER tags
        Array of tag names to delete. Maximum 10 per call.

    .PARAMETER reason
        Optional free-text justification.

    .OUTPUTS
        reply object with a confirmation message.

    .EXAMPLE
        Remove-CortexTagPermanently -tags @('PCI','HIPAA') -reason 'Retired compliance scopes'

    .LINK
        https://docs-cortex.paloaltonetworks.com/r/Cortex-XDR-REST-API/Delete-Tags-Permanently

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
        [ValidateCount(1, 10)]
        [string[]]$tags,

        [string]$reason
    )
    Begin {
        $hArguments = Get-FunctionParameters -Simple -RemoveParam "CortexAPI"
    }
    Process {
        if (-not $PSCmdlet.ShouldProcess(($tags -join ', '), "Permanently delete Cortex tag(s)")) { return }
        return Invoke-CortexAPI -CortexAPI $CortexAPI -Endpoint "/v1/tags/agents/delete_permanently" -Arguments $hArguments
    }
}
