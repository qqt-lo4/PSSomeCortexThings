function Set-CortexUserRole {
    <#
    .SYNOPSIS
        POST /public_api/v1/rbac/set_user_role - assign or clear a user role.

    .DESCRIPTION
        Adds the listed users to -role_name. Passing an empty -role_name removes
        the role from those users. Requires Cortex XDR Pro per Endpoint, Pro, or
        Pro per GB.

    .PARAMETER CortexAPI
        Connection object from Connect-Cortex. Defaults to $Global:CortexInfo.

    .PARAMETER user_emails
        Array of user email addresses to update.

    .PARAMETER role_name
        Role name to assign. Empty string clears the role for the listed users.

    .OUTPUTS
        Object with an update_count string.

    .EXAMPLE
        Set-CortexUserRole -user_emails @('alice@corp.com') -role_name 'Analyst'

    .LINK
        https://docs-cortex.paloaltonetworks.com/r/Cortex-XDR-REST-API/Set-a-User-Role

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
        [string[]]$user_emails,

        [Parameter(Mandatory)]
        [AllowEmptyString()]
        [string]$role_name
    )
    Begin {
        $hArguments = Get-FunctionParameters -Simple -RemoveParam "CortexAPI"
    }
    Process {
        return Invoke-CortexAPI -CortexAPI $CortexAPI -Endpoint "/v1/rbac/set_user_role" -Arguments $hArguments
    }
}
