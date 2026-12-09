[CmdletBinding()]
param(
    [string]$OutputPath,
    [int]$TopProcessCount = 15
)

$ErrorActionPreference = 'Stop'
$Root = Split-Path -Parent $PSScriptRoot
if (-not $OutputPath) {
    $OutputPath = Join-Path $Root ("reports\diagnostic-{0}.json" -f (Get-Date -Format 'yyyyMMdd-HHmmss'))
}
$OutputPath = [IO.Path]::GetFullPath($OutputPath)
New-Item -ItemType Directory -Path (Split-Path -Parent $OutputPath) -Force | Out-Null

function Get-SafeCim([string]$ClassName) {
    try { @(Get-CimInstance -ClassName $ClassName -ErrorAction Stop) }
    catch { @() }
}

function Get-RegistryValue([string]$Path, [string]$Name) {
    try { (Get-ItemProperty -LiteralPath $Path -Name $Name -ErrorAction Stop).$Name }
    catch { $null }
}

$os = Get-SafeCim 'Win32_OperatingSystem' | Select-Object -First 1
$cpu = Get-SafeCim 'Win32_Processor' | Select-Object -First 1
$gpus = Get-SafeCim 'Win32_VideoController'
$ram = Get-SafeCim 'Win32_PhysicalMemory'
$disks = Get-SafeCim 'Win32_DiskDrive'
$logical = Get-SafeCim 'Win32_LogicalDisk' | Where-Object DriveType -eq 3
$powerText = (& powercfg.exe /getactivescheme 2>$null) -join ' '
$powerGuid = [regex]::Match($powerText, '[0-9a-fA-F-]{36}').Value

$processes = Get-Process -ErrorAction SilentlyContinue |
    Sort-Object WorkingSet64 -Descending |
    Select-Object -First $TopProcessCount |
    ForEach-Object {
        [ordered]@{
            name = $_.ProcessName
            workingSetMB = [math]::Round($_.WorkingSet64 / 1MB, 1)
            cpuSeconds = if ($null -ne $_.CPU) { [math]::Round($_.CPU, 1) } else { $null }
        }
    }

$disk153 = @()
try {
    $disk153 = @(Get-WinEvent -FilterHashtable @{
        LogName='System'; ProviderName='disk'; Id=153; StartTime=(Get-Date).AddDays(-7)
    } -ErrorAction Stop)
} catch {}

$fortniteConfig = Join-Path $env:LOCALAPPDATA 'FortniteGame\Saved\Config\WindowsClient\GameUserSettings.ini'
$fortnite = [ordered]@{ configFound = (Test-Path -LiteralPath $fortniteConfig); selectedSettings = @{} }
if ($fortnite.configFound) {
    $keys = @('bUseDynamicResolution','NeverUpscaledResolutionQuality','sg.ResolutionQuality',
        'sg.ViewDistanceQuality','sg.TextureQuality','sg.EffectsQuality','sg.ShadingQuality',
        'FrameRateLimit','PreferredRHI','bUseVSync','ResolutionSizeX','ResolutionSizeY')
    foreach ($line in Get-Content -LiteralPath $fortniteConfig -ErrorAction SilentlyContinue) {
        if ($line -match '^([^=]+)=(.*)$' -and $keys -contains $matches[1]) {
            $fortnite.selectedSettings[$matches[1]] = $matches[2]
        }
    }
}

$report = [ordered]@{
    schemaVersion = 1
    capturedAt = (Get-Date).ToString('o')
    evidenceType = 'observed unless noted'
    system = [ordered]@{
        os = if ($os) { "$($os.Caption) $($os.Version) build $($os.BuildNumber)" } else { $null }
        cpu = if ($cpu) { $cpu.Name.Trim() } else { $null }
        logicalProcessors = if ($cpu) { $cpu.NumberOfLogicalProcessors } else { $null }
        totalMemoryGB = if ($os) { [math]::Round($os.TotalVisibleMemorySize / 1MB, 2) } else { $null }
        freeMemoryMB = if ($os) { [math]::Round($os.FreePhysicalMemory / 1KB, 0) } else { $null }
        activePowerScheme = $powerGuid
        gameMode = Get-RegistryValue 'HKCU:\Software\Microsoft\GameBar' 'AutoGameModeEnabled'
        gameDvr = Get-RegistryValue 'HKCU:\System\GameConfigStore' 'GameDVR_Enabled'
    }
    memoryModules = @($ram | ForEach-Object {
        [ordered]@{ capacityGB=[math]::Round($_.Capacity/1GB,0); configuredSpeed=$_.ConfiguredClockSpeed; bank=$_.BankLabel }
    })
    graphics = @($gpus | ForEach-Object {
        [ordered]@{ name=$_.Name; driverVersion=$_.DriverVersion; refreshRate=$_.CurrentRefreshRate; width=$_.CurrentHorizontalResolution; height=$_.CurrentVerticalResolution }
    })
    disks = @($disks | ForEach-Object {
        [ordered]@{ model=$_.Model; interface=$_.InterfaceType; sizeGB=[math]::Round($_.Size/1GB,1); status=$_.Status }
    })
    volumes = @($logical | ForEach-Object {
        [ordered]@{ drive=$_.DeviceID; sizeGB=[math]::Round($_.Size/1GB,1); freeGB=[math]::Round($_.FreeSpace/1GB,1) }
    })
    diskEvent153Last7Days = $disk153.Count
    topProcessesByWorkingSet = @($processes)
    games = [ordered]@{ fortnite = $fortnite }
    limitations = @(
        'Temperatures and detailed SMART may require vendor or sensor tools.',
        'Channel mode cannot be proven solely from populated memory bank labels.',
        'This inventory is not a gameplay benchmark.'
    )
}

$report | ConvertTo-Json -Depth 8 | Set-Content -LiteralPath $OutputPath -Encoding UTF8
Write-Output "Diagnostic saved: $OutputPath"

