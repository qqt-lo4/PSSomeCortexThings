function Update-CortexLegacyExceptionRule {
    <#
    .SYNOPSIS
        POST /public_api/v1/legacy_exceptions/edit - edit a legacy exception rule.

    .DESCRIPTION
        Edits an existing legacy exception. -platform must match the module's
        supported platforms. Pass an empty -profile_ids array for -scope 'GLOBAL'.

    .PARAMETER CortexAPI
        Connection object from Connect-Cortex. Defaults to $Global:CortexInfo.

    .PARAMETER exception_id
        Target exception id.

    .PARAMETER name
        Rule name.

    .PARAMETER platform
        Target OS.

    .PARAMETER module
        Module numeric id.

    .PARAMETER profile_ids
        Prevention profile ids; empty array for GLOBAL scope.

    .PARAMETER status
        ENABLED or DISABLED.

    .PARAMETER scope
        PROFILE or GLOBAL.

    .PARAMETER conditions
        Module-specific conditions hashtable.

    .PARAMETER description
        Optional description.

    .OUTPUTS
        reply string with the edited rule id.

    .EXAMPLE
        Update-CortexLegacyExceptionRule -exception_id $sId -name 'allow-X' `
            -platform Windows -module 1 -profile_ids @() -status ENABLED -scope GLOBAL `
            -conditions @{ remoteIpsWhitelist = @('10.0.0.1') }

    .LINK
        https://docs-cortex.paloaltonetworks.com/r/Cortex-XDR-REST-API/Edit-Legacy-Exception-Rule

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
        [string]$exception_id,

        [Parameter(Mandatory)]
        [string]$name,

        [Parameter(Mandatory)]
        [string]$platform,

        [Parameter(Mandatory)]
        [int]$module,

        [Parameter(Mandatory)]
        [int[]]$profile_ids,

        [Parameter(Mandatory)]
        [ValidateSet('ENABLED', 'DISABLED')]
        [string]$status,

        [Parameter(Mandatory)]
        [ValidateSet('PROFILE', 'GLOBAL')]
        [string]$scope,

        [Parameter(Mandatory)]
        [hashtable]$conditions,

        [string]$description
    )
    Begin {
        $hArguments = Get-FunctionParameters -Simple -RemoveParam "CortexAPI"
    }
    Process {
        return Invoke-CortexAPI -CortexAPI $CortexAPI -Endpoint "/v1/legacy_exceptions/edit" -Arguments $hArguments
    }
}
