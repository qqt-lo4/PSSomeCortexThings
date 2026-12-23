function Invoke-CortexScript {
    <#
    .SYNOPSIS
        POST /public_api/v1/scripts/run_script - run a library script on endpoints.

    .DESCRIPTION
        Launches a script identified by its -script_uid on every endpoint matched
        by -filters. -filters must include exactly one block with field
        'endpoint_id_list', operator 'in', and an array of endpoint ids. Requires
        Cortex XDR Pro per Endpoint or Pro per GB.

    .PARAMETER CortexAPI
        Connection object from Connect-Cortex. Defaults to $Global:CortexInfo.

    .PARAMETER filters
        Array of filter objects targeting endpoints.

    .PARAMETER script_uid
        Script GUID, returned by Get-CortexScript.

    .PARAMETER parameters_values
        Hashtable of script parameter values keyed by parameter name.

    .PARAMETER timeout
        Per-endpoint timeout in seconds. Default server-side: 600.

    .PARAMETER incident_id
        Optional incident id to surface the action in that incident's timeline.

    .OUTPUTS
        reply object with action_id, status, endpoints_count.

    .EXAMPLE
        Invoke-CortexScript -script_uid $sUid `
            -filters @(@{ field='endpoint_id_list'; operator='in'; value=@('agent-id-1') })

    .LINK
        https://docs-cortex.paloaltonetworks.com/r/Cortex-XDR-REST-API/Run-Script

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
        [array]$filters,

        [Parameter(Mandatory)]
        [string]$script_uid,

        [hashtable]$parameters_values,

        [int]$timeout,

        [string]$incident_id
    )
    Begin {
        $hArguments = Get-FunctionParameters -Simple -RemoveParam "CortexAPI"
    }
    Process {
        return Invoke-CortexAPI -CortexAPI $CortexAPI -Endpoint "/v1/scripts/run_script" -Arguments $hArguments
    }
}
