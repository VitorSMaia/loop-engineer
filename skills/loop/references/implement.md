# Fase implement

Objetivo: aplicar a abordagem escolhida com testes e commits limpos.

## 1. Pré-condições (só na primeira entrada; nos ciclos de correção, pule para o passo 3)

1. `git status --porcelain` vazio? Se não: pare e pergunte — stash, seguir em cima ou cancelar. Nunca descarte.
2. `base` = `git branch --show-current`.
3. Branch `<tipo>/<id>-<slug>` (tipo: `fix` para bug, `feat` para feature, `refactor` para refactor) já existe? Se sim: pare e pergunte — reaproveitar ou outro nome.
4. `git switch -c <branch>`.
5. Grave `base` e `branch` em `session.md`.

## 2. Testes primeiro (quando `test` não for `-`)

Para cada critério de aceite que vira teste:
1. Escreva o teste seguindo o padrão dos testes vizinhos (mesma pasta, mesmo estilo).
2. Rode só esse teste. Ele deve **falhar pelo motivo certo** (bug presente, função ausente). Se passar, o teste não prova nada: reescreva.
3. Commit: `test: <o que o teste cobre>`.

## 3. Implementar

- Faça a menor mudança que cumpre a abordagem e os critérios.
- Siga as convenções do `knowledge.md` e do código ao redor (nomes, estilo, densidade de comentários).
- Não refatore o que a tarefa não pede.
- Rode os testes da área até passarem.
- Commits atômicos: cada commit compila e passa nos testes. Mensagem: `<tipo>(<escopo opcional>): <o que mudou>`.

## 4. Ciclo de correção

Vindo do verify com falhas:
1. Leia a lista de falhas (critério ❌ ou achado bloqueante).
2. Corrija a causa, não o sintoma. Um teste falhando não se "conserta" mudando a asserção, a menos que a asserção esteja errada — e nesse caso, diga isso no resumo.
3. Commit: `fix: <o que corrigiu>`.

Grave `fase_atual: implement` e siga para verify.
