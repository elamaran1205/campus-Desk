# ============================================================
# add-rule.ps1 — Append a rule to CLAUDE.md instantly
# ============================================================

. "$PSScriptRoot\_lib.ps1"

Clear-Host
Show-Banner "Add Rule"

$type = Read-Host "Type: [1] Coding [2] Business [3] Pattern (default 1)"
$prefix = switch ($type) {
    "2" { "[BUSINESS]" }
    "3" { "[PATTERN]" }
    default { "[CODING]" }
}
$rule = Read-Host "Describe the rule"

& "$ScriptsDir\update-claude-md.ps1" -Mode "quick" -NewRule "$prefix $rule"

Write-Host ""
Write-Host "Rule appended permanently to CLAUDE.md AUTO section." -ForegroundColor Green
