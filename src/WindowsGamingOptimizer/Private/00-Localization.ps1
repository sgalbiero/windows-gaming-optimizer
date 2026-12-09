function Get-WgoString {
    param([Parameter(Mandatory)][string]$Name, [object[]]$ArgumentList)

    $culture = [Globalization.CultureInfo]::CurrentUICulture.Name
    if ($culture -ne 'pt-BR') { $culture = 'en-US' }
    $path = Join-Path (Join-Path $script:WgoModuleRoot 'Resources') (Join-Path $culture 'WindowsGamingOptimizer.strings.psd1')
    $strings = Import-PowerShellDataFile -LiteralPath $path
    $value = $strings[$Name]
    if (-not $value) { $value = $Name }
    if ($ArgumentList) { return ($value -f $ArgumentList) }
    return $value
}

function New-WgoEvidence {
    param([string]$Name, [ValidateSet('observed','inferred','unavailable')][string]$Status, $Value, [string]$Source, [string]$Note)
    [pscustomobject][ordered]@{ name=$Name; status=$Status; value=$Value; source=$Source; note=$Note }
}
