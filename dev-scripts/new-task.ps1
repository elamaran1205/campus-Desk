# ============================================================
# new-task.ps1 — Assign a new task (writes TASK.md)
# ============================================================

. "$PSScriptRoot\_lib.ps1"
Import-AgentEnv

Clear-Host
Show-Banner "New Task Assignment"

$featureName = Read-Host "Feature name (e.g. WFH Leave Policy)"
Write-Host ""
Write-Host "What needs to be built? (press Enter twice when done):" -ForegroundColor Yellow
$lines = @(); $blank = 0
while ($blank -lt 1) {
    $l = Read-Host "  "
    if ($l -eq "") { $blank++ } else { $blank = 0; $lines += $l }
}
$desc = $lines -join "`n  "

Write-Host ""
$modules     = Read-Host "Which existing modules are involved? (comma-separated)"
$doNotCreate = Read-Host "What must NOT be created new? (e.g. new module, new guards)"
$priority    = Read-Host "Priority [high / medium / low]"
$behavior    = Read-Host "Behavior  [1] Plan-first  [2] Plan-and-go  (default 1)"
$planInstr   = if ($behavior -eq "2") { "Write the plan then proceed immediately." } else { "Write the plan and STOP. Wait for my approval before any code." }

$today = Get-Date -Format "yyyy-MM-dd HH:mm"

$task = @"
# Current Task — $featureName
> Assigned: $today | Priority: $priority

## What to Build
$desc

## Modules to work in
$modules

## Constraints — Hard Rules
- Do NOT create: $doNotCreate
- Follow ALL rules in CLAUDE.md
- Read existing files before writing anything new
- Check CLAUDE.md "Implemented Features" first

## Agent Instructions
1. Read SESSION.md, then CLAUDE.md
2. Read all files in the modules listed above
3. Write a plan listing every file you will modify or create
4. $planInstr

## After completion the agent must
Run:
``````powershell
dev-scripts\update-claude-md.ps1 -Mode agent ``
  -NewFeature "$featureName — <one-line description>" ``
  -NewRule "<any business rule discovered>"
``````
Then provide a summary: files modified, files created, migrations, endpoints, what to test.

## Definition of Done
- [ ] Feature works end-to-end
- [ ] Existing features unbroken
- [ ] Migration created if DB changed
- [ ] CLAUDE.md AUTO section refreshed
- [ ] Summary delivered
"@

Set-Content $Global:TaskMd $task -Encoding UTF8

Write-Host ""
Write-Host "TASK.md saved for: $featureName" -ForegroundColor Green
Write-Host ""

if ((Read-Host "Start dev session now? [y/n]") -match "^y") {
    & "$ScriptsDir\start-dev.ps1"
}
