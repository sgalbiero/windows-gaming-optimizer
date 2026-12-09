$Root = Split-Path -Parent $PSScriptRoot

Describe 'Repository contract' {
    It 'has agent instructions' { Test-Path (Join-Path $Root 'AGENTS.md') | Should Be $true }
    It 'has valid defaults JSON' {
        { Get-Content (Join-Path $Root 'config\defaults.json') -Raw | ConvertFrom-Json } | Should Not Throw
    }
    It 'supports WhatIf for temporary state scripts' {
        ((Get-Command (Join-Path $Root 'scripts\Start-GamingMode.ps1')).Parameters.Keys -contains 'WhatIf') | Should Be $true
        ((Get-Command (Join-Path $Root 'scripts\Stop-GamingMode.ps1')).Parameters.Keys -contains 'WhatIf') | Should Be $true
    }
}

