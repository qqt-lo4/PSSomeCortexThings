function Set-CortexFeaturedIp {
    <#
    .SYNOPSIS
        POST /public_api/v1/featured_fields/replace_ip_addresses - replace featured IPs.

    .DESCRIPTION
        Replaces the full featured-IPs list with the supplied entries; any IP
        not in -fields is removed. Each value accepts a single IP, a range, or
        CIDR (max 256 chars). Requires Cortex XDR Pro per Endpoint or Pro per GB.

    .PARAMETER CortexAPI
        Connection object from Connect-Cortex. Defaults to $Global:CortexInfo.

    .PARAMETER fields
        Array of hashtables: @{ value='10.0.0.0/24'; comment='optional' }.

    .OUTPUTS
        Boolean.

    .EXAMPLE
        Set-CortexFeaturedIp -fields @(@{ value='10.0.0.0/24'; comment='DC subnet' })

    .LINK
        https://docs-cortex.paloaltonetworks.com/r/Cortex-XDR-REST-API/Replace-Featured-IP-Addresses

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
        return Invoke-CortexAPI -CortexAPI $CortexAPI -Endpoint "/v1/featured_fields/replace_ip_addresses" -Arguments $hArguments
    }
}
