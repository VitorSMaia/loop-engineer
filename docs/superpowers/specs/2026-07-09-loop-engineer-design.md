# LoopEngineer — Design Spec

> Documentação estática para humanos — nenhuma skill lê este arquivo em runtime. Não referenciar a partir de `skills/`.

**Data:** 2026-07-09  
**Status:** Aprovado (rev. 2 — base de conhecimento por projeto)  
**Autor:** João Maia + Cursor Agent

## 1. Visão Geral

LoopEngineer é um framework pessoal para padronizar como agentes Cursor trabalham em tarefas reais vindas do Jira. O objetivo é replicar o mesmo fluxo de engenharia em qualquer projeto, com skills modulares, memória entre sessões e artefatos documentados.

### Decisões de escopo

| Decisão | Escolha |
|---------|---------|
| Objetivo | Framework pessoal replicável entre projetos |
| Usuário | Individual (sem governança de time) |
| Entrada Jira | Link da tarefa na execução (+ fallback: colar texto se fetch falhar) |
| Deploy | `LoopEngineer/`, `.claude/` e projetos como **irmãos na mesma pasta-raiz** |
| Branches | `bugfix/DEV-{ID}-{slug}` ou `feature/DEV-{ID}-{slug}` a partir de `main` |
| Isolamento | Branch normal (`git checkout -b`), sem worktree no MVP |
| Testes | Rodar existentes; criar novos antes do fix se não existirem; **não commitar** testes novos |
| Stack | Misto — detectar framework de testes automaticamente por projeto |
| Ecossistema | Microserviços interligados de um grande projeto |
| Conhecimento | Cada projeto tem `.cursor/` com dados consolidados do serviço |

## 2. Arquitetura

### 2.1 Layout no servidor

```
pasta-raiz/
├── .claude/                             # config compartilhada (skills, regras)
│   ├── skills/ → LoopEngineer/skills/
│   ├── rules/loop-engineer.mdc
│   └── loop-engineer.json
├── LoopEngineer/                        # framework
├── ms-auth/
│   └── .cursor/                         # conhecimento deste microserviço
│       ├── skills → ../.claude/skills
│       └── rules → ../.claude/rules
└── ms-pagamentos/
    └── .cursor/
```

**Regras:**

- LoopEngineer e os microserviços são **irmãos** na mesma pasta-raiz.
- Skills e regras ficam em `.claude/` (compartilhado).
- Cada microserviço symlink `.cursor/skills` e `.cursor/rules` para `../.claude/`.

### 2.1.1 Base de conhecimento por projeto (`.cursor/`)

Cada microserviço tem uma pasta `.cursor/` com dados consolidados. O agente **consulta esses arquivos antes de explorar o código**, reduzindo gasto de tokens e mantendo contexto consistente.

```
projeto-ms/.cursor/
├── index.md              # manifest — o que ler primeiro, resumos de 1 linha
├── project.md            # identidade: nome, propósito, stack, responsabilidade
├── architecture.md       # módulos, camadas, diretórios-chave
├── integrations.md       # outros microserviços, APIs, filas, bancos
├── environment.md        # ambientes, portas, variáveis (nomes, sem secrets)
├── development.md        # o que já está desenvolvido: endpoints, features, módulos
├── conventions.md        # padrões de código específicos deste serviço
└── tasks/
    └── DEV-{ID}/         # artefatos por tarefa (relatório, testes, comentário Jira)
```

**Ordem de leitura obrigatória do agente:**

1. `index.md` — visão geral e índice
2. `project.md` + `integrations.md` — entender o serviço e dependências
3. `development.md` + `architecture.md` — o que já existe antes de buscar no código
4. Código-fonte — **somente** quando a base não responde

**Atualização após tarefa:** a skill `task-artifacts` atualiza `development.md` com resumo do que foi adicionado/alterado (append com data e DEV-ID).

### 2.1.2 Mapa do ecossistema (central)

Como os microserviços são interligados, `LoopEngineer/` mantém a visão global:

```
LoopEngineer/memory/ecosystem/
├── microservices-map.md   # lista de serviços, relações, responsabilidades
└── dependencies.md        # matriz de dependências entre serviços
```

