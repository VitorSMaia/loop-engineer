---
name: task-artifacts
description: >-
  Gera artefatos finais da tarefa em .cursor/tasks/DEV-{ID}/ (com rationale),
  atualiza development.md, registra aprendizados em .cursor/patterns.md e
  gera comentário Jira para cópia manual.
---

# Task Artifacts

## Pré-condição

Massa de Teste 1 + Massa de Teste 2 passando (ver `test-validate`). Implementação concluída.

## Arquivos a gerar

Diretório: `.cursor/tasks/DEV-{ID}/`

| Arquivo | Template fonte |
|---------|----------------|
| `task-report.md` | `LoopEngineer/templates/task-report.md` |
| `test-guide.md` | `LoopEngineer/templates/test-guide.md` (se não existir) |
| `jira-comment.md` | `LoopEngineer/templates/jira-comment.md` |

`task-report.md` **deve** incluir a seção **Rationale** (ver template) — justificativa técnica da abordagem escolhida entre as 3 opções de `fix-investigate`, não só a lista de mudanças.

## Atualizar base de conhecimento

### `development.md` — append na tabela Histórico

```markdown
| {DATE} | DEV-{ID} | {resumo de 1 linha} |
```

Se novos endpoints/módulos: adicionar nas tabelas correspondentes.

### `architecture.md` — somente se novo módulo/pasta criado

## Retenção de conhecimento — `.cursor/patterns.md`

Ao final, listar **3 regras ou padrões** aprendidos resolvendo esta tarefa (ex.: convenção de nomes descoberta, armadilha do domínio, padrão de arquitetura confirmado). Anexar em `.cursor/patterns.md` (criar com o cabeçalho abaixo se ainda não existir):

```markdown
# Padrões e Aprendizados

> Append-only. Cada entrada é consultada por fix-investigate em tarefas futuras.

## DEV-{ID} — {DATE}
1. {regra/padrão 1}
2. {regra/padrão 2}
3. {regra/padrão 3}
```

## Atualizar sessão

`.cursor/tasks/DEV-{ID}/session.md`:

```markdown
- fase_atual: concluída
- status: concluída
- concluido_em: {ISO8601}
```

## Comentário Jira

Gerar `jira-comment.md` em formato wiki markup. Informar ao usuário:

> Comentário pronto em `.cursor/tasks/DEV-{ID}/jira-comment.md` — copie e cole no Jira manualmente.

## Regras

- Não postar no Jira automaticamente
- Não commitar — usuário decide o que versionar
