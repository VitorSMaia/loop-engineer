# Cria .cursor/ no microserviço e aponta para ../.claude/
# Uso: .\init-project.ps1 -ProjectPath ".\ms-auth" [-ServiceName "ms-auth"]

param(
    [Parameter(Mandatory = $true)]
    [string]$ProjectPath,
    [string]$ServiceName = ""
)

$ErrorActionPreference = "Stop"
$BootstrapDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$LoopEngineerRoot = Resolve-Path (Join-Path $BootstrapDir "..")
$TemplateDir = Join-Path $LoopEngineerRoot "templates"

$ProjectDir = (Resolve-Path $ProjectPath).Path
if (-not $ServiceName) {
    $ServiceName = Split-Path -Leaf $ProjectDir
}
$WorkspaceRoot = Split-Path -Parent $ProjectDir
$ClaudeRoot = Join-Path $WorkspaceRoot ".claude"
$CursorDir = Join-Path $ProjectDir ".cursor"
$TasksDir = Join-Path $CursorDir "tasks"
$Date = Get-Date -Format "yyyy-MM-dd"

if (-not (Test-Path $ClaudeRoot)) {
    Write-Host ".claude/ nao encontrado. Executando init-claude-root.ps1..."
    & (Join-Path $BootstrapDir "init-claude-root.ps1") -WorkspaceRoot $WorkspaceRoot
}

New-Item -ItemType Directory -Force -Path $TasksDir | Out-Null

function Copy-Template {
    param([string]$Src, [string]$Dest)
    $content = Get-Content $Src -Raw -Encoding UTF8
    $content = $content -replace '\{\{SERVICE_NAME\}\}', $ServiceName
    $content = $content -replace '\{\{DATE\}\}', $Date
    $content = $content -replace '\{\{STACK\}\}', 'a definir'
    $content = $content -replace '\{\{RESPONSIBILITY\}\}', 'a definir'
    $content = $content -replace '\{\{DESCRIPTION\}\}', 'a definir'
    $content = $content -replace '\{\{DIRECTORY_TREE\}\}', '.'
    [System.IO.File]::WriteAllText($Dest, $content)
}

$maps = @(
    @("project-index.md", "index.md"),
    @("project-identity.md", "project.md"),
    @("project-architecture.md", "architecture.md"),
    @("project-integrations.md", "integrations.md"),
    @("project-environment.md", "environment.md"),
    @("project-development.md", "development.md"),
    @("project-conventions.md", "conventions.md"),
    @("project-loop-engineer-config.json", "loop-engineer.json")
)

foreach ($m in $maps) {
    Copy-Template (Join-Path $TemplateDir $m[0]) (Join-Path $CursorDir $m[1])
}
Copy-Template (Join-Path $TemplateDir "project-AGENTS.md") (Join-Path $ProjectDir "AGENTS.md")

New-Item -ItemType File -Force -Path (Join-Path $TasksDir ".gitkeep") | Out-Null

function Link-Or-Copy {
    param([string]$Link, [string]$Target)
    if (Test-Path $Link) { return }
    try {
        New-Item -ItemType SymbolicLink -Path $Link -Target $Target | Out-Null
    } catch {
        try {
            New-Item -ItemType Junction -Path $Link -Target $Target -ErrorAction Stop | Out-Null
        } catch {
            Copy-Item -Path $Target -Destination $Link -Recurse -Force
        }
    }
}

$ClaudeSkills = Join-Path $ClaudeRoot "skills"
$ClaudeRules = Join-Path $ClaudeRoot "rules"
Link-Or-Copy (Join-Path $CursorDir "skills") $ClaudeSkills
Link-Or-Copy (Join-Path $CursorDir "rules") $ClaudeRules

Write-Host ".cursor/ criado em $CursorDir"
Write-Host "  ../.claude/ -> $ClaudeRoot"
Write-Host "  projectRef: ../$ServiceName"
Write-Host "Proximo passo: invocar skill project-knowledge"
