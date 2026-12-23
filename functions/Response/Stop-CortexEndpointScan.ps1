function Stop-CortexEndpointScan {
    <#
    .SYNOPSIS
        POST /public_api/v1/endpoints/abort_scan - cancel scans on endpoints.

    .DESCRIPTION
        Cancels scans that are still Pending or In Progress on the targeted
        endpoints. Pass -filters as the literal string 'all' to abort every
        in-flight scan in the tenant, or as an array of filter objects on
        fields endpoint_id_list, dist_name, group_name, scan_status. Requires
        Cortex XDR Prevent, Pro per Endpoint, or Pro per GB.

    .PARAMETER CortexAPI
        Connection object from Connect-Cortex. Defaults to $Global:CortexInfo.

    .PARAMETER filters
        Array of filter objects, or the literal string 'all'.

    .PARAMETER incident_id
        Optional incident id for timeline tracking.

    .OUTPUTS
        Object with action_id, endpoints_count.

    .EXAMPLE
        Stop-CortexEndpointScan -filters 'all'

    .EXAMPLE
        Stop-CortexEndpointScan -filters @(@{ field='scan_status'; operator='in'; value=@('in_progress') })

    .LINK
        https://docs-cortex.paloaltonetworks.com/r/Cortex-XDR-REST-API/Cancel-Scan-Endpoints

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
        return Invoke-CortexAPI -CortexAPI $CortexAPI -Endpoint "/v1/endpoints/abort_scan" -Arguments $hArguments
    }
}
