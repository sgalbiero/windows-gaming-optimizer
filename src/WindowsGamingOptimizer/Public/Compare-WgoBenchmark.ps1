function Compare-WgoBenchmark {
    <#
    .SYNOPSIS Compares two benchmark result objects without inventing missing metrics.
    .EXAMPLE Compare-WgoBenchmark -Baseline $before -Candidate $after
    #>
    [CmdletBinding()]
    param([Parameter(Mandatory)]$Baseline,[Parameter(Mandatory)]$Candidate)
    $higher = @('averageFps','medianFps','onePercentLowFps','pointOnePercentLowFps')
    $lower = @('frameTimeP95Ms','frameTimeP99Ms','hitchesPerMinute','largestHitchMs')
    $comparisons = @()
    foreach($name in @($higher+$lower)) {
        $before=$Baseline.metrics.$name; $after=$Candidate.metrics.$name
        if($null -eq $before -or $null -eq $after) { $comparisons += [pscustomobject]@{metric=$name;status='unavailable';baseline=$before;candidate=$after;deltaPercent=$null}; continue }
        $delta = if([double]$before -ne 0){(([double]$after-[double]$before)/[double]$before)*100}else{$null}
        $improved = if($higher -contains $name){[double]$after -gt [double]$before}else{[double]$after -lt [double]$before}
        $comparisons += [pscustomobject][ordered]@{metric=$name;status=if($improved){'improved'}elseif([double]$after -eq [double]$before){'unchanged'}else{'regressed'};baseline=$before;candidate=$after;deltaPercent=if($null -ne $delta){[math]::Round($delta,3)}else{$null}}
    }
    $improved=@($comparisons|Where-Object status -eq 'improved').Count; $regressed=@($comparisons|Where-Object status -eq 'regressed').Count
    [pscustomobject][ordered]@{ baselineContext=$Baseline.context; candidateContext=$Candidate.context; comparisons=$comparisons; decision=if($regressed -eq 0 -and $improved -gt 0){'candidate-supported'}elseif($regressed -gt 0){'review-tradeoffs-or-rollback'}else{'inconclusive'} }
}
