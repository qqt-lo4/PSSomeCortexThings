function Set-CortexFeaturedAdGroup {
    <#
    .SYNOPSIS
        POST /public_api/v1/featured_fields/replace_ad_groups - replace featured AD groups/OUs.

    .DESCRIPTION
        Replaces the full featured-AD-groups/OUs list with the supplied entries;
        any group/OU not in -fields is removed. Each entry: value as 'DOMAIN/NAME'
        (max 256 chars), optional type ('group' default or 'OU'), optional
        comment. Requires Cortex XDR Pro per Endpoint or Pro per GB.

    .PARAMETER CortexAPI
        Connection object from Connect-Cortex. Defaults to $Global:CortexInfo.

    .PARAMETER fields
        Array of hashtables: @{ value='CORP/Admins'; type='group'; comment='optional' }.

    .OUTPUTS
        Boolean.

    .EXAMPLE
        Set-CortexFeaturedAdGroup -fields @(@{ value='CORP/Domain Admins'; type='group' })

    .LINK
        https://docs-cortex.paloaltonetworks.com/r/Cortex-XDR-REST-API/Replace-Featured-Active-Directory-Groups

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
        return Invoke-CortexAPI -CortexAPI $CortexAPI -Endpoint "/v1/featured_fields/replace_ad_groups" -Arguments $hArguments
    }
}
