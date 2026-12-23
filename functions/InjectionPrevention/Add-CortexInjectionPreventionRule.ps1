function Add-CortexInjectionPreventionRule {
    <#
    .SYNOPSIS
        POST /public_api/v1/disable_injection_prevention_rules/add - create a rule.

    .DESCRIPTION
        Creates a Disable Injection and Prevention rule with auto-expiration
        (24 or 48 hours). -profile_ids is only meaningful when -scope is
        'profile'; pass an empty array for -scope 'global'.

    .PARAMETER CortexAPI
        Connection object from Connect-Cortex. Defaults to $Global:CortexInfo.

    .PARAMETER rule_name
        Rule name (1..100 chars).

    .PARAMETER description
        Description (max 500 chars).

    .PARAMETER platform
        windows, linux, or macos.

    .PARAMETER process_name
        Process name pattern (1..100 chars).

    .PARAMETER path
        Path pattern (1..1000 chars).

    .PARAMETER hours_to_expiration
        24 or 48.

    .PARAMETER scope
        global or profile.

    .PARAMETER profile_ids
        Required when -scope is 'profile'.

    .OUTPUTS
        reply string with the new rule id.

    .EXAMPLE
        Add-CortexInjectionPreventionRule -rule_name 'lab-bypass' -description 'lab build' `
            -platform windows -process_name 'build.exe' -path 'C:\\lab\\build\\build.exe' `
            -hours_to_expiration 24 -scope global

    .LINK
        https://docs-cortex.paloaltonetworks.com/r/Cortex-XDR-REST-API/Add-Disable-Injection-and-Prevention-rule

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
        [ValidateLength(1, 100)]
        [string]$rule_name,

        [Parameter(Mandatory)]
        [ValidateLength(0, 500)]
        [string]$description,

        [Parameter(Mandatory)]
        [ValidateSet('windows', 'linux', 'macos')]
        [string]$platform,

        [Parameter(Mandatory)]
        [ValidateLength(1, 100)]
        [string]$process_name,

        [Parameter(Mandatory)]
        [ValidateLength(1, 1000)]
        [string]$path,

        [Parameter(Mandatory)]
        [ValidateSet(24, 48)]
        [int]$hours_to_expiration,

        [Parameter(Mandatory)]
        [ValidateSet('global', 'profile')]
        [string]$scope,

        [int[]]$profile_ids
    )
    Begin {
        if ($scope -eq 'profile' -and (-not $profile_ids -or $profile_ids.Count -eq 0)) {
            throw "Add-CortexInjectionPreventionRule : -profile_ids is required when -scope is 'profile'."
        }
        $hArguments = Get-FunctionParameters -Simple -RemoveParam "CortexAPI"
    }
    Process {
        return Invoke-CortexAPI -CortexAPI $CortexAPI -Endpoint "/v1/disable_injection_prevention_rules/add" -Arguments $hArguments
    }
}
