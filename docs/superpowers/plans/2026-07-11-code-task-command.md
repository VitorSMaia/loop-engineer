# /code-task Command Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Substituir o orquestrador `loop-engineer` (gatilho por linguagem natural) pelo slash command `/code-task <link-jira>`, que detecta tipo automaticamente, apresenta 3 abordagens (único gate) e roda o resto do fluxo (testes → implementação → validação cruzada com auto-correção → documentação → retenção de conhecimento) sem paradas adicionais.

**Architecture:** `commands/code-task.md` é o novo entry point. Aciona as skills já existentes (`jira-analyze`, `fix-investigate`, `branch-setup`, `test-validate`, `fix-implement`, `task-artifacts`) — cinco delas ganham ajustes pontuais, `branch-setup` e `fix-implement` ficam como estão. `skills/loop-engineer/` é removida.

**Tech Stack:** Markdown (skills/commands/templates), Cursor/Claude Code Agent Skills

## Global Constraints

- Entrada do comando: só o link do Jira — sem `Tipo`/`Projeto` no input
- Tipo (bug/feature) é auto-detectado (campo Issue Type → heurística → pergunta só se ambíguo)
- Projeto = workspace aberto. Sem `../nome`, sem pasta-irmã
- Único gate do fluxo: escolha entre exatamente 3 abordagens, em `fix-investigate`
- Loop de auto-correção entre `fix-implement` e Massa de Teste 2: máx. 5 ciclos, contados em `session.md` (`ciclo_correcao`)
- Armazenamento: `{projeto}/.cursor/tasks/DEV-{ID}/session.md|task-report.md|jira-comment.md` + `{projeto}/.cursor/patterns.md` (append-only). Não usa mais `LoopEngineer/memory/sessions/` nem `LoopEngineer/memory/decisions/` para este fluxo
- Testes novos: nunca commitados
- Branches: `bugfix/DEV-{ID}-{slug}` ou `feature/DEV-{ID}-{slug}` a partir de `main` (sem mudança)

---

## File Map

```
LoopEngineer/
├── commands/
│   └── code-task.md              # NOVO — entry point
├── skills/
│   ├── loop-engineer/             # REMOVIDA
│   ├── jira-analyze/SKILL.md      # ajustada
│   ├── fix-investigate/SKILL.md   # ajustada
│   ├── branch-setup/SKILL.md      # sem mudança
│   ├── test-validate/SKILL.md     # ajustada
│   ├── fix-implement/SKILL.md     # sem mudança
│   └── task-artifacts/SKILL.md    # ajustada
├── templates/
│   └── task-report.md             # ajustado (seção Rationale)
├── docs/superpowers/specs/2026-07-11-code-task-command-design.md   # já existe
└── README.md                      # ajustado
```

---

### Task 1: Ajustar skill `jira-analyze`

**Files:**
- Modify: `skills/jira-analyze/SKILL.md` (arquivo inteiro)

**Interfaces:**
- Consumes: link Jira passado por `commands/code-task.md` (Task 5)
- Produces: `.cursor/tasks/DEV-{ID}/session.md` com `tipo`, `jira_url`, `fase_atual: jira-analyze`, consumido por `fix-investigate` (Task 2)

- [ ] **Step 1: Substituir todo o conteúdo de `skills/jira-analyze/SKILL.md`**

```markdown
---
name: jira-analyze
description: >-
  Analisa tarefa Jira a partir do link informado pelo usuário. Detecta tipo
  (bug/feature) automaticamente, lê base .cursor/ do projeto antes de
  explorar código. Produz resumo, requisitos e escopo. Não pausa — segue
  direto para fix-investigate.
---

# Jira Analyze

## Entrada

- **Link Jira** (obrigatório) — ex.: `https://sua-empresa.atlassian.net/browse/DEV-1234`

Sem `Tipo` nem `Projeto` como input — tipo é detectado automaticamente (ver abaixo) e o projeto é sempre o workspace aberto (sem resolução `../{nome}`).

## Obter conteúdo da tarefa

