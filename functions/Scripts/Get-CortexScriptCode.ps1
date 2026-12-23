function Get-CortexScriptCode {
    <#
    .SYNOPSIS
        POST /public_api/v1/scripts/get_script_code - source of a library script.

    .DESCRIPTION
        Returns the source code of one script identified by -script_uid.
        Requires Cortex XDR Pro per Endpoint or Pro per GB.

    .PARAMETER CortexAPI
        Connection object from Connect-Cortex. Defaults to $Global:CortexInfo.

    .PARAMETER script_uid
        Script GUID returned by Get-CortexScript.

    .OUTPUTS
        reply string containing the script source.

    .EXAMPLE
        Get-CortexScriptCode -script_uid $sUid

    .LINK
        https://docs-cortex.paloaltonetworks.com/r/Cortex-XDR-REST-API/Get-Script-Code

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
        return Invoke-CortexAPI -CortexAPI $CortexAPI -Endpoint "/v1/scripts/get_script_code" -Arguments $hArguments
    }
}
