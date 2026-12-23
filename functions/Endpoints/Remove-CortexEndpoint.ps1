function Remove-CortexEndpoint {
    <#
    .SYNOPSIS
        POST /public_api/v1/endpoints/delete - delete up to 1000 endpoints.

    .DESCRIPTION
        Deletes the endpoints matched by -filters from the Cortex XDR web UI. The
        records remain in the underlying database. Up to 1000 endpoints per call;
        filters are AND-combined server-side. Requires Cortex XDR Prevent or
        Pro per Endpoint.

    .PARAMETER CortexAPI
        Connection object from Connect-Cortex. Defaults to $Global:CortexInfo.

    .PARAMETER filters
        Array of filter objects identifying the target endpoints.

    .OUTPUTS
        Empty body on success.

    .EXAMPLE
        Remove-CortexEndpoint -filters @(@{ field='endpoint_id_list'; operator='in'; value=@('agent-id-1') })

    .LINK
        https://docs-cortex.paloaltonetworks.com/r/Cortex-XDR-REST-API/Delete-Endpoints

    .NOTES
        Author  : Loïc Ade
        Version : 1.0.0

        1.0.0 (2026-06-24) - Initial version.
    #>
    [CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'High')]
    Param(
        [AllowNull()]
        [object]$CortexAPI,

        [Parameter(Mandatory)]
        [array]$filters
    )
    Begin {
        $hArguments = Get-FunctionParameters -Simple -RemoveParam "CortexAPI"
    }
    Process {
        if (-not $PSCmdlet.ShouldProcess(($filters | ConvertTo-Json -Compress -Depth 5), "Delete Cortex endpoint(s)")) { return }
        return Invoke-CortexAPI -CortexAPI $CortexAPI -Endpoint "/v1/endpoints/delete" -Arguments $hArguments
    }
}
