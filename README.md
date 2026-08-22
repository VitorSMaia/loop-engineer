# LoopEngineer

Framework para tarefas Jira com agentes Cursor.

## Dois fluxos

**`/code-task <link-jira>`** — pipeline para uma tarefa de Jira. TDD, gate unico
(3 abordagens), auto-correcao ate 5 ciclos. Skills em `skills/`, agentes de pipeline
em `agents/`.

**`/team-flow <objetivo>`** — orquestra o **time de agentes** numa feature maior:
PO refina (gate) -> Tech Lead planeja o contrato e as tarefas (gate) -> design-web +
backend/frontend/DBA implementam em paralelo no nivel marcado -> Tech Lead +
ethical-hacking revisam -> fechamento com o que exige mao humana.

Os 17 papeis do time vivem em `~/.claude/agents/` (globais do Claude Code): `ceo`,
`cto`, `product-owner`, `scrum-master`, `techlead-fullstack`, `backend-{jr,pl,sr}`,
`frontend-{jr,pl,sr}`, `dba-{jr,pl,sr}`, `devops`, `ethical-hacking`, `design-web`.
No **Cursor**, o mesmo fluxo esta em `.cursor/rules/team-flow.mdc` com os mandatos
inline (o Cursor nao registra subagentes nomeados).

> Dependencia: `/team-flow` no Claude Code precisa dos 17 agentes instalados em
> `~/.claude/agents/`. Sem eles, use a variante Cursor (papeis inline) ou instale-os.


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

## Instalar como plugin

Desenvolvimento/teste (carrega só nesta sessão):

```bash
claude --plugin-dir "/caminho/para/LoopEngineer"
```

Uso local permanente (carrega sozinho toda sessão): coloque ou linke esta pasta em `~/.claude/skills/loop-engineer/`.

Depois de instalado como plugin, os comandos podem aparecer com namespace — `/loop-engineer:code-task` em vez de `/code-task` — dependendo de como o Claude Code resolve o nome do plugin.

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
| `/code-task <link-jira>` | Entry point — orquestra o fluxo completo (análise → 3 abordagens → implementação → testes → docs) |
| `/code-analysis [caminho]` | Analisa e sintetiza o entendimento completo do projeto |
| `/code-analysis-security [caminho]` | Auditoria estática de segurança (código + dependências) |
| `/code-search-bugs [caminho]` | Busca bugs — erros de lógica, edge cases, recursos vazando |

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

- [Design Spec](docs/superpowers/specs/2026-07-09-loop-engineer-design.md)

## Branches

| Tipo | Padrão |
|------|--------|
| Bug | `bugfix/DEV-{ID}-{slug}` |
| Feature | `feature/DEV-{ID}-{slug}` |
