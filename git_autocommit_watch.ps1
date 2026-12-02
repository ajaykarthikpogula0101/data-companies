$ErrorActionPreference = "Continue"
$repo = "C:\Users\nayar\OneDrive\Desktop\Hiring\data-companies"
$log  = Join-Path $repo "git_autocommit.log"
Set-Location $repo

# Only watch code/config files; never runtime artifacts or data.
$exts = @(".py", ".ps1", ".bat", ".md", ".txt", ".json", ".gitignore", "requirements.txt")
$ignore = @(".log", ".err", ".pid", ".progress", ".bak", ".csv", ".xlsx", ".zip")

function Is-Tracked {
    param($Path)
    $name = Split-Path $Path -Leaf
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

$fsw = New-Object System.IO.FileSystemWatcher $repo
$fsw.IncludeSubdirectories = $true
$fsw.EnableRaisingEvents = $true
$fsw.NotifyFilter = [System.IO.NotifyFilters]::LastWrite -bor [System.IO.NotifyFilters]::FileName -bor [System.IO.NotifyFilters]::Size

Add-Content $log ("{0} WATCHER STARTED on {1}" -f (Get-Date).ToString("yyyy-MM-dd HH:mm:ss"), $repo)

$pending = $false
while ($true) {
    $evt = $fsw.WaitForChanged([System.IO.WatcherChangeTypes]::Changed -bor [System.IO.WatcherChangeTypes]::Created -bor [System.IO.WatcherChangeTypes]::Deleted -bor [System.IO.WatcherChangeTypes]::Renamed, 5000)
    if ($evt.Name -and (Is-Tracked $evt.FullPath)) { $pending = $true }
    if ($pending -and -not $evt.TimedOut) { continue }
    if ($pending) {
        Start-Sleep -Seconds 5
        Invoke-AutoCommit
        $pending = $false
    }
}
