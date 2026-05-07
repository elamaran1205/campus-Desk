# ============================================================
# dev.ps1 -- SINGLE entry point for a full dev session
#
# Run this every day. It handles everything:
#   - Asks what feature to build
#   - Picks the model
#   - Sets Ollama env vars
#   - Refreshes CLAUDE.md
#   - Launches Claude Code (interactive)
#   - After you /exit Claude, auto-saves DEVLOG + updates CLAUDE.md + offers commit
#
# Usage:
#   dev-scripts\dev.ps1
#   dev-scripts\dev.ps1 -Feature "Add bulk leave import"   (skip the prompt)
# ============================================================

param(
    [string]$Feature  = "",
    [string]$Model    = "",
    [switch]$NoLaunch
)

. "$PSScriptRoot\_lib.ps1"
Import-AgentEnv
Show-Banner "Dev Session"

# ============================================================
# 1. FEATURE / TASK
# ============================================================
$existingTask = ""
if (Test-Path $Global:TaskMd) {
    $line = Get-Content $Global:TaskMd | Where-Object { $_ -match "^# Task:" } | Select-Object -First 1
    $existingTask = ($line -replace "^# Task:\s*", "").Trim()
}

if ($Feature) {
    $existingTask = $Feature
} elseif ($existingTask) {
    Write-Host "Active task  : $existingTask" -ForegroundColor Yellow
    $ans = Read-Host "Continue with this? [Y/n/new description]"
    if ($ans -eq "n" -or $ans -eq "N") { $existingTask = "" }
    elseif ($ans -and $ans -ne "y" -and $ans -ne "Y") { $existingTask = $ans }
}

if (-not $existingTask) {
    $existingTask = Read-Host "What are you building today?"
    if (-not $existingTask) { $existingTask = "General development" }
}

# Write TASK.md
@"
# Task: $existingTask

Started: $(Get-Date -Format 'yyyy-MM-dd HH:mm')

## Instructions for Claude
- Read CLAUDE.md first (AUTO block has current project map)
- Follow all patterns and rules in CLAUDE.md strictly
- After each completed sub-task, append a timestamped note to MEMORY.md:
    [HH:mm] what was done
- Before finishing, write a final [DONE] summary line to MEMORY.md
"@ | Set-Content $Global:TaskMd -Encoding UTF8

Write-Host "Task set     : $existingTask" -ForegroundColor Green

# ============================================================
# 2. MODEL
# ============================================================
$lastModelFile = Join-Path $ScriptsDir ".last-model.txt"
$defaultModel  = if (Test-Path $lastModelFile) { (Get-Content $lastModelFile -Raw).Trim() }
                 elseif ($env:ANTHROPIC_MODEL)  { $env:ANTHROPIC_MODEL }
                 else                            { "kimi-k2.5:cloud" }

if (-not $Model) {
    # Fetch live model list from Ollama
    $ollamaModels = @()
    try {
        $r = Invoke-RestMethod "$($env:ANTHROPIC_BASE_URL -replace '/v1$','')/api/tags" -TimeoutSec 4 -ErrorAction Stop
        $ollamaModels = @($r.models | ForEach-Object { $_.name } | Sort-Object)
    } catch {}
    if ($ollamaModels.Count -eq 0) {
        # fallback list if Ollama unreachable
        $ollamaModels = @("kimi-k2.5:cloud","kimi-k2-thinking:cloud","qwen3.5:cloud","qwen3-coder:30b","glm-4.7-flash:cloud")
    }

    Write-Host ""
    Write-Host "Available models (from Ollama):" -ForegroundColor Cyan
    for ($i = 0; $i -lt $ollamaModels.Count; $i++) {
        $tag = if ($ollamaModels[$i] -eq $defaultModel) { "  <-- last used" } else { "" }
        Write-Host ("  " + ($i+1) + ") " + $ollamaModels[$i] + $tag)
    }
    Write-Host ""
    $pick = (Read-Host "Pick number, type model name, or Enter for [$defaultModel]").Trim()

    if (-not $pick) {
        $Model = $defaultModel
    } elseif ($pick -match "^\d+$") {
        $idx = [int]$pick - 1
        $Model = if ($idx -ge 0 -and $idx -lt $ollamaModels.Count) { $ollamaModels[$idx] } else { $defaultModel }
    } else {
        $Model = $pick   # user typed exact model name e.g. kimi-k2.6:cloud
    }
}
Set-Content $lastModelFile $Model -Encoding ASCII
Write-Host "Model        : $Model" -ForegroundColor Green

