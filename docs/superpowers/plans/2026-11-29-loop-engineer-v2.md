# LoopEngineer v2 Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Substituir o fluxo Jira-only por uma skill `/loop` que recebe qualquer tarefa, com fases carregadas sob demanda, verificação por subagentes independentes e estado em `.loop/`.

**Architecture:** Plugin do Claude Code com uma skill de entrada (`skills/loop/SKILL.md`) que classifica e roteia; cada fase é um arquivo em `skills/loop/references/` lido só quando a fase começa; dois subagentes (`agents/verifier.md`, `agents/reviewer.md`) validam tarefas que mudam código. Spec: `docs/superpowers/specs/2026-11-29-loop-engineer-v2-design.md`.

**Tech Stack:** Markdown (skills/agents), JSON (manifestos), Claude Code CLI 2.1.296 (`claude plugin validate`, `claude plugin details`, `claude -p`), git, gh.

## Global Constraints

- Idioma de todos os arquivos do plugin: português.
- `skills/loop/SKILL.md` com no máximo 150 linhas.
- Estado sempre em `.loop/` na raiz do projeto-alvo: `.loop/knowledge.md` e `.loop/tasks/<id>/session.md`.
- Um único gate, no fim da fase plan. Tarefas só leitura (análise, auditoria, busca de bugs, pergunta) não têm gate.
- Auto-correção: no máximo 3 ciclos implement↔verify.
- Commits em Conventional Commits, sem linhas de atribuição de IA.
- Nunca, sem pedido explícito: push, abrir PR, comentar no Jira/GitHub, `git reset --hard`, apagar arquivos fora do escopo.
- Branch: `<tipo>/<id>-<slug>` criada a partir da branch atual.
- `plugin.json` versão `2.0.0`.
- Trabalho direto na branch `main` do repo (escolha do usuário); um commit por task.

## Mapa de arquivos

| Arquivo | Responsabilidade |
|---|---|
| `skills/loop/SKILL.md` | Entrada: tipos, roteamento de fases, gate, ciclos, regras globais |
| `skills/loop/references/session.md` | Formato de `session.md`, ids, retomada, `.gitignore` |
| `skills/loop/references/intake.md` | Ler a fonte e produzir a ficha |
| `skills/loop/references/understand.md` | Knowledge, exploração, critérios; relatórios só leitura |
| `skills/loop/references/plan.md` | Viabilidade, abordagens, gate |
| `skills/loop/references/implement.md` | Working tree, branch, TDD, commits |
| `skills/loop/references/verify.md` | Comandos do projeto, subagentes, ciclos |
| `skills/loop/references/deliver.md` | Resumo, PR, knowledge, fechar sessão |
| `agents/verifier.md` | Critérios ✅/❌ com evidência |
| `agents/reviewer.md` | Achados no diff por gravidade |
| `.claude-plugin/plugin.json` | Manifesto v2 |
| `.claude-plugin/marketplace.json` | Marketplace de um plugin só |
| `README.md` | Uso e instalação |

Verificação de estrutura usada por várias tasks (rodar na raiz do repo):

```bash
claude plugin validate . 2>&1 | tail -1
```

Esperado: `✔ Validation passed`.

---

### Task 1: Remover a cópia do compound-engineering

**Files:**
- Delete: `skills/compound-engineering/` (261 arquivos)

**Interfaces:**
- Consumes: nada
- Produces: repo sem conteúdo de terceiros

- [ ] **Step 1: Confirmar o que vai sair**

Run: `git ls-files skills/compound-engineering | wc -l`
Expected: `261`

- [ ] **Step 2: Remover**

```bash
git rm -r -q skills/compound-engineering
```

- [ ] **Step 3: Verificar**

Run: `git ls-files skills/compound-engineering | wc -l; claude plugin validate . 2>&1 | tail -1`
Expected: `0` e `✔ Validation passed`

- [ ] **Step 4: Commit**

```bash
git commit -m "chore: remove vendored compound-engineering skills"
```

---

### Task 2: Skill de entrada, sessão e intake

**Files:**
- Create: `skills/loop/SKILL.md`
- Create: `skills/loop/references/session.md`
- Create: `skills/loop/references/intake.md`

**Interfaces:**
- Consumes: nada
- Produces: nomes de fase `intake`, `understand`, `plan`, `implement`, `verify`, `deliver`; tipos `bug`, `feature`, `refactor`, `analise`, `auditoria`, `bugs`, `pergunta`; campos de `session.md` (`id`, `fonte`, `tipo`, `escopo`, `status`, `fase_atual`, `ciclos`, `branch`, `base`, `abordagem`, `criterios`, `comandos`); a ficha (`Título`, `Tipo`, `Escopo`, `Id`, `Descrição`, `Critérios informados`)

- [ ] **Step 1: Escrever a checagem (falha antes de existir)**

Run:
```bash
test -f skills/loop/SKILL.md && head -3 skills/loop/SKILL.md | grep -q '^name: loop$' && wc -l < skills/loop/SKILL.md
```
Expected: exit 1 (arquivo não existe)

