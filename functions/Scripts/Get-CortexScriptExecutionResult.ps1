function Get-CortexScriptExecutionResult {
    <#
    .SYNOPSIS
        POST /public_api/v1/scripts/get_script_execution_results - per-endpoint outcomes.

    .DESCRIPTION
        Returns the per-endpoint outcome of a script-run action: stdout, status,
        retrieved/failed file counts, retention date, and the input scope.
        Combine with Get-CortexScriptExecutionStatus for the aggregate counters.
        Requires Cortex XDR Pro per Endpoint or Pro per GB.

    .PARAMETER CortexAPI
        Connection object from Connect-Cortex. Defaults to $Global:CortexInfo.

    .PARAMETER action_id
        Action id from Invoke-CortexScript/Invoke-CortexScriptSnippet.

    .OUTPUTS
        reply object with script_name, script_description, script_parameters,
        date_created, scope, error_message, and a per-endpoint results array.

    .EXAMPLE
        Get-CortexScriptExecutionResult -action_id '12345'

    .LINK
        https://docs-cortex.paloaltonetworks.com/r/Cortex-XDR-REST-API/Get-Script-Execution-Results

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
        return Invoke-CortexAPI -CortexAPI $CortexAPI -Endpoint "/v1/scripts/get_script_execution_results" -Arguments $hArguments
    }
}
