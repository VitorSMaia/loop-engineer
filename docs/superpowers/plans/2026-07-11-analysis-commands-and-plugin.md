# Analysis Commands + Plugin Packaging Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Add three read-only analysis commands (`/code-analysis`, `/code-analysis-security`, `/code-search-bugs`), migrate `/code-task` from `commands/` to the `skills/{name}/SKILL.md` pattern that Claude Code plugins actually use, and package the repo as a minimal local Claude Code plugin (`.claude-plugin/plugin.json`, no marketplace.json).

**Architecture:** Every command is a `skills/{name}/SKILL.md` with an `argument-hint` frontmatter field — this matches the real plugin convention observed in an already-installed plugin (`compound-engineering`), where `ce-work/SKILL.md` uses the same pattern. `/code-analysis` reuses the existing `project-knowledge` skill as its engine instead of duplicating project-reading logic. `/code-analysis-security` and `/code-search-bugs` are net-new, read-only, no-mutation skills.

**Tech Stack:** Markdown (skills/plugin manifest), Cursor/Claude Code Agent Skills

## Global Constraints

- All four commands (`code-task`, `code-analysis`, `code-analysis-security`, `code-search-bugs`) live at `skills/{name}/SKILL.md` with an `argument-hint` field — no top-level `commands/` directory
- `code-analysis`, `code-analysis-security`, `code-search-bugs` are **read-only**: no branch creation, no code edits, no commits
- `code-analysis-security` scope is **static analysis only** (code + dependency manifests) — never live exploitation/pentest against running/production systems
- Reports from the two audit commands are shown in chat AND saved to `.cursor/reports/{comando}-{DATA}.md` in the target project
- `/code-analysis` must reuse `project-knowledge`'s logic (invoke it when `.cursor/` is missing/stale) rather than re-implementing project reading
- Plugin packaging is local-use only: `.claude-plugin/plugin.json` only, no `marketplace.json`
- Workspace = target project (same rule as `/code-task` — no `../nome` resolution anywhere)

---

## File Map

```
LoopEngineer/
├── .claude-plugin/
│   └── plugin.json                        # NOVO
├── skills/
│   ├── code-task/SKILL.md                 # NOVO (migrado de commands/code-task.md)
│   ├── code-analysis/SKILL.md             # NOVO
│   ├── code-analysis-security/SKILL.md    # NOVO
│   └── code-search-bugs/SKILL.md          # NOVO
├── commands/                              # REMOVIDA (só tinha code-task.md)
└── README.md                              # ajustado
```

---

### Task 1: Skill `code-analysis`

**Files:**
- Create: `skills/code-analysis/SKILL.md`

**Interfaces:**
- Consumes: existing `skills/project-knowledge/SKILL.md` (invoked, not duplicated) and `.cursor/*.md` files
- Produces: a synthesized chat report; no files written by this skill itself (delegates writes to `project-knowledge`)

- [ ] **Step 1: Criar `skills/code-analysis/SKILL.md`**

```markdown
---
name: code-analysis
description: >-
  Analisa e sintetiza o entendimento completo do projeto-alvo: identidade,
  arquitetura, integrações, o que já está implementado e convenções.
  Reaproveita/atualiza a base .cursor/ via project-knowledge quando necessário.
argument-hint: "[caminho/módulo opcional a focar — vazio = projeto inteiro]"
---

# /code-analysis

## Uso

```
/code-analysis [caminho ou módulo]
```

Roda dentro do projeto-alvo já aberto (workspace = projeto). Somente leitura — não cria branch, não edita código, não commita.

## Fluxo

1. Checar se `.cursor/index.md` existe e está preenchido (sem placeholders "a definir" nos campos essenciais de `project.md`/`architecture.md`)
2. Se não existir ou estiver desatualizado: invocar a skill `project-knowledge` para preencher/atualizar a base `.cursor/` antes de continuar
3. Ler, nesta ordem: `.cursor/index.md` → `project.md` → `integrations.md` → `development.md` → `architecture.md` → `conventions.md`
4. Se um argumento (caminho/módulo) foi passado, focar a síntese nessa área — mas ainda ler a base inteira para contexto
5. Sintetizar em um relatório único (não apenas colar os arquivos)

## Saída (apresentar ao usuário)

```markdown
## Análise — {nome do projeto}