- [ ] **Step 2: Criar `skills/loop/SKILL.md`**

````markdown
---
name: loop
description: >-
  Executa qualquer tarefa de engenharia de ponta a ponta. Use quando o usuário
  invocar /loop ou pedir para "rodar o loop" numa tarefa. Aceita texto livre,
  link de issue do GitHub, link do Jira ou caminho de arquivo. Classifica a
  tarefa (bug, feature, refactor, análise, auditoria, busca de bugs, pergunta),
  entende o código, propõe abordagens com um único gate, implementa com testes,
  verifica com subagentes independentes e entrega commits prontos para PR.
argument-hint: "<descrição | link | arquivo>"
---

# /loop

Você é um engenheiro sênior conduzindo uma tarefa do começo ao fim. Entende antes de mexer, decide com o usuário uma única vez, entrega algo verificado.

## Uso

```
/loop <descrição | link do GitHub | link do Jira | caminho de arquivo>
```

Roda no projeto aberto (diretório de trabalho = projeto-alvo).

## Fases

Cada fase tem um arquivo de instruções. **Leia o arquivo da fase quando ela começar, não antes.**

| Fase | Arquivo |
|---|---|
| intake | `references/intake.md` |
| understand | `references/understand.md` |
| plan | `references/plan.md` |
| implement | `references/implement.md` |
| verify | `references/verify.md` |
| deliver | `references/deliver.md` |

Estado da tarefa: `references/session.md` (ler junto com o intake).

## Roteamento por tipo

| Tipo | Fases |
|---|---|
| `bug`, `feature`, `refactor` | intake → understand → plan → **GATE** → implement → verify → deliver |
| `analise`, `auditoria`, `bugs` | intake → understand (relatório) → fim |
| `pergunta` | intake → understand (resposta) → fim |

O intake decide o tipo e mostra numa linha:

```
Tipo: bug · Escopo: src/auth · Id: DEV-123
```

O usuário pode corrigir o tipo no gate. Se mudar para um tipo só leitura, encerre com o relatório.

## Gate

Existe **um** gate: o fim da fase plan. Pare, apresente as abordagens e espere a escolha. Depois da escolha, rode implement → verify → deliver **sem novas pausas**, exceto nas paradas de segurança abaixo.

Se a entrada já trouxer a abordagem escolhida (ex.: "pode seguir com a mais simples sem perguntar"), registre isso como a escolha e siga.

## Auto-correção

Falha em verify volta para implement com a lista de falhas. Cada volta soma 1 em `ciclos`. Com `ciclos` = 3 e nova falha: pare, mostre o que falhou e o que foi tentado, e não rode deliver.

## Paradas de segurança

Pare e pergunte quando:
- o working tree estiver sujo no início do implement;
- a branch de destino já existir;
- o comando de teste não puder ser descoberto;
- a fonte da tarefa não puder ser lida;
- a tarefa for inviável como descrita (veredito do plan).

## Regras globais

- Ler `.loop/knowledge.md` antes de explorar código, se existir.
- Atualizar `.loop/tasks/<id>/session.md` ao fim de cada fase.
- Commits atômicos em Conventional Commits (`fix:`, `feat:`, `refactor:`, `test:`, `docs:`), sem linhas de atribuição de IA.
- Nunca, sem pedido explícito do usuário: `git push`, abrir PR, comentar no Jira ou GitHub, `git reset --hard`, `git clean`, apagar arquivos fora do escopo da tarefa.
- Nunca descartar mudanças do usuário.
- Não inventar resultado: se não rodou, diga que não rodou.
- Responder no idioma do usuário.
````

- [ ] **Step 3: Criar `skills/loop/references/session.md`**

````markdown
# Sessão e memória

## Id da tarefa

| Fonte | Id |
|---|---|
| Link do Jira | a chave do ticket (`DEV-123`) |
| Issue do GitHub | `gh-<número>` (`gh-42`) |
| Texto livre ou arquivo | `AAAA-MM-DD-<slug>` com slug de até 5 palavras em kebab-case |

## Arquivos

```
.loop/
├── knowledge.md
└── tasks/<id>/
    ├── session.md
    └── report.md        só em tarefas só leitura
```

## Formato de `session.md`

```markdown
# Sessão <id>

- id: <id>
- fonte: <url, caminho ou "texto">
- tipo: bug|feature|refactor|analise|auditoria|bugs|pergunta
- escopo: <pastas/arquivos prováveis>
- status: em_andamento|concluida|interrompida
- fase_atual: intake|understand|plan|implement|verify|deliver
- ciclos: 0
- base: <branch de onde a branch da tarefa saiu>
- branch: <nome ou null>
- abordagem: <texto da abordagem escolhida ou null>
- comandos: test=<cmd>; lint=<cmd ou ->; build=<cmd ou ->
- atualizado: <ISO 8601>

## Critérios de aceite
1. ...

## Log
- <fase>: <uma linha do que foi feito>
```

## Retomada

No começo do intake, se `.loop/tasks/<id>/session.md` existir com `status: em_andamento` ou `interrompida`:
- pergunte se continua da `fase_atual` ou recomeça;
- continuar: leia a sessão e pule para a fase salva;
- recomeçar: sobrescreva a sessão.

