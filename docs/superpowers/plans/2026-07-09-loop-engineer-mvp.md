# LoopEngineer MVP Implementation Plan

> Documentação estática para humanos/planejamento — nenhuma skill lê este arquivo em runtime. Não referenciar a partir de `skills/`.

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Entregar o framework LoopEngineer com 8 skills, templates de conhecimento por microserviço, bootstrap, memória de ecossistema e fluxo Jira completo.

**Architecture:** Orquestrador `loop-engineer` invoca skills modulares por fase. Cada microserviço mantém base `.cursor/` local; LoopEngineer centraliza skills, templates e mapa do ecossistema. Agente lê `.cursor/` antes de explorar código.

**Tech Stack:** Markdown (skills/templates), Bash (bootstrap), Git, Cursor Agent Skills

## Global Constraints

- Branches: `bugfix/DEV-{ID}-{slug}` ou `feature/DEV-{ID}-{slug}` a partir de `main`
- Tipo de tarefa (bug/feature): informado explicitamente pelo usuário — não inferir no MVP
- Testes novos criados antes do fix: **nunca commitados**
- Sem worktree, sem MCP Jira, sem commits/push automáticos no MVP
- Slug: kebab-case, máx. 40 caracteres, sem acentos
- `.cursor/` de conhecimento: commitável; `tasks/` opcional no `.gitignore`
- Skills em `LoopEngineer/skills/{nome}/SKILL.md` com frontmatter YAML

---

## File Map

```
LoopEngineer/
├── skills/
│   ├── loop-engineer/SKILL.md
│   ├── jira-analyze/SKILL.md
│   ├── branch-setup/SKILL.md
│   ├── fix-investigate/SKILL.md
│   ├── test-validate/SKILL.md
│   ├── fix-implement/SKILL.md
│   ├── task-artifacts/SKILL.md
│   └── project-knowledge/SKILL.md
├── templates/
│   ├── bug-task.md
│   ├── feature-task.md
│   ├── task-report.md
│   ├── test-guide.md
│   ├── jira-comment.md
│   ├── project-index.md
│   ├── project-identity.md
│   ├── project-architecture.md
│   ├── project-integrations.md
│   ├── project-environment.md
│   ├── project-development.md
│   ├── project-conventions.md
│   ├── ecosystem-map.md
│   └── ecosystem-dependencies.md
├── memory/
│   ├── sessions/.gitkeep
│   ├── decisions/.gitkeep
│   ├── patterns/.gitkeep
│   └── ecosystem/
│       ├── microservices-map.md
│       └── dependencies.md
├── bootstrap/
│   └── init-project.sh
├── .gitignore
└── README.md
```

---

### Task 1: Scaffold de diretórios e gitignore

**Files:**
- Create: `memory/sessions/.gitkeep`, `memory/decisions/.gitkeep`, `memory/patterns/.gitkeep`
- Create: `memory/ecosystem/` (preenchido na Task 3)
- Create: `skills/`, `templates/`, `bootstrap/`
- Create: `.gitignore`
- Modify: `README.md` (seção estrutura — na Task 10)

**Interfaces:**
- Produces: estrutura de pastas vazia pronta para receber arquivos

- [ ] **Step 1: Criar diretórios**

```bash
cd LoopEngineer
mkdir -p skills templates bootstrap memory/sessions memory/decisions memory/patterns memory/ecosystem
touch memory/sessions/.gitkeep memory/decisions/.gitkeep memory/patterns/.gitkeep
```

- [ ] **Step 2: Criar `.gitignore`**

```gitignore
# Sessões ativas são locais — não versionar estado temporário
memory/sessions/*.md
!memory/sessions/.gitkeep

# OS
.DS_Store
Thumbs.db
```

- [ ] **Step 3: Verificar estrutura**

```bash
find . -type d | sort
```

Expected: `skills`, `templates`, `bootstrap`, `memory/sessions`, `memory/decisions`, `memory/patterns`, `memory/ecosystem`

- [ ] **Step 4: Commit**

```bash
git add .gitignore memory/
git commit -m "chore: scaffold LoopEngineer directory structure"
```

---

### Task 2: Templates de conhecimento do projeto

**Files:**
- Create: `templates/project-index.md`
- Create: `templates/project-identity.md`
- Create: `templates/project-architecture.md`
- Create: `templates/project-integrations.md`
- Create: `templates/project-environment.md`
- Create: `templates/project-development.md`
- Create: `templates/project-conventions.md`

