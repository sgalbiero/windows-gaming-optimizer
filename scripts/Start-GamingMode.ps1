[CmdletBinding(SupportsShouldProcess)]
param(
    [string[]]$ProcessesToClose = @('opera','msedge','Discord','Spotify','Notion','FigmaAgent'),
    [switch]$SkipPowerPlan,
    [switch]$NonInteractive,
    [switch]$ApproveProcessClosure,
    [switch]$ForceClose
)

$ErrorActionPreference = 'Stop'
$Root = Split-Path -Parent $PSScriptRoot
$LogDir = Join-Path $Root 'logs'
$StatePath = Join-Path $LogDir 'gaming-mode-state.json'

$activeText = (& powercfg.exe /getactivescheme) -join ' '
$activeGuid = [regex]::Match($activeText, '[0-9a-fA-F-]{36}').Value
if (-not $activeGuid) { throw 'Unable to identify the active power scheme.' }

$running = foreach ($name in $ProcessesToClose) {
    Get-Process -Name $name -ErrorAction SilentlyContinue | ForEach-Object {
        [pscustomobject]@{ Name=$_.ProcessName; Id=$_.Id; Path=$_.Path; WorkingSetMB=[math]::Round($_.WorkingSet64/1MB,1) }
    }
}

if ($WhatIfPreference) {
    if (-not $SkipPowerPlan) { Write-Output 'WHATIF: temporarily select High performance when available.' }
    foreach ($item in $running) { Write-Output "WHATIF: offer to close $($item.Name) PID $($item.Id) ($($item.WorkingSetMB) MB)." }
    return
}

if (Test-Path -LiteralPath $StatePath) {
    Write-Output 'Gaming Mode is already active; no duplicate changes were made.'
    return
}

New-Item -ItemType Directory -Path $LogDir -Force | Out-Null
$LogPath = Join-Path $LogDir ("Start-GamingMode-{0}.log" -f (Get-Date -Format 'yyyyMMdd-HHmmss'))
function Write-Log([string]$Message) {
    ("{0} {1}" -f (Get-Date -Format 's'), $Message) | Tee-Object -FilePath $LogPath -Append
}

$state = [ordered]@{
    schemaVersion=1; startedAt=(Get-Date).ToString('o'); originalPowerScheme=$activeGuid
    powerSchemeChanged=$false; closedProcesses=@()
}
$state | ConvertTo-Json -Depth 6 | Set-Content -LiteralPath $StatePath -Encoding UTF8

try {
    if (-not $SkipPowerPlan) {
        $high = '8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c'
        $available = ((& powercfg.exe /list) -join ' ') -match [regex]::Escape($high)
        if ($available -and $PSCmdlet.ShouldProcess('Power plan', 'Temporarily activate High performance')) {
            & powercfg.exe /setactive $high
            if ($LASTEXITCODE -ne 0) { throw 'Failed to activate High performance.' }
            $state.powerSchemeChanged = $true
            Write-Log "Power plan changed from $activeGuid to $high."
        } elseif (-not $available) {
            Write-Log 'High performance is unavailable; power plan was preserved.'
        }
    }

    foreach ($item in $running) {
        $approved = $false
        if ($NonInteractive) { $approved = $ApproveProcessClosure }
        else {
            $answer = Read-Host "Close $($item.Name) PID $($item.Id), using $($item.WorkingSetMB) MB? [y/N]"
            $approved = $answer -match '^(s|sim|y|yes)$'
        }
        if (-not $approved) { Write-Log "Preserved: $($item.Name) PID $($item.Id)."; continue }

        $process = Get-Process -Id $item.Id -ErrorAction SilentlyContinue
        if (-not $process) { continue }
        if ($PSCmdlet.ShouldProcess("$($item.Name) PID $($item.Id)", 'Request graceful close')) {
            $requested = $process.CloseMainWindow()
            if ($requested) { $process.WaitForExit(5000) | Out-Null }
            $process.Refresh()
            if (-not $process.HasExited -and $ForceClose) { Stop-Process -Id $process.Id -Force }
            elseif (-not $process.HasExited) { Write-Log "Did not close and was not forced: $($item.Name)."; continue }
            $state.closedProcesses += [ordered]@{ name=$item.Name; path=$item.Path }
            Write-Log "Closed: $($item.Name)."
        }
    }

    $state | ConvertTo-Json -Depth 6 | Set-Content -LiteralPath $StatePath -Encoding UTF8
    Write-Log 'Gaming Mode started; security features and services were preserved.'
} catch {
    Write-Log "ERROR: $($_.Exception.Message)"
    throw
}

