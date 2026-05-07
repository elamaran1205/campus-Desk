# ============================================================
# status.ps1 — Quick health/status snapshot of the project
# ============================================================

. "$PSScriptRoot\_lib.ps1"
Import-AgentEnv

Clear-Host
Show-Banner "Project Status"

$stack    = Get-TechStack
$proj     = Get-ProjectFiles
$branch   = Get-GitBranch
$changed  = Get-GitChangedFiles

Write-Host "Project root : $Global:ProjectRoot" -ForegroundColor Gray
Write-Host "Branch       : $branch" -ForegroundColor Gray
Write-Host ""

Write-Host "Stack" -ForegroundColor Cyan
Write-Host "  Framework : $($stack.Framework)"
Write-Host "  Language  : $($stack.Language)"
Write-Host "  ORM/DB    : $($stack.ORM)"
Write-Host "  Frontend  : $($stack.Frontend)"
Write-Host ""

Write-Host "Code metrics" -ForegroundColor Cyan
Write-Host "  Modules      : $($proj.Modules.Count)"
Write-Host "  Services     : $($proj.Services.Count)"
Write-Host "  Controllers  : $($proj.Controllers.Count)"
Write-Host "  Repositories : $($proj.Repositories.Count)"
Write-Host "  Entities     : $($proj.Entities.Count)"
Write-Host "  TypeScript   : $($proj.TotalTs) .ts + $($proj.TotalTsx) .tsx"
Write-Host ""

Write-Host "Knowledge files" -ForegroundColor Cyan
foreach ($f in @($Global:ClaudeMd, $Global:TaskMd, $Global:DevLog, $Global:SessionMd, $Global:MemoryMd)) {
    $name = Split-Path $f -Leaf
    if (Test-Path $f) {
        $size = (Get-Item $f).Length
        $modif = (Get-Item $f).LastWriteTime.ToString("yyyy-MM-dd HH:mm")
        Write-Host "  [OK] $name  ($size bytes, modified $modif)" -ForegroundColor Green
    } else {
        Write-Host "  [--] $name  (missing)" -ForegroundColor Yellow
    }
}
Write-Host ""

Write-Host "Uncommitted changes" -ForegroundColor Cyan
if ($changed.Count -eq 0) {
    Write-Host "  (clean)" -ForegroundColor Green
} else {
    $changed | Select-Object -First 25 | ForEach-Object { Write-Host "  $_" }
    if ($changed.Count -gt 25) { Write-Host "  ... and $($changed.Count - 25) more" -ForegroundColor DarkGray }
}
Write-Host ""

# Current task summary
if (Test-Path $Global:TaskMd) {
    Write-Host "Current task (TASK.md head)" -ForegroundColor Cyan
    Get-Content $Global:TaskMd | Select-Object -First 8 | ForEach-Object { Write-Host "  $_" -ForegroundColor DarkGray }
    Write-Host ""
}
