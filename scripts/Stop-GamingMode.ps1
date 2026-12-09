[CmdletBinding(SupportsShouldProcess)]
param([switch]$RestartClosedApps)

$ErrorActionPreference = 'Stop'
$Root = Split-Path -Parent $PSScriptRoot
$LogDir = Join-Path $Root 'logs'
$StatePath = Join-Path $LogDir 'gaming-mode-state.json'

if (-not (Test-Path -LiteralPath $StatePath)) {
    Write-Output 'Gaming Mode is already inactive.'
    return
}
$state = Get-Content -LiteralPath $StatePath -Raw | ConvertFrom-Json
if ($WhatIfPreference) {
    if ($state.powerSchemeChanged) { Write-Output "WHATIF: restore power scheme $($state.originalPowerScheme)." }
    if ($RestartClosedApps) { Write-Output 'WHATIF: reopen applications recorded in state.' }
    Write-Output 'WHATIF: remove temporary state after successful restoration.'
    return
}

New-Item -ItemType Directory -Path $LogDir -Force | Out-Null
$LogPath = Join-Path $LogDir ("Stop-GamingMode-{0}.log" -f (Get-Date -Format 'yyyyMMdd-HHmmss'))
function Write-Log([string]$Message) {
    ("{0} {1}" -f (Get-Date -Format 's'), $Message) | Tee-Object -FilePath $LogPath -Append
}

if ($state.powerSchemeChanged -and $state.originalPowerScheme -and
    $PSCmdlet.ShouldProcess('Power plan', "Restore $($state.originalPowerScheme)")) {
    & powercfg.exe /setactive $state.originalPowerScheme
    if ($LASTEXITCODE -ne 0) { throw 'Failed to restore the original power plan.' }
    Write-Log "Power plan restored: $($state.originalPowerScheme)."
}

if ($RestartClosedApps) {
    foreach ($item in $state.closedProcesses) {
        if ($item.path -and (Test-Path -LiteralPath $item.path) -and
            -not (Get-Process -Name $item.name -ErrorAction SilentlyContinue) -and
            $PSCmdlet.ShouldProcess($item.path, 'Reopen application')) {
            Start-Process -FilePath $item.path
            Write-Log "Reopened: $($item.name)."
        }
    }
}

Remove-Item -LiteralPath $StatePath -Force
Write-Log 'Gaming Mode stopped and temporary state restored.'

