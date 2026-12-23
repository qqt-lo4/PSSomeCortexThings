function Update-CortexSyslog {
    <#
    .SYNOPSIS
        POST /public_api/v1/integrations/syslog/update - edit a syslog integration.

    .DESCRIPTION
        Updates the named fields of an existing syslog integration. Only
        -syslog_id is mandatory; pass only the fields you want to change.
        Requires the View/Edit Alert Notification permission.

    .PARAMETER CortexAPI
        Connection object from Connect-Cortex. Defaults to $Global:CortexInfo.

    .PARAMETER syslog_id
        Identifier of the syslog integration to update.

    .PARAMETER name
        New integration name.

    .PARAMETER address
        New IP or FQDN.

    .PARAMETER port
        New listening port (string per the API).

    .PARAMETER protocol
        TCP, UDP, or TLS.

    .PARAMETER facility
        New RFC 5424 facility value.

    .PARAMETER security_info
        TLS-only hashtable: certificate_name, ignore_cert_errors, certificate_content.

    .OUTPUTS
        Boolean.

    .EXAMPLE
        Update-CortexSyslog -syslog_id 42 -address 'siem2.lan'

    .LINK
        https://docs-cortex.paloaltonetworks.com/r/Cortex-XDR-REST-API/Update-a-syslog-integration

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
        [string]$syslog_id,

        [string]$name,

        [string]$address,

        [string]$port,

        [ValidateSet('TCP', 'UDP', 'TLS')]
        [string]$protocol,

        [string]$facility,

        [hashtable]$security_info
    )
    Begin {
        $hArguments = Get-FunctionParameters -Simple -RemoveParam "CortexAPI"
    }
    Process {
        return Invoke-CortexAPI -CortexAPI $CortexAPI -Endpoint "/v1/integrations/syslog/update" -Arguments $hArguments
    }
}
