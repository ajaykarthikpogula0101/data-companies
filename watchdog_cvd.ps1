$ErrorActionPreference = "Continue"
Set-Location "C:\Users\nayar\OneDrive\Desktop\Hiring\data-companies"
$env:PYTHONIOENCODING = "utf-8"
$env:JOB_SCRAPER_COMPANY_BUDGET = "45"
$env:JOB_SCRAPER_BROWSER_WORKERS = "4"
$env:JOB_SCRAPER_RENDER_ATTEMPTS = "1"
$attempt = 0
while ($true) {
    $attempt++
    Add-Content -Path "run_cvd.log" -Value ("=== attempt {0} {1} ===" -f $attempt, (Get-Date).ToString("yyyy-MM-dd HH:mm:ss"))
    $output = & python run_cvd_hiring.py --input "Hiring_new_9k_12-10-2026.xlsx" --output hiring_new9k_CVD_delivery.csv --workers 25 2>&1 | Out-String
    Add-Content -Path "run_cvd.log" -Value $output
    if ($output -match "Done\.") {
        Add-Content -Path "run_cvd.log" -Value "=== WATCHDOG: run completed, exiting ==="
        break
    }
    Add-Content -Path "run_cvd.log" -Value "=== WATCHDOG: process exited unexpectedly, restarting in 30s ==="
    Start-Sleep -Seconds 30
}