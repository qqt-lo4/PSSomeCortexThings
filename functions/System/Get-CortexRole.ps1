function Get-CortexRole {
    <#
    .SYNOPSIS
        POST /public_api/v1/rbac/get_roles - role detail.

    .DESCRIPTION
        Returns the detail of one or more roles by name (permissions, creator,
        insert/update times, associated users and groups). Pass an empty list to
        let Cortex decide the default behavior. Requires Cortex XDR Pro per
        Endpoint, Pro, or Pro per GB.

    .PARAMETER CortexAPI
        Connection object from Connect-Cortex. Defaults to $Global:CortexInfo.

    .PARAMETER role_names
        Array of role names to inspect.

    .OUTPUTS
        reply array of role objects.

    .EXAMPLE
        Get-CortexRole -role_names @('Account Admin')

    .LINK
        https://docs-cortex.paloaltonetworks.com/r/Cortex-XDR-REST-API/Get-Roles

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
        [string[]]$role_names
    )
    Begin {
        $hArguments = Get-FunctionParameters -Simple -RemoveParam "CortexAPI"
    }
    Process {
        $aRaw = Invoke-CortexAPI -CortexAPI $CortexAPI -Endpoint "/v1/rbac/get_roles" -Arguments $hArguments
        # Cortex's get_roles returns reply as an array of arrays where each
        # inner array carries a single role object: [[role1], [role2], ...].
        # Flatten one level so consumers see role objects directly instead of
        # arrays with intrinsic Count/Length/Rank/SyncRoot members.
        if ($null -eq $aRaw) { return $aRaw }
        return @($aRaw | ForEach-Object { $_ })
    }
}
