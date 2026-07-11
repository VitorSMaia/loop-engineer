---
name: loop-engineer
description: >-
  Orquestrador do fluxo LoopEngineer. Recebe link da tarefa Jira,
  coordena análise, branch, investigação, testes, implementação e artefatos.
  Use com "loop DEV-1234", "continua DEV-1234", ou ao informar link do Jira.
---

# Loop Engineer

## Entrada esperada

```
bug de sustentação
Projeto: ../ms-auth
Jira: https://sua-empresa.atlassian.net/browse/DEV-1234
```

| Campo | Obrigatório | Formato |
|-------|-------------|---------|
| Tipo | sim | `bug de sustentação` ou `feature` |
| Projeto | não* | `../{nome-do-projeto}` |
| Jira | sim | URL com `DEV-\d+` |

\* Se omitido, usar workspace aberto.

## Resolver `../{nome}`

LoopEngineer e os projetos são **irmãos** na mesma pasta-raiz:

```
pasta-raiz/
├── .claude/
├── LoopEngineer/
└── ms-auth/    ← ../ms-auth
```

1. Pasta-raiz = pai de `LoopEngineer/` (e de qualquer microserviço)
2. `../ms-auth` → extrair `ms-auth` → `pasta-raiz/ms-auth`
3. Validar `.cursor/index.md` existe no destino

**Nunca** pedir ou usar caminho absoluto no prompt — só `../{nome}`.

## Configuração

1. `../.claude/loop-engineer.json` — dirs relativos (`LoopEngineer`, `.claude`)
2. `{projeto}/.cursor/loop-engineer.json` — `projectRef`, `serviceName`
3. `../.claude/skills/` — skills compartilhadas

## Atalhos

| Comando | Ação |
|---------|------|
| `loop DEV-{ID}` + link Jira | Fluxo completo |
| `continua DEV-{ID}` | Retoma sessão |
| `artefatos DEV-{ID}` | Só artefatos |
| `investiga DEV-{ID}` | Só investigação |

## Fluxo

1. Validar entrada + resolver `../{nome}`
2. **jira-analyze** (carrega `.cursor/` — ver ordem de leitura nessa skill) → GATE
3. **branch-setup**
4. **fix-investigate** → GATE
5. **test-validate** (antes)
6. **fix-implement**
7. **test-validate** (depois) → GATE
8. **task-artifacts**

O `.cursor/` é carregado uma única vez por `jira-analyze`. As skills seguintes reaproveitam esse contexto — não recarregar os mesmos arquivos.

## Sessão (`memory/sessions/DEV-{ID}.md`)

```markdown
# Sessão DEV-{ID}
- project_ref: ../ms-auth
- projeto: {diretório resolvido}
- jira_url: {url}
- tipo: bugfix|feature
- branch: {branch}
- fase_atual: {skill}
- solucao_aprovada: {texto ou null}
- atualizado: {ISO8601}
```

<!-- ponytail: sem cap de tamanho; se o arquivo passar de ~200 linhas, resumir entradas antigas antes de continuar acrescentando -->

## Regras globais

- Ler `.cursor/` do projeto ANTES de explorar código
- Consultar `memory/ecosystem/` se cruzar microserviços
- Respeitar gates
- Não commitar, não pushar, não postar no Jira
