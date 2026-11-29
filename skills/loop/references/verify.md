# Fase verify

Objetivo: provar que a tarefa está pronta, com olhos que não implementaram.

## 1. Checagem rápida

Rode `test` (e `lint`/`build` se configurados). Falhou: volte direto para implement sem chamar os subagentes (conta 1 ciclo).

## 2. Subagentes em paralelo

Dispare os dois na mesma mensagem com a ferramenta de agentes:

| Subagente | `subagent_type` | Prompt |
|---|---|---|
| verifier | `loop-engineer:verifier` | critérios de aceite numerados, `comandos`, `branch` |
| reviewer | `loop-engineer:reviewer` | `base`, `branch`, conteúdo de `.loop/knowledge.md` |

Não envie a abordagem, o raciocínio nem o histórico da implementação.

Se o `subagent_type` não existir na sessão, use `general-purpose` com o conteúdo de `agents/verifier.md` ou `agents/reviewer.md` (deste plugin) como instruções.

## 3. Decidir

| Resultado | Ação |
|---|---|
| Os dois `aprovado` | Siga para deliver |
| Algum `reprovado` e `ciclos` < 3 | `ciclos += 1`, volte para implement com a lista de ❌ e BLOQUEANTE |
| Algum `reprovado` e `ciclos` = 3 | Pare: `status: interrompida`, mostre falhas atuais e o que cada ciclo tentou |

SUGESTÕES nunca disparam ciclo: guarde para o deliver.

Grave em `session.md`: `fase_atual: verify`, `ciclos`, e no log os vereditos.
