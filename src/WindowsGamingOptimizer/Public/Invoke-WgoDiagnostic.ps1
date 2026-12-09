function Invoke-WgoDiagnostic {
    <#
    .SYNOPSIS Collects an anonymized Windows gaming diagnostic.
    .DESCRIPTION Uses structured Windows interfaces where available and labels every fact as observed, inferred, or unavailable.
    .PARAMETER OutputPath Optional JSON destination. No file is created when omitted.
    .EXAMPLE Invoke-WgoDiagnostic
    .EXAMPLE Invoke-WgoDiagnostic -OutputPath .\diagnostic.json
    #>
    [CmdletBinding()]
    param([string]$OutputPath, [ValidateRange(1,100)][int]$TopProcessCount=15)

    function Get-SafeCim([string]$ClassName) { try { @(Get-CimInstance -ClassName $ClassName -ErrorAction Stop) } catch { @() } }
    function Get-Reg([string]$Path,[string]$Name) { try { (Get-ItemProperty -LiteralPath $Path -Name $Name -ErrorAction Stop).$Name } catch { $null } }
    $captured = (Get-Date).ToUniversalTime().ToString('o')
    $os = Get-SafeCim 'Win32_OperatingSystem' | Select-Object -First 1
    $system = Get-SafeCim 'Win32_ComputerSystem' | Select-Object -First 1
    $cpu = Get-SafeCim 'Win32_Processor' | Select-Object -First 1
    $gpus = @(Get-SafeCim 'Win32_VideoController')
    $memory = @(Get-SafeCim 'Win32_PhysicalMemory')
    $volumes = @(Get-SafeCim 'Win32_LogicalDisk' | Where-Object DriveType -eq 3)
    $pageFiles = @(Get-SafeCim 'Win32_PageFileUsage')
    $battery = @(Get-SafeCim 'Win32_Battery')
    $processes = @(Get-Process -ErrorAction SilentlyContinue | Sort-Object WorkingSet64 -Descending | Select-Object -First $TopProcessCount | ForEach-Object {
        [pscustomobject][ordered]@{ name=$_.ProcessName; workingSetMB=[math]::Round($_.WorkingSet64/1MB,1); cpuSeconds=if ($null -ne $_.CPU) {[math]::Round($_.CPU,1)} else {$null} }
    })
    $diskEvents = @(); try { $diskEvents = @(Get-WinEvent -FilterHashtable @{LogName='System';ProviderName='disk';Id=153;StartTime=(Get-Date).AddDays(-7)} -ErrorAction Stop) } catch { $diskEvents = @() }
    $power = $null; try { $power = Get-WgoPowerSchemeGuid } catch { $power = $null }
    $evidence = @(
        New-WgoEvidence 'windows' $(if($os){'observed'}else{'unavailable'}) $(if($os){[ordered]@{caption=$os.Caption;version=$os.Version;build=$os.BuildNumber}}else{$null}) 'Win32_OperatingSystem' $null
        New-WgoEvidence 'deviceType' $(if($battery.Count){'inferred'}elseif($system){'inferred'}else{'unavailable'}) $(if($battery.Count){'notebook'}elseif($system){'desktop-or-battery-unavailable'}else{$null}) 'Win32_Battery' 'Chassis/battery detection is not definitive.'
        New-WgoEvidence 'cpu' $(if($cpu){'observed'}else{'unavailable'}) $(if($cpu){[ordered]@{name=$cpu.Name.Trim();cores=$cpu.NumberOfCores;logicalProcessors=$cpu.NumberOfLogicalProcessors}}else{$null}) 'Win32_Processor' $null
        New-WgoEvidence 'memory' $(if($memory.Count){'observed'}else{'unavailable'}) @($memory | ForEach-Object {[ordered]@{capacityGB=[math]::Round($_.Capacity/1GB,2);configuredSpeedMHz=$_.ConfiguredClockSpeed;bank=$_.BankLabel}}) 'Win32_PhysicalMemory' 'Populated banks suggest but do not prove channel mode.'
        New-WgoEvidence 'graphics' $(if($gpus.Count){'observed'}else{'unavailable'}) @($gpus | ForEach-Object {[ordered]@{name=$_.Name;driverVersion=$_.DriverVersion;width=$_.CurrentHorizontalResolution;height=$_.CurrentVerticalResolution;refreshRateHz=$_.CurrentRefreshRate}}) 'Win32_VideoController' $null
        New-WgoEvidence 'powerScheme' $(if($power){'observed'}else{'unavailable'}) $power 'powercfg /getactivescheme' $null
        New-WgoEvidence 'gameMode' $(if($null -ne (Get-Reg 'HKCU:\Software\Microsoft\GameBar' 'AutoGameModeEnabled')){'observed'}else{'unavailable'}) (Get-Reg 'HKCU:\Software\Microsoft\GameBar' 'AutoGameModeEnabled') 'registry' $null
        New-WgoEvidence 'backgroundRecording' $(if($null -ne (Get-Reg 'HKCU:\System\GameConfigStore' 'GameDVR_Enabled')){'observed'}else{'unavailable'}) (Get-Reg 'HKCU:\System\GameConfigStore' 'GameDVR_Enabled') 'registry' $null
        New-WgoEvidence 'volumes' $(if($volumes.Count){'observed'}else{'unavailable'}) @($volumes | ForEach-Object {[ordered]@{drive=$_.DeviceID;sizeGB=[math]::Round($_.Size/1GB,1);freeGB=[math]::Round($_.FreeSpace/1GB,1)}}) 'Win32_LogicalDisk' $null
        New-WgoEvidence 'storageEvents153Last7Days' 'observed' $diskEvents.Count 'Windows System event log' 'Event availability depends on log retention and access.'
        New-WgoEvidence 'paging' $(if($pageFiles.Count){'observed'}else{'unavailable'}) @($pageFiles | ForEach-Object {[ordered]@{allocatedMB=$_.AllocatedBaseSize;currentUsageMB=$_.CurrentUsage;peakUsageMB=$_.PeakUsage}}) 'Win32_PageFileUsage' $null
        New-WgoEvidence 'topProcessesByWorkingSet' 'observed' $processes 'Get-Process' 'Process names and aggregate resource values only; no paths or user names.'
        New-WgoEvidence 'temperature' 'unavailable' $null 'Windows inbox interfaces' 'Reliable sensors may require a vendor tool.'
        New-WgoEvidence 'smartDetail' 'unavailable' $null 'Windows inbox interfaces' 'Logical health is not detailed SMART telemetry.'
    )
    $report = [pscustomobject][ordered]@{ schemaVersion=1; projectVersion=$script:WgoVersion; capturedAt=$captured; privacy=[ordered]@{anonymized=$true;excluded=@('userName','serialNumber','ipAddress','macAddress','personalPaths')}; evidence=$evidence; limitations=@('This report is not a gameplay benchmark.','Hardware and registry availability varies by Windows edition, permissions, and drivers.') }
    if ($OutputPath) {
        $full = [IO.Path]::GetFullPath($OutputPath); $parent = Split-Path -Parent $full
        if (-not (Test-Path -LiteralPath $parent)) { New-Item -ItemType Directory -Path $parent -Force | Out-Null }
        Assert-WgoSafeFilePath -Path $full | Out-Null
        $report | ConvertTo-Json -Depth 12 | Set-Content -LiteralPath $full -Encoding UTF8
    }
    return $report
}
