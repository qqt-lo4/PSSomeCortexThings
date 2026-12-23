function Update-CortexIncident {
    <#
    .SYNOPSIS
        POST /public_api/v1/incidents/update_incident - edit an incident.

    .DESCRIPTION
        Updates fields on an incident. Pass 'none' (or an empty string) to
        -assigned_user_mail or -manual_severity to clear them. Adding a comment
        means supplying -comment @{ comment_action='add'; value='text' }. Custom
        fields can be set by binding them through -PSBoundParameters splat.

    .PARAMETER CortexAPI
        Connection object from Connect-Cortex. Defaults to $Global:CortexInfo.

    .PARAMETER incident_id
        Target incident identifier.

    .PARAMETER assigned_user_mail
        New assignee email. 'none' or empty unassigns.

    .PARAMETER manual_severity
        Admin-defined severity. 'none' or empty clears.

    .PARAMETER status
        New incident status.

    .PARAMETER resolve_comment
        Resolution comment (resolved statuses only).

    .PARAMETER comment
        Hashtable @{ comment_action='add'; value='text' } to add an incident comment.

    .PARAMETER notes
        Replaces existing notes.

    .OUTPUTS
        Boolean.

    .EXAMPLE
        Update-CortexIncident -incident_id 42 -status 'resolved_true_positive' -resolve_comment 'patched'

    .LINK
        https://docs-cortex.paloaltonetworks.com/r/Cortex-XDR-REST-API/Update-an-Incident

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

        [string]$assigned_user_mail,

        [string]$manual_severity,

        [string]$status,

        [string]$resolve_comment,

        [hashtable]$comment,

        [string]$notes
    )
    Begin {
        $hArguments = Get-FunctionParameters -Simple -RemoveParam "CortexAPI"
    }
    Process {
        return Invoke-CortexAPI -CortexAPI $CortexAPI -Endpoint "/v1/incidents/update_incident" -Arguments $hArguments
    }
}
