# ============================================================
# setup.ps1 -- One-time project bootstrap. Idempotent.
# Run once after copying dev-scripts/ into a new project.
# ============================================================

. "$PSScriptRoot\_lib.ps1"
Show-Banner "Project Setup"

# 1) Ensure .env.agent exists
if (-not (Test-Path $Global:EnvFile)) {
@"
# Ollama / Claude Code config
ANTHROPIC_BASE_URL=http://localhost:11434
ANTHROPIC_AUTH_TOKEN=ollama
ANTHROPIC_API_KEY=
ANTHROPIC_MODEL=kimi-k2.5:cloud
"@ | Set-Content $Global:EnvFile -Encoding UTF8
    Write-Host "  Created .env.agent (edit to change defaults)." -ForegroundColor Green
} else {
    Write-Host "  .env.agent already present." -ForegroundColor DarkGray
}

# 2) Ensure CLAUDE.md exists with sentinel block
if (-not (Test-Path $Global:ClaudeMd)) {
@"
# Project Knowledge Base

This file is the persistent context for Claude Code.
Manual notes go above the AUTO markers; they will never be touched.

$($Global:AutoStart)
_(empty -- run dev-scripts\update-claude-md.ps1 to populate)_
$($Global:AutoEnd)
"@ | Set-Content $Global:ClaudeMd -Encoding UTF8
    Write-Host "  Created CLAUDE.md with sentinel markers." -ForegroundColor Green
} elseif (-not ((Get-Content $Global:ClaudeMd -Raw) -match [regex]::Escape($Global:AutoStart))) {
    Add-Content $Global:ClaudeMd "`n$($Global:AutoStart)`n_(empty)_`n$($Global:AutoEnd)" -Encoding UTF8
    Write-Host "  Added sentinel markers to existing CLAUDE.md." -ForegroundColor Yellow
} else {
    Write-Host "  CLAUDE.md already configured." -ForegroundColor DarkGray
}

# 3) Ensure DEVLOG.md exists
if (-not (Test-Path $Global:DevLog)) {
    "# Development Log`n" | Set-Content $Global:DevLog -Encoding UTF8
    Write-Host "  Created DEVLOG.md." -ForegroundColor Green
}

# 4) Initialize learning sidecar
$learningJson = Join-Path $ScriptsDir ".learning.json"
if (-not (Test-Path $learningJson)) {
    '{ "Features": [], "Rules": [] }' | Set-Content $learningJson -Encoding UTF8
}

# 5) Verify Ollama / Claude CLI
Write-Host ""
Write-Host "Checking dependencies..." -ForegroundColor Cyan
try {
    $r = Invoke-WebRequest "http://localhost:11434/api/tags" -UseBasicParsing -TimeoutSec 3
    Write-Host "  [OK] Ollama is running on :11434" -ForegroundColor Green
} catch {
    Write-Host "  [!!] Ollama not reachable on :11434 -- start it before using start-dev.ps1" -ForegroundColor Red
}
$claude = Get-Command claude -ErrorAction SilentlyContinue
if ($claude) {
    Write-Host "  [OK] claude CLI found at $($claude.Source)" -ForegroundColor Green
} else {
    Write-Host "  [!!] 'claude' CLI not found in PATH" -ForegroundColor Red
}

# 6) First scan
& "$ScriptsDir\update-claude-md.ps1" -Mode "deep"

Write-Host ""
Write-Host "Setup complete." -ForegroundColor Cyan
Write-Host "Next: dev-scripts\new-task.ps1 -Feature 'Your first task'" -ForegroundColor Yellow