Exemplo de `microservices-map.md`:

```markdown
# Mapa de Microserviços

| Serviço | Pasta | Responsabilidade | Depende de |
|---------|-------|------------------|------------|
| ms-auth | ../ms-auth | Autenticação e tokens | ms-usuarios |
| ms-pagamentos | ../ms-pagamentos | Cobrança e PIX | ms-auth, ms-notificacoes |
```

O agente lê o mapa central **quando a tarefa pode impactar outro serviço** ou quando precisa identificar qual projeto abrir.

### 2.2 Abordagem escolhida

**Orquestrador + skills modulares** — uma skill principal `loop-engineer` invoca skills filhas por fase, com gates de aprovação nos pontos críticos.

### 2.3 Fluxo principal

```
Colar tarefa + tipo (bug/feature) + projeto
  → Carregar base .cursor/ do projeto + mapa do ecossistema
  → Analisar tarefa                    [gate: aprovar entendimento]
  → Criar branch a partir de main
  → Investigar soluções existentes
  → Propor soluções + análise impacto  [gate: aprovar solução]
  → Testes (rodar ou criar sem commit)
  → Implementar fix
  → Re-rodar testes                    [gate: testes passam]
  → Gerar artefatos (.cursor/tasks/ + comentário Jira)
```

### 2.4 Gates de aprovação

1. **Entendimento** — resumo da tarefa, escopo, riscos
2. **Solução** — opções com impacto; recomendação da menos impactante
3. **Testes** — resultado dos automatizados + guia manual

## 3. Convenções

### 3.1 Branches

| Tipo | Padrão | Exemplo |
|------|--------|---------|
| Bug (sustentação) | `bugfix/DEV-{ID}-{slug}` | `bugfix/DEV-1234-corrige-login-timeout` |
| Feature | `feature/DEV-{ID}-{slug}` | `feature/DEV-5678-adiciona-filtro-data` |

- **ID:** chave Jira (`DEV-1234`)
- **Slug:** kebab-case, máx. 40 caracteres, sem acentos, derivado do título
- **Base:** sempre `main`
- **Tipo:** informado explicitamente pelo usuário no chat (não inferir automaticamente no MVP)

### 3.2 Artefatos no projeto alvo

```
projeto-alvo/.cursor/tasks/DEV-{ID}/
├── task-report.md      # relatório completo do que foi feito
├── test-guide.md       # passo a passo de teste manual + comandos auto
└── jira-comment.md     # comentário pronto para copiar no Jira
```

### 3.3 Entrada esperada no chat

```
bug de sustentação
Projeto: ../meu-projeto-api
Jira: https://sua-empresa.atlassian.net/browse/DEV-1234
```

`Projeto:` usa **sempre** `../{nome-do-projeto}` (irmão na mesma pasta do LoopEngineer). Sem caminhos absolutos no prompt.

## 4. Skills

### 4.1 `loop-engineer` (orquestrador)

- Valida presença de tipo, projeto e conteúdo da tarefa
- Carrega `projeto/.cursor/index.md` e arquivos relevantes **antes** de qualquer exploração de código
- Consulta `LoopEngineer/memory/ecosystem/` se a tarefa envolver dependências entre serviços
- Extrai `DEV-{ID}` e título do texto colado
- Invoca skills filhas na ordem correta
- Persiste estado em `memory/sessions/DEV-{ID}.md`
- Reconhece atalhos: `loop DEV-1234`, `continua DEV-1234`, `artefatos DEV-1234`, `investiga DEV-1234`

### 4.2 `jira-analyze`

- Recebe **link Jira** e tenta buscar título, descrição e critérios da URL
- Se fetch falhar: pede texto colado como fallback
- Salva `jira_url` na sessão
- Cruza requisitos da tarefa com o que já está documentado como desenvolvido
- Resume tarefa em linguagem clara
- Lista requisitos e critérios de aceite
- Identifica ambiguidades e pergunta
- Estima escopo usando `architecture.md` (evita varredura ampla no código)
- **Não** cria branch nem implementa

### 4.3 `branch-setup`

