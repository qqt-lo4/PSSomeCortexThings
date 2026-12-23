function Update-CortexAlert {
    <#
    .SYNOPSIS
        POST /public_api/v1/alerts/update_alerts - bulk-edit alert severity/status.

    .DESCRIPTION
        Updates -severity, -status and/or appends -comment on up to 100 alerts.
        Missing optional fields are ignored. Requires Cortex XDR Prevent, Pro
        per Endpoint, or Pro per GB.

    .PARAMETER CortexAPI
        Connection object from Connect-Cortex. Defaults to $Global:CortexInfo.

    .PARAMETER alert_id_list
        Array of alert ids (max 100).

    .PARAMETER severity
        New severity: critical, high, medium, low, informational.

    .PARAMETER status
        New status: new, under_investigation, resolved_security_testing,
        resolved_known_issue, resolved_duplicate, resolved_other,
        resolved_false_positive, resolved_true_positive.

    .PARAMETER comment
        Free-text change explanation.

    .OUTPUTS
        reply object with alerts_ids array of successful updates.

    .EXAMPLE
        Update-CortexAlert -alert_id_list @(123,456) -status 'resolved_true_positive' -comment 'verified'

    .LINK
        https://docs-cortex.paloaltonetworks.com/r/Cortex-XDR-REST-API/Update-Alerts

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
        [ValidateCount(1, 100)]
        [string[]]$alert_id_list,

        [ValidateSet('critical', 'high', 'medium', 'low', 'informational')]
        [string]$severity,

        [ValidateSet('new', 'under_investigation', 'resolved_security_testing', 'resolved_known_issue', 'resolved_duplicate', 'resolved_other', 'resolved_false_positive', 'resolved_true_positive')]
        [string]$status,

        [string]$comment
    )
    Begin {
        $hArguments = Get-FunctionParameters -Simple -RemoveParam "CortexAPI"
    }
    Process {
        return Invoke-CortexAPI -CortexAPI $CortexAPI -Endpoint "/v1/alerts/update_alerts" -Arguments $hArguments
    }
}