# ============================================================
# 3. ENV VARS  (set in current process so claude inherits them)
# ============================================================
$baseUrl   = if ($env:ANTHROPIC_BASE_URL)   { $env:ANTHROPIC_BASE_URL   } else { "http://localhost:11434" }
$authToken = if ($env:ANTHROPIC_AUTH_TOKEN) { $env:ANTHROPIC_AUTH_TOKEN } else { "ollama" }
[System.Environment]::SetEnvironmentVariable("ANTHROPIC_BASE_URL",  $baseUrl,   "Process")
[System.Environment]::SetEnvironmentVariable("ANTHROPIC_AUTH_TOKEN", $authToken, "Process")
[System.Environment]::SetEnvironmentVariable("ANTHROPIC_API_KEY",    "",          "Process")
Write-Host "Ollama       : $baseUrl ($authToken)" -ForegroundColor DarkGray

# ============================================================
# 4. REFRESH CLAUDE.md  (quick scan to update AUTO block)
# ============================================================
Write-Host ""
& "$ScriptsDir\update-claude-md.ps1" -Mode "quick" | Out-Null
Write-Host "  [CLAUDE.md] AUTO block refreshed." -ForegroundColor DarkGray

# ============================================================
# 5. BUILD SESSION.md
# ============================================================
$changed = Get-GitChangedFiles
$changedBlock = if ($changed.Count) {
    ($changed | ForEach-Object { "- $_" }) -join "`n"
} else { "_(working tree clean)_" }

$lastLog = "_(no prior sessions)_"
if (Test-Path $Global:DevLog) {
    $raw = Get-Content $Global:DevLog -Raw
    $entries = @($raw -split "(?m)(?=^---)" | Where-Object { $_.Trim() })
    if ($entries.Count) { $lastLog = ($entries | Select-Object -Last 1).Trim() }
}

$memoryHint = ""
if (Test-Path $Global:MemoryMd) {
    $mLines = Get-Content $Global:MemoryMd
    $memoryHint = "`n## Notes from previous turn (MEMORY.md)`n" + (($mLines | Select-Object -Last 30) -join "`n")
}

@"
# SESSION CONTEXT  ($(Get-Date -Format 'yyyy-MM-dd HH:mm'))

## Active Task
$existingTask

## Uncommitted Changes
$changedBlock

## Most Recent DEVLOG Entry
$lastLog
$memoryHint
"@ | Set-Content $Global:SessionMd -Encoding UTF8

# ============================================================
# 6. BOOTSTRAP PROMPT
# ============================================================
$bootstrap = @"
You are working on the project at: $Global:ProjectRoot

== START OF SESSION ==
Task for this session: $existingTask

Read in this order before doing anything:
  1. CLAUDE.md  -- project knowledge base (the AUTO:START block is always current)
  2. SESSION.md -- today's task + git status + last session log
  3. TASK.md    -- implementation details

While working:
  - Append a note to MEMORY.md after each sub-task: [HH:mm] what was done
  - Before finishing, write: [DONE] brief summary of everything completed

Start by reading CLAUDE.md, then implement the task.
"@
Set-Content (Join-Path $ScriptsDir ".bootstrap.txt") $bootstrap -Encoding UTF8

if ($NoLaunch) {
    Write-Host ""
    Write-Host "(-NoLaunch) Bootstrap written but claude not started." -ForegroundColor Yellow
    return
}

# Copy bootstrap to clipboard so the user can paste it as the first message
try { Set-Clipboard -Value $bootstrap } catch {}

