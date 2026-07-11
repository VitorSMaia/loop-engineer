# LoopEngineer

Framework para tarefas Jira com agentes Cursor.

## Estrutura (tudo na mesma pasta-raiz)

```
pasta-raiz/
├── .claude/           ← skills + regras (compartilhado)
├── LoopEngineer/      ← este framework
├── ms-auth/           ← microserviço
│   └── .cursor/       ← conhecimento só deste MS
└── ms-pagamentos/
```

LoopEngineer e os projetos são **irmãos** — mesma pasta.

## Instalação

### Windows (PowerShell)

```powershell
# Na pasta-raiz (onde ficarão LoopEngineer e os projetos)
git clone <repo> LoopEngineer

# Nao precisa de permissao de execucao em .sh — use .ps1:
powershell -ExecutionPolicy Bypass -File .\LoopEngineer\bootstrap\init-claude-root.ps1
powershell -ExecutionPolicy Bypass -File .\LoopEngineer\bootstrap\init-project.ps1 -ProjectPath ".\ms-auth" -ServiceName "ms-auth"
```

### Linux / Ubuntu (bash)

```bash
# Opcao A — sem chmod (nao precisa permissao de execucao no .sh):
bash LoopEngineer/bootstrap/init-claude-root.sh
bash LoopEngineer/bootstrap/init-project.sh ./ms-auth ms-auth

# Opcao B — com permissao de execucao:
chmod +x LoopEngineer/bootstrap/*.sh
./LoopEngineer/bootstrap/init-claude-root.sh
./LoopEngineer/bootstrap/init-project.sh ./ms-auth ms-auth
```

### Git Bash no Windows

```bash
bash LoopEngineer/bootstrap/init-claude-root.sh
bash LoopEngineer/bootstrap/init-project.sh ./ms-auth ms-auth
```

## Executar tarefa

Abra o microserviço no Cursor e envie:

```
bug de sustentação
Projeto: ../ms-auth
Jira: https://sua-empresa.atlassian.net/browse/DEV-1234
```

| Campo | Formato |
|-------|---------|
| Tipo | `bug de sustentação` ou `feature` |
| Projeto | `../{nome}` — irmão na mesma pasta do LoopEngineer |
| Jira | URL com `DEV-1234` |

O agente resolve `../ms-auth` → pasta-raiz/ms-auth (pai comum de LoopEngineer e dos projetos).

## Skills

| Skill | Função |
|-------|--------|
| loop-engineer | Orquestrador |
| project-knowledge | Onboarding do MS |
| jira-analyze | Análise via link Jira |
| branch-setup | Branch bugfix/feature |
| fix-investigate | Investigação |
| test-validate | Testes |
| fix-implement | Implementação |
| task-artifacts | Docs + comentário Jira |

## Documentação

- [Design Spec](docs/superpowers/specs/2026-07-09-loop-engineer-design.md)

## Branches

| Tipo | Padrão |
|------|--------|
| Bug | `bugfix/DEV-{ID}-{slug}` |
| Feature | `feature/DEV-{ID}-{slug}` |
