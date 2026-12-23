function Get-CortexDataset {
    <#
    .SYNOPSIS
        POST /public_api/v1/xql/get_datasets - list every dataset.

    .DESCRIPTION
        Returns the list of datasets (System, Lookup, Raw, User, Snapshot,
        Correlation, System Audit) with their storage properties. Requires
        Cortex XDR Pro per Endpoint or Pro per GB. XQL endpoints wrap their body
        under 'request' rather than 'request_data', so this wrapper passes -Body
        explicitly.

    .PARAMETER CortexAPI
        Connection object from Connect-Cortex. Defaults to $Global:CortexInfo.

    .OUTPUTS
        Array of dataset descriptors.

    .EXAMPLE
        Get-CortexDataset

    .LINK
        https://docs-cortex.paloaltonetworks.com/r/Cortex-XDR-REST-API/Get-all-datasets

    .NOTES
        Author  : Loïc Ade
        Version : 1.0.0

        1.0.0 (2026-06-24) - Initial version.
    #>
    [CmdletBinding()]
    Param(
        [AllowNull()]
        [object]$CortexAPI
    )
    Process {
        return Invoke-CortexAPI -CortexAPI $CortexAPI -Endpoint "/v1/xql/get_datasets" -Body @{ request = @{} }
    }
}
