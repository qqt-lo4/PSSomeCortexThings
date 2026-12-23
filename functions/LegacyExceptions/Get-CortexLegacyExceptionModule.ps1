function Get-CortexLegacyExceptionModule {
    <#
    .SYNOPSIS
        POST /public_api/v1/legacy_exceptions/get_modules - supported legacy modules.

    .DESCRIPTION
        Lists every legacy exception module available in the tenant, with its
        module_id, supported platforms and conditions_definition schema. The
        module_id and conditions_definition shape are the inputs you need to
        build add/edit legacy exception requests. Per Cortex docs, no body is
        required - the wrapper sends a bare empty body.

    .PARAMETER CortexAPI
        Connection object from Connect-Cortex. Defaults to $Global:CortexInfo.

    .OUTPUTS
        Array of module descriptors.

    .EXAMPLE
        Get-CortexLegacyExceptionModule

    .LINK
        https://docs-cortex.paloaltonetworks.com/r/Cortex-XDR-REST-API/Get-Legacy-Exceptions-Modules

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
        return Invoke-CortexAPI -CortexAPI $CortexAPI -Endpoint "/v1/legacy_exceptions/get_modules" -Body @{}
    }
}
