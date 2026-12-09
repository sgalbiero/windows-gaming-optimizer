@{
    RootModule = 'WindowsGamingOptimizer.psm1'
    ModuleVersion = '0.2.0'
    GUID = '49b0a4f5-bad4-4f0b-a760-59360ed087ef'
    Author = 'Windows Gaming Optimizer contributors'
    CompanyName = 'Community'
    Copyright = '(c) 2026 Windows Gaming Optimizer contributors. MIT License.'
    Description = 'Evidence-led, reversible Windows gaming diagnostics and optimization.'
    PowerShellVersion = '5.1'
    CompatiblePSEditions = @('Desktop', 'Core')
    FunctionsToExport = @(
        'Invoke-WgoDiagnostic', 'Get-WgoRecommendation', 'Invoke-WgoOptimization',
        'Start-WgoGamingSession', 'Stop-WgoGamingSession', 'Measure-WgoGame',
        'Compare-WgoBenchmark', 'Undo-WgoSession'
    )
    CmdletsToExport = @()
    VariablesToExport = @()
    AliasesToExport = @()
    PrivateData = @{
        PSData = @{
            Prerelease = 'alpha'
            Tags = @('Windows', 'Gaming', 'Diagnostics', 'Benchmark')
            ProjectUri = 'https://github.com/sgalbiero/windows-gaming-optimizer'
            LicenseUri = 'https://opensource.org/license/mit'
        }
    }
}