**Interfaces:**
- Produces: templates copiados por `bootstrap/init-project.sh` para `projeto/.cursor/`

- [ ] **Step 1: Criar `templates/project-index.md`**

```markdown
# {{SERVICE_NAME}} — Índice

> Manifest do microserviço. O agente deve ler este arquivo primeiro.

| Arquivo | Resumo |
|---------|--------|
| [project.md](project.md) | Identidade, stack, responsabilidade |
| [architecture.md](architecture.md) | Módulos, camadas, diretórios |
| [integrations.md](integrations.md) | Serviços e APIs consumidas |
| [environment.md](environment.md) | Ambientes, portas, configs |
| [development.md](development.md) | O que já está implementado |
| [conventions.md](conventions.md) | Padrões de código |

**Última atualização:** {{DATE}}
**Stack:** {{STACK}}
```

- [ ] **Step 2: Criar `templates/project-identity.md`**

```markdown
# {{SERVICE_NAME}}

## Identidade

| Campo | Valor |
|-------|-------|
| Nome | {{SERVICE_NAME}} |
| Repositório | {{REPO_PATH}} |
| Stack | {{STACK}} |
| Responsabilidade | {{RESPONSIBILITY}} |

## Propósito

{{DESCRIPTION}}

## Escopo

O que este serviço **faz**:
-

O que este serviço **não faz**:
-
```

- [ ] **Step 3: Criar `templates/project-architecture.md`**

```markdown
# Arquitetura — {{SERVICE_NAME}}

## Estrutura de diretórios

```
{{DIRECTORY_TREE}}
```

## Módulos principais

| Módulo | Caminho | Responsabilidade |
|--------|---------|-------------------|
| | | |

## Camadas

- **Apresentação/API:**
- **Domínio:**
- **Infraestrutura:**
- **Persistência:**

## Pontos de entrada

| Tipo | Caminho/Arquivo | Descrição |
|------|-----------------|-----------|
| | | |
```

- [ ] **Step 4: Criar `templates/project-integrations.md`**

```markdown
# Integrações — {{SERVICE_NAME}}

## Microserviços consumidos

| Serviço | Protocolo | Endpoint/Base URL | Uso |
|---------|-----------|-------------------|-----|
| | HTTP/gRPC | | |

## Bancos de dados

| Banco | Tipo | Uso |
|-------|------|-----|
| | | |

## Filas / Mensageria

| Fila/Topic | Direção | Uso |
|------------|---------|-----|
| | produtor/consumidor | |

## APIs externas

| API | Uso |
|-----|-----|
| | |
```

- [ ] **Step 5: Criar `templates/project-environment.md`**

```markdown
# Ambiente — {{SERVICE_NAME}}

> Nunca incluir secrets, tokens ou senhas neste arquivo.

## Ambientes

| Ambiente | URL/Host | Porta | Observações |
|----------|----------|-------|-------------|
| local | localhost | | |
| homolog | | | |
| produção | | | |

## Variáveis de ambiente (nomes apenas)

| Variável | Descrição |
|----------|-----------|
| | |

## Como rodar localmente

```bash
# preencher após análise do projeto
```
```

- [ ] **Step 6: Criar `templates/project-development.md`**

```markdown
# Desenvolvimento — {{SERVICE_NAME}}

> Registro do que já está implementado. Atualizado após cada tarefa concluída.

## Endpoints / APIs

| Método | Rota | Descrição | Status |
|--------|------|-----------|--------|
| | | | implementado |

## Features / Módulos

| Feature | Caminho | Descrição |
|---------|---------|-----------|
| | | |

## Histórico de alterações

<!-- Append-only: cada entrada = data + DEV-ID + resumo -->

| Data | DEV-ID | Resumo |
|------|--------|--------|
| | | |
```

- [ ] **Step 7: Criar `templates/project-conventions.md`**

```markdown
# Convenções — {{SERVICE_NAME}}

## Nomenclatura

- Arquivos:
- Classes/Types:
- Variáveis:
- Branches: `bugfix/DEV-{ID}-{slug}` | `feature/DEV-{ID}-{slug}`

## Padrões de código

-

## Testes

- Framework:
- Localização dos testes:
- Comando para rodar:

## Commits

- Padrão de mensagem:
```

- [ ] **Step 8: Commit**

