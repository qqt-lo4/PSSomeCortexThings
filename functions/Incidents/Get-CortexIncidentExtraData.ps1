function Get-CortexIncidentExtraData {
    <#
    .SYNOPSIS
        POST /public_api/v1/incidents/get_incident_extra_data - full incident payload.

    .DESCRIPTION
        Returns the full payload of one incident: incident detail, every alert
        with its events, plus network and file artifacts. Server rate-limits
        this endpoint to 10 requests per minute. Requires Cortex XDR Prevent,
        Pro per Endpoint, or Pro per GB.

    .PARAMETER CortexAPI
        Connection object from Connect-Cortex. Defaults to $Global:CortexInfo.

    .PARAMETER incident_id
        Target incident identifier.

    .PARAMETER alerts_limit
        Max alerts to retrieve. Server default: 1000.

    .OUTPUTS
        Object with incident, alerts, network_artifacts, file_artifacts.

    .EXAMPLE
        Get-CortexIncidentExtraData -incident_id 42

    .LINK
        https://docs-cortex.paloaltonetworks.com/r/Cortex-XDR-REST-API/Get-Extra-Incident-Data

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
        [string]$incident_id,

        [int]$alerts_limit
    )
    Begin {
        $hArguments = Get-FunctionParameters -Simple -RemoveParam "CortexAPI"
    }
    Process {
        return Invoke-CortexAPI -CortexAPI $CortexAPI -Endpoint "/v1/incidents/get_incident_extra_data" -Arguments $hArguments
    }
}