Write-Host ""
Write-Host "--------------------------------------------" -ForegroundColor Green
Write-Host "  Claude Code is starting (model: $Model)" -ForegroundColor Green
Write-Host "--------------------------------------------" -ForegroundColor Green
Write-Host ""
Write-Host "  Your FIRST message is already in the clipboard." -ForegroundColor Yellow
Write-Host "  >>> Press Ctrl+V then Enter to send the context prompt. <<<" -ForegroundColor Yellow
Write-Host ""
Write-Host "  Then give follow-up messages as normal." -ForegroundColor DarkGray
Write-Host "  Type /exit when done." -ForegroundColor DarkGray
Write-Host "--------------------------------------------" -ForegroundColor DarkGray
Write-Host ""

$sessionStart = Get-Date

# ============================================================
# 7. INTERACTIVE SESSION  (script waits here until you /exit)
# ============================================================
Push-Location $Global:ProjectRoot
& claude --model $Model
Pop-Location

# ============================================================
# 8. POST-SESSION  (runs automatically after /exit)
# ============================================================
$duration = [int]((Get-Date) - $sessionStart).TotalMinutes

Write-Host ""
Write-Host "============================================" -ForegroundColor Cyan
Write-Host "  Session ended  ($duration min)            " -ForegroundColor Cyan
Write-Host "============================================" -ForegroundColor Cyan
Write-Host ""

# Auto-extract summary from MEMORY.md
$memorySummary = ""
if (Test-Path $Global:MemoryMd) {
    $mLines = Get-Content $Global:MemoryMd
    $doneLine = $mLines | Where-Object { $_ -match "\[DONE\]" } | Select-Object -Last 1
    if ($doneLine) {
        $memorySummary = ($doneLine -replace ".*\[DONE\]\s*", "").Trim()
    }
    if (-not $memorySummary) {
        $last5 = ($mLines | Where-Object { $_.Trim() } | Select-Object -Last 5) -join "; "
        $memorySummary = $last5
    }
}

if ($memorySummary) {
    Write-Host "Auto-detected: $memorySummary" -ForegroundColor DarkGray
}

$summary = (Read-Host "Summary of what was completed (Enter to accept above)").Trim()
if (-not $summary) { $summary = if ($memorySummary) { $memorySummary } else { $existingTask } }

$newFeature = (Read-Host "Feature to save permanently in CLAUDE.md? (Enter to skip)").Trim()
$newRule    = (Read-Host "Business rule to save permanently? (Enter to skip)").Trim()

# Write DEVLOG entry
$changed2 = Get-GitChangedFiles
$changedBlock2 = if ($changed2.Count) {
    ($changed2 | ForEach-Object { "- $_" }) -join "`n"
} else { "_(no uncommitted changes)_" }

$memBody = if (Test-Path $Global:MemoryMd) {
    "`n**Session notes (MEMORY.md):**`n" + (Get-Content $Global:MemoryMd -Raw)
} else { "" }

$logEntry = @"

---
## $(Get-Date -Format 'yyyy-MM-dd HH:mm')  ($duration min)

**Task:** $existingTask
**Done:** $summary

**Files changed:**
$changedBlock2
$memBody
"@
Add-Content $Global:DevLog $logEntry -Encoding UTF8
Write-Host "  [DEVLOG.md] Entry saved." -ForegroundColor Green

# Update CLAUDE.md learned items
& "$ScriptsDir\update-claude-md.ps1" -Mode "quick" `
    -NewFeature $newFeature -NewRule $newRule | Out-Null
Write-Host "  [CLAUDE.md] Updated." -ForegroundColor Green

# Archive MEMORY.md -- it was saved to DEVLOG, clear for next session
if (Test-Path $Global:MemoryMd) {
    Remove-Item $Global:MemoryMd -Force
    Write-Host "  [MEMORY.md] Archived and cleared for next session." -ForegroundColor DarkGray
}

# Clear TASK.md
if (Test-Path $Global:TaskMd) { Remove-Item $Global:TaskMd -Force }

# Offer commit
Write-Host ""
$doCommit = (Read-Host "Commit all changes? [Y/n]").Trim()
if ($doCommit -ne "n" -and $doCommit -ne "N") {
    & "$ScriptsDir\commit.ps1" -Message "feat: $summary"
}

Write-Host ""
Write-Host "All done. Run dev-scripts\dev.ps1 again next session." -ForegroundColor Cyan
