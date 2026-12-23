function Get-CortexAlertPcap {
    <#
    .SYNOPSIS
        POST /public_api/v1/alerts/get_alerts_pcap - PCAP data for filtered alerts.

    .DESCRIPTION
        Returns the PCAP payload (when available) for each alert matching
        -filters. Filter fields: alert_id_list, alert_source, severity,
        creation_time. Operators: in (for the first three), gte/lte (for
        creation_time). total_count is capped server-side at 9999. Requires
        Cortex XDR Prevent, Pro per Endpoint, or Pro per GB.

    .PARAMETER CortexAPI
        Connection object from Connect-Cortex. Defaults to $Global:CortexInfo.

    .PARAMETER filters
        Array of filter objects (field/operator/value).

    .PARAMETER search_from
        Zero-based start offset.

    .PARAMETER search_to
        End offset (exclusive).

    .PARAMETER sort
        Sort hashtable, e.g. @{ field='creation_time'; keyword='desc' }.

    .OUTPUTS
        Object with total_count, result_count and alerts array (id + pcap_data).

    .EXAMPLE
        Get-CortexAlertPcap -filters @(@{ field='alert_id_list'; operator='in'; value=@(123) })

    .LINK
        https://docs-cortex.paloaltonetworks.com/r/Cortex-XDR-REST-API/Retrieve-PCAP-Packet

    .NOTES
        Author  : Loïc Ade
        Version : 1.0.0

        1.0.0 (2026-06-24) - Initial version.
    #>
    [CmdletBinding()]
    Param(
        [AllowNull()]
        [object]$CortexAPI,

        [array]$filters,

        [string]$search_from,

        [string]$search_to,

        [hashtable]$sort
    )
    Begin {
        $hArguments = Get-FunctionParameters -Simple -RemoveParam "CortexAPI"
    }
    Process {
        return Invoke-CortexAPI -CortexAPI $CortexAPI -Endpoint "/v1/alerts/get_alerts_pcap" -Arguments $hArguments
    }
}