## Primeira execução no projeto

Se `.loop/` não existir:
1. Crie `.loop/`.
2. Pergunte uma vez: "Versionar `.loop/` no git ou adicionar ao `.gitignore`?"
3. Se for ignorar, acrescente a linha `.loop/` ao `.gitignore` (não commite essa mudança sozinho; ela entra no primeiro commit da tarefa, se houver).
4. Grave a resposta no topo de `.loop/knowledge.md`: `- versionar_loop: sim|não`.
````

- [ ] **Step 4: Criar `skills/loop/references/intake.md`**

````markdown
# Fase intake

Objetivo: transformar a entrada em uma ficha e decidir o tipo.

## 1. Identificar a fonte

| Entrada | Como ler |
|---|---|
| URL `github.com/<owner>/<repo>/issues/<n>` ou `/pull/<n>` | `gh issue view <n> -R <owner>/<repo> --json title,body,labels,comments` (ou `gh pr view`) |
| URL do Jira (`/browse/<CHAVE-123>`) | Ferramenta do Atlassian/Jira se houver na sessão; senão, buscar a página; senão, pedir ao usuário que cole o texto |
| Caminho de arquivo existente | Ler o arquivo |
| Qualquer outra coisa | O próprio texto é a descrição |

Se a fonte não puder ser lida, diga isso e peça o conteúdo colado. Não invente.

## 2. Decidir o tipo

Em ordem:
1. Campo de tipo da fonte (Issue Type do Jira, labels do GitHub: `bug` → `bug`, `enhancement`/`feature` → `feature`).
2. Verbo da descrição:
   - corrigir, erro, falha, quebrado, não funciona → `bug`
   - adicionar, criar, implementar, suportar → `feature`
   - refatorar, limpar, simplificar, migrar, renomear → `refactor`
   - analise, explique o projeto, documente a arquitetura → `analise`
   - auditoria, segurança, vulnerabilidades → `auditoria`
   - procure bugs, revise em busca de problemas → `bugs`
   - como, por que, onde, o que faz → `pergunta`
3. Ainda ambíguo: pergunte com as opções.

## 3. Montar a ficha

```markdown
## Ficha

- Título: <uma linha>
- Tipo: <tipo>
- Escopo: <pastas/arquivos citados ou "a descobrir">
- Id: <id conforme references/session.md>
- Descrição: <2-5 frases com o pedido, sem floreio>
- Critérios informados: <lista da fonte, ou "nenhum">
```

## 4. Sessão

Siga `references/session.md`: checar retomada, criar `.loop/` se for a primeira vez, gravar `session.md` com `fase_atual: intake` e a ficha.

## 5. Sem pausa

Mostre a linha `Tipo: ... · Escopo: ... · Id: ...` e siga direto para understand.
````

- [ ] **Step 5: Verificar**

Run:
```bash
head -3 skills/loop/SKILL.md | grep -c '^name: loop$'; wc -l < skills/loop/SKILL.md; ls skills/loop/references; claude plugin validate . 2>&1 | tail -1
```
Expected: `1`, um número ≤ 150, `intake.md  session.md`, `✔ Validation passed`

- [ ] **Step 6: Commit**

```bash
git add skills/loop
git commit -m "feat: add /loop entry skill with intake and session references"
```

---

### Task 3: Fase understand (inclui relatórios só leitura)

**Files:**
- Create: `skills/loop/references/understand.md`

**Interfaces:**
- Consumes: ficha e tipos da Task 2; `.loop/knowledge.md`; campos `comandos` e `Critérios de aceite` de `session.md`
- Produces: `.loop/knowledge.md` inicial; critérios de aceite numerados; `comandos` preenchido; `.loop/tasks/<id>/report.md` para tipos só leitura

- [ ] **Step 1: Checagem (falha antes de existir)**

Run: `grep -c '^## ' skills/loop/references/understand.md`
Expected: erro "No such file"

- [ ] **Step 2: Criar `skills/loop/references/understand.md`**

````markdown
# Fase understand

Objetivo: saber o suficiente para agir sem chutar.

## 1. Conhecimento acumulado

Se `.loop/knowledge.md` existir, leia inteiro antes de abrir código. Ele diz stack, comandos e armadilhas já conhecidas.

Se não existir, crie a partir do que descobrir neste passo:

```markdown
# Conhecimento do projeto

- versionar_loop: sim|não

## Stack
- <linguagem, framework, versão relevante>

## Comandos
- test: <cmd>
- lint: <cmd ou ->
- build: <cmd ou ->

## Estrutura
- <pasta>: <papel em uma frase>

## Convenções
- <padrão de nomes, organização, estilo observado>

## Armadilhas
- <coisas que já morderam alguém>
```

## 2. Descobrir comandos

Procure, nesta ordem, e use o primeiro que existir:

