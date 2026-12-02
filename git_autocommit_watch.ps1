$ErrorActionPreference = "Continue"
$repo = "C:\Users\nayar\OneDrive\Desktop\Hiring\data-companies"
$log  = Join-Path $repo "git_autocommit.log"
Set-Location $repo

# Single-instance guard: lock file holds the watcher PID. If that PID is
# still a live powershell running this script, exit; otherwise take the lock.
$lock = Join-Path $repo "git_autocommit.lock"
if (Test-Path $lock) {
    $lockedPid = (Get-Content $lock -ErrorAction SilentlyContinue).Trim()
    if ($lockedPid -and $lockedPid -ne [string]$PID) {
        $alive = Get-Process -Id $lockedPid -ErrorAction SilentlyContinue
        if ($alive) {
            Add-Content $log ("{0} WATCHER SKIPPED (already running PID {1})" -f (Get-Date).ToString("yyyy-MM-dd HH:mm:ss"), $lockedPid)
            exit 0
        }
    }
    Remove-Item $lock -Force -ErrorAction SilentlyContinue
}
Set-Content $lock ([string]$PID)
try {
    $me = Get-CimInstance Win32_Process -Filter ("ProcessId={0}" -f $PID) -ErrorAction SilentlyContinue
    if ($me -and $me.CommandLine -notlike '*git_autocommit_watch.ps1*') {
        Add-Content $log ("{0} WATCHER REFUSED (not launched from script)" -f (Get-Date).ToString("yyyy-MM-dd HH:mm:ss"))
        exit 0
    }
} catch { }

# Only watch code/config files; never runtime artifacts or data.
$exts = @(".py", ".ps1", ".bat", ".md", ".txt", ".json", ".gitignore", "requirements.txt")
$ignore = @(".log", ".err", ".pid", ".progress", ".bak", ".csv", ".xlsx", ".zip")

function Is-Tracked {
    param($Path)
    $name = Split-Path $Path -Leaf
    if (-not $name) { return $false }
    $ext = [System.IO.Path]::GetExtension($name).ToLower()
    foreach ($e in $ignore) { if ($name.EndsWith($e, [System.StringComparison]::OrdinalIgnoreCase)) { return $false } }
    foreach ($e in $exts) { if ($name -eq "requirements.txt") { return $true }; if ($ext -eq $e) { return $true } }
    return $false
}

function Invoke-AutoCommit {
    $staged = git status --porcelain 2>$null
    if (-not $staged) { return }
    $staged = $staged | Where-Object {
        $f = ($_ -replace '^.. ', '').Trim()
        Is-Tracked $f
    }
    if (-not $staged) { return }
    Add-Content $log ("{0} AUTO-COMMIT: {1} file(s)" -f (Get-Date).ToString("yyyy-MM-dd HH:mm:ss"), $staged.Count)
    git add -A 2>&1 | Out-Null
    $msg = "auto: sync code changes ({0})" -f (Get-Date).ToString("yyyyMMdd_HHmmss")
    git commit -m $msg -q 2>&1 | Out-Null
    if ($LASTEXITCODE -eq 0) {
        $push = git push origin main 2>&1 | Out-String
        Add-Content $log ("{0} AUTO-COMMIT DONE: {1} -> {2}" -f (Get-Date).ToString("yyyy-MM-dd HH:mm:ss"), $msg, (git log --oneline -1))
        Add-Content $log $push
    }
}

Add-Content $log ("{0} WATCHER STARTED (poll mode) on {1}" -f (Get-Date).ToString("yyyy-MM-dd HH:mm:ss"), $repo)

$lastState = ""
while ($true) {
    Start-Sleep -Seconds 10
    $state = git status --porcelain 2>$null
    if (-not $state) {
        $lastState = ""
        continue
    }
    $code = $state | Where-Object {
        $f = ($_ -replace '^.. ', '').Trim()
        Is-Tracked $f
    }
    if (-not $code) {
        $lastState = ""
        continue
    }
    if ($code -join "`n" -eq $lastState) { continue }
    $lastState = $code -join "`n"
    Start-Sleep -Seconds 8
    Invoke-AutoCommit
}
