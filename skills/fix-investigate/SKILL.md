---
name: fix-investigate
description: >-
  Investiga viabilidade e soluções para tarefa entendida por jira-analyze.
  Consulta base .cursor/ e .cursor/patterns.md antes de buscar no código.
  Propõe exatamente 3 abordagens com impacto e viabilidade. Único gate
  do fluxo /code-task.
---

# Fix Investigate

## Pré-condição

`jira-analyze` concluído (entendimento pronto). Branch **ainda não criada** — isso só acontece depois do gate desta skill.

## Ordem de consulta

1. `.cursor/development.md` — algo similar já implementado?
2. `.cursor/patterns.md` — regras/padrões aprendidos em tarefas anteriores (se existir)
3. Código — **apenas** nos módulos indicados por `architecture.md`

## Busca no código

- Grep por termos da tarefa, nomes de erro, endpoints afetados
- Buscar commits recentes na área: `git log --oneline -10 -- {arquivo}`

## Viabilidade

Antes de listar as abordagens, registrar um veredito curto: a tarefa é viável com os recursos/arquitetura atuais? Se **não** for viável como descrita (ex.: depende de uma integração que não existe), parar aqui e reportar ao usuário em vez de inventar 3 abordagens forçadas.

## Saída

```markdown
## Investigação — DEV-{ID}

### Viabilidade
{viável | viável com ressalvas | inviável — motivo}

### Contexto encontrado
- {o que já existe}

### Abordagens (exatamente 3)

| # | Abordagem | Impacto | Arquivos | Prós | Contras |
|---|-----------|---------|----------|------|---------|
| A | | baixo | | | |
| B | | médio | | | |
| C | | alto | | | |

### Recomendação
**Opção {X}** — menor impacto porque {justificativa}.
```

## Gate

**Único gate do fluxo `/code-task`.** Parar e aguardar o usuário escolher A, B ou C (ou pedir ajuste) antes de prosseguir para `branch-setup`. Registrar a escolha em `session.md`:

```markdown
- abordagem_escolhida: {A|B|C — texto da abordagem}
- fase_atual: fix-investigate
```

## Regras

- Não alterar arquivos
- Sempre exatamente 3 opções (a menos que a tarefa seja inviável — nesse caso, reportar e parar)
- Recomendar sempre a de menor impacto
