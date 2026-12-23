function Get-CortexXqlQuota {
    <#
    .SYNOPSIS
        POST /public_api/v1/xql/get_quota - daily XQL quota and live concurrency.

    .DESCRIPTION
        Returns the tenant's XQL quota counters (license, purchased, used, eval),
        the daily running/rejected query totals, and the currently active query
        ids with their XQL string and elapsed duration. Requires Cortex XDR Pro
        per Endpoint or Pro per GB.

    .PARAMETER CortexAPI
        Connection object from Connect-Cortex. Defaults to $Global:CortexInfo.

    .OUTPUTS
        reply object with the quota counters.

    .EXAMPLE
        Get-CortexXqlQuota

    .LINK
        https://docs-cortex.paloaltonetworks.com/r/Cortex-XDR-REST-API/Get-XQL-Query-Quota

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
        return Invoke-CortexAPI -CortexAPI $CortexAPI -Endpoint "/v1/xql/get_quota" -Arguments @{}
    }
}