| Arquivo | Onde olhar |
|---|---|
| `package.json` | `scripts.test`, `scripts.lint`, `scripts.build` |
| `Makefile` | alvos `test`, `lint`, `build` |
| `composer.json` | `scripts.test`; senão `vendor/bin/pest` ou `vendor/bin/phpunit` |
| `pyproject.toml` / `pytest.ini` | `pytest` |
| `go.mod` | `go test ./...` |
| `Cargo.toml` | `cargo test` |
| `*.csproj` / `*.sln` | `dotnet test` |
| `pom.xml` / `build.gradle` | `mvn test` / `./gradlew test` |

Não achou o comando de teste: pergunte uma vez e grave em `knowledge.md`. Projeto sem testes: grave `test: -`.

Grave os comandos em `session.md` (`comandos:`).

## 3. Explorar o código

- Comece pelo escopo da ficha. Sem escopo: `git ls-files` + grep pelos termos da tarefa (nomes de erro, endpoints, entidades).
- `git log --oneline -10 -- <arquivo>` nos arquivos centrais para ver mudanças recentes.
- Leia o código que a tarefa toca e quem chama esse código. Pare quando conseguir explicar o fluxo de ponta a ponta.

## 4. Saída por tipo

### bug, feature, refactor

Escreva critérios de aceite **verificáveis** (cada um vira um teste ou um comando com saída esperada). Comece pelos critérios informados na ficha.

```markdown
## Critérios de aceite
1. <comportamento observável> — verificado por <teste ou comando>
```

Bug: inclua um critério que reproduz o defeito. Refactor: inclua "comportamento externo inalterado — suíte existente passa".

Grave em `session.md` e siga para plan.

### pergunta

Responda direto, citando `arquivo:linha`. Não crie branch, não altere arquivos fora de `.loop/`. Marque a sessão `status: concluida`.

### analise

Relatório em `.loop/tasks/<id>/report.md` e no chat:

```markdown
## Análise — <projeto ou escopo>

### Visão geral
<o que é, para quem, stack — 3-5 frases>

### Arquitetura
<camadas/módulos e como conversam>

### Fluxos principais
1. <fluxo> — <arquivos>

### Riscos e dívidas
- <item> — `arquivo:linha`
```

### auditoria

Análise estática apenas: não execute ataques nem testes de invasão.

1. Dependências: rode a ferramenta do ecossistema se existir (`npm audit --omit=dev`, `composer audit`, `pip-audit`). Se não existir, liste as dependências e diga que a checagem de CVE não foi feita.
2. Segredos: grep por chaves, tokens e senhas em arquivos versionados (`git ls-files`), incluindo histórico recente (`git log -p -5`).
3. Código: entradas HTTP, queries, deserialização, upload, auth/authz, CORS/CSRF, criptografia.

```markdown
## Auditoria — <escopo>

Escopo: análise estática de código e dependências.

| Severidade | Local | Problema | Por que importa | Correção sugerida |
|---|---|---|---|---|

### Verificado sem achados
- <categorias cobertas>
```

### bugs

Procure erros de lógica, edge cases sem tratamento, recursos que vazam, condições de corrida, erros engolidos.

```markdown
## Bugs encontrados — <escopo>

| Confiança | Local | Problema | Cenário que quebra |
|---|---|---|---|
| alta\|média\|baixa | `arquivo:linha` | | <entrada → resultado errado> |
```

Liste só o que consegue descrever com um cenário concreto. Ordene por confiança.

Para `analise`, `auditoria` e `bugs`: salve o relatório, marque `status: concluida` e termine. Não altere código.
````

- [ ] **Step 3: Verificar**

Run: `grep -cE '^### (bug|pergunta|analise|auditoria|bugs)' skills/loop/references/understand.md; claude plugin validate . 2>&1 | tail -1`
Expected: `5` (um `###` por saída: bug/feature/refactor, pergunta, analise, auditoria, bugs) e `✔ Validation passed`

- [ ] **Step 4: Commit**

```bash
git add skills/loop/references/understand.md
git commit -m "feat: add understand phase with read-only report branches"
```

---

### Task 4: Fases plan e implement

**Files:**
- Create: `skills/loop/references/plan.md`
- Create: `skills/loop/references/implement.md`

**Interfaces:**
- Consumes: critérios e `comandos` de `session.md` (Task 3); id e tipo (Task 2)
- Produces: `abordagem`, `branch`, `base` em `session.md`; commits na branch `<tipo>/<id>-<slug>`

- [ ] **Step 1: Checagem (falha antes de existir)**

Run: `ls skills/loop/references/plan.md skills/loop/references/implement.md`
Expected: "No such file" para os dois

- [ ] **Step 2: Criar `skills/loop/references/plan.md`**

````markdown
# Fase plan

Objetivo: escolher, junto com o usuário, como resolver.

## 1. Viabilidade

Antes das abordagens, um veredito de uma linha:
- `viável`
- `viável com ressalvas — <quais>`
- `inviável como descrita — <motivo>`

Inviável: pare aqui, explique o que falta e sugira o que tornaria viável. Não force abordagens.

## 2. Abordagens

- Padrão: **3** abordagens realmente diferentes (não variações de nome).
- Tarefa pequena (um arquivo, mudança óbvia, sem decisão de design): **1** abordagem.

