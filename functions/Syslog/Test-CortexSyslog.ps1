function Test-CortexSyslog {
    <#
    .SYNOPSIS
        POST /public_api/v1/integrations/syslog/test - test a syslog integration.

    .DESCRIPTION
        Sends a probe to the supplied syslog target. Pass -syslog_id to reuse an
        existing integration's stored cert data, or pass an ad-hoc spec
        (-address/-port/-protocol/-facility/-security_info) for a dry-run before
        creating it. Requires the View Alert Notification permission.

    .PARAMETER CortexAPI
        Connection object from Connect-Cortex. Defaults to $Global:CortexInfo.

    .PARAMETER syslog_id
        Existing integration id; loads its stored cert data.

    .PARAMETER name
        Integration name to test (ad-hoc).

    .PARAMETER address
        IP or FQDN to test.

    .PARAMETER port
        Listening port (string per the API).

    .PARAMETER protocol
        TCP, UDP, or TLS.

    .PARAMETER facility
        RFC 5424 facility value.

    .PARAMETER security_info
        TLS-only hashtable: certificate_name, ignore_cert_errors, certificate_content.

    .OUTPUTS
        Empty body on success.

    .EXAMPLE
        Test-CortexSyslog -syslog_id 42

    .LINK
        https://docs-cortex.paloaltonetworks.com/r/Cortex-XDR-REST-API/Test-syslog-integration

    .NOTES
        Author  : Loïc Ade
        Version : 1.0.0

        1.0.0 (2026-06-24) - Initial version.
    #>
    [CmdletBinding()]
    Param(
        [AllowNull()]
        [object]$CortexAPI,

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
        return Invoke-CortexAPI -CortexAPI $CortexAPI -Endpoint "/v1/integrations/syslog/test" -Arguments $hArguments
    }
}
