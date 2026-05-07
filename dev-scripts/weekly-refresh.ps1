# ============================================================
# weekly-refresh.ps1 -- Deep project rescan + weekly summary
#
# Run once a week (or schedule it). Does everything start-of-week:
#   - Deep rescan of all modules/services/repos
#   - Shows what was committed this week
#   - Shows DEVLOG entries from this week
#   - Cleans stale TASK.md (older than 7 days)
#   - Updates CLAUDE.md AUTO block with full deep scan
# ============================================================

. "$PSScriptRoot\_lib.ps1"
Import-AgentEnv
Show-Banner "Weekly Refresh"

$root = $Global:ProjectRoot
Push-Location $root

# ============================================================
# 1. What was committed this week?
# ============================================================
Write-Host "Git commits this week:" -ForegroundColor Cyan
$commits = git log --oneline --since="7 days ago" 2>$null
if ($commits) {
    $commits | ForEach-Object { Write-Host "  $_" -ForegroundColor White }
} else {
    Write-Host "  (no commits in last 7 days)" -ForegroundColor DarkGray
}
Write-Host ""

# ============================================================
# 2. DEVLOG entries this week
# ============================================================
if (Test-Path $Global:DevLog) {
    $cutoff = (Get-Date).AddDays(-7).ToString("yyyy-MM-dd")
    $raw    = Get-Content $Global:DevLog -Raw
    $entries = @($raw -split "(?m)(?=^---)" | Where-Object { $_.Trim() })
    $recentEntries = $entries | Where-Object { $_ -match "## 20\d\d-\d\d-\d\d" } | Where-Object {
        if ($_ -match "## (\d{4}-\d\d-\d\d)") { $matches[1] -ge $cutoff } else { $false }
    }
    Write-Host "DEVLOG sessions this week: $($recentEntries.Count)" -ForegroundColor Cyan
    $recentEntries | ForEach-Object {
        $header = ($_ -split "`n" | Select-Object -First 2) -join " "
        Write-Host "  $header" -ForegroundColor DarkGray
    }
    Write-Host ""
}

# ============================================================
# 3. Clean up stale TASK.md
# ============================================================
if (Test-Path $Global:TaskMd) {
    $taskAge = ((Get-Date) - (Get-Item $Global:TaskMd).LastWriteTime).TotalDays
    if ($taskAge -gt 7) {
        Write-Host "TASK.md is $([int]$taskAge) days old." -ForegroundColor Yellow
        $clean = (Read-Host "Archive it to DEVLOG and clear? [y/N]").Trim()
        if ($clean -eq "y" -or $clean -eq "Y") {
            $staleContent = Get-Content $Global:TaskMd -Raw
            $entry = "`n---`n## $(Get-Date -Format 'yyyy-MM-dd HH:mm') -- Stale task archived`n$staleContent`n"
            Add-Content $Global:DevLog $entry -Encoding UTF8
            Remove-Item $Global:TaskMd -Force
            Write-Host "  Stale TASK.md archived to DEVLOG." -ForegroundColor Green
        }
    } else {
        Write-Host "TASK.md is $([int]$taskAge) day(s) old -- still fresh." -ForegroundColor DarkGray
    }
    Write-Host ""
}

# ============================================================
# 4. Clean up orphaned SESSION.md / MEMORY.md
# ============================================================
foreach ($f in @($Global:SessionMd, $Global:MemoryMd)) {
    if (Test-Path $f) {
        $age = ((Get-Date) - (Get-Item $f).LastWriteTime).TotalDays
        if ($age -gt 1) {
            Remove-Item $f -Force
            Write-Host "  Cleared stale $(Split-Path $f -Leaf) ($([int]$age) days old)." -ForegroundColor DarkGray
        }
    }
}

# ============================================================
# 5. Deep CLAUDE.md refresh
# ============================================================
Write-Host "Running deep project scan..." -ForegroundColor Cyan
& "$ScriptsDir\update-claude-md.ps1" -Mode "deep"

# ============================================================
# 6. Summary stats
# ============================================================
Write-Host ""
Write-Host "Project stats:" -ForegroundColor Cyan
$proj = Get-ProjectFiles
Write-Host "  Modules      : $($proj.Modules.Count)"
Write-Host "  Services     : $($proj.Services.Count)"
Write-Host "  Controllers  : $($proj.Controllers.Count)"
Write-Host "  Repositories : $($proj.Repositories.Count)"
Write-Host "  TS files     : $($proj.TotalTs) .ts + $($proj.TotalTsx) .tsx"

$logLines = if (Test-Path $Global:DevLog) { (Get-Content $Global:DevLog).Count } else { 0 }
Write-Host "  DEVLOG lines : $logLines"

# ============================================================
# 7. Schedule reminder
# ============================================================
Write-Host ""
Write-Host "Weekly refresh complete." -ForegroundColor Green
Write-Host "Run 'dev-scripts\dev.ps1' to start your next session." -ForegroundColor Yellow

Pop-Location