### 1. Extrair DEV-ID do link

Regex na URL: `DEV-\d+` (ex.: `/browse/DEV-1234` → `DEV-1234`)

### 2. Verificar sessão existente

Antes de buscar o conteúdo, checar se `.cursor/tasks/DEV-{ID}/session.md` já existe e não está marcado `status: concluída`. Se existir:

- Perguntar ao usuário se quer retomar da `fase_atual` registrada ou começar do zero
- Se retomar: pular para a fase indicada, reaproveitando o que já está salvo em `session.md`
- Se começar do zero: sobrescrever `session.md`

### 3. Buscar conteúdo

1. Tentar acessar o link (fetch da página)
2. Extrair: título, descrição, critérios de aceite, passos para reproduzir, **Issue Type** (campo do Jira)
3. Se o fetch falhar (login, VPN, permissão):
   - Informar que não foi possível acessar o Jira automaticamente
   - Pedir ao usuário colar o **texto da tarefa** no chat
   - Continuar com o texto colado

### 4. Detectar tipo (bug/feature)

1. Campo **Issue Type** do Jira: "Bug" → `bugfix`; "Story"/"Task"/outros → `feature`
2. Se o fetch falhou ou o campo não veio claro: heurística no título/descrição — palavras como "erro", "corrigir", "não funciona", "falha" → `bugfix`; caso contrário → `feature`
3. Se ainda ambíguo: perguntar ao usuário antes de prosseguir para `fix-investigate`

### 5. Criar/atualizar sessão

Criar `.cursor/tasks/DEV-{ID}/session.md`:

```markdown
# Sessão DEV-{ID}
- jira_url: {url}
- tipo: bugfix|feature
- fase_atual: jira-analyze
- branch: null
- abordagem_escolhida: null
- ciclo_correcao: 0
- atualizado: {ISO8601}
```

## Ordem de leitura do projeto (OBRIGATÓRIA)

1. `.cursor/index.md`
2. `.cursor/project.md`
3. `.cursor/integrations.md`
4. `.cursor/development.md`
5. `.cursor/architecture.md`
6. `.cursor/conventions.md`

Essa é a única leitura desses arquivos no fluxo — `fix-investigate` e `test-validate` reaproveitam este contexto, não releem.

## Extrair da tarefa

- **DEV-ID:** do link ou regex `DEV-\d+` no conteúdo
- **Título:** campo Summary/Título ou `<title>` da página
- **Descrição, critérios de aceite, passos para reproduzir** (bugs)

## Saída (apresentar ao usuário)

```markdown
## Entendimento — DEV-{ID}

**Link:** {jira_url}
**Tipo:** bugfix | feature (detectado automaticamente)
**Título:** {title}

### Resumo
{2-3 frases}

### Requisitos
1. ...

### Já implementado (de development.md)
- {o que existe e é relevante}

### Escopo estimado
- Arquivos/módulos prováveis: {lista de architecture.md}
```

## Sem gate

Ao terminar, seguir **direto** para `fix-investigate` — não pausar aqui. O único gate do fluxo `/code-task` é depois de `fix-investigate`.

## Regras

