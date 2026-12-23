function New-CortexSyslog {
    <#
    .SYNOPSIS
        POST /public_api/v1/integrations/syslog/create - create a syslog integration.

    .DESCRIPTION
        Registers a syslog server target. -SecurityInfo is only meaningful when
        -Protocol is TLS. Requires the View/Edit Alert Notification permission.

    .PARAMETER CortexAPI
        Connection object from Connect-Cortex. Defaults to $Global:CortexInfo.

    .PARAMETER name
        Unique integration name.

    .PARAMETER address
        Syslog server IP or FQDN.

    .PARAMETER port
        Syslog listener port.

    .PARAMETER protocol
        TCP, UDP, or TLS.

    .PARAMETER facility
        RFC 5424 facility (e.g. FAC_USER).

    .PARAMETER security_info
        TLS-only hashtable: certificate_name, ignore_cert_errors, certificate_content.

    .OUTPUTS
        Object with syslog_integration_id and name.

    .EXAMPLE
        New-CortexSyslog -name 'siem-1' -address 'siem.lan' -port 6514 -protocol TLS `
                         -facility 'FAC_USER' -security_info @{ certificate_name='siem'; ignore_cert_errors=$false }

    .LINK
        https://docs-cortex.paloaltonetworks.com/r/Cortex-XDR-REST-API/Create-a-syslog-integration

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
        [string]$name,

        [Parameter(Mandatory)]
        [string]$address,

        [Parameter(Mandatory)]
        [int]$port,

        [Parameter(Mandatory)]
        [ValidateSet('TCP', 'UDP', 'TLS')]
        [string]$protocol,

        [Parameter(Mandatory)]
        [string]$facility,

        [hashtable]$security_info
    )
    Begin {
        $hArguments = Get-FunctionParameters -Simple -RemoveParam "CortexAPI"
    }
    Process {
        return Invoke-CortexAPI -CortexAPI $CortexAPI -Endpoint "/v1/integrations/syslog/create" -Arguments $hArguments
    }
}