- `git fetch origin main`
- `git checkout main && git pull`
- Cria branch `bugfix/` ou `feature/` conforme tipo informado
- Confirma branch ativa
- **Não** usa worktree, commit ou push

### 4.4 `fix-investigate`

- Consulta `development.md` e `LoopEngineer/memory/decisions/` por correções similares
- Busca no código **apenas** nas áreas indicadas pela base de conhecimento
- Busca padrões similares já corrigidos no código
- Lista 2–3 abordagens possíveis
- Tabela de impacto (baixo/médio/alto)
- Recomenda menor impacto com justificativa
- **Não** altera arquivos

### 4.5 `test-validate`

Ordem de execução:

1. Detecta framework de testes do projeto
2. Roda testes existentes relacionados à área
3. Se não existem: cria testes do comportamento esperado **antes** da implementação
4. Testes novos ficam unstaged — **nunca commitados**
5. Após implementação: re-roda testes
6. Gera `test-guide.md`

**Detecção de stack:**

| Sinal no projeto | Framework |
|------------------|-----------|
| `*.csproj` + `*Tests*` | xUnit / NUnit / MSTest |
| `package.json` + jest/vitest | Jest / Vitest |
| `pyproject.toml` / `pytest.ini` | pytest |
| `pom.xml` / `build.gradle` | JUnit |
| `composer.json` + phpunit | PHPUnit |

Se não detectar: apenas guia manual detalhado.

### 4.6 `fix-implement`

- Implementa solução aprovada com mudança mínima
- Lista arquivos alterados
- **Não** commita (usuário commita manualmente)
- **Não** refatora fora do escopo

### 4.7 `task-artifacts`

- Gera `task-report.md`, `test-guide.md`, `jira-comment.md` em `.cursor/tasks/DEV-{ID}/`
- Atualiza `projeto/.cursor/development.md` com resumo do que foi feito (data + DEV-ID)
- Se endpoints/módulos novos: atualiza `architecture.md` quando relevante
- Formato Jira: wiki markup (`h3.`, `h4.`, `*` para bullets)
- Atualiza sessão como "concluída"
- **Não** posta no Jira automaticamente

### 4.8 `project-knowledge` (nova skill — manutenção da base)

Usada para criar ou enriquecer a base `.cursor/` de um microserviço:

- Gera scaffold a partir de templates (`bootstrap/init-project.sh`)
- Analisa o projeto uma vez e preenche `project.md`, `architecture.md`, `development.md`
- Atualiza `LoopEngineer/memory/ecosystem/microservices-map.md` ao registrar novo serviço
- **Não** substitui leitura de código na primeira vez — consolida o que encontrou para consultas futuras

## 5. Memória Externa

```
LoopEngineer/memory/
├── sessions/
│   └── DEV-{ID}.md          # estado da sessão (temporário)
├── decisions/
│   └── DEV-{ID}.md          # decisões permanentes
└── patterns/
    └── {topico}.md          # padrões recorrentes (fase 2)
```

### Sessão (`sessions/DEV-{ID}.md`)

Registra: projeto, tipo, branch, fase atual, solução aprovada, timestamp. Permite retomar com `continua DEV-{ID}`.

### Decisões (`decisions/DEV-{ID}.md`)

Solução escolhida, alternativas descartadas e motivo. Consultado em tarefas similares futuras.

## 6. Templates

Localizados em `LoopEngineer/templates/`:

### Templates de tarefa

| Arquivo | Uso |
|---------|-----|
| `bug-task.md` | Checklist interno para bugs de sustentação |
| `feature-task.md` | Checklist interno para features |
| `task-report.md` | Relatório final em `.cursor/tasks/` |
| `test-guide.md` | Guia de teste manual + comandos |
| `jira-comment.md` | Comentário para copiar no Jira |

### Templates de conhecimento do projeto (`.cursor/`)

