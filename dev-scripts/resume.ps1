# ============================================================
# resume.ps1 — Re-launch claude using the last bootstrap + model
# Use this between message turns when claude exits or you Ctrl-C.
# ============================================================

. "$PSScriptRoot\_lib.ps1"
Import-AgentEnv

$env:ANTHROPIC_BASE_URL   = if ($env:ANTHROPIC_BASE_URL)   { $env:ANTHROPIC_BASE_URL }   else { "http://localhost:11434" }
$env:ANTHROPIC_AUTH_TOKEN = if ($env:ANTHROPIC_AUTH_TOKEN) { $env:ANTHROPIC_AUTH_TOKEN } else { "ollama" }

$bootstrapFile = Join-Path $ScriptsDir ".bootstrap.txt"
$lastModelFile = Join-Path $ScriptsDir ".last-model.txt"

# Refresh AUTO section + SESSION.md
& "$ScriptsDir\update-claude-md.ps1" -Mode "quick" | Out-Null

# Regenerate SESSION.md so it reflects current TASK + git + last devlog
$branch    = Get-GitBranch
$changed   = Get-GitChangedFiles
$lastDevlog = ""
if (Test-Path $Global:DevLog) {
    $logRaw = Get-Content $Global:DevLog -Raw
    $matches = [regex]::Matches($logRaw, "(?ms)^---\s*\n## .+?(?=\n---|\z)")
    if ($matches.Count -gt 0) { $lastDevlog = $matches[$matches.Count - 1].Value.Trim() }
}
$taskBody  = if (Test-Path $Global:TaskMd) { Get-Content $Global:TaskMd -Raw } else { "(no TASK.md)" }
$memoryBody = if (Test-Path $Global:MemoryMd) { Get-Content $Global:MemoryMd -Raw } else { "(no MEMORY.md)" }
$changedBlock = if ($changed.Count) { ($changed | ForEach-Object { "- $_" }) -join "`n" } else { "_(clean)_" }

$session = @"
# SESSION CONTEXT — RESUMED
> Generated: $(Get-Date -Format "yyyy-MM-dd HH:mm") | Branch: $branch

## Resume Instructions
1. Read MEMORY.md (your scratch-pad from the previous turn)
2. Read CLAUDE.md
3. Continue exactly where MEMORY.md last entry ended
4. Append a new note to MEMORY.md before sending each reply

## Current Task
$taskBody

## Working Memory
$memoryBody

## Uncommitted changes
$changedBlock

## Last completed session
$lastDevlog
"@
Set-Content $Global:SessionMd $session -Encoding UTF8

# Pick model (use last, or prompt)
$model = if (Test-Path $lastModelFile) { (Get-Content $lastModelFile -Raw).Trim() } else { "kimi-k2.5:cloud" }
Write-Host "Resuming with model: $model" -ForegroundColor Cyan
$override = Read-Host "Press Enter to keep, or type a different model"
if ($override) { $model = $override }
Set-Content $lastModelFile $model -Encoding UTF8

$bootstrap = if (Test-Path $bootstrapFile) {
    (Get-Content $bootstrapFile -Raw).Trim()
} else {
    "Read SESSION.md, then MEMORY.md, then CLAUDE.md. Resume the in-progress task."
}

Set-Location $Global:ProjectRoot
$bootstrap | claude --model $model
