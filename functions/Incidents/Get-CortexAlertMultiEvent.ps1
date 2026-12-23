function Get-CortexAlertMultiEvent {
    <#
    .SYNOPSIS
        POST /public_api/v{1,2}/alerts/get_alerts_multi_events - alerts with events.

    .DESCRIPTION
        Returns alerts with their full 100+ event-field payload (host, user,
        event_type, MITRE mapping, is_pcap, ...). Filter fields: alert_id_list,
        alert_source, severity, creation_time, server_creation_time
        (plus external_id_list on v1). Operators: in, gte, lte. total_count
        capped server-side at 9999. -ApiVersion defaults to v2; pass v1 to hit
        the legacy variant that still exposes external_id_list.

    .PARAMETER CortexAPI
        Connection object from Connect-Cortex. Defaults to $Global:CortexInfo.

    .PARAMETER ApiVersion
        v1 (legacy) or v2 (default). v2 is recommended.

    .PARAMETER filters
        Array of filter objects (field/operator/value).

    .PARAMETER search_from
        Zero-based start offset (v1 only).

    .PARAMETER search_to
        End offset (exclusive, v1 only).

    .PARAMETER sort
        Sort hashtable (v1 only), e.g. @{ field='creation_time'; keyword='desc' }.

    .OUTPUTS
        reply with total_count, result_count, alerts array.

    .EXAMPLE
        Get-CortexAlertMultiEvent -filters @(@{ field='severity'; operator='in'; value=@('high') })

    .LINK
        https://docs-cortex.paloaltonetworks.com/r/Cortex-XDR-REST-API/Get-Alerts-Multi-Events-v2

    .LINK
        https://docs-cortex.paloaltonetworks.com/r/Cortex-XDR-REST-API/Get-Alerts-Multi-Events-v1

    .NOTES
        Author  : Loïc Ade
        Version : 1.0.0

        1.0.0 (2026-06-24) - Initial version. Unified v1/v2 since they share the
                             filter schema; v1 also accepts search_from/search_to/sort.
    #>
    [CmdletBinding()]
    Param(
        [AllowNull()]
        [object]$CortexAPI,

        [ValidateSet('v1', 'v2')]
        [string]$ApiVersion = 'v2',

        [array]$filters,

        [int]$search_from,

        [int]$search_to,

        [hashtable]$sort
    )
    Begin {
        $hArguments = Get-FunctionParameters -Simple -RemoveParam "CortexAPI", "ApiVersion"
    }
    Process {
        return Invoke-CortexAPI -CortexAPI $CortexAPI -Endpoint "/$ApiVersion/alerts/get_alerts_multi_events" -Arguments $hArguments
    }
}