| Arquivo | Destino | Conteúdo |
|---------|---------|----------|
| `project-index.md` | `.cursor/index.md` | Manifest com links e resumos |
| `project-identity.md` | `.cursor/project.md` | Nome, propósito, stack, owner |
| `project-architecture.md` | `.cursor/architecture.md` | Estrutura de pastas, módulos, camadas |
| `project-integrations.md` | `.cursor/integrations.md` | Serviços, APIs, filas, DBs consumidos |
| `project-environment.md` | `.cursor/environment.md` | Ambientes, portas, configs (sem secrets) |
| `project-development.md` | `.cursor/development.md` | Features, endpoints, módulos já implementados |
| `project-conventions.md` | `.cursor/conventions.md` | Padrões de código do serviço |

### Template de ecossistema

| Arquivo | Destino |
|---------|---------|
| `ecosystem-map.md` | `LoopEngineer/memory/ecosystem/microservices-map.md` |
| `ecosystem-dependencies.md` | `LoopEngineer/memory/ecosystem/dependencies.md` |

## 7. Bootstrap

### 7.1 Pasta-raiz — `init-claude-root.sh` (uma vez)

```bash
./LoopEngineer/bootstrap/init-claude-root.sh
```

Cria `.claude/` na pasta-raiz (pai de LoopEngineer/):

```
.claude/
├── skills/ → LoopEngineer/skills/
├── rules/loop-engineer.mdc
└── loop-engineer.json
```

### 7.2 Por microserviço — `init-project.sh`

```bash
./LoopEngineer/bootstrap/init-project.sh ./ms-auth ms-auth
```

```
ms-auth/.cursor/
├── index.md, project.md, ...
├── loop-engineer.json          # projectRef: ../ms-auth
├── skills → ../.claude/skills
├── rules → ../.claude/rules
└── tasks/
```

**Fluxo de onboarding:**

1. `init-claude-root.sh` (na pasta-raiz)
2. `init-project.sh ./ms-auth ms-auth`
3. Skill `project-knowledge`

A pasta `.cursor/` **deve ser commitada** no repo de cada microserviço — é conhecimento compartilhado do projeto, não artefato temporário. Exceção: `tasks/` pode ir no `.gitignore` se preferir artefatos locais.

## 8. Tratamento de Erros

| Situação | Comportamento |
|----------|---------------|
| Branch já existe | Avisar; perguntar se usa existente ou cria sufixo `-v2` |
| `main` desatualizada | Pull; se conflito, parar e pedir intervenção |
| Sem framework de testes | Apenas guia manual |
| Testes falham após fix | Voltar para `fix-implement`; não gerar artefatos |
| Projeto não definido | Perguntar caminho antes de continuar |
| Sessão interrompida | Retomar via `continua DEV-{ID}` lendo `memory/sessions/` |

## 9. Roadmap — Pilares Originais

| Pilar | MVP | Fase 2 |
|-------|-----|--------|
| Skills | 8 skills (orquestrador + 6 fases + project-knowledge) | Skills por stack (.NET, Node…) |
| Memória externa | `sessions/` + `decisions/` + `.cursor/` por projeto + `ecosystem/` | `patterns/` automático |
| WorkTrees | Não | Skill `worktree-setup` opcional |
| Plugins & MCP | Não | MCP Jira para buscar tarefa |
| Sub-Agentes | Busca paralela em `fix-investigate` | `explore` + `ci-investigator` |
| Automação | Não | Cursor Automation ao mover card no Jira |

## 10. Critérios de Sucesso (MVP)

1. Usuário cola tarefa Jira + tipo → agente executa fluxo completo com gates
2. Branch criada com padrão correto a partir de `main`
3. Soluções investigadas com análise de impacto antes de implementar
4. Testes existentes executados; novos criados sem commit quando necessário
5. Artefatos gerados em `.cursor/tasks/DEV-{ID}/` com comentário Jira pronto
6. Sessão retomável após interrupção via `continua DEV-{ID}`
7. Framework funciona em projetos com stacks mistos (detecção automática)
8. Agente consulta `.cursor/` do projeto antes de explorar código
9. Base de conhecimento atualizada após cada tarefa concluída
10. Mapa de ecossistema documenta relações entre microserviços

## 11. Fora de Escopo (MVP)

- Integração automática com Jira (API/MCP)
- Git worktrees
- Commits e push automáticos
- Cursor Automations
- Governança de time / onboarding
- Postagem automática de comentários no Jira
