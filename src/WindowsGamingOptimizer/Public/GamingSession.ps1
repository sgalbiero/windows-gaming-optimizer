function Start-WgoGamingSession {
    <# .SYNOPSIS Starts a reversible temporary gaming session. .EXAMPLE Start-WgoGamingSession -Consent -WhatIf #>
    [CmdletBinding(SupportsShouldProcess,ConfirmImpact='High')]
    param([switch]$Consent, [string]$SessionRoot=(Get-WgoDefaultSessionRoot))
    if ($WhatIfPreference) {
        return Invoke-WgoOptimization -ActionId 'windows.power-plan.temporary-high-performance' -Consent:$Consent -SessionRoot $SessionRoot -WhatIf -Confirm:$false
    }
    if ($PSCmdlet.ShouldProcess('Gaming session', 'Start temporary gaming session')) {
        Invoke-WgoOptimization -ActionId 'windows.power-plan.temporary-high-performance' -Consent:$Consent -SessionRoot $SessionRoot -Confirm:$false
    }
}
function Stop-WgoGamingSession {
    <# .SYNOPSIS Stops and rolls back a temporary gaming session. .EXAMPLE Stop-WgoGamingSession -SessionId $id -Confirm:$false #>
    [CmdletBinding(SupportsShouldProcess,ConfirmImpact='High')]
    param([Parameter(Mandatory)][string]$SessionId, [string]$SessionRoot=(Get-WgoDefaultSessionRoot))
    if ($WhatIfPreference) {
        return Undo-WgoSession -SessionId $SessionId -SessionRoot $SessionRoot -WhatIf -Confirm:$false
    }
    if ($PSCmdlet.ShouldProcess($SessionId, 'Stop and roll back gaming session')) {
        Undo-WgoSession -SessionId $SessionId -SessionRoot $SessionRoot -Confirm:$false
    }
}
