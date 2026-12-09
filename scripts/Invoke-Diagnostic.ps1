[CmdletBinding()]
param([string]$OutputPath, [ValidateRange(1,100)][int]$TopProcessCount=15)
$root = Split-Path -Parent $PSScriptRoot
Import-Module (Join-Path $root 'src\WindowsGamingOptimizer\WindowsGamingOptimizer.psd1') -Force
if (-not $OutputPath) { $OutputPath = Join-Path $root ("reports\diagnostic-{0}.json" -f (Get-Date -Format 'yyyyMMdd-HHmmss')) }
Invoke-WgoDiagnostic -OutputPath $OutputPath -TopProcessCount $TopProcessCount
