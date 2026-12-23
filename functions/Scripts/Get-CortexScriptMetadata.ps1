function Get-CortexScriptMetadata {
    <#
    .SYNOPSIS
        POST /public_api/v1/scripts/get_script_metadata - script metadata by uid.

    .DESCRIPTION
        Returns description, input parameter spec, supported platforms, output
        shape, and risk flag of one script. Requires Cortex XDR Pro per Endpoint
        or Pro per GB.

    .PARAMETER CortexAPI
        Connection object from Connect-Cortex. Defaults to $Global:CortexInfo.

    .PARAMETER script_uid
        Script GUID returned by Get-CortexScript.

    .OUTPUTS
        Object with script_id, name, description, modification_date, created_by,
        is_high_risk, *_supported, entry_point, script_input, script_output_type,
        script_output_dictionary_definitions.

    .EXAMPLE
        Get-CortexScriptMetadata -script_uid $sUid

    .LINK
        https://docs-cortex.paloaltonetworks.com/r/Cortex-XDR-REST-API/Get-Script-Metadata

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
        [string]$script_uid
    )
    Begin {
        $hArguments = Get-FunctionParameters -Simple -RemoveParam "CortexAPI"
    }
    Process {
        return Invoke-CortexAPI -CortexAPI $CortexAPI -Endpoint "/v1/scripts/get_script_metadata" -Arguments $hArguments
    }
}
