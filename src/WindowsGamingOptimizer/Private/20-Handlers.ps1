function Invoke-WgoApplyHandler {
    param([Parameter(Mandatory)]$Action, [Parameter(Mandatory)]$Session, [hashtable]$Context)
    switch ($Action.apply.handler) {
        'SetTemporaryHighPerformancePowerPlan' {
            $original = Get-WgoPowerSchemeGuid
            $target = '8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c'
            $available = ((& powercfg.exe /list 2>$null) -join ' ') -match [regex]::Escape($target)
            if (-not $available) { throw (Get-WgoString 'HighPerformanceUnavailable') }
            $Session.State.backups += [ordered]@{ type='powerScheme'; value=$original }
            Save-WgoSessionState $Session
            & powercfg.exe /setactive $target
            if ($LASTEXITCODE -ne 0) { throw (Get-WgoString 'PowerPlanApplyFailed') }
            return [ordered]@{ handler=$Action.apply.handler; target=$target; original=$original }
        }
        'PatchFortniteKnownSettings' {
            if (Get-Process -Name 'FortniteClient-Win64-Shipping' -ErrorAction SilentlyContinue) { throw (Get-WgoString 'FortniteRunning') }
            if (-not $Context -or -not $Context.ConfigPath -or -not $Context.Settings) { throw (Get-WgoString 'FortniteContextRequired') }
            $path = Assert-WgoSafeFilePath -Path ([string]$Context.ConfigPath) -MustExist
            $backup = Join-Path $Session.Directory 'fortnite.GameUserSettings.ini.backup'
            if (Test-Path -LiteralPath $backup) { throw 'Backup already exists.' }
            Copy-Item -LiteralPath $path -Destination $backup
            $Session.State.backups += [ordered]@{ type='file'; original=$path; backup=$backup }
            Save-WgoSessionState $Session
            $settings = @{}
            if ($Context.Settings -is [Collections.IDictionary]) {
                foreach ($key in $Context.Settings.Keys) { $settings[[string]$key] = $Context.Settings[$key] }
            } else {
                $Context.Settings.psobject.Properties | ForEach-Object { $settings[$_.Name] = $_.Value }
            }
            $before = @(Get-Content -LiteralPath $path)
            $after = @(Set-WgoKnownIniValues -Lines $before -Settings $settings)
            $diff = Compare-Object -ReferenceObject $before -DifferenceObject $after
            $after | Set-Content -LiteralPath $path -Encoding UTF8
            return [ordered]@{ handler=$Action.apply.handler; path=$path; changedLines=@($diff).Count }
        }
        default { throw "Action handler is not allowed: $($Action.apply.handler)." }
    }
}

function Test-WgoAppliedAction {
    param($Applied, $Session)
    switch ($Applied.handler) {
        'SetTemporaryHighPerformancePowerPlan' { return ((Get-WgoPowerSchemeGuid) -eq $Applied.target) }
        'PatchFortniteKnownSettings' {
            $content = Get-Content -LiteralPath $Applied.path -Raw
            $expected = @{}
            if ($Session.State.context.Settings -is [Collections.IDictionary]) {
                foreach ($key in $Session.State.context.Settings.Keys) { $expected[[string]$key] = $Session.State.context.Settings[$key] }
            } else {
                $Session.State.context.Settings.psobject.Properties | ForEach-Object { $expected[$_.Name] = $_.Value }
            }
            foreach ($key in $expected.Keys) {
                if ($content -notmatch "(?m)^$([regex]::Escape($key))=$([regex]::Escape([string]$expected[$key]))\r?$") { return $false }
            }
            return $true
        }
    }
    return $false
}

function Invoke-WgoRollbackHandler {
    param($Applied, $Session)
    switch ($Applied.handler) {
        'SetTemporaryHighPerformancePowerPlan' {
            & powercfg.exe /setactive $Applied.original
            if ($LASTEXITCODE -ne 0) { throw (Get-WgoString 'RollbackFailed') }
        }
        'PatchFortniteKnownSettings' {
            $backup = @($Session.State.backups | Where-Object type -eq 'file' | Select-Object -Last 1)[0]
            if (-not $backup -or -not (Test-Path -LiteralPath $backup.backup -PathType Leaf)) { throw (Get-WgoString 'BackupMissing') }
            $target = Assert-WgoSafeFilePath -Path $backup.original -MustExist
            Copy-Item -LiteralPath $backup.backup -Destination $target -Force
        }
        default { throw "Rollback handler is not allowed: $($Applied.handler)." }
    }
}
