# Fase implement

Objetivo: aplicar a abordagem escolhida com testes e commits limpos.

## 1. Pré-condições (só na primeira entrada; nos ciclos de correção, pule para a seção 4; na retomada com `branch` definida, faça `git switch <branch>` e vá para a seção 3)

1. `git status --porcelain -- . ':!.loop'` vazio (desconsidere a linha `.loop/` que o próprio loop acrescentou ao `.gitignore`)? Se não: pare e pergunte — stash, seguir em cima ou cancelar. Nunca descarte.
2. `base` = `git branch --show-current`.
3. A branch (nome conforme `references/session.md`) já existe? Se sim: pare e pergunte — reaproveitar ou outro nome.
4. `git switch -c <branch>`. Se `.gitignore` foi alterado pelo loop, commite à parte: `chore: ignore .loop/`.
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
- Commits atômicos: cada commit compila; os commits `test:` do passo 2 falham por design; do primeiro commit de implementação em diante, a suíte passa. Mensagem: `<tipo>(<escopo opcional>): <o que mudou>`.

## 4. Ciclo de correção

Vindo do verify com falhas:
1. Leia a lista de falhas (critério ❌ ou achado bloqueante).
2. Corrija a causa, não o sintoma. Um teste falhando não se "conserta" mudando a asserção, a menos que a asserção esteja errada — e nesse caso, diga isso no resumo.
3. Commit com o prefixo conforme o que mudou (`feat:`, `refactor:`, `test:`; `fix:` só se for bug): `<prefixo>: <o que corrigiu>`.

Grave `fase_atual: implement` e siga para verify.