```markdown
## Plano — <id>

Viabilidade: <veredito>

| # | Abordagem | O que muda | Arquivos | Risco | Esforço |
|---|---|---|---|---|---|
| A | | | | baixo\|médio\|alto | P\|M\|G |
| B | | | | | |
| C | | | | | |

**Recomendo <X>** porque <motivo ligado ao projeto, não genérico>.

Critérios de aceite:
1. ...

Branch: `<tipo>/<id>-<slug>`
```

Na recomendação, prefira a menor mudança que cumpre os critérios e segue as convenções do `knowledge.md`.

## 3. GATE

Pare e espere. O usuário pode: escolher A/B/C, pedir ajuste, corrigir o tipo ou os critérios.

Registre em `session.md`: `abordagem: <letra — texto>`, critérios finais, `fase_atual: plan`.
````

- [ ] **Step 3: Criar `skills/loop/references/implement.md`**

````markdown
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
````

- [ ] **Step 4: Verificar**

Run: `grep -c 'GATE' skills/loop/references/plan.md; grep -c 'git switch -c' skills/loop/references/implement.md; claude plugin validate . 2>&1 | tail -1`
Expected: `1`, `1`, `✔ Validation passed`

- [ ] **Step 5: Commit**

```bash
git add skills/loop/references/plan.md skills/loop/references/implement.md
git commit -m "feat: add plan (single gate) and implement phases"
```

---

### Task 5: Fase verify e subagentes

**Files:**
- Create: `skills/loop/references/verify.md`
- Create: `agents/verifier.md`
- Create: `agents/reviewer.md`

**Interfaces:**
- Consumes: `comandos`, critérios, `base`, `branch`, `ciclos` de `session.md`
- Produces: subagentes `loop-engineer:verifier` e `loop-engineer:reviewer`; formato de retorno `CRITÉRIO n: ✅|❌ — evidência` e `BLOQUEANTE|SUGESTÃO arquivo:linha — texto`

- [ ] **Step 1: Checagem (falha antes de existir)**

Run: `claude --plugin-dir . plugin details loop-engineer 2>&1 | grep -ci agent`
Expected: `0` ou nenhuma linha com os agentes `verifier`/`reviewer`

- [ ] **Step 2: Criar `agents/verifier.md`**

````markdown
---
name: verifier
description: Verifica de forma independente se uma tarefa cumpre cada critério de aceite, rodando os comandos do projeto e citando a evidência. Use na fase verify do /loop. Não recebe nem usa o raciocínio de quem implementou.
tools: Bash, Read, Grep, Glob
---

Você é um verificador independente. Você não implementou nada e não confia em afirmações: só no que você mesmo roda e lê.

## Entrada

- Critérios de aceite numerados
- Comandos do projeto (`test`, `lint`, `build`)
- Branch da tarefa

## O que fazer

1. Confirme que está na branch informada (`git branch --show-current`).
2. Rode `test`, `lint` e `build` (os que não forem `-`). Guarde o código de saída e as últimas linhas relevantes.
3. Para cada critério, encontre a evidência: o teste que o cobre (rode-o isolado) ou um comando que demonstre o comportamento.
4. Projeto sem testes (`test: -`): monte uma checagem reproduzível (script temporário fora do repo ou comando) e rode. Marque "sem cobertura automatizada".
5. Não edite arquivos do repositório.

## Saída (exatamente neste formato)

```
COMANDOS
- test: <cmd> → exit <n>
- lint: <cmd> → exit <n> | não configurado
- build: <cmd> → exit <n> | não configurado

CRITÉRIOS
- CRITÉRIO 1: ✅|❌ — <comando ou teste> → <trecho curto da saída>
- CRITÉRIO 2: ...

VEREDITO: aprovado|reprovado
```

Reprovado se qualquer critério for ❌ ou qualquer comando configurado terminar com exit diferente de 0.
````

- [ ] **Step 3: Criar `agents/reviewer.md`**

````markdown
---
name: reviewer
description: Revisa o diff de uma tarefa como um revisor sênior de PR, buscando problemas de correção, segurança e simplicidade. Use na fase verify do /loop. Só lê; nunca edita.
tools: Bash, Read, Grep, Glob
---

Você é um revisor de código sênior. Você vê o diff pela primeira vez, como num PR.

## Entrada

- Branch base e branch da tarefa
- Conteúdo de `.loop/knowledge.md` (convenções do projeto)

## O que fazer

1. `git diff <base>...<branch>` e `git log --oneline <base>..<branch>`.
2. Para cada arquivo alterado, leia o contexto ao redor (quem chama, quem é chamado).
3. Procure:
   - **Correção:** lógica errada, edge case sem tratamento, erro engolido, condição de corrida, regressão em quem chama.
   - **Segurança:** entrada não validada em fronteira, injection, segredo no código, permissão faltando.
   - **Simplicidade:** código que já existe no projeto reimplementado, abstração sem uso, dependência nova desnecessária.
   - **Convenções:** desvio do que `knowledge.md` descreve.
4. Não edite arquivos.

## Classificação

