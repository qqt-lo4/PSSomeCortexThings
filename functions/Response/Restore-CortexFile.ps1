function Restore-CortexFile {
    <#
    .SYNOPSIS
        POST /public_api/v1/endpoints/restore - restore a quarantined file.

    .DESCRIPTION
        Restores a quarantined file identified by SHA256. Omit -endpoint_id to
        restore on every endpoint where the file is quarantined. Requires
        Cortex XDR Prevent, Pro per Endpoint, or Pro per GB.

    .PARAMETER CortexAPI
        Connection object from Connect-Cortex. Defaults to $Global:CortexInfo.

    .PARAMETER file_hash
        SHA256 of the file to restore.

    .PARAMETER endpoint_id
        Specific endpoint to target.

    .PARAMETER incident_id
        Optional incident id for timeline tracking.

    .OUTPUTS
        Object with action_id, status, endpoints_count.

    .EXAMPLE
        Restore-CortexFile -file_hash $sSha256 -endpoint_id 'agent-id-1'

    .LINK
        https://docs-cortex.paloaltonetworks.com/r/Cortex-XDR-REST-API/Restore-File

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
        [ValidatePattern('^[A-Fa-f0-9]{64}$')]
        [string]$file_hash,

        [string]$endpoint_id,

        [int]$incident_id
    )
    Begin {
        $hArguments = Get-FunctionParameters -Simple -RemoveParam "CortexAPI"
    }
    Process {
        return Invoke-CortexAPI -CortexAPI $CortexAPI -Endpoint "/v1/endpoints/restore" -Arguments $hArguments
    }
}
