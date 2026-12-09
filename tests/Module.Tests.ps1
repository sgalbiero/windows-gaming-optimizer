Describe 'WindowsGamingOptimizer module' {
    BeforeAll {
        $Root = Split-Path -Parent $PSScriptRoot
        $Manifest = Join-Path $Root 'src\WindowsGamingOptimizer\WindowsGamingOptimizer.psd1'
        Import-Module $Manifest -Force
    }

    It 'imports and exports the public contract' {
        $commands = @(Get-Command -Module WindowsGamingOptimizer).Name
        @('Invoke-WgoDiagnostic','Get-WgoRecommendation','Invoke-WgoOptimization','Start-WgoGamingSession','Stop-WgoGamingSession','Measure-WgoGame','Compare-WgoBenchmark','Undo-WgoSession') |
            ForEach-Object { if ($commands -notcontains $_) { throw "Missing exported command: $_" } }
    }

    It 'provides help synopsis and an example for every public command' {
        Get-Command -Module WindowsGamingOptimizer | ForEach-Object {
            $help = Get-Help $_.Name
            if ([string]::IsNullOrWhiteSpace([string]$help.Synopsis)) { throw "Missing synopsis: $($_.Name)" }
            if (@($help.examples.example).Count -le 0) { throw "Missing example: $($_.Name)" }
        }
    }

    It 'returns only classified diagnostic evidence without personal identifiers' {
        $report = Invoke-WgoDiagnostic
        if (@($report.evidence).Count -le 0) { throw 'No diagnostic evidence' }
        if (@($report.evidence | Where-Object { @('observed','inferred','unavailable') -notcontains $_.status }).Count) { throw 'Unclassified evidence' }
        if (-not $report.privacy.anonymized) { throw 'Report not marked anonymized' }
        foreach ($item in $report.evidence) { if ($item.PSObject.Properties.Name -contains 'path') { throw 'Evidence exposes a path property' } }
    }

    It 'does not create state under WhatIf' {
        $root = Join-Path $TestDrive 'whatif-sessions'
        $result = Invoke-WgoOptimization -ActionId 'windows.power-plan.temporary-high-performance' -Consent -SessionRoot $root -WhatIf
        if ($result.sessionCreated) { throw 'WhatIf reported a session' }
        if (Test-Path -LiteralPath $root) { throw 'WhatIf created state' }
    }

    It 'measures a CSV fixture without inventing samples' {
        $result = Measure-WgoGame -CsvPath (Join-Path $PSScriptRoot 'fixtures\presentmon-sample.csv') -Context @{game='Fortnite';pass=1}
        if ($result.metrics.sampleCount -ne 10) { throw 'Wrong sample count' }
        if ($result.metrics.frameTimeP99Ms -ne 100) { throw 'Wrong P99' }
        if ($result.metrics.hitchesPerMinute -le 0) { throw 'Expected hitches' }
    }

    It 'compares benchmark results' {
        $before = Measure-WgoGame -CsvPath (Join-Path $PSScriptRoot 'fixtures\presentmon-sample.csv')
        $after = $before.PSObject.Copy(); $after.metrics = $before.metrics.PSObject.Copy(); $after.metrics.averageFps = $before.metrics.averageFps + 1
        $comparison = Compare-WgoBenchmark -Baseline $before -Candidate $after
        if (@($comparison.comparisons | Where-Object metric -eq 'averageFps')[0].status -ne 'improved') { throw 'Average FPS was not classified as improved' }
    }
}

Describe 'Fortnite transactional action' {
    BeforeAll {
        $Root = Split-Path -Parent $PSScriptRoot
        Import-Module (Join-Path $Root 'src\WindowsGamingOptimizer\WindowsGamingOptimizer.psd1') -Force
    }

    It 'patches known keys, preserves unknown keys, and rolls back' {
        $config = Join-Path $TestDrive 'Unicode espaço\GameUserSettings.ini'
        New-Item -ItemType Directory -Path (Split-Path -Parent $config) -Force | Out-Null
        Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'fixtures\GameUserSettings.ini') -Destination $config
        $original = Get-Content -LiteralPath $config -Raw
        $sessions = Join-Path $TestDrive 'sessions'
        $result = Invoke-WgoOptimization -ActionId 'game.fortnite.patch-known-settings' -Consent -Confirm:$false -SessionRoot $sessions -Context @{ConfigPath=$config;Settings=@{'sg.ResolutionQuality'='75';'bUseDynamicResolution'='True'}}
        if ((Get-Content -LiteralPath $config -Raw) -notmatch 'UnknownFutureKey=preserve-me') { throw 'Unknown key was not preserved' }
        if ((Get-Content -LiteralPath $config -Raw) -notmatch 'sg.ResolutionQuality=75') { throw 'Known key was not patched' }
        $patched = Get-Content -LiteralPath $config -Raw
        $second = Invoke-WgoOptimization -ActionId 'game.fortnite.patch-known-settings' -Consent -Confirm:$false -SessionRoot $sessions -Context @{ConfigPath=$config;Settings=@{'sg.ResolutionQuality'='75';'bUseDynamicResolution'='True'}}
        if ((Get-Content -LiteralPath $config -Raw) -ne $patched) { throw 'Applying the same settings was not idempotent' }
        Undo-WgoSession -SessionId $second.sessionId -SessionRoot $sessions -Confirm:$false | Out-Null
        $undo = Undo-WgoSession -SessionId $result.sessionId -SessionRoot $sessions -Confirm:$false
        if ($undo.state -ne 'rolledBack') { throw 'Wrong rollback state' }
        if ((Get-Content -LiteralPath $config -Raw) -ne $original) { throw 'Rollback did not restore exact content' }
    }
}

Describe 'Localization resources' {
    BeforeAll { $script:LocalizationTestRoot = Split-Path -Parent $PSScriptRoot }

    It 'has matching en-US and pt-BR keys' {
        $en = Import-PowerShellDataFile (Join-Path $script:LocalizationTestRoot 'src\WindowsGamingOptimizer\Resources\en-US\WindowsGamingOptimizer.strings.psd1')
        $pt = Import-PowerShellDataFile (Join-Path $script:LocalizationTestRoot 'src\WindowsGamingOptimizer\Resources\pt-BR\WindowsGamingOptimizer.strings.psd1')
        if (@($en.Keys | Where-Object { -not $pt.ContainsKey($_) }).Count) { throw 'pt-BR keys missing' }
        if (@($pt.Keys | Where-Object { -not $en.ContainsKey($_) }).Count) { throw 'en-US keys missing' }
    }
}

Describe 'Declarative action safety' {
    BeforeAll { $script:ActionTestRoot = Split-Path -Parent $PSScriptRoot }

    It 'does not contain executable script text in JSON' {
        $actions = Get-Content -LiteralPath (Join-Path $script:ActionTestRoot 'actions\actions.json') -Raw | ConvertFrom-Json
        if (@($actions.actions).Count -le 0) { throw 'No declarative actions' }
        foreach($action in $actions.actions) { if ($action.apply.handler -notmatch '^[A-Za-z][A-Za-z0-9]+$') { throw 'Invalid handler identifier' } }
    }
}
