---
name: fix-investigate
description: >-
  Investiga soluções para tarefa aprovada. Consulta base .cursor/ e
  memory/decisions/ antes de buscar no código. Propõe opções com impacto.
---

# Fix Investigate

## Pré-condição

Entendimento e branch já aprovados/criados.

## Ordem de consulta

1. Reaproveitar `development.md` e `architecture.md` já lidos por `jira-analyze` — não reler
2. `LoopEngineer/memory/decisions/` — grep por palavras-chave da tarefa
3. Código — **apenas** nos módulos indicados por `architecture.md`

## Busca no código

- Grep por termos da tarefa, nomes de erro, endpoints afetados
- Buscar commits recentes na área: `git log --oneline -10 -- {arquivo}`

## Saída

```markdown
## Investigação — DEV-{ID}

### Contexto encontrado
- {o que já existe}

### Opções

| # | Abordagem | Impacto | Arquivos | Prós | Contras |
|---|-----------|---------|----------|------|---------|
| A | | baixo | | | |
| B | | médio | | | |
| C | | alto | | | |

### Recomendação
**Opção {X}** — menor impacto porque {justificativa}.
```

## Gate

Aguardar aprovação da solução antes de `test-validate` / `fix-implement`.

## Regras

- Não alterar arquivos
- Mínimo 2 opções quando possível
- Recomendar sempre a de menor impacto
