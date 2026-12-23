function Add-CortexIndicatorJson {
    <#
    .SYNOPSIS
        POST /public_api/v1/indicators/insert_jsons - bulk-insert IOCs from objects.

    .DESCRIPTION
        Inserts simple indicators from an array of objects. Cortex does not scan
        historic data - only new incoming data is matched. Requires Cortex XDR Pro
        per Endpoint or Pro per GB. The body's request_data is an array, not a
        hashtable, so the wrapper builds the body explicitly with -Body.

    .PARAMETER CortexAPI
        Connection object from Connect-Cortex. Defaults to $Global:CortexInfo.

    .PARAMETER Indicators
        Array of indicator hashtables. Required keys: indicator, type, severity.
        Optional: expiration_date, comment, reputation, reliability, vendors, class.
        type in HASH/IP/DOMAIN_NAME/FILENAME, severity in INFO/LOW/MEDIUM/HIGH/
        CRITICAL/unknown, reliability in A..G.

    .PARAMETER Validate
        Return per-item validation errors in the response.

    .OUTPUTS
        reply object with success boolean and validation_errors array.

    .EXAMPLE
        Add-CortexIndicatorJson -Indicators @(
            @{ indicator='1.2.3.4'; type='IP'; severity='HIGH' }
        ) -Validate

    .LINK
        https://docs-cortex.paloaltonetworks.com/r/Cortex-XDR-REST-API/Insert-Simple-Indicators-JSON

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
        [array]$Indicators,

        [switch]$Validate
    )
    Process {
        $hBody = @{ request_data = $Indicators }
        if ($Validate.IsPresent) { $hBody['validate'] = $true }
        return Invoke-CortexAPI -CortexAPI $CortexAPI -Endpoint "/v1/indicators/insert_jsons" -Body $hBody
    }
}
