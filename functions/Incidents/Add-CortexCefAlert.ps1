function Add-CortexCefAlert {
    <#
    .SYNOPSIS
        POST /public_api/v1/alerts/insert_cef_alerts - bulk-insert CEF alerts.

    .DESCRIPTION
        Inserts a batch of alerts in CEF (Common Event Format) strings. Server
        rate limit: 600 alerts per minute. Requires Cortex XDR Pro per GB.

    .PARAMETER CortexAPI
        Connection object from Connect-Cortex. Defaults to $Global:CortexInfo.

    .PARAMETER alerts
        Array of CEF-formatted alert strings.

    .OUTPUTS
        Boolean true on success.

    .EXAMPLE
        Add-CortexCefAlert -alerts @('CEF:0|Vendor|Product|1.0|100|Probe|3|src=1.1.1.1')

    .LINK
        https://docs-cortex.paloaltonetworks.com/r/Cortex-XDR-REST-API/Insert-CEF-Alerts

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
        [string[]]$alerts
    )
    Begin {
        $hArguments = Get-FunctionParameters -Simple -RemoveParam "CortexAPI"
    }
    Process {
        return Invoke-CortexAPI -CortexAPI $CortexAPI -Endpoint "/v1/alerts/insert_cef_alerts" -Arguments $hArguments
    }
}