- Não criar branch
- Não alterar código
- Não explorar código se `.cursor/development.md` já responde
- Link Jira é a entrada padrão; texto colado é fallback quando o fetch falhar
```

- [ ] **Step 2: Verificar que o gate próprio foi removido e a detecção de tipo está presente**

```bash
grep -c "^## Gate$" skills/jira-analyze/SKILL.md
grep -c "Detectar tipo" skills/jira-analyze/SKILL.md
grep -c '\.cursor/tasks/DEV-{ID}/session\.md' skills/jira-analyze/SKILL.md
```

Expected: primeiro comando → `0` (sem seção "## Gate"); segundo e terceiro → `1` ou mais

- [ ] **Step 3: Commit**

```bash
git add skills/jira-analyze/SKILL.md
git commit -m "feat(jira-analyze): auto-detect type, drop own gate, session moves to project"
```

---

### Task 2: Ajustar skill `fix-investigate`

**Files:**
- Modify: `skills/fix-investigate/SKILL.md` (arquivo inteiro)

**Interfaces:**
- Consumes: entendimento de `jira-analyze` (Task 1), `.cursor/patterns.md` se existir (produzido por Task 4)
- Produces: `abordagem_escolhida` em `session.md`, consumido por `branch-setup` e `fix-implement` via `commands/code-task.md` (Task 5)

- [ ] **Step 1: Substituir todo o conteúdo de `skills/fix-investigate/SKILL.md`**

```markdown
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
```

- [ ] **Step 2: Verificar que exige exatamente 3 abordagens e mantém o gate**

```bash
grep -c "exatamente 3" skills/fix-investigate/SKILL.md
grep -c "^## Gate$" skills/fix-investigate/SKILL.md
grep -c "Viabilidade" skills/fix-investigate/SKILL.md
```

Expected: todos `1` ou mais

- [ ] **Step 3: Commit**

```bash
git add skills/fix-investigate/SKILL.md
git commit -m "feat(fix-investigate): require exactly 3 approaches with viability verdict"
```

---

### Task 3: Ajustar skill `test-validate`

**Files:**
- Modify: `skills/test-validate/SKILL.md` (arquivo inteiro)

**Interfaces:**
- Consumes: critérios de aceite de `jira-analyze` (Task 1), `abordagem_escolhida` (Task 2), implementação de `fix-implement`
- Produces: `ciclo_correcao` em `session.md`, lido/incrementado a cada volta do loop; sinaliza para `commands/code-task.md` (Task 5) quando seguir para `task-artifacts` ou voltar para `fix-implement`

- [ ] **Step 1: Substituir todo o conteúdo de `skills/test-validate/SKILL.md`**

```markdown
---
name: test-validate
description: >-
  Detecta framework de testes. Fase Massa 1 (antes da implementação):
  testes dos critérios de aceite do ticket. Fase Massa 2 (depois):
  edge cases com auto-correção junto com fix-implement, até 5 ciclos.
---

# Test Validate

## Detecção de framework

| Sinal no projeto | Framework | Comando típico |
|-------------------|-----------|-----------------|
| `*.csproj` + pasta `*Tests*` | xUnit/NUnit/MSTest | `dotnet test` |
| `package.json` → jest | Jest | `npm test` ou `npx jest` |
| `package.json` → vitest | Vitest | `npx vitest run` |
| `pyproject.toml` / `pytest.ini` | pytest | `pytest` |
| `pom.xml` | JUnit/Maven | `mvn test` |
| `build.gradle` | JUnit/Gradle | `./gradlew test` |
| `composer.json` → phpunit | PHPUnit | `./vendor/bin/phpunit` |

Ler também `.cursor/conventions.md` para comando exato.

## Massa de Teste 1 (antes da implementação)

1. Rodar testes existentes da área afetada (se existirem)
2. Escrever testes que cobrem **cada critério de aceite** listado na saída de `jira-analyze` — mesmo que já existam testes parecidos, garantir que os critérios específicos do ticket estão cobertos
3. Rodar os testes novos — devem **falhar** (bug ainda presente) ou **confirmar ausência** (feature ainda não existe)
4. Manter arquivos **unstaged** — `git status` deve mostrá-los como untracked ou modified unstaged
5. **NUNCA** `git add` nos testes novos
6. Atualizar `session.md`: `fase_atual: test-validate-massa1`

## Massa de Teste 2 (depois da implementação — loop de auto-correção)

1. Re-rodar a Massa de Teste 1 — devem passar agora
2. Escrever um **segundo grupo de testes**, com valores diferentes dos da Massa 1: casos de borda, entradas vazias, valores extremos/negativos/muito grandes
3. Rodar Massa 1 + Massa 2 juntas
4. Se **todas passarem**: seguir para `task-artifacts`
5. Se **alguma falhar**:
   - Incrementar `ciclo_correcao` em `session.md`
   - Se `ciclo_correcao <= 5`: voltar para `fix-implement` com a lista de falhas, repetir a partir do passo 1 desta seção
   - Se `ciclo_correcao > 5`: **parar o loop**, mostrar o histórico de tentativas e as falhas atuais, pedir intervenção manual — não gerar artefatos finais

