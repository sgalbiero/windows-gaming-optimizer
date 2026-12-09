function Invoke-WgoOptimization {
    <#
    .SYNOPSIS Applies one allow-listed declarative action in a transactional session.
    .PARAMETER ActionId Stable action identifier from actions/actions.json.
    .PARAMETER Consent Confirms the user reviewed and approved the mutation.
    .PARAMETER Context Action-specific values, such as a Fortnite config path and known settings.
    .PARAMETER SessionRoot Local session, backup, and audit directory.
    .EXAMPLE Invoke-WgoOptimization -ActionId windows.power-plan.temporary-high-performance -Consent -WhatIf
    #>
    [CmdletBinding(SupportsShouldProcess,ConfirmImpact='High')]
    param([Parameter(Mandatory)][string]$ActionId, [switch]$Consent, [hashtable]$Context, [string]$SessionRoot=(Get-WgoDefaultSessionRoot))
    $action = Get-WgoActionManifest $ActionId
    if (-not $action.mutatesState) { throw 'Invoke-WgoOptimization only accepts state-changing actions.' }
    if ($action.requiresConsent -and -not $Consent) { throw (Get-WgoString 'ConsentRequired' @($ActionId)) }
    if ($WhatIfPreference) {
        return [pscustomobject][ordered]@{ actionId=$ActionId; whatIf=$true; sessionCreated=$false; risk=$action.risk; backup=$action.backup; verify=$action.verify; rollback=$action.rollback }
    }
    if (-not $PSCmdlet.ShouldProcess($ActionId, 'Apply reversible optimization action')) { return }
    $session = New-WgoSessionState -Action $action -SessionRoot $SessionRoot -Context $Context
    $session.State.consents += [ordered]@{ actionId=$ActionId; granted=$true; recordedAt=(Get-Date).ToUniversalTime().ToString('o') }
    Save-WgoSessionState $session
    try {
        $applied = Invoke-WgoApplyHandler -Action $action -Session $session -Context $Context
        $session.State.appliedActions += $applied
        Save-WgoSessionState $session
        $verified = Test-WgoAppliedAction -Applied $applied -Session $session
        $session.State.verifications += [ordered]@{ actionId=$ActionId; succeeded=$verified; checkedAt=(Get-Date).ToUniversalTime().ToString('o') }
        if (-not $verified) { throw 'Post-apply verification failed.' }
        $session.State.finalState='applied'; $session.State.completedAt=(Get-Date).ToUniversalTime().ToString('o'); Save-WgoSessionState $session
        return [pscustomobject][ordered]@{ sessionId=$session.State.id; state=$session.State.finalState; sessionPath=$session.StatePath; actionId=$ActionId }
    } catch {
        if (@($session.State.appliedActions).Count -eq 0 -and @($session.State.backups).Count -gt 0) {
            if ($action.apply.handler -eq 'SetTemporaryHighPerformancePowerPlan') {
                $backup = @($session.State.backups | Where-Object type -eq 'powerScheme' | Select-Object -Last 1)[0]
                $session.State.appliedActions += [ordered]@{ handler=$action.apply.handler; target='8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c'; original=$backup.value; recoveryOnly=$true }
            } elseif ($action.apply.handler -eq 'PatchFortniteKnownSettings') {
                $session.State.appliedActions += [ordered]@{ handler=$action.apply.handler; path=[string]$Context.ConfigPath; recoveryOnly=$true }
            }
        }
        $session.State.errors += [ordered]@{ message=$_.Exception.Message; recordedAt=(Get-Date).ToUniversalTime().ToString('o') }
        $session.State.finalState='failed'; Save-WgoSessionState $session
        throw
    }
}
