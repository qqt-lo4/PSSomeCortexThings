function Add-CortexPreventionProfileSigner {
    <#
    .SYNOPSIS
        POST /public_api/v1/profiles/add_signer_cn_to_allowlist - add CN to allowlist.

    .DESCRIPTION
        Adds one or more signer CN strings to a Windows malware prevention
        profile's allowlist. The Default profile cannot be targeted. Cap of 1000
        signers per profile. Body fields are sent at the root level - no
        request_data envelope - so the wrapper uses -Body.

    .PARAMETER CortexAPI
        Connection object from Connect-Cortex. Defaults to $Global:CortexInfo.

    .PARAMETER ProfileName
        Name of the Windows malware prevention profile. Cannot be 'Default'.

    .PARAMETER Signers
        One CN string or array of CN strings to add.

    .OUTPUTS
        reply is null on success.

    .EXAMPLE
        Add-CortexPreventionProfileSigner -ProfileName 'lab' -Signers 'CN=Microsoft Corporation, O=Microsoft'

    .LINK
        https://docs-cortex.paloaltonetworks.com/r/Cortex-XDR-REST-API/Add-Signer-CN-to-Allowlist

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
        [ValidateScript({ $_ -ne 'Default' })]
        [string]$ProfileName,

        [Parameter(Mandatory)]
        [string[]]$Signers
    )
    Process {
        $hBody = @{
            profile_name = $ProfileName
            signers      = $Signers
        }
        return Invoke-CortexAPI -CortexAPI $CortexAPI -Endpoint "/v1/profiles/add_signer_cn_to_allowlist" -Body $hBody
    }
}
