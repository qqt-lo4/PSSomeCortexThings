function Invoke-CortexScriptSnippet {
    <#
    .SYNOPSIS
        POST /public_api/v1/scripts/run_snippet_code_script - run an inline snippet.

    .DESCRIPTION
        Sends a code snippet to one or more endpoints for execution. Use
        Invoke-CortexScript instead when the script already exists in the script
        library. -filters must include exactly one block with field
        'endpoint_id_list', operator 'in', and an array of endpoint ids.

    .PARAMETER CortexAPI
        Connection object from Connect-Cortex. Defaults to $Global:CortexInfo.

    .PARAMETER filters
        Array of filter objects targeting endpoints.

    .PARAMETER snippet_code
        Inline script snippet to execute.

    .PARAMETER timeout
        Per-endpoint timeout in seconds. Default server-side: 600.

    .PARAMETER incident_id
        Optional incident id to surface the action in that incident's timeline.

    .OUTPUTS
        Object with action_id and endpoints_count.

    .EXAMPLE
        Invoke-CortexScriptSnippet `
            -filters @(@{ field='endpoint_id_list'; operator='in'; value=@('agent-id-1') }) `
            -snippet_code 'Write-Host hello'

    .LINK
        https://docs-cortex.paloaltonetworks.com/r/Cortex-XDR-REST-API/Run-Snippet-Code-Script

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
        [array]$filters,

        [Parameter(Mandatory)]
        [string]$snippet_code,

        [int]$timeout,

        [string]$incident_id
    )
    Begin {
        $hArguments = Get-FunctionParameters -Simple -RemoveParam "CortexAPI"
    }
    Process {
        return Invoke-CortexAPI -CortexAPI $CortexAPI -Endpoint "/v1/scripts/run_snippet_code_script" -Arguments $hArguments
    }
}