```bash
git add templates/project-*.md
git commit -m "feat: add project knowledge base templates"
```

---

### Task 3: Templates de tarefa, ecossistema e seeds de memória

**Files:**
- Create: `templates/bug-task.md`, `templates/feature-task.md`
- Create: `templates/task-report.md`, `templates/test-guide.md`, `templates/jira-comment.md`
- Create: `templates/ecosystem-map.md`, `templates/ecosystem-dependencies.md`
- Create: `memory/ecosystem/microservices-map.md`, `memory/ecosystem/dependencies.md`

**Interfaces:**
- Consumes: Task 1 (memory/ecosystem/ exists)
- Produces: templates de artefatos + mapa inicial do ecossistema

- [ ] **Step 1: Criar `templates/bug-task.md`**

```markdown
# Bug de Sustentação — DEV-{ID}

## Contexto
- **Título:** {TITLE}
- **Descrição:** {DESCRIPTION}
- **Comportamento atual:** {ACTUAL}
- **Comportamento esperado:** {EXPECTED}

## Análise
- [ ] Causa raiz identificada
- [ ] Soluções existentes no código verificadas
- [ ] Impacto das alternativas avaliado

## Solução escolhida
- **Abordagem:**
- **Justificativa (menor impacto):**
- **Arquivos alterados:**
```

- [ ] **Step 2: Criar `templates/feature-task.md`**

```markdown
# Feature — DEV-{ID}

## Contexto
- **Título:** {TITLE}
- **Descrição:** {DESCRIPTION}
- **Critérios de aceite:**

## Análise
- [ ] Requisitos mapeados
- [ ] Impacto em integrações verificado
- [ ] Escopo definido

## Solução escolhida
- **Abordagem:**
- **Justificativa:**
- **Arquivos alterados:**
```

- [ ] **Step 3: Criar `templates/task-report.md`**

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

## Análise de impacto

| Opção | Impacto | Escolhida |
|-------|---------|-----------|
| | | |

## Implementação

| Arquivo | Alteração |
|---------|-----------|
| | |

## Testes
- **Automatizados:** `{COMMAND}` → {RESULT}
- **Novos (não commitados):** {FILES}
- **Manual:** ver test-guide.md

## Observações
{NOTES}
```

- [ ] **Step 4: Criar `templates/test-guide.md`**

```markdown
# Guia de Teste — DEV-{ID}

## Pré-requisitos
- Branch: `{BRANCH}`
- Ambiente: {ENVIRONMENT}

## Testes automatizados

```bash
{COMMAND}
```

**Resultado esperado:** todos passando

## Testes manuais

### Cenário 1: {NAME}
1. {STEP}
**Resultado esperado:** {EXPECTED}

### Cenário 2: Regressão
1. {STEP}
**Resultado esperado:** {EXPECTED}
```

- [ ] **Step 5: Criar `templates/jira-comment.md`**

```markdown
h3. Resolução — DEV-{ID}

*Branch:* {BRANCH}
*Status:* Pronto para revisão

h4. O que foi feito
* {BULLET_1}
* {BULLET_2}

h4. Causa / Escopo
{CAUSE_OR_SCOPE}

h4. Como testar
# {MANUAL_STEP_1}
# {MANUAL_STEP_2}

h4. Testes automatizados
{COMMAND} — {N} testes passando

h4. Observações
{NOTES}
```

- [ ] **Step 6: Criar `templates/ecosystem-map.md` e seed**

Copiar conteúdo para `memory/ecosystem/microservices-map.md`:

```markdown
# Mapa de Microserviços

> Atualizar ao registrar cada microserviço via skill `project-knowledge`.

| Serviço | Pasta | Responsabilidade | Depende de |
|---------|-------|------------------|------------|
| | | | |
```

- [ ] **Step 7: Criar `templates/ecosystem-dependencies.md` e seed**

Copiar para `memory/ecosystem/dependencies.md`:

```markdown
# Matriz de Dependências

| De → Para | Protocolo | Descrição |
|-----------|-----------|-----------|
| | | |
```

- [ ] **Step 8: Commit**

```bash
git add templates/ memory/ecosystem/
git commit -m "feat: add task, ecosystem templates and memory seeds"
```

---

### Task 4: Script bootstrap `init-project.sh`

**Files:**
- Create: `bootstrap/init-project.sh`

**Interfaces:**
- Consumes: templates de `templates/project-*.md` (Task 2)
- Produces: script que cria `projeto/.cursor/` completo

- [ ] **Step 1: Criar `bootstrap/init-project.sh`**

```bash
#!/usr/bin/env bash
set -euo pipefail

