# ============================================================
# end-day.ps1 -- Close current task: append to DEVLOG, refresh CLAUDE.md, commit
# Usage:  .\end-day.ps1 -Summary "What was completed"
# ============================================================

param(
    [Parameter(Mandatory)] [string]$Summary,
    [string]$NewFeature = "",
    [string]$NewRule    = "",
    [switch]$NoCommit
)

. "$PSScriptRoot\_lib.ps1"
Import-AgentEnv
Show-Banner "End of Session"

$today   = Get-Date -Format "yyyy-MM-dd"
$ts      = Get-Date -Format "yyyy-MM-dd HH:mm"
$changed = Get-GitChangedFiles
$changedBlock = if ($changed.Count) { ($changed | ForEach-Object { "- $_" }) -join "`n" } else { "_(no uncommitted changes)_" }

$task = if (Test-Path $Global:TaskMd) { (Get-Content $Global:TaskMd -Raw) } else { "_(no TASK.md)_" }

$logEntry = @"

---
## $ts -- Session closed

**Summary:** $Summary

**Files changed:**
$changedBlock

**Active task at close:**
$task
"@

Add-Content $Global:DevLog $logEntry -Encoding UTF8
Write-Host "  [DEVLOG.md] Entry appended." -ForegroundColor Green

& "$ScriptsDir\update-claude-md.ps1" -Mode "quick" -NewFeature $NewFeature -NewRule $NewRule

if (-not $NoCommit) {
    & "$ScriptsDir\commit.ps1" -Message "feat: $Summary"
}

# Clear active TASK so the next session starts fresh
if (Test-Path $Global:TaskMd) { Remove-Item $Global:TaskMd -Force }

Write-Host ""
Write-Host "Session closed. Run start-dev.ps1 next time to resume." -ForegroundColor Cyan
