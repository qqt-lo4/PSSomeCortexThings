function Start-CortexForensicsTriage {
    <#
    .SYNOPSIS
        POST /public_api/v1/triage_endpoint - launch Forensics triage on endpoints.

    .DESCRIPTION
        Initiates a Forensics triage collection on the listed agents. All agents
        must be the same OS (Windows or macOS, not mixed) with Forensics License
        enabled. -collector_uuid pins a specific preset (otherwise the default is
        used). Max 10 concurrent triages per tenant.

    .PARAMETER CortexAPI
        Connection object from Connect-Cortex. Defaults to $Global:CortexInfo.

    .PARAMETER agent_ids
        Array of agent ids to triage.

    .PARAMETER collector_uuid
        Triage preset uuid (from Get-CortexTriagePreset). Omits to use default.

    .OUTPUTS
        Object with group_action_id, successful_agent_ids, unsuccessful_agent_ids.

    .EXAMPLE
        Start-CortexForensicsTriage -agent_ids @('agent-id-1') -collector_uuid $sUuid

    .LINK
        https://docs-cortex.paloaltonetworks.com/r/Cortex-XDR-REST-API/Initiate-Forensics-Triage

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
        [string[]]$agent_ids,

        [string]$collector_uuid
    )
    Begin {
        $hArguments = Get-FunctionParameters -Simple -RemoveParam "CortexAPI"
    }
    Process {
        return Invoke-CortexAPI -CortexAPI $CortexAPI -Endpoint "/v1/triage_endpoint" -Arguments $hArguments
    }
}
