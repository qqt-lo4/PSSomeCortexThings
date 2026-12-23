function Add-CortexIndicatorCsv {
    <#
    .SYNOPSIS
        POST /public_api/v1/indicators/insert_csv - bulk-insert IOCs from a CSV string.

    .DESCRIPTION
        Inserts simple indicators (hash, IP, path, domain, filename) from a CSV
        payload. Cortex does not scan historic data - only new incoming data is
        matched. Requires Cortex XDR Pro per Endpoint or Pro per GB. The body's
        request_data is a CSV string, not a hashtable, so the wrapper builds the
        body explicitly with -Body.

    .PARAMETER CortexAPI
        Connection object from Connect-Cortex. Defaults to $Global:CortexInfo.

    .PARAMETER Csv
        CSV string with a header row plus IOC rows. Columns:
        indicator,type,severity,expiration_date[,comment,reputation,reliability,
        class,vendor.name,vendor.reputation,vendor.reliability]
        type in HASH/IP/PATH/DOMAIN_NAME/FILENAME, severity in INFO/LOW/MEDIUM/
        HIGH/CRITICAL, expiration_date as epoch ms or 'Never'.

    .PARAMETER Validate
        Return per-row validation errors in the response.

    .OUTPUTS
        reply object with success boolean and validation_errors array.

    .EXAMPLE
        Add-CortexIndicatorCsv -Csv $sCsvBody -Validate

    .LINK
        https://docs-cortex.paloaltonetworks.com/r/Cortex-XDR-REST-API/Insert-Simple-Indicators-CSV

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
        [string]$Csv,

        [switch]$Validate
    )
    Process {
        $hBody = @{ request_data = $Csv }
        if ($Validate.IsPresent) { $hBody['validate'] = $true }
        return Invoke-CortexAPI -CortexAPI $CortexAPI -Endpoint "/v1/indicators/insert_csv" -Body $hBody
    }
}
