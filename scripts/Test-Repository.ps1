[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$Root = Split-Path -Parent $PSScriptRoot
$errors = [Collections.Generic.List[string]]::new()
$required = @(
    'README.md','README.pt-BR.md','AGENTS.md','LICENSE','SECURITY.md','CONTRIBUTING.md','CHANGELOG.md',
    'config\defaults.json','schemas\config.schema.json',
    'src\WindowsGamingOptimizer\WindowsGamingOptimizer.psd1','actions\actions.json',
    'scripts\Invoke-Diagnostic.ps1','scripts\Start-GamingMode.ps1','scripts\Stop-GamingMode.ps1'
)

foreach ($relative in $required) {
    if (-not (Test-Path -LiteralPath (Join-Path $Root $relative))) { $errors.Add("Missing: $relative") }
}

Get-ChildItem -LiteralPath $Root -Recurse -Filter '*.json' | ForEach-Object {
    try { Get-Content -LiteralPath $_.FullName -Raw | ConvertFrom-Json | Out-Null }
    catch { $errors.Add("Invalid JSON: $($_.FullName) - $($_.Exception.Message)") }
}

Get-ChildItem -LiteralPath $Root -Recurse -Include '*.ps1','*.psm1','*.psd1' | Where-Object { -not $_.PSIsContainer } | ForEach-Object {
    $tokens = $null; $parseErrors = $null
    [Management.Automation.Language.Parser]::ParseFile($_.FullName, [ref]$tokens, [ref]$parseErrors) | Out-Null
    foreach ($parseError in $parseErrors) { $errors.Add("PowerShell syntax: $($_.Name): $($parseError.Message)") }
}

$forbidden = '(?i)(Invoke-Expression|\biex\b|\bRealtime\b|Disable.*(Defender|Firewall|UAC|WindowsUpdate))'
$sourceFiles = Get-ChildItem -LiteralPath (Join-Path $Root 'src') -Recurse -Include '*.ps1','*.psm1','*.psd1' | Where-Object { -not $_.PSIsContainer }
foreach ($source in $sourceFiles) {
    if (Select-String -LiteralPath $source.FullName -Pattern $forbidden -Quiet) { $errors.Add("Forbidden unsafe pattern: $($source.FullName)") }
}

if ($errors.Count) {
    $errors | ForEach-Object { Write-Error $_ }
    exit 1
}
Write-Output 'Repository validation passed.'

