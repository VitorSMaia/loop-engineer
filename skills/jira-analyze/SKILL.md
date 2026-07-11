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
