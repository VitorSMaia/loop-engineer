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

Se `.cursor/index.md` ou `.cursor/rules/loop-engineer.mdc` não existir:

```bash
/path/to/LoopEngineer/bootstrap/init-project.sh <projeto> [nome-servico]
```

Isso cria `.cursor/` e symlinks para `../.claude/`.

Se `.cursor/index.md` ou `../.claude/` não existir, rode `init-claude-root.sh` na pasta-raiz.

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
