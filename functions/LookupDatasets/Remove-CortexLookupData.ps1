function Remove-CortexLookupData {
    <#
    .SYNOPSIS
        POST /public_api/v1/xql/lookups/remove_data - delete rows from a lookup dataset.

    .DESCRIPTION
        Deletes lookup rows whose fields match every key/value pair in -Filters.
        Filter logic is AND within a block; multiple filter blocks are OR-combined.
        Constraints: 3 min request timeout, ~1000 entries per 10 s rate, no
        concurrent edits. Requires Cortex XDR Pro per Endpoint or Pro per GB.

    .PARAMETER CortexAPI
        Connection object from Connect-Cortex. Defaults to $Global:CortexInfo.

    .PARAMETER DatasetName
        Target lookup dataset name.

    .PARAMETER Filters
        Hashtable (one block, AND fields) or array of hashtables (OR of blocks)
        identifying rows to delete.

    .OUTPUTS
        Object with a deleted row count.

    .EXAMPLE
        Remove-CortexLookupData -DatasetName users -Filters @{ uid = '123' }

    .LINK
        https://docs-cortex.paloaltonetworks.com/r/Cortex-XDR-REST-API/Remove-data-from-a-lookup-dataset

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
        [string]$DatasetName,

        [Parameter(Mandatory)]
        [object]$Filters
    )
    Process {
        if (-not $PSCmdlet.ShouldProcess($DatasetName, "Delete rows from Cortex lookup dataset")) { return }
        $hRequest = @{
            dataset_name = $DatasetName
            filters      = $Filters
        }
        return Invoke-CortexAPI -CortexAPI $CortexAPI -Endpoint "/v1/xql/lookups/remove_data" -Body @{ request = $hRequest }
    }
}
