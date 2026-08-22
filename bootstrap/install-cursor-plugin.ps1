# Instala ou atualiza o LoopEngineer como plugin local permanente do Cursor.
# Uso: powershell -ExecutionPolicy Bypass -File .\bootstrap\install-cursor-plugin.ps1

$ErrorActionPreference = "Stop"
$BootstrapDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$Source = Resolve-Path (Join-Path $BootstrapDir "..")
$Target = Join-Path $env:USERPROFILE ".cursor\plugins\local\loop-engineer"

if (-not (Test-Path (Join-Path $Source ".cursor-plugin\plugin.json"))) {
    throw "Manifesto ausente: $Source\.cursor-plugin\plugin.json"
}

New-Item -ItemType Directory -Path (Split-Path $Target -Parent) -Force | Out-Null

$excludeDirs = @('.git', 'node_modules', '.claude', '.worktrees', '.tmp', '.superpowers', 'docs')
$robocopyArgs = @(
    $Source, $Target,
    '/MIR',
    '/XD', ($excludeDirs -join ' '),
    '/XF', '.env',
    '/NFL', '/NDL', '/NJH', '/NJS', '/NC', '/NS'
)
& robocopy @robocopyArgs | Out-Null
if ($LASTEXITCODE -ge 8) { throw "robocopy falhou com codigo $LASTEXITCODE" }

Write-Host "Plugin Cursor instalado em $Target"
Write-Host "Proximo passo: Customize -> Plugins -> confirmar loop-engineer; depois Developer: Reload Window"
