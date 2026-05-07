# ============================================================
# _lib.ps1 -- Shared helpers for all dev-scripts
# Dot-source from any script:  . "$PSScriptRoot\_lib.ps1"
# Portable across projects -- no hardcoded paths.
# ============================================================

# Project root = parent of dev-scripts folder
$Global:ProjectRoot = (Resolve-Path "$PSScriptRoot\..").Path
$Global:ScriptsDir  = $PSScriptRoot
$Global:EnvFile     = Join-Path $ScriptsDir ".env.agent"
$Global:ClaudeMd    = Join-Path $ProjectRoot "CLAUDE.md"
$Global:DevLog      = Join-Path $ProjectRoot "DEVLOG.md"
$Global:TaskMd      = Join-Path $ProjectRoot "TASK.md"
$Global:SessionMd   = Join-Path $ProjectRoot "SESSION.md"
$Global:MemoryMd    = Join-Path $ProjectRoot "MEMORY.md"

$Global:AutoStart = "<!-- AUTO:START - managed by dev-scripts, do not edit -->"
$Global:AutoEnd   = "<!-- AUTO:END -->"

function Import-AgentEnv {
    if (-not (Test-Path $Global:EnvFile)) { return }
    Get-Content $Global:EnvFile | ForEach-Object {
        $line = $_.Trim()
        if ($line -eq "" -or $line.StartsWith("#")) { return }
        if ($line -match "^([^=]+)=(.*)$") {
            $name  = $matches[1].Trim()
            $value = $matches[2].Trim().Trim('"').Trim("'")
            [System.Environment]::SetEnvironmentVariable($name, $value, "Process")
        }
    }
}

function Get-ScanPaths {
    $paths = @()
    foreach ($candidate in @("src", "backend\src", "frontend\src", "apps", "packages")) {
        $full = Join-Path $Global:ProjectRoot $candidate
        if (Test-Path $full) { $paths += $full }
    }
    return $paths
}

function Get-TechStack {
    $stack = [ordered]@{
        Framework = "Unknown"
        Language  = "Unknown"
        ORM       = "None"
        Frontend  = "None"
    }
    $candidates = @(
        (Join-Path $Global:ProjectRoot "package.json"),
        (Join-Path $Global:ProjectRoot "backend\package.json"),
        (Join-Path $Global:ProjectRoot "frontend\package.json")
    )
    foreach ($pkgPath in $candidates) {
        if (-not (Test-Path $pkgPath)) { continue }
        try {
            $pkg = Get-Content $pkgPath -Raw | ConvertFrom-Json
            $deps = @{}
            if ($pkg.dependencies)    { $pkg.dependencies.PSObject.Properties    | ForEach-Object { $deps[$_.Name] = $_.Value } }
            if ($pkg.devDependencies) { $pkg.devDependencies.PSObject.Properties | ForEach-Object { $deps[$_.Name] = $_.Value } }

            if ($deps.'@nestjs/core')    { $stack.Framework = "NestJS $($deps.'@nestjs/core')" }
            if ($deps.next)              { $stack.Frontend  = "Next.js $($deps.next)" }
            if ($deps.react -and $stack.Frontend -eq "None") { $stack.Frontend = "React $($deps.react)" }
            if ($deps.typescript)        { $stack.Language  = "TypeScript $($deps.typescript)" }
            if ($deps.typeorm)           { $stack.ORM = "TypeORM" }
            if ($deps.prisma)            { $stack.ORM = "Prisma" }
            if ($deps.'@nestjs/typeorm') { $stack.ORM = "TypeORM (NestJS)" }
            if ($deps.pg -and $stack.ORM -eq "None") { $stack.ORM = "Raw pg (PostgreSQL)" }
        } catch {}
    }
    return $stack
}

function Get-ProjectFiles {
    $result = [ordered]@{
        Modules     = @()
        Services    = @()
        Controllers = @()
        Repositories= @()
        Entities    = @()
        DTOs        = @()
        Migrations  = @()
        TotalTs     = 0
        TotalTsx    = 0
    }
    foreach ($scanRoot in (Get-ScanPaths)) {
        $files = Get-ChildItem $scanRoot -Recurse -File -ErrorAction SilentlyContinue
        foreach ($f in $files) {
            $rel = $f.FullName.Replace($Global:ProjectRoot, "").Replace("\","/").TrimStart("/")
            switch -regex ($f.Name) {
                "\.service\.ts$"     { $result.Services    += $rel }
                "\.controller\.ts$"  { $result.Controllers += $rel }
                "\.repository\.ts$"  { $result.Repositories+= $rel }
                "\.entity\.ts$"      { $result.Entities    += $rel }
                "\.dto\.ts$"         { $result.DTOs        += $rel }
            }
            if ($f.Extension -eq ".ts")  { $result.TotalTs++ }
            if ($f.Extension -eq ".tsx") { $result.TotalTsx++ }
        }
        $modulesDir = Join-Path $scanRoot "modules"
        if (Test-Path $modulesDir) {
            $result.Modules += (Get-ChildItem $modulesDir -Directory).Name
        }
    }
    foreach ($mp in @("migrations", "database\migrations", "backend\src\database\migrations", "prisma\migrations")) {
        $full = Join-Path $Global:ProjectRoot $mp
        if (Test-Path $full) {
            $result.Migrations += (Get-ChildItem $full -File -ErrorAction SilentlyContinue |
                Sort-Object LastWriteTime -Descending | Select-Object -First 10 |
                ForEach-Object { $_.Name })
        }
    }
    $result.Modules = $result.Modules | Sort-Object -Unique
    return $result
}

function Get-GitChangedFiles {
    Push-Location $Global:ProjectRoot
    try {
        $out = git status --porcelain 2>$null
        if (-not $out) { return @() }
        return ($out | ForEach-Object { ($_ -replace "^...", "").Trim() })
    } finally { Pop-Location }
}

function Get-GitBranch {
    Push-Location $Global:ProjectRoot
    try { return (git rev-parse --abbrev-ref HEAD 2>$null) }
    finally { Pop-Location }
}

function Update-AutoSection {
    param([Parameter(Mandatory)] [string]$NewAutoBody)
    $existing = if (Test-Path $Global:ClaudeMd) { Get-Content $Global:ClaudeMd -Raw } else { "" }
    if ($null -eq $existing) { $existing = "" }

    $block = "$($Global:AutoStart)`n$NewAutoBody`n$($Global:AutoEnd)"

    if ($existing.Contains($Global:AutoStart) -and $existing.Contains($Global:AutoEnd)) {
        $startIdx = $existing.IndexOf($Global:AutoStart)
        $endIdx   = $existing.IndexOf($Global:AutoEnd) + $Global:AutoEnd.Length
        $before   = $existing.Substring(0, $startIdx)
        $after    = $existing.Substring($endIdx)
        $merged   = $before + $block + $after
    } elseif ($existing.Trim() -eq "") {
        $merged = $block
    } else {
        $merged = $block + "`n`n" + $existing
    }

    Set-Content -Path $Global:ClaudeMd -Value $merged -Encoding UTF8
}

function Show-Banner {
    param([string]$Title)
    Write-Host ""
    Write-Host "============================================" -ForegroundColor Cyan
    Write-Host ("   " + $Title.PadRight(40)) -ForegroundColor Cyan
    Write-Host "============================================" -ForegroundColor Cyan
    Write-Host ""
}
