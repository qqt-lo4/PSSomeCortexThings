function Add-CortexParsedAlert {
    <#
    .SYNOPSIS
        POST /public_api/v1/alerts/insert_parsed_alerts - bulk-insert parsed alerts.

    .DESCRIPTION
        Inserts up to 60 alerts as structured objects (product/vendor required,
        IPs/ports/timestamp/severity/description optional). Server rate limit:
        600 alerts per minute. Requires Cortex XDR Pro per Endpoint or Pro per GB.

    .PARAMETER CortexAPI
        Connection object from Connect-Cortex. Defaults to $Global:CortexInfo.

    .PARAMETER alerts
        Array of alert hashtables. Mandatory keys: product, vendor. Optional:
        local_ip, local_port, remote_ip, remote_port, event_timestamp, severity,
        alert_name, alert_description, action_status, local_ip_v6, remote_ip_v6.

    .OUTPUTS
        Boolean.

    .EXAMPLE
        Add-CortexParsedAlert -alerts @(@{ product='IDS'; vendor='Acme'; alert_name='probe' })

    .LINK
        https://docs-cortex.paloaltonetworks.com/r/Cortex-XDR-REST-API/Insert-Parsed-Alerts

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
        [ValidateCount(1, 60)]
        [hashtable[]]$alerts
    )
    Begin {
        $hArguments = Get-FunctionParameters -Simple -RemoveParam "CortexAPI"
    }
    Process {
        return Invoke-CortexAPI -CortexAPI $CortexAPI -Endpoint "/v1/alerts/insert_parsed_alerts" -Arguments $hArguments
    }
}
