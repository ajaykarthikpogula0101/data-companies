$ErrorActionPreference = "Continue"
Set-Location "C:\Users\nayar\OneDrive\Desktop\Hiring\data-companies"
$env:PYTHONIOENCODING = "utf-8"
$env:JOB_SCRAPER_COMPANY_BUDGET = "45"
$env:JOB_SCRAPER_BROWSER_WORKERS = "2"
$env:JOB_SCRAPER_RENDER_ATTEMPTS = "1"
$env:JOB_SCRAPER_DISABLE_RENDER = "1"
$attempt = 0
$progressFile = "hiring_newCompanies_CVD_delivery.csv.progress"
$outTmp = "run_newhc_tmp.log"
$errTmp = "run_newhc_err.log"
while ($true) {
    $attempt++
    Add-Content -Path "run_newhc.log" -Value ("=== attempt {0} {1} ===" -f $attempt, (Get-Date).ToString("yyyy-MM-dd HH:mm:ss"))
    $py = Start-Process -FilePath python -ArgumentList 'run_cvd_hiring.py','--input','newCompanies_Hiring.xlsx','--output','hiring_newCompanies_CVD_delivery.csv','--workers','15','--no-search' -WorkingDirectory "C:\Users\nayar\OneDrive\Desktop\Hiring\data-companies" -RedirectStandardOutput $outTmp -RedirectStandardError $errTmp -WindowStyle Hidden -PassThru
    $lastProgress = (Get-Content $progressFile -ErrorAction SilentlyContinue | Measure-Object -Line).Lines
    $lastChange = Get-Date
    while (-not $py.HasExited) {
        Start-Sleep -Seconds 45
        $py.Refresh()
        if ($py.HasExited) { break }
        $lines = (Get-Content $progressFile -ErrorAction SilentlyContinue | Measure-Object -Line).Lines
        if ($lines -gt $lastProgress) {
            $lastProgress = $lines
            $lastChange = Get-Date
        }
        elseif (((Get-Date) - $lastChange).TotalMinutes -ge 15) {
            Add-Content -Path "run_newhc.log" -Value ("=== WATCHDOG: no progress for 10 min, killing python (PID {0}) ===" -f $py.Id)
            Stop-Process -Id $py.Id -Force -ErrorAction SilentlyContinue
            break
        }
    }
    if (Test-Path $outTmp) { Add-Content -Path "run_newhc.log" -Value (Get-Content $outTmp); Remove-Item $outTmp -ErrorAction SilentlyContinue }
    if (Test-Path $errTmp) { Add-Content -Path "run_newhc.log" -Value (Get-Content $errTmp); Remove-Item $errTmp -ErrorAction SilentlyContinue }
    $py.Refresh()
    if ($py.ExitCode -eq 0 -and $py.HasExited) {
        Add-Content -Path "run_newhc.log" -Value "=== WATCHDOG: python exited cleanly, run complete ==="
        break
    }
    Add-Content -Path "run_newhc.log" -Value "=== WATCHDOG: restarting in 30s ==="
    Start-Sleep -Seconds 30
}