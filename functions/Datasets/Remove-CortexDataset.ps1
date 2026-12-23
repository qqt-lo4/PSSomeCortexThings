function Remove-CortexDataset {
    <#
    .SYNOPSIS
        POST /public_api/v2/xql/delete_dataset - delete a dataset.

    .DESCRIPTION
        Deletes a Lookup, Raw, User, Snapshot, or Correlation dataset. Datasets with
        dependencies require -Force. System and protected datasets cannot be deleted.
        Requires Cortex XDR Pro per Endpoint or Pro per GB. This is the only known
        endpoint on the v2 path today; the dispatcher carries the version segment
        through the endpoint string.

    .PARAMETER CortexAPI
        Connection object from Connect-Cortex. Defaults to $Global:CortexInfo.

    .PARAMETER dataset_name
        Name of the dataset to delete.

    .PARAMETER Force
        Force deletion when the dataset has dependencies. Maps to the body's
        'force' boolean.

    .OUTPUTS
        Empty body on success.

    .EXAMPLE
        Remove-CortexDataset -dataset_name 'users' -Force

    .LINK
        https://docs-cortex.paloaltonetworks.com/r/Cortex-XDR-REST-API/Delete-a-dataset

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
        [string]$dataset_name,

        [switch]$Force
    )
    Process {
        if (-not $PSCmdlet.ShouldProcess($dataset_name, "Delete Cortex dataset")) { return }
        $hBody = @{
            request = @{
                dataset_name = $dataset_name
                force        = [bool]$Force
            }
        }
        return Invoke-CortexAPI -CortexAPI $CortexAPI -Endpoint "/v2/xql/delete_dataset" -Body $hBody
    }
}
