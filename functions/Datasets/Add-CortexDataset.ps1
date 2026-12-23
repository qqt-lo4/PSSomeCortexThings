function Add-CortexDataset {
    <#
    .SYNOPSIS
        POST /public_api/v1/xql/add_dataset - create a lookup dataset.

    .DESCRIPTION
        Creates a lookup-type dataset with the supplied schema. Cortex currently
        only accepts dataset_type 'lookup'. Requires Cortex XDR Pro per Endpoint
        or Pro per GB. Note: XQL endpoints wrap their body under 'request' rather
        than 'request_data', so this wrapper passes -Body explicitly.

    .PARAMETER CortexAPI
        Connection object from Connect-Cortex. Defaults to $Global:CortexInfo.

    .PARAMETER dataset_name
        Designated name of the dataset.

    .PARAMETER dataset_schema
        Hashtable of field name to type (text, number, bool, datetime).

    .PARAMETER dataset_type
        Dataset type. Currently only 'lookup' is supported. Defaults to 'lookup'.

    .OUTPUTS
        Object with a dataset_name property.

    .EXAMPLE
        Add-CortexDataset -dataset_name 'users' -dataset_schema @{
            uid = 'text'; username = 'text'; salary = 'number'; is_admin = 'bool' }

    .LINK
        https://docs-cortex.paloaltonetworks.com/r/Cortex-XDR-REST-API/Add-Dataset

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
        [string]$dataset_name,

        [Parameter(Mandatory)]
        [hashtable]$dataset_schema,

        [ValidateSet('lookup')]
        [string]$dataset_type = 'lookup'
    )
    Process {
        $hBody = @{
            request = @{
                dataset_name   = $dataset_name
                dataset_schema = $dataset_schema
                dataset_type   = $dataset_type
            }
        }
        return Invoke-CortexAPI -CortexAPI $CortexAPI -Endpoint "/v1/xql/add_dataset" -Body $hBody
    }
}
