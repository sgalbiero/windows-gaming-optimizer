# Examples

## Diagnostic and recommendations

```powershell
Import-Module .\src\WindowsGamingOptimizer\WindowsGamingOptimizer.psd1
$diagnostic = Invoke-WgoDiagnostic
$diagnostic | Get-WgoRecommendation
```

## Benchmark comparison

```powershell
$before = Measure-WgoGame -CsvPath .\before.csv -Context @{game='Fortnite';resolution='1920x1080';pass=1}
$after  = Measure-WgoGame -CsvPath .\after.csv  -Context @{game='Fortnite';resolution='1920x1080';pass=2}
Compare-WgoBenchmark -Baseline $before -Candidate $after
```

## Fortnite preview and application

```powershell
$context = @{ ConfigPath="$env:LOCALAPPDATA\FortniteGame\Saved\Config\WindowsClient\GameUserSettings.ini"; Settings=@{'sg.ResolutionQuality'='75'} }
Invoke-WgoOptimization -ActionId game.fortnite.patch-known-settings -Context $context -Consent -WhatIf
# After reviewing the preview and closing Fortnite:
$session = Invoke-WgoOptimization -ActionId game.fortnite.patch-known-settings -Context $context -Consent -Confirm:$false
Undo-WgoSession -SessionId $session.sessionId -Confirm:$false
```