### Identidade
{propósito, stack, responsabilidade — de project.md}

### Arquitetura
{módulos, camadas, diretórios-chave — de architecture.md}

### Integrações
{serviços, APIs, filas, bancos — de integrations.md}

### Já implementado
{features/endpoints principais — de development.md}

### Convenções
{padrões de código, testes — de conventions.md}

### Observações
{lacunas na base de conhecimento, se houver}
```

## Regras

- Não criar branch, não editar código, não commitar
- Não duplicar a lógica de `project-knowledge` — invocá-la quando a base estiver ausente/desatualizada, não reimplementar a leitura de projeto
- Se o argumento apontar para um módulo que não existe, informar e listar os módulos reais de `architecture.md`
```

- [ ] **Step 2: Verificar frontmatter e reaproveitamento de project-knowledge**

```bash
grep -c "^argument-hint:" skills/code-analysis/SKILL.md
grep -c "project-knowledge" skills/code-analysis/SKILL.md
grep -c "Não criar branch" skills/code-analysis/SKILL.md
```

Expected: todos `1` ou mais

- [ ] **Step 3: Commit**

```bash
git add skills/code-analysis/SKILL.md
git commit -m "feat: add /code-analysis command (reuses project-knowledge)"
```

---

### Task 2: Skill `code-analysis-security`

**Files:**
- Create: `skills/code-analysis-security/SKILL.md`

**Interfaces:**
- Consumes: `.cursor/project.md`, `.cursor/integrations.md`
- Produces: `.cursor/reports/security-{DATA}.md` in the target project

- [ ] **Step 1: Criar `skills/code-analysis-security/SKILL.md`**

```markdown
---
name: code-analysis-security
description: >-
  Auditoria estática de segurança do projeto-alvo: dependências com CVEs
  conhecidas, segredos hardcoded, padrões de vulnerabilidade no código
  (injection, auth fraca, criptografia insegura, CORS/CSRF, path traversal).
  Não executa testes de invasão contra sistemas em produção.
argument-hint: "[caminho/módulo opcional a focar — vazio = projeto inteiro]"
---

# /code-analysis-security

## Uso

```
/code-analysis-security [caminho ou módulo]
```

Roda dentro do projeto-alvo já aberto (workspace = projeto). Somente leitura — não cria branch, não edita código, não commita.

**Escopo: análise estática de código e dependências.** Não executa ataques nem testes de invasão contra sistemas em produção — isso exige autorização explícita e infraestrutura fora do alcance desta skill.

## Fluxo

1. Ler `.cursor/project.md` e `.cursor/integrations.md` — saber stack e integrações para focar nas classes de vulnerabilidade relevantes
2. **Dependências:** localizar manifesto (`package.json`, `requirements.txt`, `*.csproj`, `pom.xml`, `go.mod`, `composer.json`). Se houver ferramenta de auditoria disponível no ambiente (`npm audit`, `pip-audit`, etc.), rodar. Senão, listar as dependências e sinalizar que a checagem de CVE precisa ser manual
3. **Segredos hardcoded:** grep por padrões de chave de API, senha, token em código-fonte e arquivos de config versionados (não em `.gitignore`)
4. **Código:** revisar as áreas indicadas por `integrations.md` (pontos de entrada HTTP, queries a banco, deserialização) buscando:
   - Injection (SQL, comando, template)
   - Auth/authz fraca ou ausente em endpoints sensíveis
   - Criptografia insegura (MD5/SHA1 para senha, chaves fracas, uso de `Math.random`/equivalente para tokens de segurança)
   - CORS/CSRF mal configurado
   - Path traversal / upload sem validação
   - Deserialização insegura de input externo

## Saída (apresentar ao usuário e salvar em arquivo)

```markdown
## Auditoria de Segurança — {nome do projeto}

**Escopo:** análise estática de código e dependências. Não inclui testes de invasão contra sistemas em produção.

### Achados

