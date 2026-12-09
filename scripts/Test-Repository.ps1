[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$Root = Split-Path -Parent $PSScriptRoot
$errors = [Collections.Generic.List[string]]::new()
$required = @(
    'README.md','AGENTS.md','LICENSE','SECURITY.md','CONTRIBUTING.md',
    'config\defaults.json','schemas\config.schema.json',
    'scripts\Invoke-Diagnostic.ps1','scripts\Start-GamingMode.ps1','scripts\Stop-GamingMode.ps1'
)

foreach ($relative in $required) {
    if (-not (Test-Path -LiteralPath (Join-Path $Root $relative))) { $errors.Add("Missing: $relative") }
}

Get-ChildItem -LiteralPath $Root -Recurse -Filter '*.json' | ForEach-Object {
    try { Get-Content -LiteralPath $_.FullName -Raw | ConvertFrom-Json | Out-Null }
    catch { $errors.Add("Invalid JSON: $($_.FullName) - $($_.Exception.Message)") }
}

Get-ChildItem -LiteralPath (Join-Path $Root 'scripts') -Filter '*.ps1' | ForEach-Object {
    $tokens = $null; $parseErrors = $null
    [Management.Automation.Language.Parser]::ParseFile($_.FullName, [ref]$tokens, [ref]$parseErrors) | Out-Null
    foreach ($parseError in $parseErrors) { $errors.Add("PowerShell syntax: $($_.Name): $($parseError.Message)") }
}

if ($errors.Count) {
    $errors | ForEach-Object { Write-Error $_ }
    exit 1
}
Write-Output 'Repository validation passed.'

