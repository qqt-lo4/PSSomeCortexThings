function New-CortexDistribution {
    <#
    .SYNOPSIS
        POST /public_api/v1/distributions/create - create an installation package.

    .DESCRIPTION
        Creates an agent installation package. Returns a distribution_id used by
        Get-CortexDistributionStatus and Get-CortexDistributionUrl. Requires
        Cortex XDR Prevent or Pro per Endpoint.

    .PARAMETER CortexAPI
        Connection object from Connect-Cortex. Defaults to $Global:CortexInfo.

    .PARAMETER name
        Installation package name.

    .PARAMETER package_type
        One of standalone, upgrade, caas_embedded.

    .PARAMETER agent_version
        Agent version number, picked from Get-CortexDistributionVersion.

    .PARAMETER run_on_master_node
        Run the agent on the master node.

    .PARAMETER run_on_all_nodes
        Run the agent on every node.

    .PARAMETER platform
        OS family. windows, linux, macos, or android.

    .PARAMETER windows_version
        Version for Windows upgrade packages.

    .PARAMETER linux_version
        Version for Linux upgrade packages.

    .PARAMETER macos_version
        Version for macOS upgrade packages.

    .PARAMETER deployment_platform
        Kubernetes target. standard, openshift, gcos, bottlerocket, or gke_autopilot.

    .PARAMETER default_namespace
        Default Kubernetes namespace.

    .PARAMETER node_selector
        Hashtable of node-selector labels.

    .PARAMETER proxy
        Array of proxy addresses.

    .PARAMETER cluster_name
        Kubernetes cluster name.

    .OUTPUTS
        reply object with a distribution_id string.

    .EXAMPLE
        New-CortexDistribution -name 'win-7.9' -package_type standalone `
                               -agent_version '7.9.0' -platform windows `
                               -run_on_master_node $false -run_on_all_nodes $false

    .LINK
        https://docs-cortex.paloaltonetworks.com/r/Cortex-XDR-REST-API/Create-distributions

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
        [ValidateSet('standalone', 'upgrade', 'caas_embedded')]
        [string]$package_type,

        [Parameter(Mandatory)]
        [string]$agent_version,

        [Parameter(Mandatory)]
        [bool]$run_on_master_node,

        [Parameter(Mandatory)]
        [bool]$run_on_all_nodes,

        [ValidateSet('windows', 'linux', 'macos', 'android')]
        [string]$platform,

        [string]$windows_version,

        [string]$linux_version,

        [string]$macos_version,

        [ValidateSet('standard', 'openshift', 'gcos', 'bottlerocket', 'gke_autopilot')]
        [string]$deployment_platform,

        [string]$default_namespace,

        [hashtable]$node_selector,

        [string[]]$proxy,

        [string]$cluster_name
    )
    Begin {
        $hArguments = Get-FunctionParameters -Simple -RemoveParam "CortexAPI"
    }
    Process {
        return Invoke-CortexAPI -CortexAPI $CortexAPI -Endpoint "/v1/distributions/create" -Arguments $hArguments
    }
}
