# Windows Gaming Optimizer

Windows Gaming Optimizer is an evidence-led PowerShell platform for diagnosing, benchmarking, and safely testing reversible Windows gaming changes. It is **not an FPS booster** and makes no universal performance promises.

Status: `0.2.0-alpha`. Use diagnostics and imported benchmark data first. Every state-changing action requires consent, backup, verification, and rollback.

## Principles

- Measure before changing anything.
- Keep observations, inferences, and recommendations distinct.
- Never weaken Defender, Firewall, UAC, Windows Update, or mitigations.
- Run only internal allow-listed handlers; JSON cannot contain executable code.
- Preserve local reports, backups, and sessions outside Git.

## Quick start

```powershell
Import-Module .\src\WindowsGamingOptimizer\WindowsGamingOptimizer.psd1 -Force
$report = Invoke-WgoDiagnostic -OutputPath .\reports\diagnostic.json
$recommendations = $report | Get-WgoRecommendation
$run = Measure-WgoGame -CsvPath .\tests\fixtures\presentmon-sample.csv -Context @{
    game='Fortnite'; executable='FortniteClient-Win64-Shipping.exe'; mapOrRoute='repeatable route'
    resolution='1920x1080'; renderScale=75; renderer='dx12'; frameCap=60
    backgroundApps='documented'; duration='capture-derived'; warmup='120s'; pass=1
}
Invoke-WgoOptimization -ActionId windows.power-plan.temporary-high-performance -Consent -WhatIf
```

`PresentMon` is optional. This alpha validates a user-supplied executable but does not download, install, or automatically launch it. `Measure-WgoGame` imports an existing compatible CSV.

## Public commands

`Invoke-WgoDiagnostic`, `Get-WgoRecommendation`, `Invoke-WgoOptimization`, `Start-WgoGamingSession`, `Stop-WgoGamingSession`, `Measure-WgoGame`, `Compare-WgoBenchmark`, and `Undo-WgoSession`.

Use `Get-Help <command> -Full` for parameters and examples. See [architecture](docs/architecture.md), [compatibility](docs/compatibility.md), [threat model](docs/threat-model.md), and the preserved [Ryzen 5 4600G case study](docs/case-studies/fortnite-ryzen-4600g.md).

## Validation

```powershell
.\scripts\Test-Repository.ps1
Invoke-Pester .\tests
Invoke-ScriptAnalyzer -Path .\src,.\scripts,.\tests -Recurse -Settings .\PSScriptAnalyzerSettings.psd1
```

Read [README.pt-BR.md](README.pt-BR.md) for Portuguese documentation. This software does not replace Microsoft, game publisher, or hardware vendor support.
