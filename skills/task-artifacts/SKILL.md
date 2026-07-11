---
name: task-artifacts
description: >-
  Gera artefatos finais da tarefa em .cursor/tasks/DEV-{ID}/,
  atualiza development.md e gera comentário Jira para cópia manual.
---

# Task Artifacts

## Pré-condição

Testes passando. Implementação concluída.

## Arquivos a gerar

Diretório: `{projeto}/.cursor/tasks/DEV-{ID}/`

| Arquivo | Template fonte |
|---------|---------------|
| `task-report.md` | `LoopEngineer/templates/task-report.md` |
| `test-guide.md` | `LoopEngineer/templates/test-guide.md` (se não existir) |
| `jira-comment.md` | `LoopEngineer/templates/jira-comment.md` |

## Atualizar base de conhecimento

### `development.md` — append na tabela Histórico

```markdown
| {DATE} | DEV-{ID} | {resumo de 1 linha} |
```

Se novos endpoints/módulos: adicionar nas tabelas correspondentes.

### `architecture.md` — somente se novo módulo/pasta criado

## Atualizar memória LoopEngineer

### `memory/sessions/DEV-{ID}.md`

```markdown
status: concluída
completed_at: {ISO8601}
```

### `memory/decisions/DEV-{ID}.md`

```markdown
# Decisão — DEV-{ID}

## Solução escolhida
{texto}

## Alternativas descartadas
| Opção | Motivo |
|-------|--------|
| | |

## Data
{DATE}
```

## Comentário Jira

Gerar `jira-comment.md` em formato wiki markup. Informar ao usuário:

> Comentário pronto em `.cursor/tasks/DEV-{ID}/jira-comment.md` — copie e cole no Jira manualmente.

## Regras

- Regras globais (não commitar/pushar/postar no Jira) em `loop-engineer/SKILL.md`
