function Add-CortexHashBlockList {
    <#
    .SYNOPSIS
        POST /public_api/v1/hash_exceptions/blocklist - block-list file hashes.

    .DESCRIPTION
        Adds SHA256 hashes to the global block list. Requires Cortex XDR Prevent,
        Pro per Endpoint, or Pro per GB.

    .PARAMETER CortexAPI
        Connection object from Connect-Cortex. Defaults to $Global:CortexInfo.

    .PARAMETER hash_list
        Array of SHA256 hash strings.

    .PARAMETER comment
        Optional context for the action.

    .PARAMETER incident_id
        Optional incident id for timeline tracking.

    .OUTPUTS
        Boolean.

    .EXAMPLE
        Add-CortexHashBlockList -hash_list @($sSha256) -comment 'IOC from incident'

    .LINK
        https://docs-cortex.paloaltonetworks.com/r/Cortex-XDR-REST-API/Block-List-Files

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
        [string[]]$hash_list,

        [string]$comment,

        [int]$incident_id
    )
    Begin {
        $hArguments = Get-FunctionParameters -Simple -RemoveParam "CortexAPI"
    }
    Process {
        return Invoke-CortexAPI -CortexAPI $CortexAPI -Endpoint "/v1/hash_exceptions/blocklist" -Arguments $hArguments
    }
}
