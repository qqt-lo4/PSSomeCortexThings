function Add-CortexLookupData {
    <#
    .SYNOPSIS
        POST /public_api/v1/xql/lookups/add_data - upsert rows into a lookup dataset.

    .DESCRIPTION
        Adds or updates rows in a lookup dataset. When -KeyFields is supplied,
        existing rows matching every key are updated; otherwise rows are inserted.
        Constraints: 50 MB max dataset size, 3 min request timeout, ~1000 entries
        per 10 s rate, no concurrent edits. Fields not specified in an update set
        the value to null. Requires Cortex XDR Pro per Endpoint or Pro per GB.
        XQL endpoints wrap their body under 'request' so the wrapper uses -Body.

    .PARAMETER CortexAPI
        Connection object from Connect-Cortex. Defaults to $Global:CortexInfo.

    .PARAMETER DatasetName
        Target lookup dataset name.

    .PARAMETER Data
        Array of hashtables, one per row, keyed by the dataset schema fields.

    .PARAMETER KeyFields
        Array of column names identifying existing rows for update semantics.

    .OUTPUTS
        Object with added, updated and skipped row counts.

    .EXAMPLE
        Add-CortexLookupData -DatasetName users -KeyFields uid `
            -Data @(@{ uid='123'; username='john'; salary=5.1 })

    .LINK
        https://docs-cortex.paloaltonetworks.com/r/Cortex-XDR-REST-API/Add-or-update-data-in-a-lookup-dataset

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
        [string]$DatasetName,

        [Parameter(Mandatory)]
        [array]$Data,

        [string[]]$KeyFields
    )
    Process {
        $hRequest = @{
            dataset_name = $DatasetName
            data         = $Data
        }
        if ($KeyFields) { $hRequest['key_fields'] = $KeyFields }
        return Invoke-CortexAPI -CortexAPI $CortexAPI -Endpoint "/v1/xql/lookups/add_data" -Body @{ request = $hRequest }
    }
}
