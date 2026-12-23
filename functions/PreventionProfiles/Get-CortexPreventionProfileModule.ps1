function Get-CortexPreventionProfileModule {
    <#
    .SYNOPSIS
        POST /public_api/v1/profiles/prevention/get_modules - profile module schema.

    .DESCRIPTION
        Returns the configurable modules (and their JSON Schema) available for a
        prevention profile of the given -ProfileType on -Platform. Use this to
        build the -Modules hashtable for Add-/Update-CortexPreventionProfile.
        Body fields are sent at the root level - no request_data envelope - so
        the wrapper uses -Body.

    .PARAMETER CortexAPI
        Connection object from Connect-Cortex. Defaults to $Global:CortexInfo.

    .PARAMETER ProfileType
        Prevention profile type (e.g. 'malware').

    .PARAMETER Platform
        Target platform / OS (e.g. 'windows').

    .OUTPUTS
        Array of module descriptors (id, pretty_name, schema).

    .EXAMPLE
        Get-CortexPreventionProfileModule -ProfileType malware -Platform windows

    .LINK
        https://docs-cortex.paloaltonetworks.com/r/Cortex-XDR-REST-API/Get-Prevention-Profile-Modules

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
        [string]$ProfileType,

        [Parameter(Mandatory)]
        [string]$Platform
    )
    Process {
        $hBody = @{
            profile_type = $ProfileType
            platform     = $Platform
        }
        return Invoke-CortexAPI -CortexAPI $CortexAPI -Endpoint "/v1/profiles/prevention/get_modules" -Body $hBody
    }
}