## Sem framework detectado

- Não inventar testes
- Gerar apenas guia manual detalhado em `test-guide.md`

## Saída

```markdown
## Testes — DEV-{ID}

- **Framework:** {name}
- **Comando:** `{cmd}`
- **Massa 1:** {N} passando, {M} falhando
- **Massa 2:** {N} passando, {M} falhando
- **Ciclos de auto-correção:** {ciclo_correcao}/5
- **Novos testes (não commitados):** {files}
```
```

- [ ] **Step 2: Verificar Massa 1, Massa 2 e teto de 5 ciclos**

```bash
grep -c "Massa de Teste 1" skills/test-validate/SKILL.md
grep -c "Massa de Teste 2" skills/test-validate/SKILL.md
grep -c "ciclo_correcao <= 5" skills/test-validate/SKILL.md
grep -c "ciclo_correcao > 5" skills/test-validate/SKILL.md
```

Expected: todos `1` ou mais

- [ ] **Step 3: Commit**

```bash
git add skills/test-validate/SKILL.md
git commit -m "feat(test-validate): split into Massa 1/2 with 5-cycle auto-correction loop"
```

---

### Task 4: Ajustar template `task-report.md` e skill `task-artifacts`

**Files:**
- Modify: `templates/task-report.md` (arquivo inteiro)
- Modify: `skills/task-artifacts/SKILL.md` (arquivo inteiro)

**Interfaces:**
- Consumes: `abordagem_escolhida` (Task 2), resultado de testes (Task 3)
- Produces: `.cursor/patterns.md`, consumido por `fix-investigate` (Task 2) em tarefas futuras

- [ ] **Step 1: Substituir todo o conteúdo de `templates/task-report.md`**

```markdown
# Relatório — DEV-{ID}: {TITLE}

**Tipo:** {bugfix|feature}
**Branch:** {BRANCH}
**Data:** {DATE}
**Status:** concluído

## Resumo
{SUMMARY}

## Problema / Requisito
{REQUIREMENT}

## Abordagens avaliadas

| Opção | Impacto | Escolhida |
|-------|---------|-----------|
| | | |

## Rationale
{Justificativa técnica: por que a opção escolhida venceu as outras 2 — trade-offs considerados, riscos descartados}

## Implementação

| Arquivo | Alteração |
|---------|-----------|
| | |

## Testes
- **Massa 1 (critérios de aceite):** `{COMMAND}` → {RESULT}
- **Massa 2 (edge cases):** `{COMMAND}` → {RESULT}
- **Ciclos de auto-correção:** {N}/5
- **Novos (não commitados):** {FILES}
- **Manual:** ver test-guide.md

## Observações
{NOTES}
```

- [ ] **Step 2: Substituir todo o conteúdo de `skills/task-artifacts/SKILL.md`**

```markdown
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
```

- [ ] **Step 3: Verificar Rationale e retenção de conhecimento**

```bash
grep -c "^## Rationale$" templates/task-report.md
grep -c "patterns.md" skills/task-artifacts/SKILL.md
grep -c "3 regras ou padrões" skills/task-artifacts/SKILL.md
```

Expected: todos `1` ou mais

- [ ] **Step 4: Commit**

```bash
git add templates/task-report.md skills/task-artifacts/SKILL.md
git commit -m "feat(task-artifacts): add rationale section and patterns.md knowledge retention"
```

---

### Task 5: Criar comando `/code-task`

**Files:**
- Create: `commands/code-task.md`

**Interfaces:**
- Consumes: skills ajustadas nas Tasks 1-4, `branch-setup` e `fix-implement` sem mudança
- Produces: entry point invocável como `/code-task <link-jira>`

- [ ] **Step 1: Criar diretório `commands/`**

```bash
mkdir -p commands
```

- [ ] **Step 2: Criar `commands/code-task.md`**

```markdown
---
name: code-task
description: >-
  Slash command /code-task <link-jira>. Substitui o loop-engineer:
  recebe só o link do Jira, detecta tipo automaticamente, apresenta 3
  abordagens (único gate) e roda testes + implementação + validação
  cruzada em loop de auto-correção até documentar e reter aprendizados.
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

