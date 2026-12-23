function Add-CortexPreventionProfile {
    <#
    .SYNOPSIS
        POST /public_api/v1/profiles/prevention/add - create a prevention profile.

    .DESCRIPTION
        Creates a prevention profile of the given -ProfileType for the specified
        -Platform. Module configuration is opaque to this wrapper; build it from
        the schema returned by Get-CortexPreventionProfileModule for the same
        (ProfileType, Platform) pair. Body fields are sent at the root level - no
        request_data envelope - so the wrapper uses -Body.

    .PARAMETER CortexAPI
        Connection object from Connect-Cortex. Defaults to $Global:CortexInfo.

    .PARAMETER Name
        Profile name.

    .PARAMETER ProfileType
        Prevention profile type (e.g. 'malware').

    .PARAMETER Platform
        Target platform / OS (e.g. 'windows').

    .PARAMETER Modules
        Module configuration hashtable, shape driven by the schema returned by
        Get-CortexPreventionProfileModule.

    .PARAMETER Description
        Optional free-text description.

    .OUTPUTS
        Integer id of the new profile.

    .EXAMPLE
        Add-CortexPreventionProfile -Name 'lab' -ProfileType malware -Platform windows -Modules $hModules

    .LINK
        https://docs-cortex.paloaltonetworks.com/r/Cortex-XDR-REST-API/Add-Prevention-Profile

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
        [string]$Name,

        [Parameter(Mandatory)]
        [string]$ProfileType,

        [Parameter(Mandatory)]
        [string]$Platform,

        [Parameter(Mandatory)]
        [hashtable]$Modules,

        [string]$Description
    )
    Process {
        $hBody = @{
            name         = $Name
            profile_type = $ProfileType
            platform     = $Platform
            modules      = $Modules
        }
        if ($Description) { $hBody['description'] = $Description }
        return Invoke-CortexAPI -CortexAPI $CortexAPI -Endpoint "/v1/profiles/prevention/add" -Body $hBody
    }
}
