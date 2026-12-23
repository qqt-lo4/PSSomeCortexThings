function Get-CortexTriagePreset {
    <#
    .SYNOPSIS
        POST /public_api/v1/get_triage_presets - list Forensics triage presets.

    .DESCRIPTION
        Returns every Forensics triage preset (uuid, name, OS, description,
        creator, type). Use the uuid as -collector_uuid in
        Start-CortexForensicsTriage. Requires the Forensics add-on license.

    .PARAMETER CortexAPI
        Connection object from Connect-Cortex. Defaults to $Global:CortexInfo.

    .OUTPUTS
        Array of triage preset objects.

    .EXAMPLE
        Get-CortexTriagePreset

    .LINK
        https://docs-cortex.paloaltonetworks.com/r/Cortex-XDR-REST-API/Get-triage-presets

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
        return Invoke-CortexAPI -CortexAPI $CortexAPI -Endpoint "/v1/get_triage_presets" -Arguments @{}
    }
}
