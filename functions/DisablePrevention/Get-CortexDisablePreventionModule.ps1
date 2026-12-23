function Get-CortexDisablePreventionModule {
    <#
    .SYNOPSIS
        POST /public_api/v1/disable_prevention/get_modules - module schema for an OS.

    .DESCRIPTION
        Returns the modules (and their conditions_definition schema) available
        for Disable Prevention rules on the supplied -platform. Use the
        module_id and schema when building Add/Update calls.

    .PARAMETER CortexAPI
        Connection object from Connect-Cortex. Defaults to $Global:CortexInfo.

    .PARAMETER platform
        windows, linux, or macos.

    .OUTPUTS
        Array of module descriptors.

    .EXAMPLE
        Get-CortexDisablePreventionModule -platform windows

    .LINK
        https://docs-cortex.paloaltonetworks.com/r/Cortex-XDR-REST-API/Get-Disable-Prevention-Modules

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
        [ValidateSet('windows', 'linux', 'macos')]
        [string]$platform
    )
    Begin {
        $hArguments = Get-FunctionParameters -Simple -RemoveParam "CortexAPI"
    }
    Process {
        return Invoke-CortexAPI -CortexAPI $CortexAPI -Endpoint "/v1/disable_prevention/get_modules" -Arguments $hArguments
    }
}
