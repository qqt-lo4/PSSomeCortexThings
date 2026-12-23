function Get-CortexUserGroup {
    <#
    .SYNOPSIS
        POST /public_api/v1/rbac/get_user_group - users in named groups.

    .DESCRIPTION
        Returns the detail of one or more user groups by name (description,
        source, insert/update times, associated user emails). Requires Cortex
        XDR Pro per Endpoint, Pro, or Pro per GB.

    .PARAMETER CortexAPI
        Connection object from Connect-Cortex. Defaults to $Global:CortexInfo.

    .PARAMETER group_names
        Array of user group names to inspect.

    .OUTPUTS
        reply array of user-group objects.

    .EXAMPLE
        Get-CortexUserGroup -group_names @('Account Admins')

    .LINK
        https://docs-cortex.paloaltonetworks.com/r/Cortex-XDR-REST-API/Get-User-Groups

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
        [string[]]$group_names
    )
    Begin {
        $hArguments = Get-FunctionParameters -Simple -RemoveParam "CortexAPI"
    }
    Process {
        return Invoke-CortexAPI -CortexAPI $CortexAPI -Endpoint "/v1/rbac/get_user_group" -Arguments $hArguments
    }
}
