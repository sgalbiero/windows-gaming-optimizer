function Get-WgoDefaultSessionRoot {
    if ($env:LOCALAPPDATA) { return (Join-Path $env:LOCALAPPDATA 'WindowsGamingOptimizer\sessions') }
    return (Join-Path ([IO.Path]::GetTempPath()) 'WindowsGamingOptimizer\sessions')
}

function Assert-WgoSafeFilePath {
    param([Parameter(Mandatory)][string]$Path, [switch]$MustExist)
    $full = [IO.Path]::GetFullPath($Path)
    if ($MustExist -and -not (Test-Path -LiteralPath $full -PathType Leaf)) { throw (Get-WgoString 'FileNotFound' @($full)) }
    $item = if (Test-Path -LiteralPath $full) { Get-Item -LiteralPath $full -Force } else { Get-Item -LiteralPath (Split-Path -Parent $full) -Force }
    if ($item.Attributes -band [IO.FileAttributes]::ReparsePoint) { throw (Get-WgoString 'ReparsePointRejected' @($item.FullName)) }
    $directory = if ($item.PSIsContainer) { $item } else { $item.Directory }
    while ($directory) {
        if ($directory.Attributes -band [IO.FileAttributes]::ReparsePoint) { throw (Get-WgoString 'ReparsePointRejected' @($directory.FullName)) }
        $directory = $directory.Parent
    }
    return $full
}

function Get-WgoActionManifest {
    param([string]$Id)
    $path = Join-Path $script:WgoProjectRoot 'actions\actions.json'
    $document = Get-Content -LiteralPath $path -Raw | ConvertFrom-Json
    $actions = @($document.actions)
    foreach ($action in $actions) {
        $required = @('id','titleKey','descriptionKey','scope','platforms','applicability','risk','mutatesState','requiresAdmin','requiresConsent','requiresReboot','temporary','backup','apply','verify','rollback','evidence')
        foreach ($field in $required) { if ($null -eq $action.$field) { throw "Invalid action manifest: missing $field." } }
        if ($script:WgoAllowedHandlers -notcontains $action.apply.handler) { throw "Action handler is not allowed: $($action.apply.handler)." }
    }
    if ($Id) {
        $match = @($actions | Where-Object id -eq $Id)
        if ($match.Count -ne 1) { throw (Get-WgoString 'UnknownAction' @($Id)) }
        return $match[0]
    }
    return $actions
}

function New-WgoSessionState {
    param([Parameter(Mandatory)]$Action, [Parameter(Mandatory)][string]$SessionRoot, [hashtable]$Context)
    $id = [guid]::NewGuid().ToString('D')
    $root = [IO.Path]::GetFullPath($SessionRoot)
    $directory = Join-Path $root $id
    New-Item -ItemType Directory -Path $directory -Force | Out-Null
    $state = [ordered]@{
        schemaVersion=1; id=$id; projectVersion=$script:WgoVersion; startedAt=(Get-Date).ToUniversalTime().ToString('o')
        completedAt=$null; inventory=[ordered]@{ osVersion=[Environment]::OSVersion.VersionString; powerShell=$PSVersionTable.PSVersion.ToString() }
        proposedActions=@($Action.id); consents=@(); backups=@(); appliedActions=@(); verifications=@(); errors=@(); rollbacks=@(); finalState='started'
        context=if ($Context) { $Context } else { @{} }
    }
    $statePath = Join-Path $directory 'session.json'
    $state | ConvertTo-Json -Depth 12 | Set-Content -LiteralPath $statePath -Encoding UTF8
    [pscustomobject]@{ Directory=$directory; StatePath=$statePath; State=$state }
}

function Save-WgoSessionState {
    param([Parameter(Mandatory)]$Session)
    $Session.State | ConvertTo-Json -Depth 12 | Set-Content -LiteralPath $Session.StatePath -Encoding UTF8
}

function Get-WgoPowerSchemeGuid {
    $text = (& powercfg.exe /getactivescheme 2>$null) -join ' '
    $guid = [regex]::Match($text, '[0-9a-fA-F-]{36}').Value
    if (-not $guid) { throw (Get-WgoString 'PowerSchemeUnavailable') }
    return $guid
}

function Set-WgoKnownIniValues {
    param([string[]]$Lines, [hashtable]$Settings)
    $known = @('bUseDynamicResolution','NeverUpscaledResolutionQuality','sg.ResolutionQuality','sg.ViewDistanceQuality','sg.TextureQuality','sg.EffectsQuality','sg.ShadingQuality','FrameRateLimit','PreferredRHI','bUseVSync','ResolutionSizeX','ResolutionSizeY')
    foreach ($key in $Settings.Keys) { if ($known -notcontains $key) { throw "Unsupported Fortnite setting: $key" } }
    $seen = @{}
    $result = foreach ($line in $Lines) {
        if ($line -match '^([^=]+)=(.*)$' -and $Settings.ContainsKey($matches[1])) {
            $key = $matches[1]; $seen[$key] = $true; "$key=$($Settings[$key])"
        } else { $line }
    }
    foreach ($key in ($Settings.Keys | Sort-Object)) { if (-not $seen[$key]) { $result += "$key=$($Settings[$key])" } }
    return ,$result
}
