function Invoke-CortexEndpointIsolate {
    <#
    .SYNOPSIS
        POST /public_api/v1/endpoints/isolate - isolate endpoints from the network.

    .DESCRIPTION
        Network-isolates the targeted endpoints. Pass exactly one of
        -endpoint_id (single) or -filters (multi, single-block filter array
        endpoint_id_list/in). Max 1000 endpoints per request. Requires Cortex
        XDR Prevent or Pro per Endpoint.

    .PARAMETER CortexAPI
        Connection object from Connect-Cortex. Defaults to $Global:CortexInfo.

    .PARAMETER endpoint_id
        Single endpoint id to isolate.

    .PARAMETER filters
        Single-block filter array: field 'endpoint_id_list', operator 'in',
        value array of endpoint ids.

    .PARAMETER incident_id
        Optional incident id for timeline tracking.

    .OUTPUTS
        Object with action_id, status, endpoints_count.

    .EXAMPLE
        Invoke-CortexEndpointIsolate -endpoint_id 'agent-id-1'

    .LINK
        https://docs-cortex.paloaltonetworks.com/r/Cortex-XDR-REST-API/Isolate-Endpoints

    .NOTES
        Author  : Loïc Ade
        Version : 1.0.0

        1.0.0 (2026-06-24) - Initial version.
    #>
    [CmdletBinding()]
    Param(
        [AllowNull()]
        [object]$CortexAPI,

        [string]$endpoint_id,

        [array]$filters,

        [string]$incident_id
    )
    Begin {
        if ($endpoint_id -and $filters) {
            throw "Invoke-CortexEndpointIsolate : pass exactly one of -endpoint_id (single) or -filters (multi)."
        }
        if (-not $endpoint_id -and -not $filters) {
            throw "Invoke-CortexEndpointIsolate : -endpoint_id or -filters is required."
        }
        $hArguments = Get-FunctionParameters -Simple -RemoveParam "CortexAPI"
    }
    Process {
        return Invoke-CortexAPI -CortexAPI $CortexAPI -Endpoint "/v1/endpoints/isolate" -Arguments $hArguments
    }
}
