function Add-CortexDisablePreventionRule {
    <#
    .SYNOPSIS
        POST /public_api/v1/disable_prevention/add - create a Disable Prevention rule.

    .DESCRIPTION
        Creates a Disable Prevention rule for one or more modules. -conditions
        keys are module-driven; pull them from
        Get-CortexDisablePreventionModule. -profile_ids is only meaningful when
        -scope is 'profile'.

    .PARAMETER CortexAPI
        Connection object from Connect-Cortex. Defaults to $Global:CortexInfo.

    .PARAMETER rule_name
        Rule name.

    .PARAMETER description
        Free-text description.

    .PARAMETER platform
        windows, linux, or macos.

    .PARAMETER module_ids
        Module ids the rule targets.

    .PARAMETER conditions
        Module-specific conditions: hash, path, signer, command, sign_thumbprint.

    .PARAMETER status
        enabled or disabled.

    .PARAMETER scope
        global or profile.

    .PARAMETER profile_ids
        Profile ids; required when -scope is 'profile'.

    .OUTPUTS
        reply string with the new rule id.

    .EXAMPLE
        Add-CortexDisablePreventionRule -rule_name 'allow build.exe' `
            -description 'lab build allowlist' -platform windows -module_ids @(1) `
            -conditions @{ path='C:\\lab\\build\\build.exe' } -status enabled -scope global

    .LINK
        https://docs-cortex.paloaltonetworks.com/r/Cortex-XDR-REST-API/Add-Disable-Prevention-Rule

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
        [string]$rule_name,

        [Parameter(Mandatory)]
        [string]$description,

        [Parameter(Mandatory)]
        [ValidateSet('windows', 'linux', 'macos')]
        [string]$platform,

        [Parameter(Mandatory)]
        [int[]]$module_ids,

        [Parameter(Mandatory)]
        [hashtable]$conditions,

        [Parameter(Mandatory)]
        [ValidateSet('enabled', 'disabled')]
        [string]$status,

        [Parameter(Mandatory)]
        [ValidateSet('global', 'profile')]
        [string]$scope,

        [int[]]$profile_ids
    )
    Begin {
        if ($scope -eq 'profile' -and (-not $profile_ids -or $profile_ids.Count -eq 0)) {
            throw "Add-CortexDisablePreventionRule : -profile_ids is required when -scope is 'profile'."
        }
        $hArguments = Get-FunctionParameters -Simple -RemoveParam "CortexAPI"
    }
    Process {
        return Invoke-CortexAPI -CortexAPI $CortexAPI -Endpoint "/v1/disable_prevention/add" -Arguments $hArguments
    }
}
