function Get-CortexHealthCheck {
    <#
    .SYNOPSIS
        GET /public_api/v1/healthcheck - tenant health status.

    .DESCRIPTION
        Returns the health condition of the Cortex XDR tenant. The only Cortex
        endpoint that uses GET (and no body); the wrapper passes -Method Get to
        the dispatcher to skip the JSON body serialization.

    .PARAMETER CortexAPI
        Connection object from Connect-Cortex. Defaults to $Global:CortexInfo.

    .OUTPUTS
        Object with a status string.

    .EXAMPLE
        Get-CortexHealthCheck

    .LINK
        https://docs-cortex.paloaltonetworks.com/r/Cortex-XDR-REST-API/System-Health-Check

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
        return Invoke-CortexAPI -CortexAPI $CortexAPI -Endpoint "/v1/healthcheck" -Method Get -DataPath ''
    }
}
