@{
    # Module manifest for PSSomeCortexThings

    # Script module associated with this manifest
    RootModule        = 'PSSomeCortexThings.psm1'

    # Version number of this module
    ModuleVersion     = '1.0.0'

    # ID used to uniquely identify this module
    GUID              = 'a7c1f9e3-2b4d-4e5a-b1c2-d3e4f5a6b7c8'

    # Author of this module
    Author            = 'Loïc Ade'

    # Description of the functionality provided by this module
    Description       = 'Cortex XDR REST API wrapper: connection, request signing, and public_api/v1 dispatch.'

    # Minimum version of PowerShell required by this module
    PowerShellVersion = '5.1'

    # Functions to export from this module
    FunctionsToExport = '*'

    # Cmdlets to export from this module
    CmdletsToExport   = @()

    # Variables to export from this module
    VariablesToExport  = @()

    # Aliases to export from this module
    AliasesToExport    = @()

    # Private data to pass to the module specified in RootModule
    PrivateData       = @{
        PSData = @{
            Tags       = @('Cortex', 'XDR', 'PaloAlto', 'API')
            ProjectUri = ''
        }
    }
}