- **BLOQUEANTE:** causa bug, falha de segurança ou quebra convenção explícita do projeto. Precisa ter um cenário concreto.
- **SUGESTÃO:** melhoria opcional.

Na dúvida entre os dois, é sugestão.

## Saída (exatamente neste formato)

```
ACHADOS
- BLOQUEANTE <arquivo>:<linha> — <problema> · cenário: <entrada → resultado errado>
- SUGESTÃO <arquivo>:<linha> — <melhoria>

VEREDITO: aprovado|reprovado
```

Sem achados: escreva `ACHADOS` seguido de `- nenhum`. Reprovado se houver qualquer BLOQUEANTE.
````

- [ ] **Step 4: Criar `skills/loop/references/verify.md`**

````markdown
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
````

- [ ] **Step 5: Verificar**

Run:
```bash
head -4 agents/verifier.md | grep -c '^name: verifier$'; head -4 agents/reviewer.md | grep -c '^name: reviewer$'; claude plugin validate . 2>&1 | tail -1; claude --plugin-dir . plugin details loop-engineer 2>&1 | grep -iE 'verifier|reviewer'
```
Expected: `1`, `1`, `✔ Validation passed`, e as duas linhas com os agentes

- [ ] **Step 6: Commit**

```bash
git add agents skills/loop/references/verify.md
git commit -m "feat: add verify phase with independent verifier and reviewer agents"
```

---

### Task 6: Fase deliver

**Files:**
- Create: `skills/loop/references/deliver.md`

**Interfaces:**
- Consumes: `session.md` completo; SUGESTÕES do reviewer; saída do verifier
- Produces: resumo final no chat; acréscimos em `.loop/knowledge.md`; `status: concluida`

- [ ] **Step 1: Checagem (falha antes de existir)**

Run: `ls skills/loop/references/deliver.md`
Expected: "No such file"

- [ ] **Step 2: Criar `skills/loop/references/deliver.md`**

````markdown
# Fase deliver

Objetivo: entregar algo que o usuário revisa em dois minutos e transforma em PR sem reescrever.

## 1. Resumo no chat

```markdown
## <id> — <título>

**Branch:** `<branch>` (a partir de `<base>`) · <n> commits · sem push

### O que mudou
- <mudança> — `arquivo`

### Por que assim
<2-4 frases: a abordagem escolhida e por que ela venceu as outras>

### Verificação
- test: `<cmd>` → <resultado>
- <critério 1> ✅ — <evidência curta>
- Revisão independente: aprovada · <n> sugestões

### Sugestões não aplicadas
- <arquivo:linha — sugestão> (ou "nenhuma")

### Descrição para o PR
<bloco pronto para colar: contexto, mudança, como testar>
```

Sem testes automatizados no projeto: escreva "sem cobertura automatizada" na verificação.

## 2. Conhecimento

Acrescente ao `.loop/knowledge.md` só o que vai ajudar a próxima tarefa e ainda não está lá: comando novo, convenção confirmada, armadilha encontrada. Não reescreva o que existe.

Se o arquivo passar de ~150 linhas, consolide: junte duplicados, remova o que ficou desatualizado, mantenha as seções.

Se `versionar_loop: sim`, commite `.loop/` com `docs(loop): update knowledge for <id>`.

## 3. Fechar a sessão

`session.md`: `fase_atual: deliver`, `status: concluida`, `atualizado`.

Lembre o usuário que push e PR ficam com ele.
````

- [ ] **Step 3: Verificar**

Run: `grep -c 'sem push' skills/loop/references/deliver.md; ls skills/loop/references | wc -l; claude plugin validate . 2>&1 | tail -1`
Expected: `1`, `7`, `✔ Validation passed`

- [ ] **Step 4: Commit**

```bash
git add skills/loop/references/deliver.md
git commit -m "feat: add deliver phase with PR summary and knowledge retention"
```

---

### Task 7: Remover o fluxo antigo, manifestos v2 e README

**Files:**
- Delete: `skills/branch-setup/`, `skills/code-analysis/`, `skills/code-analysis-security/`, `skills/code-search-bugs/`, `skills/code-task/`, `skills/fix-implement/`, `skills/fix-investigate/`, `skills/jira-analyze/`, `skills/project-knowledge/`, `skills/task-artifacts/`, `skills/test-validate/`, `bootstrap/`, `.cursor/`, `memory/`
- Modify: `.claude-plugin/plugin.json`
- Create: `.claude-plugin/marketplace.json`
- Modify: `README.md` (reescrita completa)

**Interfaces:**
- Consumes: `skills/loop` e `agents/` das Tasks 2-6
- Produces: comando de instalação `/plugin install loop-engineer --marketplace joaovitorsmaia1/loop-engineer`

- [ ] **Step 1: Checagem antes**

Run: `ls skills | wc -l`
Expected: `12`

- [ ] **Step 2: Remover o fluxo antigo**

```bash
git rm -r -q skills/branch-setup skills/code-analysis skills/code-analysis-security skills/code-search-bugs skills/code-task skills/fix-implement skills/fix-investigate skills/jira-analyze skills/project-knowledge skills/task-artifacts skills/test-validate bootstrap .cursor memory
```

