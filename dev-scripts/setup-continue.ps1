# ============================================================
# setup-continue.ps1 — Configure Continue.dev for VS Code
# Run once after installing Continue extension in VS Code
# ============================================================

$ContinueDir    = "$env:USERPROFILE\.continue"
$ContinueConfig = "$ContinueDir\config.json"

Clear-Host
Write-Host ""
Write-Host "============================================" -ForegroundColor Cyan
Write-Host "   Setting Up Continue.dev for HRMS        " -ForegroundColor Cyan
Write-Host "============================================" -ForegroundColor Cyan
Write-Host ""

if (-not (Test-Path $ContinueDir)) {
    New-Item -ItemType Directory -Path $ContinueDir | Out-Null
}

$config = @'
{
  "models": [
    {
      "title": "Kimi K2.5 Cloud (Features)",
      "provider": "ollama",
      "model": "kimi-k2.5:cloud",
      "apiBase": "http://localhost:11434",
      "contextLength": 128000,
      "systemMessage": "You are an expert NestJS/TypeScript developer on the Neusaat HRMS project. Always read CLAUDE.md and existing code before making changes. Never create new NestJS modules if existing ones can be extended. Match existing code patterns exactly. After completing any task update CLAUDE.md with what was implemented."
    },
    {
      "title": "Kimi Thinking (Architecture)",
      "provider": "ollama",
      "model": "kimi-k2-thinking:cloud",
      "apiBase": "http://localhost:11434",
      "contextLength": 128000,
      "systemMessage": "You are a senior software architect for the Neusaat HRMS project. Think deeply before suggesting solutions. Always consider the existing architecture in CLAUDE.md."
    },
    {
      "title": "Qwen3.5 Cloud (UI/Visual)",
      "provider": "ollama",
      "model": "qwen3.5:cloud",
      "apiBase": "http://localhost:11434",
      "contextLength": 128000
    },
    {
      "title": "GLM Flash (Quick Tasks)",
      "provider": "ollama",
      "model": "glm-4.7-flash:cloud",
      "apiBase": "http://localhost:11434",
      "contextLength": 32000
    }
  ],
  "tabAutocompleteModel": {
    "title": "Qwen2.5-Coder 7B (Autocomplete)",
    "provider": "ollama",
    "model": "qwen2.5-coder:7b",
    "apiBase": "http://localhost:11434",
    "contextLength": 4096
  },
  "contextProviders": [
    { "name": "code" },
    { "name": "docs" },
    { "name": "diff" },
    { "name": "terminal" },
    { "name": "problems" },
    { "name": "folder" },
    { "name": "codebase" }
  ],
  "slashCommands": [
    {
      "name": "task",
      "description": "Load TASK.md and start working on current task",
      "prompt": "Read CLAUDE.md fully to understand the project context and existing features. Then read TASK.md to understand what needs to be built. Then read the files in the involved modules. Write your implementation plan before any code. Wait for approval."
    },
    {
      "name": "extend",
      "description": "Extend existing module — never create new",
      "prompt": "Read the existing service and entity files in this module. Then extend them to implement the requested change. Do not create new NestJS modules or duplicate services."
    },
    {
      "name": "review",
      "description": "Review code against CLAUDE.md project patterns",
      "prompt": "Read CLAUDE.md coding rules. Review the selected code and list any violations of project patterns or coding rules. Be specific about which rule is violated and how to fix it."
    },
    {
      "name": "update-knowledge",
      "description": "Update CLAUDE.md after completing a task",
      "prompt": "What feature did we just complete? What business rules did you discover while implementing? Format as: FEATURE: [description] | RULE: [rule found]. I will use this to update CLAUDE.md."
    }
  ]
}
'@

Set-Content $ContinueConfig $config -Encoding UTF8

Write-Host "Continue.dev configured at: $ContinueConfig" -ForegroundColor Green
Write-Host ""
Write-Host "Install Continue in VS Code if not done:" -ForegroundColor Yellow
Write-Host "  Extensions (Ctrl+Shift+X) -> search 'Continue' -> Install"
Write-Host ""
Write-Host "Pull the fast autocomplete model:" -ForegroundColor Yellow
Write-Host "  ollama pull qwen2.5-coder:7b"
Write-Host ""
Write-Host "In VS Code, press Ctrl+L to open Continue chat" -ForegroundColor Cyan
Write-Host "Use @codebase to let it read your full project" -ForegroundColor Cyan
Write-Host ""
