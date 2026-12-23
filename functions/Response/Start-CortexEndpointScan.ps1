function Start-CortexEndpointScan {
    <#
    .SYNOPSIS
        POST /public_api/v1/endpoints/scan - run a malware scan on endpoints.

    .DESCRIPTION
        Initiates a malware scan on every endpoint matched by -filters. Filter
        fields: endpoint_id_list, dist_name, first_seen, last_seen, ip_list,
        group_name, platform, alias, isolate, hostname. Operators: in, gte, lte.
        Pass -filters as the literal string 'all' to scan every endpoint.

    .PARAMETER CortexAPI
        Connection object from Connect-Cortex. Defaults to $Global:CortexInfo.

    .PARAMETER filters
        Array of filter objects, or the literal string 'all'.

    .PARAMETER incident_id
        Optional incident id for timeline tracking.

    .OUTPUTS
        Object with action_id, endpoints_count.

    .EXAMPLE
        Start-CortexEndpointScan `
            -filters @(@{ field='endpoint_id_list'; operator='in'; value=@('agent-id-1') })

    .LINK
        https://docs-cortex.paloaltonetworks.com/r/Cortex-XDR-REST-API/Scan-Endpoints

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
        [object]$filters,

        [string]$incident_id
    )
    Begin {
        $hArguments = Get-FunctionParameters -Simple -RemoveParam "CortexAPI"
    }
    Process {
        return Invoke-CortexAPI -CortexAPI $CortexAPI -Endpoint "/v1/endpoints/scan" -Arguments $hArguments
    }
}
