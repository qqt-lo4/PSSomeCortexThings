function Update-CortexDisablePreventionRule {
    <#
    .SYNOPSIS
        POST /public_api/v1/disable_prevention/edit - edit a Disable Prevention rule.

    .DESCRIPTION
        Edits an existing Disable Prevention rule. Only -rule_id is mandatory;
        pass only the fields you want to update.

    .PARAMETER CortexAPI
        Connection object from Connect-Cortex. Defaults to $Global:CortexInfo.

    .PARAMETER rule_id
        Target rule id.

    .PARAMETER rule_name
        New rule name.

    .PARAMETER description
        New description.

    .PARAMETER platform
        windows, linux, or macos.

    .PARAMETER module_ids
        Module ids.

    .PARAMETER conditions
        Module-specific conditions.

    .PARAMETER status
        enabled or disabled.

    .PARAMETER scope
        global or profile.

    .PARAMETER profile_ids
        Profile ids; required when -scope changes to 'profile'.

    .OUTPUTS
        reply string with the edited rule id.

    .EXAMPLE
        Update-CortexDisablePreventionRule -rule_id $sId -status disabled

    .LINK
        https://docs-cortex.paloaltonetworks.com/r/Cortex-XDR-REST-API/Edit-Disable-Prevention-Rule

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
        [string]$rule_id,

        [string]$rule_name,

        [string]$description,

        [ValidateSet('windows', 'linux', 'macos')]
        [string]$platform,

        [int[]]$module_ids,

        [hashtable]$conditions,

        [ValidateSet('enabled', 'disabled')]
        [string]$status,

        [ValidateSet('global', 'profile')]
        [string]$scope,

        [int[]]$profile_ids
    )
    Begin {
        $hArguments = Get-FunctionParameters -Simple -RemoveParam "CortexAPI"
    }
    Process {
        return Invoke-CortexAPI -CortexAPI $CortexAPI -Endpoint "/v1/disable_prevention/edit" -Arguments $hArguments
    }
}
