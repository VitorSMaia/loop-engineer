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

Abra o microserviço-alvo no Cursor/Claude Code (workspace = projeto) e rode:

```
/code-task https://sua-empresa.atlassian.net/browse/DEV-1234
```

Só o link é necessário — tipo (bug/feature) é detectado automaticamente. O comando para uma única vez, para você escolher entre 3 abordagens propostas; o resto (testes, implementação, validação cruzada, documentação) roda sozinho.

## Comandos

| Comando | Função |
|---------|--------|
| `/code-task <link-jira>` | Entry point — orquestra o fluxo completo |

## Skills

| Skill | Função |
|-------|--------|
| project-knowledge | Onboarding do MS |
| jira-analyze | Análise via link Jira + detecção de tipo |
| fix-investigate | Viabilidade + 3 abordagens (único gate) |
| branch-setup | Branch bugfix/feature |
| test-validate | Massa 1 (antes) + Massa 2 (edge cases, auto-correção) |
| fix-implement | Implementação |
| task-artifacts | Docs + rationale + comentário Jira + patterns.md |

## Documentação

- [Design Spec](docs/superpowers/specs/2026-07-11-code-task-command-design.md)

## Branches

| Tipo | Padrão |
|------|--------|
| Bug | `bugfix/DEV-{ID}-{slug}` |
| Feature | `feature/DEV-{ID}-{slug}` |
