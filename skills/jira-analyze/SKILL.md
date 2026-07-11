---
name: jira-analyze
description: >-
  Analisa tarefa Jira a partir do link informado pelo usuário. Busca o
  conteúdo da URL, lê base .cursor/ do projeto antes de explorar código.
  Produz resumo, requisitos e escopo.
---

# Jira Analyze

## Entrada

- **Link Jira** (obrigatório) — ex.: `https://sua-empresa.atlassian.net/browse/DEV-1234`
- Tipo informado: `bug de sustentação` ou `feature`
- Referência do projeto: `../{nome}` — resolver na pasta-raiz (irmão de LoopEngineer)

## Obter conteúdo da tarefa

### 1. Extrair DEV-ID do link

Regex na URL: `DEV-\d+` (ex.: `/browse/DEV-1234` → `DEV-1234`)

### 2. Buscar conteúdo

1. Tentar acessar o link (fetch da página)
2. Extrair: título, descrição, critérios de aceite, passos para reproduzir, tipo/campos visíveis
3. Se o fetch falhar (login, VPN, permissão):
   - Informar que não foi possível acessar o Jira automaticamente
   - Pedir ao usuário colar o **texto da tarefa** no chat
   - Continuar com o texto colado

### 3. Registrar link na sessão

Salvar URL em `LoopEngineer/memory/sessions/DEV-{ID}.md`:

```markdown
- jira_url: {url}
```

## Ordem de leitura do projeto (OBRIGATÓRIA)

1. `{projeto}/.cursor/index.md`
2. `{projeto}/.cursor/project.md`
3. `{projeto}/.cursor/integrations.md`
4. `{projeto}/.cursor/development.md`
5. `{projeto}/.cursor/architecture.md`
6. `{projeto}/.cursor/conventions.md`

Se `LoopEngineer/memory/ecosystem/microservices-map.md` existir e a tarefa mencionar outro serviço, ler também.

Essa é a única leitura desses arquivos no fluxo — `fix-investigate` e `test-validate` reaproveitam este contexto, não releem.

## Extrair da tarefa

- **DEV-ID:** do link ou regex `DEV-\d+` no conteúdo
- **Título:** campo Summary/Título ou `<title>` da página
- **Descrição, critérios de aceite, passos para reproduzir** (bugs)

## Saída (apresentar ao usuário)

```markdown
## Entendimento — DEV-{ID}

**Link:** {jira_url}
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
- Link Jira é a entrada padrão; texto colado é fallback quando o fetch falhar
