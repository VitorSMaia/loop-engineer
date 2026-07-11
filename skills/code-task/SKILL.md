---
name: code-task
description: >-
  Slash command /code-task <link-jira>. Substitui o loop-engineer:
  recebe só o link do Jira, detecta tipo automaticamente, apresenta 3
  abordagens (único gate) e roda testes + implementação + validação
  cruzada em loop de auto-correção até documentar e reter aprendizados.
argument-hint: "<link-jira>"
---

# /code-task

## Uso

```
/code-task <link-jira>
```

Roda dentro do projeto-alvo já aberto (workspace = projeto). Não precisa de `../nome` nem de bloco de texto — só o link.

## Fluxo (ordem fixa)

1. **jira-analyze** — busca ticket, detecta tipo, lê `.cursor/`, checa sessão existente
2. **fix-investigate** — viabilidade + 3 abordagens → **GATE (única pausa)**
3. **branch-setup** — cria branch a partir de `main` com o tipo/slug definidos
4. **test-validate (Massa 1)** — testes dos critérios de aceite, antes da implementação
5. **fix-implement** — implementa a abordagem escolhida
6. **test-validate (Massa 2)** — edge cases; se falhar, volta pro passo 5 (máx. 5 ciclos — ver `ciclo_correcao` em `session.md`)
7. **task-artifacts** — relatório com rationale, comentário Jira, atualiza `development.md`
8. **task-artifacts** — retenção de conhecimento em `.cursor/patterns.md`

Passos 4-8 rodam **sem pausa** depois do gate do passo 2; o fluxo para automaticamente (requerendo intervenção manual) se o loop de auto-correção estourar 5 ciclos ou se `branch-setup` encontrar branch duplicada.

## Sessão (`.cursor/tasks/DEV-{ID}/session.md`)

Cada skill lê/atualiza este arquivo. Se `jira-analyze` encontrar uma sessão incompleta para o mesmo DEV-ID, ela pergunta se retoma da `fase_atual` salva em vez de começar do zero.

## Regras globais

- Ler `.cursor/` do projeto ANTES de explorar código
- Respeitar o gate do passo 2 — nunca pular a escolha entre as 3 abordagens
- Não commitar, não pushar, não postar no Jira
- Projeto = workspace aberto; não pedir nem resolver caminho de projeto-irmão
