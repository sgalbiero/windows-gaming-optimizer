function Undo-WgoSession {
    <#
    .SYNOPSIS Rolls back all applied actions in a session in reverse order.
    .PARAMETER SessionId Session GUID returned by Invoke-WgoOptimization.
    .EXAMPLE Undo-WgoSession -SessionId $result.sessionId -Confirm:$false
    #>
    [CmdletBinding(SupportsShouldProcess,ConfirmImpact='High')]
    param([Parameter(Mandatory)][string]$SessionId, [string]$SessionRoot=(Get-WgoDefaultSessionRoot))
    $directory = Join-Path ([IO.Path]::GetFullPath($SessionRoot)) $SessionId
    $statePath = Join-Path $directory 'session.json'
    if (-not (Test-Path -LiteralPath $statePath -PathType Leaf)) { throw (Get-WgoString 'SessionNotFound' @($SessionId)) }
    $state = Get-Content -LiteralPath $statePath -Raw | ConvertFrom-Json
    if ($WhatIfPreference) { return [pscustomobject]@{ sessionId=$SessionId; whatIf=$true; actionCount=@($state.appliedActions).Count } }
    if (-not $PSCmdlet.ShouldProcess($SessionId, 'Rollback session actions')) { return }
    $session = [pscustomobject]@{ Directory=$directory; StatePath=$statePath; State=$state }
    $actions = @($state.appliedActions)
    [array]::Reverse($actions)
    foreach ($applied in $actions) {
        Invoke-WgoRollbackHandler -Applied $applied -Session $session
        $state.rollbacks += [pscustomobject][ordered]@{ handler=$applied.handler; succeeded=$true; rolledBackAt=(Get-Date).ToUniversalTime().ToString('o') }
        Save-WgoSessionState $session
    }
    $state.finalState='rolledBack'; $state.completedAt=(Get-Date).ToUniversalTime().ToString('o'); Save-WgoSessionState $session
    [pscustomobject][ordered]@{ sessionId=$SessionId; state='rolledBack'; sessionPath=$statePath }
}
