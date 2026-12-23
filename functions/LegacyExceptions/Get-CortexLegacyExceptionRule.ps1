function Get-CortexLegacyExceptionRule {
    <#
    .SYNOPSIS
        POST /public_api/v1/legacy_exceptions/fetch - paginated list of legacy rules.

    .DESCRIPTION
        Returns Legacy Exception rules with optional filtering, sorting and
        pagination. Filters are AND-combined server-side. Use -All to follow
        search_from/search_to pagination across the full result set.

    .PARAMETER CortexAPI
        Connection object from Connect-Cortex. Defaults to $Global:CortexInfo.

    .PARAMETER filters
        Array of filter objects (field/operator/value). AND-combined.

    .PARAMETER search_from
        Zero-based start offset in the result set.

    .PARAMETER search_to
        End offset (exclusive).

    .PARAMETER sort
        Sort hashtable, e.g. @{ field = 'id'; keyword = 'desc' }.

    .PARAMETER All
        Page through every result via search_from/search_to.

    .OUTPUTS
        reply object on a single call, array of rule records with -All.

    .EXAMPLE
        Get-CortexLegacyExceptionRule -filters @(@{ field='status'; operator='eq'; value='ENABLED' }) -All

    .LINK
        https://docs-cortex.paloaltonetworks.com/r/Cortex-XDR-REST-API/Fetch-Legacy-Exception-Rules

    .NOTES
        Author  : Loïc Ade
        Version : 1.0.0

        1.0.0 (2026-06-24) - Initial version.
    #>
    [CmdletBinding()]
    Param(
        [AllowNull()]
        [object]$CortexAPI,

        [array]$filters,

        [int]$search_from,

        [int]$search_to,

        [hashtable]$sort,

        [switch]$All
    )
    Begin {
        $hArguments = Get-FunctionParameters -Simple -RemoveParam "CortexAPI", "All"

        # Epoch ms -> DateTime, and associated_targets is an array of named
        # ordered-dictionaries that V2 would otherwise render as chips pointing
        # at "System.Collections.Specialized.OrderedDictionary". Flatten to the
        # target names so the cell stays readable; fall back to JSON for items
        # without a name property.
        $fnEpoch = {
            Param($oV)
            if ($oV -and ($oV -as [int64]) -gt 0) { Convert-EpochDateTime ([int64]$oV) } else { $oV }
        }
        $fnNamedArray = {
            Param($oV)
            if ($oV -isnot [System.Collections.IEnumerable] -or $oV -is [string]) { return $oV }

            $aItems = @($oV | Where-Object { $null -ne $_ })
            if ($aItems.Count -eq 0) { return $oV }

            # All items carry a .name? Plain-text join (clean cell render).
            # Mixed/unnamed? Serialise the whole structure once - returning a
            # single valid JSON string lets V2 wrap it in <code> and the
            # JSON modal handler picks it up on click. Per-item join-stringify
            # produces "[...], [...], [...]" which isn't valid JSON, V2's
            # JSON.parse falls back to plain text, and the cell explodes.
            $aNames = @()
            $bAllNamed = $true
            foreach ($oItem in $aItems) {
                $sName = $null
                if ($oItem -is [System.Collections.IDictionary] -and $oItem.Contains('name')) { $sName = [string]$oItem['name'] }
                elseif ($oItem.PSObject.Properties['name'])                                   { $sName = [string]$oItem.name }
                if ($sName) { $aNames += $sName }
                else { $bAllNamed = $false; break }
            }
            if ($bAllNamed) { return ($aNames -join ', ') }

            try { return ($oV | ConvertTo-Json -Compress -Depth 10) }
            catch { return "$oV" }
        }
        $hTransforms = @{
            modification_time  = $fnEpoch
            creation_time      = $fnEpoch
            insert_time        = $fnEpoch
            update_time        = $fnEpoch
            associated_targets = $fnNamedArray
        }
    }
    Process {
        return Invoke-CortexAPI -CortexAPI $CortexAPI -Endpoint "/v1/legacy_exceptions/fetch" `
            -Arguments $hArguments -DataPath 'reply.data' -ColumnTransforms $hTransforms -All:$All
    }
}
