# Agentes do LoopEngineer

Um arquivo `.md` por agente. Cada um roda como **subagente isolado**: recebe uma
tarefa, trabalha em contexto próprio e devolve um relatório estruturado.

## Skill vs agente

As `skills/` são instruções carregadas no turno principal — o Claude segue o
procedimento com todo o contexto da conversa à mão.

Os `agents/` são executores isolados. Não enxergam a conversa, **não conversam com
o usuário** e devolvem apenas o texto final. Servem para trabalho pesado de leitura
(varrer o projeto inteiro) sem inflar o contexto principal, e para rodar etapas em
paralelo.

Consequência prática: **um gate nunca mora dentro de um agente.** O `fix-investigate`
devolve as 3 abordagens; quem apresenta o gate e pergunta ao usuário é o
orquestrador `/code-task`.

## Pipeline `/code-task`

```
jira-analyze ──> fix-investigate ──> [ GATE: usuário escolhe ] ──> branch-setup
                                                                        │
                                                                        v
                                                          test-validate (Massa 1)
                                                                        │
                                                                        v
task-artifacts <── test-validate (Massa 2) <────────────────── fix-implement
                          │                                             ^
                          └──────── falhou: até 5 ciclos ───────────────┘
```

| # | Agente | Papel |
|---|--------|-------|
| 1 | `jira-analyze` | entende o ticket, detecta tipo, define escopo |
| 2 | `fix-investigate` | 3 abordagens com impacto e viabilidade → gate |
| 3 | `branch-setup` | branch a partir de main, sem worktree |
| 4 | `test-validate` | Massa 1: critérios de aceite (devem falhar) |
| 5 | `fix-implement` | implementa a abordagem aprovada, mudança mínima |
| 6 | `test-validate` | Massa 2: edge cases; falha → volta ao 5 (máx. 5 ciclos) |
| 7 | `task-artifacts` | relatório, comentário Jira, retenção em `patterns.md` |

O fluxo para sozinho, exigindo intervenção manual, em dois casos: estouro dos
5 ciclos de auto-correção, ou branch duplicada no `branch-setup`.

## Análise avulsa

Não fazem parte do pipeline; rodam sob demanda e podem rodar em paralelo entre si.

| Agente | Papel |
|--------|-------|
| `code-analysis` | entendimento completo do projeto |
| `code-analysis-security` | auditoria estática de segurança |
| `code-search-bugs` | varredura de defeitos, ranqueada por confiança |
| `project-knowledge` | cria/enriquece a base `.cursor/` |

## Regras globais

Valem para todos os agentes, herdadas do fluxo `/code-task`:

- Ler `.cursor/` do projeto **antes** de explorar código
- Não commitar, não pushar, não postar no Jira
- Projeto = workspace aberto; não resolver caminho de projeto-irmão
- Bloqueio encontrado = parar e reportar, nunca improvisar
