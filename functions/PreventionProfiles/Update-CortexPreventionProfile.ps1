function Update-CortexPreventionProfile {
    <#
    .SYNOPSIS
        POST /public_api/v1/profiles/prevention/edit - edit a prevention profile.

    .DESCRIPTION
        Updates an existing prevention profile by id. At least one of -Name,
        -Description, -Modules must be supplied; default profiles cannot be
        edited. Body fields are sent at the root level - no request_data envelope
        - so the wrapper uses -Body.

    .PARAMETER CortexAPI
        Connection object from Connect-Cortex. Defaults to $Global:CortexInfo.

    .PARAMETER ProfileId
        Identifier of the profile to edit.

    .PARAMETER Name
        New profile name.

    .PARAMETER Description
        New description.

    .PARAMETER Modules
        New module configuration hashtable.

    .OUTPUTS
        Boolean true on success.

    .EXAMPLE
        Update-CortexPreventionProfile -ProfileId 42 -Description 'Tightened lab profile'

    .LINK
        https://docs-cortex.paloaltonetworks.com/r/Cortex-XDR-REST-API/Edit-Prevention-Profile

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
        [int]$ProfileId,

        [string]$Name,

        [string]$Description,

        [hashtable]$Modules
    )
    Process {
        $hUpdate = @{}
        if ($PSBoundParameters.ContainsKey('Name'))        { $hUpdate['name']        = $Name }
        if ($PSBoundParameters.ContainsKey('Description')) { $hUpdate['description'] = $Description }
        if ($PSBoundParameters.ContainsKey('Modules'))     { $hUpdate['modules']     = $Modules }
        if ($hUpdate.Count -eq 0) {
            throw "Update-CortexPreventionProfile : at least one of -Name, -Description, -Modules must be supplied."
        }
        $hBody = @{
            profile_id  = $ProfileId
            update_data = $hUpdate
        }
        return Invoke-CortexAPI -CortexAPI $CortexAPI -Endpoint "/v1/profiles/prevention/edit" -Body $hBody
    }
}
