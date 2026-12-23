function Get-CortexEndpointFile {
    <#
    .SYNOPSIS
        POST /public_api/v1/endpoints/file_retrieval - retrieve files from endpoints.

    .DESCRIPTION
        Retrieves files from endpoints matched by -filters (single block,
        endpoint_id_list/in). -files is a hashtable with OS-specific path arrays
        under keys windows, linux, macos. Caps: max 20 files across max 10
        endpoints. Poll Get-CortexFileRetrievalDetail on the returned action_id
        to grab the per-endpoint download URLs.

    .PARAMETER CortexAPI
        Connection object from Connect-Cortex. Defaults to $Global:CortexInfo.

    .PARAMETER filters
        Single-block filter array: field 'endpoint_id_list', operator 'in',
        value array of endpoint ids.

    .PARAMETER files
        Hashtable @{ windows = @(...); linux = @(...); macos = @(...) }.

    .PARAMETER incident_id
        Optional incident id for timeline tracking.

    .OUTPUTS
        Object with action_id, status, endpoints_count.

    .EXAMPLE
        Get-CortexEndpointFile `
            -filters @(@{ field='endpoint_id_list'; operator='in'; value=@('agent-1') }) `
            -files @{ windows = @('C:\suspect.exe') }

    .LINK
        https://docs-cortex.paloaltonetworks.com/r/Cortex-XDR-REST-API/Retrieve-File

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
        [hashtable]$files,

        [string]$incident_id
    )
    Begin {
        $hArguments = Get-FunctionParameters -Simple -RemoveParam "CortexAPI"
    }
    Process {
        return Invoke-CortexAPI -CortexAPI $CortexAPI -Endpoint "/v1/endpoints/file_retrieval" -Arguments $hArguments
    }
}
