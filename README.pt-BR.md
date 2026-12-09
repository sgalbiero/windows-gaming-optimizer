# Windows Gaming Optimizer

O Windows Gaming Optimizer é uma plataforma PowerShell orientada a evidências para diagnosticar, medir e testar mudanças reversíveis no Windows. **Não é um “FPS booster”** e não promete ganhos universais.

Estado: `0.2.0-alpha`. Diagnósticos e importação de benchmarks vêm antes de alterações. Toda ação mutável exige consentimento, backup, verificação e rollback.

## Início rápido

```powershell
Import-Module .\src\WindowsGamingOptimizer\WindowsGamingOptimizer.psd1 -Force
$relatorio = Invoke-WgoDiagnostic -OutputPath .\reports\diagnostico.json
$recomendacoes = $relatorio | Get-WgoRecommendation
$medicao = Measure-WgoGame -CsvPath .\tests\fixtures\presentmon-sample.csv -Context @{game='Fortnite';pass=1}
Invoke-WgoOptimization -ActionId windows.power-plan.temporary-high-performance -Consent -WhatIf
```

O PresentMon é opcional: nesta versão, o projeto não baixa, instala nem inicia a ferramenta automaticamente. Um CSV existente pode ser importado. Use `Get-Help <comando> -Full` para ajuda e exemplos.

Consulte a [arquitetura](docs/architecture.md), a [matriz de compatibilidade](docs/compatibility.md), o [modelo de ameaças](docs/threat-model.md) e o [estudo de caso original](docs/case-studies/fortnite-ryzen-4600g.md).
