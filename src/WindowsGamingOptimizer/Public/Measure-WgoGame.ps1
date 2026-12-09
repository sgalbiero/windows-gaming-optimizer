function Measure-WgoGame {
    <#
    .SYNOPSIS Calculates frame metrics from a PresentMon-compatible CSV.
    .PARAMETER CsvPath Existing capture file. Live game capture is not enabled in this alpha.
    .PARAMETER Context Reproducibility metadata for the run.
    .EXAMPLE Measure-WgoGame -CsvPath .\capture.csv -Context @{game='Fortnite';pass=1}
    #>
    [CmdletBinding()]
    param([string]$CsvPath, [string]$PresentMonPath, [hashtable]$Context=@{}, [ValidateRange(1,1000)][double]$HitchThresholdMs=50)
    if ($PresentMonPath) {
        $exe = Assert-WgoSafeFilePath -Path $PresentMonPath -MustExist
        if ([IO.Path]::GetExtension($exe) -ne '.exe' -or [IO.Path]::GetFileName($exe) -notmatch '^PresentMon') { throw 'The optional executable must be a PresentMon .exe file.' }
        $null = Get-FileHash -LiteralPath $exe -Algorithm SHA256
    }
    if (-not $CsvPath) { throw (Get-WgoString 'LiveCaptureExperimental') }
    $path = Assert-WgoSafeFilePath -Path $CsvPath -MustExist
    $rows = @(Import-Csv -LiteralPath $path)
    if (-not $rows.Count) { throw 'The benchmark CSV has no samples.' }
    $column = @('MsBetweenPresents','msBetweenPresents','FrameTime','frametime_ms') | Where-Object { $rows[0].PSObject.Properties.Name -contains $_ } | Select-Object -First 1
    if (-not $column) { throw 'No supported frametime column was found.' }
    $values = @($rows | ForEach-Object { $number=0.0; if ([double]::TryParse([string]$_.$column,[Globalization.NumberStyles]::Float,[Globalization.CultureInfo]::InvariantCulture,[ref]$number) -and $number -gt 0) {$number} })
    if (-not $values.Count) { throw 'The benchmark CSV contains no valid frametime samples.' }
    $sorted = @($values | Sort-Object)
    function Percentile([double[]]$Data,[double]$P) { $index=[math]::Ceiling($P*$Data.Count)-1; if($index -lt 0){$index=0}; [double]$Data[$index] }
    function LowFps([double[]]$Data,[double]$Fraction) { $count=[math]::Max(1,[math]::Ceiling($Data.Count*$Fraction)); $slow=@($Data | Sort-Object -Descending | Select-Object -First $count); 1000/(($slow | Measure-Object -Average).Average) }
    $duration = ($values | Measure-Object -Sum).Sum / 1000
    $hitches = @($values | Where-Object { $_ -ge $HitchThresholdMs })
    $metrics = [ordered]@{
        averageFps=[math]::Round(($values | ForEach-Object {1000/$_} | Measure-Object -Average).Average,3)
        medianFps=[math]::Round(1000/(Percentile $sorted 0.5),3)
        onePercentLowFps=[math]::Round((LowFps $values 0.01),3)
        pointOnePercentLowFps=[math]::Round((LowFps $values 0.001),3)
        frameTimeP95Ms=[math]::Round((Percentile $sorted 0.95),3)
        frameTimeP99Ms=[math]::Round((Percentile $sorted 0.99),3)
        hitchesPerMinute=if($duration -gt 0){[math]::Round($hitches.Count/($duration/60),3)}else{$null}
        largestHitchMs=if($hitches.Count){[math]::Round(($hitches|Measure-Object -Maximum).Maximum,3)}else{$null}
        durationSeconds=[math]::Round($duration,3); sampleCount=$values.Count; hitchThresholdMs=$HitchThresholdMs
    }
    [pscustomobject][ordered]@{ schemaVersion=1; source='PresentMon-compatible CSV'; capturedAt=(Get-Date).ToUniversalTime().ToString('o'); context=$Context; metrics=[pscustomobject]$metrics; unavailableMetrics=@() }
}
