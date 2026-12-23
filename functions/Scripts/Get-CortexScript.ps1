function Get-CortexScript {
    <#
    .SYNOPSIS
        POST /public_api/v1/scripts/get_scripts - filtered list of library scripts.

    .DESCRIPTION
        Returns scripts matching -filters. Filter fields: name, description,
        created_by, script_uid, modification_date, windows_supported,
        linux_supported, macos_supported, is_high_risk. Operators: in, gte, lte
        (gte/lte typically only on modification_date). Requires Cortex XDR Pro
        per Endpoint or Pro per GB.

    .PARAMETER CortexAPI
        Connection object from Connect-Cortex. Defaults to $Global:CortexInfo.

    .PARAMETER filters
        Array of filter objects (field/operator/value).

    .OUTPUTS
        reply object with total_count, result_count, scripts array.

    .EXAMPLE
        Get-CortexScript -filters @(@{ field='windows_supported'; operator='in'; value=@($true) })

    .LINK
        https://docs-cortex.paloaltonetworks.com/r/Cortex-XDR-REST-API/Get-Scripts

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
        [array]$filters
    )
    Begin {
        $hArguments = Get-FunctionParameters -Simple -RemoveParam "CortexAPI"
    }
    Process {
        return Invoke-CortexAPI -CortexAPI $CortexAPI -Endpoint "/v1/scripts/get_scripts" -Arguments $hArguments
    }
}
