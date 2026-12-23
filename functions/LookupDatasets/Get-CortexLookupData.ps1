function Get-CortexLookupData {
    <#
    .SYNOPSIS
        POST /public_api/v1/xql/lookups/get_data - query rows from a lookup dataset.

    .DESCRIPTION
        Returns rows from a lookup dataset, optionally restricted by -Filters
        (AND within a block, OR across blocks). At most 10 000 rows are returned;
        request timeout is 3 minutes. Requires Cortex XDR Pro per Endpoint or
        Pro per GB.

    .PARAMETER CortexAPI
        Connection object from Connect-Cortex. Defaults to $Global:CortexInfo.

    .PARAMETER DatasetName
        Target lookup dataset name.

    .PARAMETER Filters
        Array of filter blocks (each a hashtable of field=value). Empty/omitted
        returns the dataset.

    .PARAMETER Limit
        Maximum rows to return (server hard-cap is 10 000).

    .OUTPUTS
        reply object with data (array), filter count, and total count.

    .EXAMPLE
        Get-CortexLookupData -DatasetName users -Filters @(@{ uid = '123' }) -Limit 100

    .LINK
        https://docs-cortex.paloaltonetworks.com/r/Cortex-XDR-REST-API/Get-data-from-a-lookup-dataset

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

        [array]$Filters,

        [int]$Limit
    )
    Process {
        $hRequest = @{ dataset_name = $DatasetName }
        if ($Filters) { $hRequest['filters'] = $Filters }
        if ($Limit)   { $hRequest['limit']   = $Limit }
        return Invoke-CortexAPI -CortexAPI $CortexAPI -Endpoint "/v1/xql/lookups/get_data" -Body @{ request = $hRequest }
    }
}