Passos 4-8 rodam **sem pausa** depois do gate do passo 2 (exceto se o loop de auto-correção estourar 5 ciclos, ou se `branch-setup` encontrar branch duplicada).

## Sessão (`.cursor/tasks/DEV-{ID}/session.md`)

Cada skill lê/atualiza este arquivo. Se `jira-analyze` encontrar uma sessão incompleta para o mesmo DEV-ID, ela pergunta se retoma da `fase_atual` salva em vez de começar do zero.

## Regras globais

- Ler `.cursor/` do projeto ANTES de explorar código
- Respeitar o gate do passo 2 — nunca pular a escolha entre as 3 abordagens
- Não commitar, não pushar, não postar no Jira
- Projeto = workspace aberto; não pedir nem resolver caminho de projeto-irmão
```

- [ ] **Step 3: Verificar que o comando referencia as 6 skills e o único gate**

```bash
for s in jira-analyze fix-investigate branch-setup test-validate fix-implement task-artifacts; do
  grep -c "$s" commands/code-task.md
done
grep -c "GATE (única pausa)" commands/code-task.md
```

Expected: cada skill aparece pelo menos `1` vez; gate `1`

- [ ] **Step 4: Commit**

```bash
git add commands/code-task.md
git commit -m "feat: add /code-task slash command as new entry point"
```

---

### Task 6: Remover `loop-engineer` e atualizar `README.md`

**Files:**
- Delete: `skills/loop-engineer/`
- Modify: `README.md`

**Interfaces:**
- Consumes: Task 5 (`commands/code-task.md` já existe)

- [ ] **Step 1: Remover a skill aposentada**

```bash
rm -rf skills/loop-engineer
```

- [ ] **Step 2: Substituir a seção "Executar tarefa" do `README.md`**

Localizar o bloco atual (linhas ~51-67, do cabeçalho `## Executar tarefa` até a linha antes de `## Skills`) e substituir por:

```markdown
## Executar tarefa

Abra o microserviço-alvo no Cursor/Claude Code (workspace = projeto) e rode:

```
/code-task https://sua-empresa.atlassian.net/browse/DEV-1234
```

Só o link é necessário — tipo (bug/feature) é detectado automaticamente. O comando para uma única vez, para você escolher entre 3 abordagens propostas; o resto (testes, implementação, validação cruzada, documentação) roda sozinho.
```

- [ ] **Step 3: Substituir a tabela da seção `## Skills` do `README.md`**

Remover a linha `| loop-engineer | Orquestrador |` e adicionar uma seção `## Comandos` acima da tabela de skills:

```markdown
## Comandos

| Comando | Função |
|---------|--------|
| `/code-task <link-jira>` | Entry point — orquestra o fluxo completo |

## Skills

| Skill | Função |
|-------|--------|
| project-knowledge | Onboarding do MS |
| jira-analyze | Análise via link Jira + detecção de tipo |
| fix-investigate | Viabilidade + 3 abordagens (único gate) |
| branch-setup | Branch bugfix/feature |
| test-validate | Massa 1 (antes) + Massa 2 (edge cases, auto-correção) |
| fix-implement | Implementação |
| task-artifacts | Docs + rationale + comentário Jira + patterns.md |
```

- [ ] **Step 4: Verificar que loop-engineer sumiu e /code-task aparece**

```bash
ls skills/ | grep -c loop-engineer
grep -c "/code-task" README.md
grep -c "loop-engineer" README.md
```

Expected: primeiro comando → `0`; segundo → `1` ou mais; terceiro → `0`

- [ ] **Step 5: Commit**

```bash
git add -u skills/loop-engineer README.md
git commit -m "chore: retire loop-engineer skill in favor of /code-task command"
```

