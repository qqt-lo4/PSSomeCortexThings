function Set-CortexFeaturedUser {
    <#
    .SYNOPSIS
        POST /public_api/v1/featured_fields/replace_users - replace featured users.

    .DESCRIPTION
        Replaces the full featured-users list with the supplied entries; any
        user not in -fields is removed. Each entry has a value (username, max
        256 chars) and an optional comment. Requires Cortex XDR Pro per Endpoint
        or Pro per GB.

    .PARAMETER CortexAPI
        Connection object from Connect-Cortex. Defaults to $Global:CortexInfo.

    .PARAMETER fields
        Array of hashtables: @{ value='username'; comment='optional' }.

    .OUTPUTS
        Boolean.

    .EXAMPLE
        Set-CortexFeaturedUser -fields @(@{ value='alice'; comment='Tier 0 admin' })

    .LINK
        https://docs-cortex.paloaltonetworks.com/r/Cortex-XDR-REST-API/Replace-Featured-Users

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
        [hashtable[]]$fields
    )
    Begin {
        $hArguments = Get-FunctionParameters -Simple -RemoveParam "CortexAPI"
    }
    Process {
        return Invoke-CortexAPI -CortexAPI $CortexAPI -Endpoint "/v1/featured_fields/replace_users" -Arguments $hArguments
    }
}
