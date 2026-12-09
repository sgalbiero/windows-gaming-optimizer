[CmdletBinding(SupportsShouldProcess,ConfirmImpact='High')]
param([switch]$Consent, [string]$SessionRoot)
$root = Split-Path -Parent $PSScriptRoot
Import-Module (Join-Path $root 'src\WindowsGamingOptimizer\WindowsGamingOptimizer.psd1') -Force
$arguments = @{ Consent=$Consent; WhatIf=$WhatIfPreference; Confirm=$false }
if ($SessionRoot) { $arguments.SessionRoot = $SessionRoot }
Start-WgoGamingSession @arguments
