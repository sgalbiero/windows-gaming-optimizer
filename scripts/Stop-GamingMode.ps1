[CmdletBinding(SupportsShouldProcess,ConfirmImpact='High')]
param([Parameter(Mandatory)][string]$SessionId, [string]$SessionRoot)
$root = Split-Path -Parent $PSScriptRoot
Import-Module (Join-Path $root 'src\WindowsGamingOptimizer\WindowsGamingOptimizer.psd1') -Force
$arguments = @{ SessionId=$SessionId; WhatIf=$WhatIfPreference; Confirm=$false }
if ($SessionRoot) { $arguments.SessionRoot = $SessionRoot }
Stop-WgoGamingSession @arguments
