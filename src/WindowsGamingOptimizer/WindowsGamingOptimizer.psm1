Set-StrictMode -Version 2.0

$script:WgoModuleRoot = $PSScriptRoot
$script:WgoProjectRoot = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$script:WgoVersion = '0.2.0-alpha'
$script:WgoAllowedHandlers = @(
    'SetTemporaryHighPerformancePowerPlan',
    'PatchFortniteKnownSettings'
)

Get-ChildItem -LiteralPath (Join-Path $PSScriptRoot 'Private') -Filter '*.ps1' |
    Sort-Object Name | ForEach-Object { . $_.FullName }
Get-ChildItem -LiteralPath (Join-Path $PSScriptRoot 'Public') -Filter '*.ps1' |
    Sort-Object Name | ForEach-Object { . $_.FullName }

Export-ModuleMember -Function @(
    'Invoke-WgoDiagnostic', 'Get-WgoRecommendation', 'Invoke-WgoOptimization',
    'Start-WgoGamingSession', 'Stop-WgoGamingSession', 'Measure-WgoGame',
    'Compare-WgoBenchmark', 'Undo-WgoSession'
)
