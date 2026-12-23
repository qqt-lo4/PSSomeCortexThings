function Set-CortexFeaturedHost {
    <#
    .SYNOPSIS
        POST /public_api/v1/featured_fields/replace_hosts - replace featured hosts.

    .DESCRIPTION
        Replaces the full featured-hosts list with the supplied entries; any
        host not in -fields is removed. Each entry has a value (host name, max
        256 chars) and an optional comment. Requires Cortex XDR Pro per Endpoint
        or Pro per GB.

    .PARAMETER CortexAPI
        Connection object from Connect-Cortex. Defaults to $Global:CortexInfo.

    .PARAMETER fields
        Array of hashtables: @{ value='host'; comment='optional' }.

    .OUTPUTS
        Boolean.

    .EXAMPLE
        Set-CortexFeaturedHost -fields @(@{ value='dc01'; comment='PDC' })

    .LINK
        https://docs-cortex.paloaltonetworks.com/r/Cortex-XDR-REST-API/Replace-Featured-Hosts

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
        return Invoke-CortexAPI -CortexAPI $CortexAPI -Endpoint "/v1/featured_fields/replace_hosts" -Arguments $hArguments
    }
}
