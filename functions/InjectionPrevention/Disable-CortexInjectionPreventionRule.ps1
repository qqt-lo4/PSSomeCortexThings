function Disable-CortexInjectionPreventionRule {
    <#
    .SYNOPSIS
        POST /public_api/v1/disable_injection_prevention_rules/disable - disable rules.

    .DESCRIPTION
        Disables (does not delete) the listed Disable Injection and Prevention
        rules. At least one valid rule id is required.

    .PARAMETER CortexAPI
        Connection object from Connect-Cortex. Defaults to $Global:CortexInfo.

    .PARAMETER rule_ids
        Array of rule ids to disable.

    .OUTPUTS
        reply string confirmation.

    .EXAMPLE
        Disable-CortexInjectionPreventionRule -rule_ids @($sId)

    .LINK
        https://docs-cortex.paloaltonetworks.com/r/Cortex-XDR-REST-API/Disable-Disable-Injection-and-Prevention-Rules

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
        [string[]]$rule_ids
    )
    Begin {
        $hArguments = Get-FunctionParameters -Simple -RemoveParam "CortexAPI"
    }
    Process {
        return Invoke-CortexAPI -CortexAPI $CortexAPI -Endpoint "/v1/disable_injection_prevention_rules/disable" -Arguments $hArguments
    }
}
