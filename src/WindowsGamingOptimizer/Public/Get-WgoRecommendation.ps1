function Get-WgoRecommendation {
    <#
    .SYNOPSIS Produces evidence-linked recommendations without changing Windows.
    .PARAMETER Diagnostic A report returned by Invoke-WgoDiagnostic.
    .EXAMPLE Invoke-WgoDiagnostic | Get-WgoRecommendation
    #>
    [CmdletBinding()]
    param([Parameter(Mandatory,ValueFromPipeline)]$Diagnostic)
    process {
        $recommendations = @()
        $power = @($Diagnostic.evidence | Where-Object name -eq 'powerScheme')[0]
        if ($power.status -eq 'observed') {
            $action = Get-WgoActionManifest 'windows.power-plan.temporary-high-performance'
            $recommendations += [pscustomobject][ordered]@{ actionId=$action.id; status='inferred'; risk=$action.risk; evidence=@('powerScheme'); rationale='A temporary A/B test can determine whether the active plan affects the workload; no universal gain is assumed.' }
        }
        $storage = @($Diagnostic.evidence | Where-Object name -eq 'storageEvents153Last7Days')[0]
        if ($storage.status -eq 'observed' -and [int]$storage.value -gt 0) {
            $recommendations += [pscustomobject][ordered]@{ actionId=$null; status='inferred'; risk='medium'; evidence=@('storageEvents153Last7Days'); rationale='Investigate storage health and preserve personal backups before performance experiments. No automatic repair is proposed.' }
        }
        return $recommendations
    }
}