if [ $# -lt 1 ]; then
  echo "Uso: init-project.sh <caminho-do-projeto> [nome-do-servico]"
  exit 1
fi

PROJECT_DIR="$(cd "$1" && pwd)"
SERVICE_NAME="${2:-$(basename "$PROJECT_DIR")}"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
LOOP_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
TEMPLATE_DIR="$LOOP_ROOT/templates"
CURSOR_DIR="$PROJECT_DIR/.cursor"
DATE="$(date +%Y-%m-%d)"

mkdir -p "$CURSOR_DIR/tasks"

copy_template() {
  local src="$1"
  local dest="$2"
  sed -e "s/{{SERVICE_NAME}}/$SERVICE_NAME/g" \
      -e "s/{{DATE}}/$DATE/g" \
      -e "s/{{STACK}}/a definir/g" \
      -e "s/{{REPO_PATH}}/$PROJECT_DIR/g" \
      -e "s/{{RESPONSIBILITY}}/a definir/g" \
      -e "s/{{DESCRIPTION}}/a definir/g" \
      -e "s/{{DIRECTORY_TREE}}/./g" \
      "$src" > "$dest"
}

copy_template "$TEMPLATE_DIR/project-index.md"        "$CURSOR_DIR/index.md"
copy_template "$TEMPLATE_DIR/project-identity.md"     "$CURSOR_DIR/project.md"
copy_template "$TEMPLATE_DIR/project-architecture.md" "$CURSOR_DIR/architecture.md"
copy_template "$TEMPLATE_DIR/project-integrations.md" "$CURSOR_DIR/integrations.md"
copy_template "$TEMPLATE_DIR/project-environment.md"    "$CURSOR_DIR/environment.md"
copy_template "$TEMPLATE_DIR/project-development.md"  "$CURSOR_DIR/development.md"
copy_template "$TEMPLATE_DIR/project-conventions.md"  "$CURSOR_DIR/conventions.md"

touch "$CURSOR_DIR/tasks/.gitkeep"

echo "✓ Base .cursor/ criada em $CURSOR_DIR"
echo "  Próximo passo: invocar skill project-knowledge para preencher os arquivos"
```

- [ ] **Step 2: Tornar executável e testar localmente**

```bash
chmod +x bootstrap/init-project.sh
mkdir -p /tmp/test-ms
./bootstrap/init-project.sh /tmp/test-ms ms-test
ls /tmp/test-ms/.cursor/
```

Expected: `index.md project.md architecture.md integrations.md environment.md development.md conventions.md tasks/`

- [ ] **Step 3: Commit**

```bash
git add bootstrap/init-project.sh
git commit -m "feat: add bootstrap script for project .cursor/ scaffold"
```

---

### Task 5: Skill `project-knowledge`

**Files:**
- Create: `skills/project-knowledge/SKILL.md`

**Interfaces:**
- Consumes: `bootstrap/init-project.sh`, templates, `memory/ecosystem/microservices-map.md`
- Produces: skill invocável para onboarding de microserviços

- [ ] **Step 1: Criar `skills/project-knowledge/SKILL.md`**

```markdown
---
name: project-knowledge
description: >-
  Cria ou enriquece a base de conhecimento .cursor/ de um microserviço.
  Use ao registrar um projeto novo no ecossistema ou para atualizar
  documentação consolidada após análise do código.
---

# Project Knowledge

## Quando usar

- Novo microserviço sendo adicionado ao ecossistema
- Base `.cursor/` existe mas está com placeholders "a definir"
- Usuário pede "registrar projeto", "documentar microserviço", "preencher .cursor"

## Pré-requisitos

- Caminho do projeto informado
- `LoopEngineer/bootstrap/init-project.sh` já executado (ou `.cursor/` existe)

## Procedimento

### 1. Garantir scaffold

Se `.cursor/index.md` não existir:

```bash
/path/to/LoopEngineer/bootstrap/init-project.sh <projeto> [nome-servico]
```

### 2. Analisar o projeto (uma vez)

Ler estrutura real do código. Preencher:

| Arquivo | O que extrair |
|---------|---------------|
| `project.md` | stack, propósito, responsabilidade |
| `architecture.md` | árvore de diretórios (2 níveis), módulos, camadas |
| `integrations.md` | HTTP clients, connection strings, env vars de URLs |
| `environment.md` | portas, nomes de env vars (sem valores secretos) |
| `development.md` | endpoints, controllers, features implementadas |
| `conventions.md` | framework de testes, padrão de pastas, comando de teste |
| `index.md` | atualizar resumos de 1 linha por arquivo |

### 3. Registrar no ecossistema

Adicionar linha em `LoopEngineer/memory/ecosystem/microservices-map.md`:

```markdown
| {nome} | {caminho} | {responsabilidade} | {dependências} |
```

Atualizar `LoopEngineer/memory/ecosystem/dependencies.md` com relações encontradas.

### 4. Confirmar com usuário

Apresentar resumo do que foi documentado. Perguntar se algo está incorreto antes de considerar concluído.

## Regras

- Consolidar para consulta futura — não substituir leitura de código em tarefas ativas
- Nunca incluir secrets em `environment.md`
- Manter `development.md` factual — só o que existe, não o que deveria existir
```

- [ ] **Step 2: Commit**

```bash
git add skills/project-knowledge/
git commit -m "feat: add project-knowledge skill"
```

---

### Task 6: Skills de fase — `jira-analyze` e `branch-setup`

**Files:**
- Create: `skills/jira-analyze/SKILL.md`
- Create: `skills/branch-setup/SKILL.md`

**Interfaces:**
- Consumes: `.cursor/` do projeto alvo
- Produces: skills de análise e criação de branch

- [ ] **Step 1: Criar `skills/jira-analyze/SKILL.md`**

```markdown
---
name: jira-analyze
description: >-
  Analisa tarefa Jira colada manualmente. Lê base .cursor/ do projeto
  antes de explorar código. Produz resumo, requisitos e escopo.
---

# Jira Analyze

## Entrada

- Texto da tarefa Jira (colado pelo usuário)
- Tipo informado: `bug de sustentação` ou `feature`
- Caminho do projeto

## Ordem de leitura (OBRIGATÓRIA)

1. `{projeto}/.cursor/index.md`
2. `{projeto}/.cursor/project.md`
3. `{projeto}/.cursor/integrations.md`
4. `{projeto}/.cursor/development.md`
5. `{projeto}/.cursor/architecture.md`

Se `LoopEngineer/memory/ecosystem/microservices-map.md` existir e a tarefa mencionar outro serviço, ler também.

## Extrair da tarefa

- **DEV-ID:** regex `DEV-\d+`
- **Título:** primeira linha ou campo "Summary"/"Título"
- **Descrição, critérios de aceite, passos para reproduzir** (bugs)

## Saída (apresentar ao usuário)

```markdown
## Entendimento — DEV-{ID}

**Tipo:** bugfix | feature
**Título:** {title}

### Resumo
{2-3 frases}

### Requisitos
1. ...

### Já implementado (de development.md)
- {o que existe e é relevante}

### Escopo estimado
- Arquivos/módulos prováveis: {lista de architecture.md}

### Riscos / Ambiguidades
- {perguntas se houver}
```

## Gate

**Parar e aguardar aprovação explícita** ("ok", "aprovado", "pode seguir") antes de invocar `branch-setup`.

## Regras

- Não criar branch
- Não alterar código
- Não explorar código se `.cursor/development.md` já responde
```

- [ ] **Step 2: Criar `skills/branch-setup/SKILL.md`**

```markdown
---
name: branch-setup
description: >-
  Cria branch a partir de main com padrão bugfix/ ou feature/.
  Usa checkout normal, sem worktree.
---

# Branch Setup

## Entrada

- `DEV-{ID}` extraído da tarefa
- Tipo: `bug` → prefixo `bugfix/` | `feature` → prefixo `feature/`
- Título da tarefa (para gerar slug)
- Caminho do projeto (repo git)

## Gerar slug

1. Pegar título da tarefa
2. Remover acentos
3. Lowercase
4. Substituir espaços e caracteres especiais por `-`
5. Truncar em 40 caracteres
6. Remover `-` no início/fim

Exemplo: "Corrige login timeout" → `corrige-login-timeout`

## Branch final

```
{prefixo}DEV-{ID}-{slug}
```

Exemplo: `bugfix/DEV-1234-corrige-login-timeout`

## Comandos (executar no diretório do projeto)

```bash
git fetch origin main
git checkout main
git pull origin main
git checkout -b {branch}
git branch --show-current
```

## Branch já existe

Se `git checkout -b` falhar por branch existente:

1. Informar ao usuário
2. Perguntar: usar existente OU criar com sufixo `-v2`

## Regras

- Base sempre `main`
- Não commitar, não pushar
- Não usar worktree
- Confirmar branch ativa antes de prosseguir
```

- [ ] **Step 3: Commit**

```bash
git add skills/jira-analyze/ skills/branch-setup/
git commit -m "feat: add jira-analyze and branch-setup skills"
```

---

### Task 7: Skills de fase — `fix-investigate` e `fix-implement`

**Files:**
- Create: `skills/fix-investigate/SKILL.md`
- Create: `skills/fix-implement/SKILL.md`

- [ ] **Step 1: Criar `skills/fix-investigate/SKILL.md`**

```markdown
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

1. `{projeto}/.cursor/development.md` — algo similar já implementado?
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
```

- [ ] **Step 2: Criar `skills/fix-implement/SKILL.md`**

```markdown
---
name: fix-implement
description: >-
  Implementa solução aprovada com mudança mínima. Não commita.
---

# Fix Implement

## Pré-condição

Solução aprovada pelo usuário. Testes preparados (se aplicável).

## Procedimento

1. Implementar **somente** o escopo aprovado
2. Mudança mínima — sem refatoração fora do escopo
3. Listar cada arquivo alterado com resumo da mudança

## Saída

```markdown
## Implementação — DEV-{ID}

| Arquivo | Alteração |
|---------|-----------|
| | |

**Próximo passo:** re-rodar testes (skill test-validate)
```

## Regras

- Não commitar — usuário commita manualmente
- Não refatorar código adjacente
- Se encontrar bloqueio, parar e informar
```

- [ ] **Step 3: Commit**

```bash
git add skills/fix-investigate/ skills/fix-implement/
git commit -m "feat: add fix-investigate and fix-implement skills"
```

---

### Task 8: Skill `test-validate`

**Files:**
- Create: `skills/test-validate/SKILL.md`

- [ ] **Step 1: Criar `skills/test-validate/SKILL.md`**

```markdown
---
name: test-validate
description: >-
  Detecta framework de testes, executa testes existentes, cria testes
  novos (sem commit) se necessário, e gera guia de teste manual.
---

# Test Validate

## Detecção de framework

| Sinal | Framework | Comando típico |
|-------|-----------|----------------|
| `*.csproj` + pasta `*Tests*` | xUnit/NUnit/MSTest | `dotnet test` |
| `package.json` → jest | Jest | `npm test` ou `npx jest` |
| `package.json` → vitest | Vitest | `npx vitest run` |
| `pyproject.toml` / `pytest.ini` | pytest | `pytest` |
| `pom.xml` | JUnit/Maven | `mvn test` |
| `build.gradle` | JUnit/Gradle | `./gradlew test` |
| `composer.json` → phpunit | PHPUnit | `./vendor/bin/phpunit` |

Ler também `{projeto}/.cursor/conventions.md` para comando exato.

## Ordem de execução

### Fase A — Antes da implementação

1. Rodar testes existentes da área afetada (se existirem)
2. Se **não existem** testes para o comportamento esperado:
   - Criar testes que descrevem o comportamento **correto**
   - Rodar — devem **falhar** (comportamento ainda não implementado)
   - Manter arquivos **unstaged** — `git status` deve mostrá-los como untracked ou modified unstaged
   - **NUNCA** `git add` nos testes novos

### Fase B — Após implementação (invocar novamente)

1. Re-rodar todos os testes da área
2. Todos devem passar
3. Gerar `{projeto}/.cursor/tasks/DEV-{ID}/test-guide.md` a partir de `LoopEngineer/templates/test-guide.md`

## Sem framework detectado

- Não inventar testes
- Gerar apenas guia manual detalhado em `test-guide.md`

## Gate

Se testes falham após implementação → voltar para `fix-implement`. Não gerar artefatos finais.

## Saída

```markdown
## Testes — DEV-{ID}

- **Framework:** {name}
- **Comando:** `{cmd}`
- **Resultado:** {N} passando, {M} falhando
- **Novos testes (não commitados):** {files}
- **Guia manual:** .cursor/tasks/DEV-{ID}/test-guide.md
```
```

- [ ] **Step 2: Commit**

```bash
git add skills/test-validate/
git commit -m "feat: add test-validate skill"
```

---

### Task 9: Skill `task-artifacts`

**Files:**
- Create: `skills/task-artifacts/SKILL.md`

- [ ] **Step 1: Criar `skills/task-artifacts/SKILL.md`**

```markdown
---
name: task-artifacts
description: >-
  Gera artefatos finais da tarefa em .cursor/tasks/DEV-{ID}/,
  atualiza development.md e gera comentário Jira para cópia manual.
---

# Task Artifacts

## Pré-condição

Testes passando. Implementação concluída.

## Arquivos a gerar

Diretório: `{projeto}/.cursor/tasks/DEV-{ID}/`

| Arquivo | Template fonte |
|---------|---------------|
| `task-report.md` | `LoopEngineer/templates/task-report.md` |
| `test-guide.md` | `LoopEngineer/templates/test-guide.md` (se não existir) |
| `jira-comment.md` | `LoopEngineer/templates/jira-comment.md` |

## Atualizar base de conhecimento

### `development.md` — append na tabela Histórico

```markdown
| {DATE} | DEV-{ID} | {resumo de 1 linha} |
```

Se novos endpoints/módulos: adicionar nas tabelas correspondentes.

### `architecture.md` — somente se novo módulo/pasta criado

## Atualizar memória LoopEngineer

### `memory/sessions/DEV-{ID}.md`

```markdown
status: concluída
completed_at: {ISO8601}
```

### `memory/decisions/DEV-{ID}.md`

```markdown
# Decisão — DEV-{ID}

## Solução escolhida
{texto}

## Alternativas descartadas
| Opção | Motivo |
|-------|--------|
| | |

## Data
{DATE}
```

## Comentário Jira

Gerar `jira-comment.md` em formato wiki markup. Informar ao usuário:

> Comentário pronto em `.cursor/tasks/DEV-{ID}/jira-comment.md` — copie e cole no Jira manualmente.

## Regras

- Não postar no Jira automaticamente
- Não commitar — usuário decide o que versionar
```

- [ ] **Step 2: Commit**

```bash
git add skills/task-artifacts/
git commit -m "feat: add task-artifacts skill"
```

---

### Task 10: Skill orquestradora `loop-engineer` + README

**Files:**
- Create: `skills/loop-engineer/SKILL.md`
- Modify: `README.md`

- [ ] **Step 1: Criar `skills/loop-engineer/SKILL.md`**

```markdown
---
name: loop-engineer
description: >-
  Orquestrador do fluxo LoopEngineer. Recebe tarefa Jira colada manualmente,
  coordena análise, branch, investigação, testes, implementação e artefatos.
  Use com "loop DEV-1234", "continua DEV-1234", ou ao colar tarefa do Jira.
---

# Loop Engineer

## Entrada esperada

```
bug de sustentação
Projeto: /srv/projetos/ms-auth

[colar tarefa DEV-1234]
```

## Atalhos

| Comando | Ação |
|---------|------|
| `loop DEV-{ID}` + tarefa | Fluxo completo do zero |
| `continua DEV-{ID}` | Retoma de `LoopEngineer/memory/sessions/DEV-{ID}.md` |
| `artefatos DEV-{ID}` | Só `task-artifacts` |
| `investiga DEV-{ID}` | Só `fix-investigate` |

## Fluxo (ordem fixa)

1. **Validar entrada** — tipo (bug/feature), projeto, texto da tarefa
2. **Carregar contexto** — ler `{projeto}/.cursor/index.md` + arquivos relevantes
3. **jira-analyze** → GATE entendimento
4. **branch-setup**
5. **fix-investigate** → GATE solução
6. **test-validate** (fase A — antes do fix)
7. **fix-implement**
8. **test-validate** (fase B — após fix) → GATE testes
9. **task-artifacts**

## Sessão (`memory/sessions/DEV-{ID}.md`)

Criar/atualizar após cada fase:

```markdown
# Sessão DEV-{ID}
- projeto: {path}
- tipo: bugfix|feature
- branch: {branch}
- fase_atual: {skill-name}
- solucao_aprovada: {texto ou null}
- atualizado: {ISO8601}
```

## Retomar sessão

1. Ler `memory/sessions/DEV-{ID}.md`
2. Identificar `fase_atual`
3. Continuar da próxima fase pendente

## Skills filhas (ler SKILL.md de cada uma)

- `jira-analyze`
- `branch-setup`
- `fix-investigate`
- `test-validate`
- `fix-implement`
- `task-artifacts`
- `project-knowledge` (fora do fluxo principal — onboarding)

## Regras globais

- Ler `.cursor/` do projeto ANTES de explorar código
- Consultar `memory/ecosystem/` se tarefa cruza microserviços
- Respeitar todos os gates — nunca pular aprovação
- Não commitar, não pushar, não postar no Jira
```

- [ ] **Step 2: Atualizar `README.md`**

Adicionar seções:

```markdown
## Instalação no servidor

```bash
# Na raiz dos projetos
git clone <repo> LoopEngineer
```

## Registrar microserviço

```bash
./LoopEngineer/bootstrap/init-project.sh /srv/projetos/ms-auth ms-auth
# Depois, no Cursor: invocar skill project-knowledge
```

## Executar tarefa

```
bug de sustentação
Projeto: /srv/projetos/ms-auth

[colar tarefa DEV-1234]
```

## Skills disponíveis

| Skill | Função |
|-------|--------|
| loop-engineer | Orquestrador principal |
| project-knowledge | Onboarding de microserviço |
| jira-analyze | Análise da tarefa |
| branch-setup | Criação de branch |
| fix-investigate | Investigação de soluções |
| test-validate | Testes automatizados + guia |
| fix-implement | Implementação |
| task-artifacts | Documentação final |

## Configurar skills no Cursor

Copiar ou symlink `LoopEngineer/skills/*` para `.cursor/skills/` do workspace
ou adicionar `LoopEngineer/skills` como skills path nas configurações do Cursor.
```

- [ ] **Step 3: Verificar todas as skills existem**

```bash
ls skills/*/SKILL.md
```

Expected: 8 arquivos (loop-engineer, jira-analyze, branch-setup, fix-investigate, test-validate, fix-implement, task-artifacts, project-knowledge)

- [ ] **Step 4: Commit final**

```bash
git add skills/loop-engineer/ README.md docs/superpowers/specs/
git commit -m "feat: add loop-engineer orchestrator skill and complete MVP framework"
```

---

### Task 11: Smoke test manual do framework

**Files:**
- Test: bootstrap + templates (sem projeto real)

- [ ] **Step 1: Rodar bootstrap em projeto fake**

```bash
mkdir -p /tmp/loop-smoke-ms
./bootstrap/init-project.sh /tmp/loop-smoke-ms ms-smoke
cat /tmp/loop-smoke-ms/.cursor/index.md
```

Expected: arquivo com `ms-smoke` e data de hoje

- [ ] **Step 2: Simular artefatos de tarefa**

```bash
mkdir -p /tmp/loop-smoke-ms/.cursor/tasks/DEV-9999
cp templates/task-report.md /tmp/loop-smoke-ms/.cursor/tasks/DEV-9999/
cp templates/jira-comment.md /tmp/loop-smoke-ms/.cursor/tasks/DEV-9999/
ls /tmp/loop-smoke-ms/.cursor/tasks/DEV-9999/
```

Expected: `task-report.md jira-comment.md`

- [ ] **Step 3: Checklist de spec**

| Critério spec | Verificado |
|---------------|------------|
| 8 skills em `skills/` | |
| 14 templates em `templates/` | |
| bootstrap cria 7 arquivos + tasks/ | |
| ecosystem seeds existem | |
| memory/sessions, decisions, patterns | |
| README com instruções | |

- [ ] **Step 4: Limpar e documentar resultado**

```bash
rm -rf /tmp/loop-smoke-ms /tmp/test-ms
```

Anotar no README ou num comentário se algo falhou.

---

## Self-Review

| Spec Section | Task |
|--------------|------|
| Base `.cursor/` por projeto | Task 2, 4 |
| Mapa ecossistema | Task 3 |
| 8 skills | Tasks 5-10 |
| Templates tarefa | Task 3 |
| Bootstrap | Task 4 |
| Memória sessions/decisions | Tasks 1, 9, 10 |
| Fluxo com gates | Task 10 (loop-engineer) |
| Testes sem commit | Task 8 |
| Branch naming | Task 6 |
| Critérios de sucesso 1-10 | Tasks 4-11 |

**Placeholder scan:** nenhum TBD encontrado.

---

## Execution Handoff

Plan complete and saved to `docs/superpowers/plans/2026-07-09-loop-engineer-mvp.md`.
