function Get-CortexFileRetrievalDetail {
    <#
    .SYNOPSIS
        POST /public_api/v1/actions/file_retrieval_details - per-endpoint download URLs.

    .DESCRIPTION
        Returns the download URL of every successfully retrieved file from a
        Retrieve-CortexFile (file_retrieval) action. URLs are keyed by endpoint id.

    .PARAMETER CortexAPI
        Connection object from Connect-Cortex. Defaults to $Global:CortexInfo.

    .PARAMETER group_action_id
        Action id returned by Retrieve-CortexFile.

    .OUTPUTS
        reply with data: endpoint_id -> signed download URL.

    .EXAMPLE
        Get-CortexFileRetrievalDetail -group_action_id '12345'

    .LINK
        https://docs-cortex.paloaltonetworks.com/r/Cortex-XDR-REST-API/File-Retrieval-Details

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
        [string]$group_action_id
    )
    Begin {
        $hArguments = Get-FunctionParameters -Simple -RemoveParam "CortexAPI"
    }
    Process {
        return Invoke-CortexAPI -CortexAPI $CortexAPI -Endpoint "/v1/actions/file_retrieval_details" -Arguments $hArguments
    }
}