---

### Task 7: Smoke test manual do fluxo completo

**Files:**
- Test: `commands/code-task.md` + skills ajustadas (sem projeto real)

- [ ] **Step 1: Checklist de arquivos**

```bash
ls commands/code-task.md
ls skills/*/SKILL.md
ls skills/ | grep -c loop-engineer
```

Expected: `commands/code-task.md` existe; 6 SKILL.md listados (`jira-analyze`, `fix-investigate`, `branch-setup`, `test-validate`, `fix-implement`, `task-artifacts`) + `project-knowledge` = 7 total; `loop-engineer` → `0`

- [ ] **Step 2: Simular projeto-alvo e trilhar o caminho de armazenamento**

```bash
mkdir -p /tmp/code-task-smoke/.cursor/tasks/DEV-9999
cd /tmp/code-task-smoke

cat > .cursor/tasks/DEV-9999/session.md <<'EOF'
# Sessão DEV-9999
- jira_url: https://example.atlassian.net/browse/DEV-9999
- tipo: bugfix
- fase_atual: fix-investigate
- branch: bugfix/DEV-9999-exemplo
- abordagem_escolhida: B
- ciclo_correcao: 2
- atualizado: 2026-07-11T12:00:00Z
EOF

echo "# Padrões e Aprendizados" > .cursor/patterns.md
echo "" >> .cursor/patterns.md
echo "## DEV-9999 — 2026-07-11" >> .cursor/patterns.md
echo "1. Exemplo de aprendizado" >> .cursor/patterns.md

ls .cursor/tasks/DEV-9999/
cat .cursor/patterns.md
```

Expected: `session.md` listado; `patterns.md` mostra o cabeçalho + entrada `DEV-9999`

- [ ] **Step 3: Checklist de spec**

| Critério do spec (`2026-07-11-code-task-command-design.md`) | Verificado |
|---|---|
| `/code-task <link>` sem bloco de texto colado | |
| Tipo auto-detectado (sem input manual) | |
| Único gate — escolha entre 3 abordagens | |
| Massa 1 antes da implementação | |
| Massa 2 depois, com auto-correção (teto 5 ciclos) | |
| Rationale no relatório final | |
| `.cursor/patterns.md` recebe 3 aprendizados por tarefa | |
| Sessão retomável sem comando separado | |
| `loop-engineer` removida | |

- [ ] **Step 4: Limpar**

```bash
rm -rf /tmp/code-task-smoke
```

Anotar no PR ou num comentário se algum item do checklist falhou.

---

## Self-Review

| Spec Section | Task |
|---|---|
| Entrada só o link, tipo auto-detectado | Task 1 |
| Workspace = projeto, sem `../nome` | Tasks 1, 5, 6 |
| Único gate (3 abordagens) | Tasks 2, 5 |
| `branch-setup` sem mudança | Task 5 (referenciado, não modificado) |
| Massa 1 / Massa 2 + auto-correção 5 ciclos | Task 3 |
| `fix-implement` sem mudança, reusada no loop | Task 5 (referenciado) |
| Rationale no relatório | Task 4 |
| Retenção de conhecimento (`patterns.md`) | Task 4 |
| Armazenamento em `{projeto}/.cursor/tasks/DEV-{ID}/` | Tasks 1, 3, 4 |
| Sessão retomável | Tasks 1, 5 |
| `loop-engineer` aposentada | Task 6 |
| Critérios de sucesso 1-8 do spec | Task 7 (checklist) |

**Placeholder scan:** nenhum TBD encontrado — todo conteúdo de skill/template/command está completo, não resumido.

**Type/field consistency:** `fase_atual`, `abordagem_escolhida`, `ciclo_correcao`, `status` usados com os mesmos nomes em `jira-analyze`, `fix-investigate`, `test-validate`, `task-artifacts` e `commands/code-task.md`.

---

## Execution Handoff

Plan complete and saved to `docs/superpowers/plans/2026-07-11-code-task-command.md`.