| Severidade | Local | Descrição | Por que importa | Correção sugerida |
|---|---|---|---|---|
| Critical\|High\|Medium\|Low | arquivo:linha | | | |

### Dependências verificadas
{lista + CVEs encontradas, se houver}

### Nenhum achado em
{categorias verificadas sem problema — deixa claro o que foi coberto}
```

Salvar cópia em `.cursor/reports/security-{DATA}.md` (criar `.cursor/reports/` se não existir).

## Regras

- Não criar branch, não editar código, não commitar
- Não executar exploits nem ataques reais — apenas leitura e análise estática
- Se não houver ferramenta de auditoria de dependências disponível, dizer isso explicitamente em vez de inventar resultado
```

- [ ] **Step 2: Verificar escopo estático e persistência de relatório**

```bash
grep -c "não executa" skills/code-analysis-security/SKILL.md -i
grep -c "reports/security" skills/code-analysis-security/SKILL.md
grep -c "Não executar exploits" skills/code-analysis-security/SKILL.md
```

Expected: todos `1` ou mais

- [ ] **Step 3: Commit**

```bash
git add skills/code-analysis-security/SKILL.md
git commit -m "feat: add /code-analysis-security command (static audit only)"
```

---

### Task 3: Skill `code-search-bugs`

**Files:**
- Create: `skills/code-search-bugs/SKILL.md`

**Interfaces:**
- Consumes: `.cursor/development.md`, `.cursor/architecture.md`
- Produces: `.cursor/reports/bugs-{DATA}.md` in the target project

- [ ] **Step 1: Criar `skills/code-search-bugs/SKILL.md`**

```markdown
---
name: code-search-bugs
description: >-
  Busca por bugs no projeto-alvo: erros de lógica, edge cases não tratados,
  vazamento de recursos, código morto, contratos quebrados entre
  chamador/chamado. Relatório ranqueado por confiança — não corrige nada.
argument-hint: "[caminho/módulo opcional a focar — vazio = projeto inteiro]"
---

# /code-search-bugs

## Uso

```
/code-search-bugs [caminho ou módulo]
```

Roda dentro do projeto-alvo já aberto (workspace = projeto). Somente leitura — não cria branch, não edita código, não commita. Correção automática é papel do `/code-task`.

## Fluxo

1. Ler `.cursor/development.md` e `.cursor/architecture.md` — saber o que existe e onde procurar
2. Buscar por padrões de risco no código:
   - Exceções capturadas e ignoradas silenciosamente
   - Recursos abertos sem garantia de fechamento (arquivos, conexões, streams)
   - Condições de corrida visíveis (estado compartilhado sem lock em código concorrente)
   - Comparações/conversões de tipo suspeitas, off-by-one em loops/slices
   - Código morto ou inalcançável que sinaliza lógica quebrada
   - Contratos quebrados entre função chamadora e chamada (ex.: chamador assume que a função nunca retorna null, mas a assinatura permite)
   - `TODO`/`FIXME`/`HACK` relevantes deixados no código
3. Cruzar cada achado com os testes existentes: se não há teste cobrindo o comportamento, marcar confiança menor (não verificado em runtime) em vez de "bug confirmado"

## Saída (apresentar ao usuário e salvar em arquivo)

```markdown
## Busca de Bugs — {nome do projeto}

### Achados (por confiança)

| Confiança | Local | Cenário de falha | Sugestão |
|---|---|---|---|
| Alta\|Média\|Baixa | arquivo:linha | {input/estado} → {resultado errado/crash} | |

### TODOs/FIXMEs relevantes
{lista, se houver}
```

Salvar cópia em `.cursor/reports/bugs-{DATA}.md` (criar `.cursor/reports/` se não existir).

## Regras

- Não criar branch, não editar código, não commitar, não corrigir os achados
- Achados sem teste cobrindo o comportamento: confiança "Baixa" ou "Média", nunca "Alta" só por leitura
- Não listar estilo/formatação como bug — isso não é o escopo desta skill
```

- [ ] **Step 2: Verificar ranqueamento por confiança e não-correção**

