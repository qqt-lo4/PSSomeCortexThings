function Invoke-CortexEndpointUnisolate {
    <#
    .SYNOPSIS
        POST /public_api/v1/endpoints/unisolate - release endpoints from isolation.

    .DESCRIPTION
        Removes network isolation from endpoints. Pass exactly one of
        -endpoint_id (single) or -filters (multi); the two are mutually
        exclusive in the API. Requires Cortex XDR Prevent or Pro per Endpoint.

    .PARAMETER CortexAPI
        Connection object from Connect-Cortex. Defaults to $Global:CortexInfo.

    .PARAMETER endpoint_id
        Single endpoint id to unisolate.

    .PARAMETER filters
        Single-block filter array: field 'endpoint_id_list', operator 'IN',
        value array of endpoint ids.

    .PARAMETER incident_id
        Optional incident id for timeline tracking.

    .OUTPUTS
        Object with action_id, status, endpoints_count.

    .EXAMPLE
        Invoke-CortexEndpointUnisolate -endpoint_id 'agent-id-1'

    .LINK
        https://docs-cortex.paloaltonetworks.com/r/Cortex-XDR-REST-API/Unisolate-Endpoints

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
            throw "Invoke-CortexEndpointUnisolate : pass exactly one of -endpoint_id (single) or -filters (multi)."
        }
        if (-not $endpoint_id -and -not $filters) {
            throw "Invoke-CortexEndpointUnisolate : -endpoint_id or -filters is required."
        }
        $hArguments = Get-FunctionParameters -Simple -RemoveParam "CortexAPI"
    }
    Process {
        return Invoke-CortexAPI -CortexAPI $CortexAPI -Endpoint "/v1/endpoints/unisolate" -Arguments $hArguments
    }
}
