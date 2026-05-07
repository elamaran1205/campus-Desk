# ============================================================
# update-claude-md.ps1
# Refreshes the AUTO-managed section of CLAUDE.md.
# Manual content outside the AUTO markers is preserved forever.
# ============================================================

param(
    [string]$Mode         = "quick",
    [string]$NewFeature   = "",
    [string]$NewRule      = "",
    [string]$NewEntity    = "",
    [string]$ChangedFiles = ""
)

. "$PSScriptRoot\_lib.ps1"
Import-AgentEnv

$timestamp = Get-Date -Format "yyyy-MM-dd HH:mm"
$today     = Get-Date -Format "yyyy-MM-dd"

Write-Host "  [CLAUDE.md] Updating AUTO section ($Mode)..." -ForegroundColor DarkGray

$LearningJson = Join-Path $ScriptsDir ".learning.json"
$learning = if (Test-Path $LearningJson) {
    Get-Content $LearningJson -Raw | ConvertFrom-Json
} else {
    [PSCustomObject]@{ Features = @(); Rules = @() }
}
if ($learning.Features -isnot [array]) { $learning.Features = @($learning.Features) | Where-Object { $_ } }
if ($learning.Rules    -isnot [array]) { $learning.Rules    = @($learning.Rules)    | Where-Object { $_ } }

if ($NewFeature) { $learning.Features += [PSCustomObject]@{ date = $today; text = $NewFeature } }
if ($NewRule)    { $learning.Rules    += [PSCustomObject]@{ date = $today; text = $NewRule    } }
$learning | ConvertTo-Json -Depth 5 | Set-Content $LearningJson -Encoding UTF8

$stack   = Get-TechStack
$proj    = Get-ProjectFiles
$branch  = Get-GitBranch
$changed = Get-GitChangedFiles

$features = ($learning.Features | ForEach-Object { "- [$($_.date)] $($_.text)" }) -join "`n"
if (-not $features) { $features = "_(none yet)_" }

$rules = ($learning.Rules | ForEach-Object { "- [$($_.date)] $($_.text)" }) -join "`n"
if (-not $rules) { $rules = "_(none yet)_" }

$modList     = if ($proj.Modules.Count)      { ($proj.Modules     | ForEach-Object { "- $_" }) -join "`n" } else { "_(none detected)_" }
$svcList     = if ($proj.Services.Count)     { ($proj.Services    | Select-Object -First 40 | ForEach-Object { "- $_" }) -join "`n" } else { "_none_" }
$ctrlList    = if ($proj.Controllers.Count)  { ($proj.Controllers | Select-Object -First 40 | ForEach-Object { "- $_" }) -join "`n" } else { "_none_" }
$repoList    = if ($proj.Repositories.Count) { ($proj.Repositories| Select-Object -First 40 | ForEach-Object { "- $_" }) -join "`n" } else { "_none_" }
$entList     = if ($proj.Entities.Count)     { ($proj.Entities    | Select-Object -First 40 | ForEach-Object { "- $_" }) -join "`n" } else { "_none (project uses raw SQL repositories)_" }
$migList     = if ($proj.Migrations.Count)   { ($proj.Migrations  | Select-Object -First 10 | ForEach-Object { "- $_" }) -join "`n" } else { "_none_" }
$changedList = if ($changed.Count)           { ($changed | Select-Object -First 30 | ForEach-Object { "- $_" }) -join "`n" } else { "_(working tree clean)_" }

$autoBody = @"
> Last refreshed: $timestamp | Mode: $Mode | Branch: $branch
> Total files: $($proj.TotalTs) .ts + $($proj.TotalTsx) .tsx | Modules: $($proj.Modules.Count) | Services: $($proj.Services.Count) | Repositories: $($proj.Repositories.Count)

## Tech Stack (auto-detected)
- Framework: $($stack.Framework)
- Language : $($stack.Language)
- ORM/DB   : $($stack.ORM)
- Frontend : $($stack.Frontend)

## Modules
$modList

## Services (extend, do not duplicate)
$svcList

## Controllers
$ctrlList

## Repositories (raw-SQL data layer)
$repoList

## Entities
$entList

## Recent migrations
$migList

## Working-tree changes (uncommitted)
$changedList

## Implemented Features (auto-append after each task)
$features

## Business Rules Discovered (auto-append while reading code)
$rules
"@

Update-AutoSection -NewAutoBody $autoBody

Write-Host "  [CLAUDE.md] AUTO section refreshed; manual content preserved." -ForegroundColor Green