```bash
grep -c "não corrige" skills/code-search-bugs/SKILL.md -i
grep -c "reports/bugs" skills/code-search-bugs/SKILL.md
grep -c "Confiança" skills/code-search-bugs/SKILL.md
```

Expected: todos `1` ou mais

- [ ] **Step 3: Commit**

```bash
git add skills/code-search-bugs/SKILL.md
git commit -m "feat: add /code-search-bugs command (read-only, confidence-ranked)"
```

---

### Task 4: Migrar `/code-task` para `skills/code-task/SKILL.md`

**Files:**
- Create: `skills/code-task/SKILL.md`
- Delete: `commands/code-task.md`, `commands/` (directory, now empty)

**Interfaces:**
- Consumes: current content of `commands/code-task.md` (unchanged except frontmatter)
- Produces: `/code-task` invokable via the same `skills/{name}/SKILL.md` + `argument-hint` pattern as Tasks 1-3

- [ ] **Step 1: Criar `skills/code-task/SKILL.md`**

```markdown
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
```

- [ ] **Step 2: Remover `commands/`**

```bash
rm -rf commands
```

- [ ] **Step 3: Verificar migração**

```bash
ls skills/code-task/SKILL.md
ls commands 2>&1 | grep -c "No such file"
grep -c "^argument-hint:" skills/code-task/SKILL.md
```

Expected: `skills/code-task/SKILL.md` existe; segundo comando → `1` (diretório não existe mais); terceiro → `1`

- [ ] **Step 4: Commit**

```bash
git add -A skills/code-task/ commands
git commit -m "feat: migrate /code-task from commands/ to skills/ (plugin-compatible pattern)"
```

---

### Task 5: Manifesto do plugin

**Files:**
- Create: `.claude-plugin/plugin.json`

**Interfaces:**
- Produces: minimal plugin manifest recognized by Claude Code for local loading (`--plugin-dir` or `~/.claude/skills/loop-engineer/`)

- [ ] **Step 1: Criar `.claude-plugin/plugin.json`**

```json
{
  "name": "loop-engineer",
  "version": "0.1.0",
  "description": "Framework para tarefas Jira com agentes Cursor/Claude Code — /code-task orquestra análise, testes, implementação e artefatos; /code-analysis, /code-analysis-security e /code-search-bugs fazem auditoria somente-leitura.",
  "author": {
    "name": "João Maia"
  }
}
```

- [ ] **Step 2: Verificar JSON válido e campos obrigatórios**

```bash
python -c "import json; d = json.load(open('.claude-plugin/plugin.json')); assert d['name'] == 'loop-engineer'; assert 'version' in d; print('valid')"
```

Expected: `valid`

(Se `python` não estiver disponível, usar `node -e "JSON.parse(require('fs').readFileSync('.claude-plugin/plugin.json','utf8')); console.log('valid')"` como alternativa.)

- [ ] **Step 3: Commit**

```bash
git add .claude-plugin/plugin.json
git commit -m "feat: add plugin manifest for local Claude Code plugin loading"
```

---

### Task 6: Atualizar `README.md`

**Files:**
- Modify: `README.md`

**Interfaces:**
- Consumes: Tasks 1-5 (all four commands + plugin manifest already exist)

- [ ] **Step 1: Substituir a tabela `## Comandos`**

Localizar a tabela atual (uma linha, só `/code-task`) e substituir por:

```markdown
## Comandos

| Comando | Função |
|---------|--------|
| `/code-task <link-jira>` | Entry point — orquestra o fluxo completo (análise → 3 abordagens → implementação → testes → docs) |
| `/code-analysis [caminho]` | Analisa e sintetiza o entendimento completo do projeto |
| `/code-analysis-security [caminho]` | Auditoria estática de segurança (código + dependências) |
| `/code-search-bugs [caminho]` | Busca bugs — erros de lógica, edge cases, recursos vazando |
```

- [ ] **Step 2: Adicionar seção `## Instalar como plugin`**

Inserir esta nova seção logo antes de `## Instalação` (que continua documentando o fluxo antigo de bootstrap/`project-knowledge`, fora de escopo desta task):

