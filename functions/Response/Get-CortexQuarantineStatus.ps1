function Get-CortexQuarantineStatus {
    <#
    .SYNOPSIS
        POST /public_api/v1/quarantine/status - quarantine state of one file.

    .DESCRIPTION
        Reports whether a specific (endpoint, file_path, file_hash) triple is
        currently quarantined. Requires Cortex XDR Prevent, Pro per Endpoint, or
        Pro per GB.

    .PARAMETER CortexAPI
        Connection object from Connect-Cortex. Defaults to $Global:CortexInfo.

    .PARAMETER endpoint_id
        Endpoint id.

    .PARAMETER file_path
        Full file path.

    .PARAMETER file_hash
        SHA256 of the file.

    .OUTPUTS
        Array entry with endpoint_id, file_path, file_hash, status (boolean).

    .EXAMPLE
        Get-CortexQuarantineStatus -endpoint_id 'agent-1' -file_path 'C:\bad.exe' -file_hash $sSha256

    .LINK
        https://docs-cortex.paloaltonetworks.com/r/Cortex-XDR-REST-API/Get-Quarantine-Status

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
        [string]$endpoint_id,

        [Parameter(Mandatory)]
        [string]$file_path,

        [Parameter(Mandatory)]
        [ValidatePattern('^[A-Fa-f0-9]{64}$')]
        [string]$file_hash
    )
    Begin {
        $hArguments = Get-FunctionParameters -Simple -RemoveParam "CortexAPI"
    }
    Process {
        return Invoke-CortexAPI -CortexAPI $CortexAPI -Endpoint "/v1/quarantine/status" -Arguments $hArguments
    }
}
