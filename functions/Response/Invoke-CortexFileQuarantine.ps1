function Invoke-CortexFileQuarantine {
    <#
    .SYNOPSIS
        POST /public_api/v1/endpoints/quarantine - quarantine a file on endpoints.

    .DESCRIPTION
        Quarantines a specific (file_path, file_hash) pair on every endpoint
        matched by -filters. A successful HTTP response only confirms the
        request was sent; if the file is absent on a target, no quarantine
        action runs there. Track real-world outcome through Get-CortexActionStatus.

    .PARAMETER CortexAPI
        Connection object from Connect-Cortex. Defaults to $Global:CortexInfo.

    .PARAMETER filters
        Single-block filter array with field 'endpoint_id_list', operator 'in'
        and value array of endpoint ids.

    .PARAMETER file_path
        Full path of the file on the endpoint.

    .PARAMETER file_hash
        SHA256 of the file.

    .PARAMETER incident_id
        Optional incident id for timeline tracking.

    .OUTPUTS
        Object with action_id, status, endpoints_count.

    .EXAMPLE
        Invoke-CortexFileQuarantine `
            -filters @(@{ field='endpoint_id_list'; operator='in'; value=@('agent-1') }) `
            -file_path 'C:\bad.exe' -file_hash $sSha256

    .LINK
        https://docs-cortex.paloaltonetworks.com/r/Cortex-XDR-REST-API/Quarantine-Files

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
        [string]$file_path,

        [Parameter(Mandatory)]
        [ValidatePattern('^[A-Fa-f0-9]{64}$')]
        [string]$file_hash,

        [string]$incident_id
    )
    Begin {
        $hArguments = Get-FunctionParameters -Simple -RemoveParam "CortexAPI"
    }
    Process {
        return Invoke-CortexAPI -CortexAPI $CortexAPI -Endpoint "/v1/endpoints/quarantine" -Arguments $hArguments
    }
}