```markdown
## Instalar como plugin

Desenvolvimento/teste (carrega só nesta sessão):

```bash
claude --plugin-dir "/caminho/para/LoopEngineer"
```

Uso local permanente (carrega sozinho toda sessão): coloque ou linke esta pasta em `~/.claude/skills/loop-engineer/`.

Depois de instalado como plugin, os comandos podem aparecer com namespace — `/loop-engineer:code-task` em vez de `/code-task` — dependendo de como o Claude Code resolve o nome do plugin.
```

- [ ] **Step 3: Verificar seções presentes**

```bash
grep -c "^## Instalar como plugin$" README.md
grep -c "/code-analysis-security" README.md
grep -c "/code-search-bugs" README.md
grep -c "^## Instalação$" README.md
```

Expected: todos `1` ou mais (última confirma que a seção antiga de bootstrap não foi removida)

- [ ] **Step 4: Commit**

```bash
git add README.md
git commit -m "docs: document all four commands and local plugin installation"
```

---

### Task 7: Smoke test manual da estrutura final

**Files:**
- Test: estrutura completa de `skills/`, `.claude-plugin/`, `README.md` (sem projeto real)

- [ ] **Step 1: Checklist de arquivos**

```bash
ls skills/code-task/SKILL.md skills/code-analysis/SKILL.md skills/code-analysis-security/SKILL.md skills/code-search-bugs/SKILL.md
ls .claude-plugin/plugin.json
ls commands 2>&1 | grep -c "No such file"
for f in skills/code-task/SKILL.md skills/code-analysis/SKILL.md skills/code-analysis-security/SKILL.md skills/code-search-bugs/SKILL.md; do
  echo "--- $f ---"
  grep -c "^argument-hint:" "$f"
done
```

Expected: os 4 `SKILL.md` existem; `.claude-plugin/plugin.json` existe; `commands` não existe mais (`1`); os 4 arquivos têm `argument-hint` (`1` cada)

- [ ] **Step 2: Checklist de spec**

| Critério do spec (`2026-07-11-analysis-commands-design.md`) | Verificado |
|---|---|
| `/code-analysis` reaproveita `project-knowledge` (não duplica) | |
| `/code-analysis-security` é escopo estático, não pentest ao vivo | |
| `/code-search-bugs` não corrige, só reporta com confiança | |
| Todos os 4 comandos em `skills/{nome}/SKILL.md` com `argument-hint` | |
| Nenhum dos 3 novos comandos cria branch/edita código/commita | |
| Relatórios salvos em `.cursor/reports/{comando}-{DATA}.md` (mencionado nos SKILL.md) | |
| `.claude-plugin/plugin.json` válido, `name: loop-engineer` | |
| `commands/` removida | |
| README documenta os 4 comandos + instalação como plugin | |

- [ ] **Step 3: Anotar resultado**

Anotar no PR ou num comentário se algum item do checklist falhou.

---

## Self-Review

| Spec Section | Task |
|---|---|
| `/code-analysis` reaproveita project-knowledge | Task 1 |
| `/code-analysis-security` escopo estático | Task 2 |
| `/code-search-bugs` ranqueado por confiança, não corrige | Task 3 |
| Padrão comum `skills/{nome}/SKILL.md` + `argument-hint` | Tasks 1-4 |
| Migração `/code-task` para o padrão de plugin | Task 4 |
| `.claude-plugin/plugin.json` (local, sem marketplace.json) | Task 5 |
| README documenta os 4 comandos + instalação | Task 6 |
| Critérios de sucesso verificáveis | Task 7 (checklist) |

**Placeholder scan:** nenhum TBD encontrado — todo conteúdo de skill/manifesto/README está completo, não resumido.

**Type/field consistency:** `argument-hint` usado com a mesma sintaxe de frontmatter em todos os 4 `SKILL.md` (mesmo padrão observado em `ce-work` do plugin compound-engineering já instalado). `.cursor/reports/{comando}-{DATA}.md` é o padrão de nome usado de forma idêntica em `code-analysis-security` e `code-search-bugs`.

---

## Execution Handoff

Plan complete and saved to `docs/superpowers/plans/2026-07-11-analysis-commands-and-plugin.md`.
