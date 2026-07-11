# Cria .claude/ na pasta-raiz (irmaos: LoopEngineer + projetos).
# Uso: .\init-claude-root.ps1
#      .\init-claude-root.ps1 -WorkspaceRoot "C:\caminho\pasta-raiz"

param(
    [string]$WorkspaceRoot = ""
)

$ErrorActionPreference = "Stop"
$BootstrapDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$LoopEngineerRoot = Resolve-Path (Join-Path $BootstrapDir "..")
$TemplateDir = Join-Path $LoopEngineerRoot "templates"

if ($WorkspaceRoot) {
    $WorkspaceRoot = (Resolve-Path $WorkspaceRoot).Path
} else {
    $WorkspaceRoot = Split-Path -Parent $LoopEngineerRoot
}

$ClaudeRoot = Join-Path $WorkspaceRoot ".claude"
$RulesDir = Join-Path $ClaudeRoot "rules"
$SkillsLink = Join-Path $ClaudeRoot "skills"
$SkillsTarget = Join-Path $LoopEngineerRoot "skills"

New-Item -ItemType Directory -Force -Path $RulesDir | Out-Null

Copy-Item (Join-Path $TemplateDir "code-claude-loop-engineer-rule.mdc") `
    (Join-Path $RulesDir "loop-engineer.mdc") -Force
Copy-Item (Join-Path $TemplateDir "code-claude-loop-engineer-config.json") `
    (Join-Path $ClaudeRoot "loop-engineer.json") -Force

if (-not (Test-Path $SkillsLink)) {
    try {
        New-Item -ItemType SymbolicLink -Path $SkillsLink -Target $SkillsTarget | Out-Null
    } catch {
        New-Item -ItemType Junction -Path $SkillsLink -Target $SkillsTarget -ErrorAction SilentlyContinue | Out-Null
        if (-not (Test-Path $SkillsLink)) {
            Copy-Item -Path $SkillsTarget -Destination $SkillsLink -Recurse -Force
            Write-Host "Aviso: symlink indisponivel — skills copiadas para $SkillsLink"
        }
    }
}

Write-Host ".claude/ criado em $ClaudeRoot"
Write-Host "  skills -> $SkillsTarget"
Write-Host "  Pasta-raiz: $WorkspaceRoot"
Write-Host "Proximo passo: init-project.ps1 em cada microservico"
