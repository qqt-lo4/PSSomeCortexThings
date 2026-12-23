function Connect-Cortex {
    <#
    .SYNOPSIS
        Builds a Cortex XDR connection object for use by Invoke-CortexAPI.

    .DESCRIPTION
        Unlike OAuth2-based APIs, Cortex XDR's public_api uses a long-lived API key
        whose credentials are presented on every request. There is no token exchange
        at connect time; this function only stores the FQDN, key id, key, and chosen
        auth scheme, then exposes a GetHeaders() method that the dispatcher invokes
        per-call to materialize the request headers.

        Two authentication schemes are supported:

        - Standard : the API key is sent verbatim in the Authorization header. The
                     headers are static for the lifetime of the connection.

        - Advanced : the Authorization header is a SHA-256 hex digest of
                     (api_key || nonce || epoch_ms). A fresh 64-char nonce and
                     timestamp are generated for every call, and the digest is
                     recomputed; the plaintext key never leaves the BSTR buffer.

    .PARAMETER FQDN
        Tenant FQDN suffix as found in the Cortex CURL example URL
        (https://api-{fqdn}/...). Do not include the "api-" prefix or any path.

    .PARAMETER KeyId
        Numeric API key ID from the API Keys table. Sent as the x-xdr-auth-id header.

    .PARAMETER Key
        The API key secret as a SecureString. Held only in the connection object;
        the BSTR is freed immediately after every header build.

    .PARAMETER AuthType
        Standard or Advanced. Defaults to Advanced because Cortex generates Advanced
        keys by default and the per-call signature is the secure path. Use Standard
        only when the API key was explicitly created as a Standard key.

    .PARAMETER Global
        Store the connection object as $Global:CortexInfo so Invoke-CortexAPI and the
        Get-*/Set-* wrappers can pick it up without an explicit -CortexAPI argument.

    .OUTPUTS
        [PSCustomObject] connection object exposing a GetHeaders() ScriptMethod.

    .EXAMPLE
        $oCortex = Connect-Cortex -FQDN 'mycorp.xdr.us.paloaltonetworks.com' `
                                  -KeyId 241 `
                                  -Key (Read-Host -AsSecureString) `
                                  -AuthType Advanced

    .EXAMPLE
        Connect-Cortex -FQDN 'mycorp.xdr.us.paloaltonetworks.com' -KeyId 17 `
                       -Key $oSecureKey -AuthType Standard -Global

    .NOTES
        Author  : Loïc Ade
        Version : 1.0.0

        1.0.0 (2026-06-24) - Initial version. Mirrors Connect-PRA's connection-object
                             pattern; replaces the OAuth Connect() handshake with a
                             per-call GetHeaders() that handles both Cortex auth
                             schemes.
    #>
    [CmdletBinding()]
    Param(
        [Parameter(Mandatory, Position = 0)]
        [string]$FQDN,

        [Parameter(Mandatory, Position = 1)]
        [string]$KeyId,

        [Parameter(Mandatory, Position = 2)]
        [securestring]$Key,

        [ValidateSet('Standard', 'Advanced')]
        [string]$AuthType = 'Advanced',

        [switch]$Global
    )

    # Required modules for URL building, hashtable manipulation and function introspection
    $aRequiredModules = @('PSSomeAPIThings', 'PSSomeCoreThings', 'PSSomeDataThings')
    $aMissingModules = @($aRequiredModules | Where-Object { -not (Get-Module -Name $_) })
    if ($aMissingModules.Count -gt 0) {
        throw "Missing required module(s): $($aMissingModules -join ', '). Import them before calling Connect-Cortex."
    }

    $oResult = [pscustomobject]@{
        fqdn      = $FQDN
        key_id    = $KeyId
        key       = $Key
        auth_type = $AuthType
    }

    # Materializes the per-call HTTP headers. The Advanced branch must run on every
    # request so the nonce + timestamp pair stays unique; the Standard branch is
    # stable but produced through the same call shape for caller symmetry.
    $oResult | Add-Member -MemberType ScriptMethod -Name "GetHeaders" -Value {
        $pBSTR = [System.Runtime.InteropServices.Marshal]::SecureStringToBSTR($this.key)
        try {
            $sUnsecureKey = [System.Runtime.InteropServices.Marshal]::PtrToStringAuto($pBSTR)

            if ($this.auth_type -eq 'Standard') {
                return @{
                    'x-xdr-auth-id' = "$($this.key_id)"
                    'Authorization' = $sUnsecureKey
                }
            }

            # Advanced: 64-char alnum nonce, current epoch ms, SHA-256 of key||nonce||ts.
            # Timestamp must mirror the reference Python: int(unix_seconds) * 1000.
            # Full-ms precision works on some Cortex regions but the validation
            # service on EU/US still expects second-aligned milliseconds.
            $sChars     = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789'
            $aChars     = $sChars.ToCharArray()
            $sNonce     = -join (1..64 | ForEach-Object { $aChars[(Get-Random -Minimum 0 -Maximum $aChars.Length)] })
            $dtEpoch    = [datetime]::SpecifyKind([datetime]'1970-01-01', [DateTimeKind]::Utc)
            $iUnixSec   = [int64]([Math]::Floor(([datetime]::UtcNow - $dtEpoch).TotalSeconds))
            $iTimestamp = $iUnixSec * 1000
            $sAuthKey   = "$sUnsecureKey$sNonce$iTimestamp"
            $aBytes     = [System.Text.Encoding]::UTF8.GetBytes($sAuthKey)

            $oSHA = [System.Security.Cryptography.SHA256]::Create()
            try {
                $aHash = $oSHA.ComputeHash($aBytes)
            } finally {
                $oSHA.Dispose()
            }
            $sHashHex = ([System.BitConverter]::ToString($aHash) -replace '-', '').ToLower()

            Write-Verbose ("Connect-Cortex/GetHeaders: key_id={0} key_len={1} nonce_len={2} ts={3} hash={4}..." -f $this.key_id, $sUnsecureKey.Length, $sNonce.Length, $iTimestamp, $sHashHex.Substring(0, 12))

            return @{
                'x-xdr-timestamp' = "$iTimestamp"
                'x-xdr-nonce'     = $sNonce
                'x-xdr-auth-id'   = "$($this.key_id)"
                'Authorization'   = $sHashHex
            }
        } finally {
            if ($pBSTR -ne [IntPtr]::Zero) {
                [System.Runtime.InteropServices.Marshal]::ZeroFreeBSTR($pBSTR)
            }
        }
    }

    if ($Global.IsPresent) {
        $Global:CortexInfo = $oResult
    } else {
        return $oResult
    }
}
