function Get-CortexEndpointList {
    <#
    .SYNOPSIS
        POST /public_api/v1/endpoints/get_endpoints - shallow list of every endpoint.

    .DESCRIPTION
        Returns minimal info (agent_id, agent_status, host_name, ip, last_seen, ...)
        for every endpoint in the tenant. This endpoint takes a bare empty body
        '{}', not the usual request_data envelope, so the wrapper passes -Body
        explicitly. For filtered queries with rich fields, use Get-CortexEndpoint.
        Requires Cortex XDR Prevent or Pro per Endpoint.

    .PARAMETER CortexAPI
        Connection object from Connect-Cortex. Defaults to $Global:CortexInfo.

    .OUTPUTS
        Array of shallow endpoint records.

    .EXAMPLE
        Get-CortexEndpointList

    .LINK
        https://docs-cortex.paloaltonetworks.com/r/Cortex-XDR-REST-API/Get-all-Endpoints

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
        return Invoke-CortexAPI -CortexAPI $CortexAPI -Endpoint "/v1/endpoints/get_endpoints" -Body @{}
    }
}