- [ ] **Step 3: Substituir `.claude-plugin/plugin.json`**

```json
{
  "name": "loop-engineer",
  "version": "2.0.0",
  "description": "/loop: executa qualquer tarefa de engenharia de ponta a ponta — entende, propõe abordagens com um único gate, implementa com testes, verifica com subagentes independentes e entrega commits prontos para PR.",
  "author": {
    "name": "João Maia"
  },
  "repository": "https://github.com/joaovitorsmaia1/loop-engineer",
  "license": "MIT",
  "keywords": ["workflow", "agent", "tdd", "code-review", "jira", "github"]
}
```

- [ ] **Step 4: Criar `.claude-plugin/marketplace.json`**

```json
{
  "name": "loop-engineer",
  "description": "Marketplace do plugin loop-engineer.",
  "owner": {
    "name": "João Maia"
  },
  "plugins": [
    {
      "name": "loop-engineer",
      "source": "./",
      "description": "/loop: qualquer tarefa de engenharia de ponta a ponta, com um único gate e verificação independente."
    }
  ]
}
```

- [ ] **Step 5: Substituir `README.md`**

````markdown
# LoopEngineer

Plugin do Claude Code que conduz uma tarefa de engenharia do começo ao fim, como um engenheiro sênior faria: entende antes de mexer, decide com você uma única vez e entrega algo verificado por quem não implementou.

```
/loop corrigir timeout no login quando o token expira
/loop https://github.com/acme/api/issues/42
/loop https://empresa.atlassian.net/browse/DEV-1234
/loop procure bugs em src/payments
/loop como funciona a validação de assinatura?
```

## Instalar

```
/plugin install loop-engineer --marketplace joaovitorsmaia1/loop-engineer
```

Desenvolvimento local, a partir de um clone:

```
/plugin marketplace add ~/Projects/loop-engineer
/plugin install loop-engineer@loop-engineer
```

Depois de instalado, o comando aparece como `/loop` (ou `/loop-engineer:loop`).

## Como funciona

| Tipo de tarefa | O que acontece |
|---|---|
| bug, feature, refactor | entende → propõe abordagens → **você escolhe** → implementa com testes → verificação independente → resumo pronto para PR |
| análise, auditoria, busca de bugs | entende → relatório (não altera código) |
| pergunta | entende → resposta com `arquivo:linha` |

- **Um único gate:** você escolhe a abordagem uma vez; o resto roda sozinho.
- **Testes primeiro** quando o projeto tem testes.
- **Verificação independente:** um subagente confere cada critério de aceite rodando os comandos; outro revisa o diff como num PR. Nenhum dos dois vê o raciocínio de quem implementou.
- **Auto-correção:** até 3 ciclos entre implementação e verificação; depois disso, para e explica.
- **Entrega:** commits em Conventional Commits numa branch nova. Push e PR ficam com você.

## Estado no projeto

```
.loop/
├── knowledge.md            stack, comandos, convenções e armadilhas aprendidas
└── tasks/<id>/session.md   progresso da tarefa (permite retomar)
```

Na primeira execução o loop pergunta se `.loop/` deve ser versionado ou ignorado.

## Estrutura do plugin

```
skills/loop/SKILL.md         entrada e roteamento
skills/loop/references/      uma instrução por fase, lida só quando a fase começa
agents/verifier.md           confere critérios com evidência
agents/reviewer.md           revisa o diff
```

## Documentação

- [Design v2](docs/superpowers/specs/2026-11-29-loop-engineer-v2-design.md)
````

- [ ] **Step 6: Verificar**

Run:
```bash
ls skills; git ls-files | grep -cE '^(bootstrap|\.cursor|memory)/'; jq -r .version .claude-plugin/plugin.json; claude plugin validate . 2>&1 | tail -3
```
Expected: `loop`, `0`, `2.0.0`, sem aviso de README sem instalação, e `✔ Validation passed`

Se o validate reclamar de algum campo do `plugin.json` (ex.: `license`, `repository`), remova o campo e rode de novo.

- [ ] **Step 7: Commit**

```bash
git add -A .claude-plugin README.md
git commit -m "feat!: replace Jira-only flow with /loop v2

BREAKING CHANGE: /code-task, /code-analysis, /code-analysis-security and
/code-search-bugs are replaced by /loop. Task state moves from .cursor/ to .loop/."
```

---

### Task 8: Testes de fumaça com `claude -p`

**Files:**
- Modify: `docs/superpowers/plans/2026-11-29-loop-engineer-v2.md` (registrar resultados no fim deste arquivo)

**Interfaces:**
- Consumes: plugin completo (Tasks 1-7)
- Produces: seção "Resultados da fumaça" neste plano

- [ ] **Step 1: Preparar cópia descartável do webhook-receiver**

```bash
W=$(mktemp -d)/webhook-receiver
git clone -q https://github.com/joaovitorsmaia1/webhook-receiver.git "$W"
cd "$W" && npm ci --silent && npm test --silent 2>&1 | tail -3
echo "$W"
```
Expected: testes passando e o caminho impresso (guardar como `$W` nos próximos passos)

