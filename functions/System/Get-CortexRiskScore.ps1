function Get-CortexRiskScore {
    <#
    .SYNOPSIS
        POST /public_api/v1/get_risk_score - risk score of a single user or endpoint.

    .DESCRIPTION
        Returns the risk score and contributing incidents for one identity. For
        users, -id has the form 'netBIOS/samAccount'. For endpoints, -id is the
        Cortex Agent id. One id per call. Requires the Identity Threat Module
        license.

    .PARAMETER CortexAPI
        Connection object from Connect-Cortex. Defaults to $Global:CortexInfo.

    .PARAMETER id
        Unique id of the user or endpoint to score.

    .OUTPUTS
        reply object with type, id, score, norm_risk_score, risk_level, reasons, email.

    .EXAMPLE
        Get-CortexRiskScore -id 'CORP/alice'

    .LINK
        https://docs-cortex.paloaltonetworks.com/r/Cortex-XDR-REST-API/Get-Risk-Score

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
        [string]$id
    )
    Begin {
        $hArguments = Get-FunctionParameters -Simple -RemoveParam "CortexAPI"
    }
    Process {
        return Invoke-CortexAPI -CortexAPI $CortexAPI -Endpoint "/v1/get_risk_score" -Arguments $hArguments
    }
}
