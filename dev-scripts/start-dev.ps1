# ============================================================
# start-dev.ps1 -- Launch a Claude Code session with full context
# Pipes a bootstrap prompt to 'claude' so the model starts with
# CLAUDE.md + TASK.md + git status already known.
# ============================================================

param(
    [string]$Model    = "",
    [switch]$NoLaunch
)

. "$PSScriptRoot\_lib.ps1"
Import-AgentEnv
Show-Banner "Start Dev Session"

if (-not $Model) {
    if ($env:ANTHROPIC_MODEL) { $Model = $env:ANTHROPIC_MODEL } else { $Model = "kimi-k2.5:cloud" }
    Write-Host "Choose model (Enter = $Model):" -ForegroundColor Cyan
    Write-Host "  1) kimi-k2.5:cloud"
    Write-Host "  2) kimi-k2-thinking:cloud"
    Write-Host "  3) qwen3.5:cloud"
    Write-Host "  4) qwen3-coder:30b"
    Write-Host "  5) glm-4.7-flash:cloud"
    $pick = Read-Host "Selection"
    switch ($pick) {
        "1" { $Model = "kimi-k2.5:cloud" }
        "2" { $Model = "kimi-k2-thinking:cloud" }
        "3" { $Model = "qwen3.5:cloud" }
        "4" { $Model = "qwen3-coder:30b" }
        "5" { $Model = "glm-4.7-flash:cloud" }
    }
}
Write-Host "Model: $Model" -ForegroundColor Green
Set-Content (Join-Path $ScriptsDir ".last-model.txt") $Model -Encoding ASCII

# Set Ollama environment variables in the current process
$baseUrl = if ($env:ANTHROPIC_BASE_URL) { $env:ANTHROPIC_BASE_URL } else { "http://localhost:11434" }
$authToken = if ($env:ANTHROPIC_AUTH_TOKEN) { $env:ANTHROPIC_AUTH_TOKEN } else { "ollama" }
[System.Environment]::SetEnvironmentVariable("ANTHROPIC_BASE_URL",  $baseUrl,  "Process")
[System.Environment]::SetEnvironmentVariable("ANTHROPIC_AUTH_TOKEN", $authToken, "Process")
[System.Environment]::SetEnvironmentVariable("ANTHROPIC_API_KEY",    "",         "Process")
Write-Host "  ANTHROPIC_BASE_URL  = $baseUrl" -ForegroundColor DarkGray
Write-Host "  ANTHROPIC_AUTH_TOKEN= $authToken" -ForegroundColor DarkGray
Write-Host "  ANTHROPIC_API_KEY   = (empty)" -ForegroundColor DarkGray

# Refresh AUTO context before bootstrapping
& "$ScriptsDir\update-claude-md.ps1" -Mode "quick" | Out-Null

# Build SESSION.md = ephemeral context bundle for this chat
$task    = if (Test-Path $Global:TaskMd) { Get-Content $Global:TaskMd -Raw } else { "_(no active task -- run new-task.ps1 first)_" }
$changed = Get-GitChangedFiles
$changedBlock = if ($changed.Count) { ($changed | ForEach-Object { "- $_" }) -join "`n" } else { "_(working tree clean)_" }
$lastLog = if (Test-Path $Global:DevLog) {
    $entries = (Get-Content $Global:DevLog -Raw) -split "(?=^---$)" -match "\S"
    if ($entries.Count) { ($entries | Select-Object -Last 1) } else { "_(no prior sessions)_" }
} else { "_(no DEVLOG yet)_" }

$session = @"
# SESSION CONTEXT  ($(Get-Date -Format 'yyyy-MM-dd HH:mm'))

## Active Task
$task

## Uncommitted Changes
$changedBlock

## Most Recent DEVLOG Entry
$lastLog
"@
Set-Content $Global:SessionMd $session -Encoding UTF8

# Build the bootstrap prompt
$bootstrap = @"
You are working on the project at: $Global:ProjectRoot

READ FIRST (in this order):
1. CLAUDE.md  -- persistent project knowledge base. The block between '$Global:AutoStart' and '$Global:AutoEnd' is auto-generated and is always current.
2. SESSION.md -- this session's task, uncommitted files, and last DEVLOG entry.
3. TASK.md    -- the specific feature you must implement now.
4. MEMORY.md  -- if present, contains your own scratchpad notes from earlier in this session.

WHILE WORKING:
- Append durable rules/decisions to MEMORY.md so context survives across messages.
- Match existing patterns: NestJS modules, raw-pg repositories, DTO validators, sentinel-managed CLAUDE.md.
- After finishing, summarize what changed -- the user will then run end-day.ps1 to commit.

Begin by reading CLAUDE.md, SESSION.md, TASK.md.
"@

Set-Content (Join-Path $ScriptsDir ".bootstrap.txt") $bootstrap -Encoding UTF8

if ($NoLaunch) {
    Write-Host ""
    Write-Host "Bootstrap prepared. Skipping launch (-NoLaunch)." -ForegroundColor Yellow
    Write-Host "  SESSION.md  -> $Global:SessionMd"
    Write-Host "  bootstrap   -> $(Join-Path $ScriptsDir '.bootstrap.txt')"
    return
}

if (-not (Get-Command claude -ErrorAction SilentlyContinue)) {
    Write-Host "ERROR: 'claude' CLI not found in PATH." -ForegroundColor Red
    return
}

Write-Host ""
Write-Host "Launching Claude Code with bootstrap..." -ForegroundColor Cyan
Push-Location $Global:ProjectRoot
try {
    $bootstrap | claude --model $Model
} finally { Pop-Location }
