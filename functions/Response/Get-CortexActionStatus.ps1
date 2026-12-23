function Get-CortexActionStatus {
    <#
    .SYNOPSIS
        POST /public_api/v1/actions/get_action_status - per-agent status of an action.

    .DESCRIPTION
        Returns the current per-agent status of a response action by
        -group_action_id. Possible statuses: PENDING, IN_PROGRESS, CANCELLED,
        PENDING_ABORT, ABORTED, EXPIRED, COMPLETED_PARTIAL, COMPLETED_SUCCESSFULLY,
        FAILED, TIMEOUT.

    .PARAMETER CortexAPI
        Connection object from Connect-Cortex. Defaults to $Global:CortexInfo.

    .PARAMETER group_action_id
        Action id returned by a previous response-action call.

    .OUTPUTS
        reply with data: agent_id -> status string.

    .EXAMPLE
        Get-CortexActionStatus -group_action_id 12345

    .LINK
        https://docs-cortex.paloaltonetworks.com/r/Cortex-XDR-REST-API/Get-Action-Status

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
        [int]$group_action_id
    )
    Begin {
        $hArguments = Get-FunctionParameters -Simple -RemoveParam "CortexAPI"
    }
    Process {
        return Invoke-CortexAPI -CortexAPI $CortexAPI -Endpoint "/v1/actions/get_action_status" -Arguments $hArguments
    }
}