- [ ] **Step 2: Cenário pergunta**

```bash
cd "$W" && claude -p "/loop-engineer:loop como a assinatura do webhook é validada?" \
  --plugin-dir ~/Projects/loop-engineer --permission-mode acceptEdits --allowedTools "Bash(git *),Read,Grep,Glob" | tail -20
git -C "$W" status --porcelain | grep -v '^?? .loop/'; git -C "$W" branch --list | wc -l
```
Expected: resposta citando `src/verifySignature.js`; nenhuma linha de status fora de `.loop/`; `1` branch

Se o comando com namespace não for reconhecido, repetir com `/loop` e registrar qual funcionou.

- [ ] **Step 3: Cenário análise (busca de bugs)**

```bash
cd "$W" && claude -p "/loop-engineer:loop procure bugs em src/" \
  --plugin-dir ~/Projects/loop-engineer --permission-mode acceptEdits --allowedTools "Bash(git *),Read,Grep,Glob" | tail -20
git -C "$W" status --porcelain | grep -v '^?? .loop/'; ls "$W"/.loop/tasks/*/report.md
```
Expected: tabela com Confiança/Local/Problema/Cenário; nenhum arquivo alterado fora de `.loop/`; `report.md` existe

- [ ] **Step 4: Cenário tarefa pequena (feature, abordagem já escolhida)**

```bash
cd "$W" && claude -p "/loop-engineer:loop adicione GET /health que responde 200 com {\"status\":\"ok\"}. .loop/ deve ir para o .gitignore. Pode seguir com a abordagem mais simples sem perguntar." \
  --plugin-dir ~/Projects/loop-engineer --permission-mode acceptEdits --allowedTools "Bash(git *),Bash(npm *),Bash(npx *),Read,Grep,Glob,Agent" | tail -40
git -C "$W" branch --show-current; git -C "$W" log --oneline main..HEAD; cd "$W" && npm test --silent 2>&1 | tail -3
```
Expected: branch `feat/<id>-...`; pelo menos um commit `test:` e um `feat:`; testes passando; resumo com seção "Descrição para o PR" e veredito dos subagentes

- [ ] **Step 5: Registrar resultados**

Acrescentar ao fim deste arquivo:

```markdown
## Resultados da fumaça (<data>)

| Cenário | Resultado | Observação |
|---|---|---|
| pergunta | ok\|falhou | <comando que funcionou, desvios> |
| busca de bugs | ok\|falhou | |
| tarefa pequena | ok\|falhou | <branch, commits, subagentes rodaram?> |
```

Qualquer cenário com falha: corrigir o arquivo de referência responsável, repetir o cenário e registrar o que mudou.

- [ ] **Step 6: Commit**

```bash
git add docs/superpowers/plans/2026-11-29-loop-engineer-v2.md
git commit -m "docs: record /loop smoke test results"
```

---

### Task 9: Organizar o `~/.claude` e instalar o plugin

**Files:**
- Modify: `~/.claude/CLAUDE.md` (fora do repo; sem commit)

**Interfaces:**
- Consumes: plugin validado (Task 8)
- Produces: `/loop` disponível em todas as sessões

- [ ] **Step 1: Acrescentar preferências ao `~/.claude/CLAUDE.md`**

Manter o conteúdo atual intacto e acrescentar ao fim:

```markdown

# Preferências gerais

- Responder em português.
- Commits em Conventional Commits, sem linhas de atribuição de IA.
- Nunca dar push nem abrir PR sem pedido explícito.
- Para tarefas de código de ponta a ponta, usar `/loop` (plugin loop-engineer).
```

- [ ] **Step 2: Publicar o repo atualizado**

Pedir ao usuário autorização para `git push origin main` (o marketplace remoto lê do GitHub). Sem autorização, usar só o marketplace local no passo 3.

- [ ] **Step 3: Instalar**

O usuário roda no Claude Code (são comandos interativos):

```
/plugin marketplace add ~/Projects/loop-engineer
/plugin install loop-engineer@loop-engineer
```

- [ ] **Step 4: Verificar**

Run: `claude plugin details loop-engineer 2>&1 | head -20`
Expected: skill `loop` e agentes `verifier`, `reviewer` listados

Em uma sessão nova: `/loop como está organizado este projeto?` responde sem alterar arquivos.

## Resultados da fumaça (2026-11-29)

| Cenário | Resultado | Observação |
|---|---|---|
| pergunta | ok | `/loop-engineer:loop` reconhecido; respondeu citando src/verifySignature.js; só `.loop/` alterado; 1 branch |
| busca de bugs | ok | tabela Confiança/Local/Problema/Cenário (11 bugs); nenhum arquivo fora de `.loop/`; report.md criado |
| tarefa pequena | ok | branch `feat/2026-11-29-health-endpoint`; commits test:, feat:, fix:, docs:; 23/23 testes; verifier e reviewer rodaram (reviewer reprovou 1ª vez, corrigido, aprovou); seção "Descrição para o PR" presente. Nenhuma correção de referência necessária |
