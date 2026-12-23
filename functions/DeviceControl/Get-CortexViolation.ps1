function Get-CortexViolation {
    <#
    .SYNOPSIS
        POST /public_api/v1/device_control/get_violations - device control violations.

    .DESCRIPTION
        Returns device-control violations (USB and other peripheral access events).
        Filters AND-combined, max 100 results per call; use -All to paginate via
        the dispatcher's search_from/search_to loop. Filter field 'timestamp' is
        the only one that accepts gte/lte operators. Requires Cortex XDR Prevent
        or Pro per Endpoint.

    .PARAMETER CortexAPI
        Connection object from Connect-Cortex. Defaults to $Global:CortexInfo.

    .PARAMETER filters
        Array of filter objects (field/operator/value).
        Allowed fields: endpoint_id_list, type, timestamp, ip_list, vendor,
        vendor_id, product, product_id, serial, hostname, violation_id_list,
        username. Operators: in, gte, lte (gte/lte only on timestamp).

    .PARAMETER search_from
        Zero-based start offset in the result set.

    .PARAMETER search_to
        End offset (exclusive).

    .PARAMETER sort
        Sort hashtable, e.g. @{ field = 'timestamp'; keyword = 'desc' }.

    .PARAMETER All
        Page through every result via search_from/search_to.

    .OUTPUTS
        reply object on a single call, array of violation records with -All.

    .EXAMPLE
        Get-CortexViolation -filters @(@{ field='hostname'; operator='in'; value=@('host1') }) -All

    .LINK
        https://docs-cortex.paloaltonetworks.com/r/Cortex-XDR-REST-API/Get-Violations

    .NOTES
        Author  : Loïc Ade
        Version : 1.0.0

        1.0.0 (2026-06-24) - Initial version.
    #>
    [CmdletBinding()]
    Param(
        [AllowNull()]
        [object]$CortexAPI,

        [array]$filters,

        [int]$search_from,

        [int]$search_to,

        [hashtable]$sort,

        [switch]$All
    )
    Begin {
        $hArguments = Get-FunctionParameters -Simple -RemoveParam "CortexAPI", "All"
    }
    Process {
        return Invoke-CortexAPI -CortexAPI $CortexAPI -Endpoint "/v1/device_control/get_violations" -Arguments $hArguments -All:$All
    }
}
