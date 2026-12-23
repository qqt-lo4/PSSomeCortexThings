function Get-CortexScriptExecutionResultFile {
    <#
    .SYNOPSIS
        POST /public_api/v1/scripts/get_script_execution_results_files - retrieved files URL.

    .DESCRIPTION
        Returns a signed download URL pointing to a zip of files retrieved by a
        script run on a specific endpoint. The link expires 10 minutes after
        issuance. Requires Cortex XDR Pro per Endpoint or Pro per GB.

    .PARAMETER CortexAPI
        Connection object from Connect-Cortex. Defaults to $Global:CortexInfo.

    .PARAMETER action_id
        Action id from Invoke-CortexScript/Invoke-CortexScriptSnippet.

    .PARAMETER endpoint_id
        Endpoint id whose retrieved files you want.

    .OUTPUTS
        Object with a DATA string carrying the signed URL.

    .EXAMPLE
        Get-CortexScriptExecutionResultFile -action_id '12345' -endpoint_id 'agent-id-1'

    .LINK
        https://docs-cortex.paloaltonetworks.com/r/Cortex-XDR-REST-API/Get-Script-Execution-Result-Files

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
        [string]$action_id,

        [Parameter(Mandatory)]
        [string]$endpoint_id
    )
    Begin {
        $hArguments = Get-FunctionParameters -Simple -RemoveParam "CortexAPI"
    }
    Process {
        return Invoke-CortexAPI -CortexAPI $CortexAPI -Endpoint "/v1/scripts/get_script_execution_results_files" -Arguments $hArguments
    }
}
