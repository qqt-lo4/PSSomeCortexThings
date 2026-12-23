function Get-CortexUser {
    <#
    .SYNOPSIS
        POST /public_api/v1/rbac/get_users - tenant users.

    .DESCRIPTION
        Returns every user on the tenant with their role, groups, scope, type,
        and last login. Requires Cortex XDR Pro per Endpoint, Pro, or Pro per GB.

    .PARAMETER CortexAPI
        Connection object from Connect-Cortex. Defaults to $Global:CortexInfo.

    .OUTPUTS
        Array of user records.

    .EXAMPLE
        Get-CortexUser

    .LINK
        https://docs-cortex.paloaltonetworks.com/r/Cortex-XDR-REST-API/Get-Users

    .NOTES
        Author  : Loïc Ade
        Version : 1.0.0

        1.0.0 (2026-06-24) - Initial version.
    #>
    [CmdletBinding()]
    Param(
        [AllowNull()]
        [object]$CortexAPI
    )
    Process {
        return Invoke-CortexAPI -CortexAPI $CortexAPI -Endpoint "/v1/rbac/get_users" -Arguments @{}
    }
}
