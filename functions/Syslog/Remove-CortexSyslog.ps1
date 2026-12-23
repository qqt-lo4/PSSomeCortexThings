function Remove-CortexSyslog {
    <#
    .SYNOPSIS
        POST /public_api/v1/integrations/syslog/delete - delete syslog integrations.

    .DESCRIPTION
        Deletes syslog integrations matched by -filters (field 'name',
        operator 'EQ'). An empty or omitted -filters deletes every syslog
        integration on the tenant; ShouldProcess prompts before sending the
        request so the wipe is intentional. Requires the View/Edit Alert
        Notification permission.

    .PARAMETER CortexAPI
        Connection object from Connect-Cortex. Defaults to $Global:CortexInfo.

    .PARAMETER filters
        Array of filter objects (field/operator/value). Omit or empty to delete
        every syslog integration.

    .OUTPUTS
        None on success.

    .EXAMPLE
        Remove-CortexSyslog -filters @(@{ field='name'; operator='EQ'; value='siem-1' })

    .LINK
        https://docs-cortex.paloaltonetworks.com/r/Cortex-XDR-REST-API/Delete-all-or-filtered-syslog-integrations

    .NOTES
        Author  : Loïc Ade
        Version : 1.0.0

        1.0.0 (2026-06-24) - Initial version.
    #>
    [CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'High')]
    Param(
        [AllowNull()]
        [object]$CortexAPI,

        [array]$filters
    )
    Begin {
        $hArguments = Get-FunctionParameters -Simple -RemoveParam "CortexAPI"
    }
    Process {
        $sTarget = if ($filters) { ($filters | ConvertTo-Json -Compress -Depth 5) } else { 'ALL syslog integrations' }
        if (-not $PSCmdlet.ShouldProcess($sTarget, "Delete Cortex syslog integration(s)")) { return }
        return Invoke-CortexAPI -CortexAPI $CortexAPI -Endpoint "/v1/integrations/syslog/delete" -Arguments $hArguments
    }
}
