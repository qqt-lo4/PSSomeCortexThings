function Get-CortexScriptExecutionStatus {
    <#
    .SYNOPSIS
        POST /public_api/v1/scripts/get_script_execution_status - per-action counters.

    .DESCRIPTION
        Returns the per-state endpoint counters for a script-run action
        (pending, in_progress, completed, failed, timeout, canceled, expired,
        aborted, pending_abort). Use Get-CortexScriptExecutionResult for the
        per-endpoint detail. Requires Cortex XDR Pro per Endpoint or Pro per GB.

    .PARAMETER CortexAPI
        Connection object from Connect-Cortex. Defaults to $Global:CortexInfo.

    .PARAMETER action_id
        Action id from Invoke-CortexScript/Invoke-CortexScriptSnippet, or from
        the Cortex XDR console under Response > Action Center.

    .OUTPUTS
        Object with general_status, per-state endpoint counters, and error_message.

    .EXAMPLE
        Get-CortexScriptExecutionStatus -action_id '12345'

    .LINK
        https://docs-cortex.paloaltonetworks.com/r/Cortex-XDR-REST-API/Get-Script-Execution-Status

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
        [string]$action_id
    )
    Begin {
        $hArguments = Get-FunctionParameters -Simple -RemoveParam "CortexAPI"
    }
    Process {
        return Invoke-CortexAPI -CortexAPI $CortexAPI -Endpoint "/v1/scripts/get_script_execution_status" -Arguments $hArguments
    }
}
