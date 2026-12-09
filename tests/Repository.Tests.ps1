Describe 'Repository contract' {
    BeforeAll { $Root = Split-Path -Parent $PSScriptRoot }

    It 'has agent instructions' { if (-not (Test-Path (Join-Path $Root 'AGENTS.md'))) { throw 'AGENTS.md missing' } }
    It 'has valid defaults JSON' {
        Get-Content (Join-Path $Root 'config\defaults.json') -Raw | ConvertFrom-Json | Out-Null
    }
    It 'supports WhatIf for temporary state scripts' {
        if ((Get-Command (Join-Path $Root 'scripts\Start-GamingMode.ps1')).Parameters.Keys -notcontains 'WhatIf') { throw 'Start wrapper lacks WhatIf' }
        if ((Get-Command (Join-Path $Root 'scripts\Stop-GamingMode.ps1')).Parameters.Keys -notcontains 'WhatIf') { throw 'Stop wrapper lacks WhatIf' }
    }
}

