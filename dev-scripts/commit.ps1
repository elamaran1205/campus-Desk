# ============================================================
# commit.ps1 -- Stage + commit using TASK.md feature name
# Usage:  .\commit.ps1 [-Message "custom message"]
# ============================================================

param([string]$Message = "")

. "$PSScriptRoot\_lib.ps1"
Push-Location $Global:ProjectRoot
try {
    if (-not $Message) {
        if (Test-Path $Global:TaskMd) {
            $taskLine = (Get-Content $Global:TaskMd | Where-Object { $_ -match "^# Task:" } | Select-Object -First 1)
            if ($taskLine) {
                $feature = ($taskLine -replace "^# Task:\s*", "").Trim()
                $Message = "feat: $feature"
            }
        }
        if (-not $Message) { $Message = "chore: progress checkpoint $(Get-Date -Format 'yyyy-MM-dd HH:mm')" }
    }

    git add -A
    git commit -m $Message
    Write-Host ""
    Write-Host "Commit created: $Message" -ForegroundColor Green
    Write-Host "Run 'git push' when ready." -ForegroundColor Yellow
} finally { Pop-Location }
