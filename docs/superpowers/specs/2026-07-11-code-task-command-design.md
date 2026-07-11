# /code-task — Design Spec

> Documentação estática para humanos — nenhuma skill lê este arquivo em runtime. Não referenciar a partir de `skills/`.

**Data:** 2026-07-11
**Status:** Aprovado
**Autor:** João Maia + Claude

## 1. Visão Geral

`/code-task` é um slash command que substitui o fluxo atual do `loop-engineer` (gatilho por linguagem natural). Recebe só o link de uma tarefa Jira, resolve tipo (bug/feature) sozinho, apresenta 3 abordagens de solução, e — após a escolha do usuário — executa um ciclo TDD autônomo (testes → implementação → validação cruzada com auto-correção → documentação → retenção de conhecimento) até o fim, sem paradas adicionais.

É o primeiro de quatro comandos planejados (`/code-analysis`, `/code-analysis-security`, `/code-search-bugs` ficam para specs futuras) e a primeira peça da migração de LoopEngineer para um plugin Claude Code.

### Decisões de escopo

| Decisão | Escolha |
|---|---|
| Substitui `loop-engineer`? | Sim — orquestração migra para o command file; skills filhas são reaproveitadas |
| Entrada | Só o link do Jira. Tipo (bug/feature) é auto-detectado |
| Onde roda | Dentro do projeto-alvo já aberto (workspace = projeto). Sem `../nome`, sem pasta-irmã |
| Gates | Um único gate: escolha entre 3 abordagens (passo 2). Resto do fluxo é autônomo |
| Loop de auto-correção | Máx. 5 ciclos entre implementação e validação cruzada antes de pedir ajuda |
| Ecossistema de microsserviços | Fora de escopo — fazia sentido só no modelo de pasta-irmã |

## 2. Arquitetura

### 2.1 Componente novo

```
LoopEngineer/commands/code-task.md    # slash command, entry point
```

Contém a orquestração (equivalente ao que `loop-engineer` SKILL.md fazia), mas aciona as skills filhas diretamente em vez de depender de gatilho por linguagem natural.

### 2.2 Skill aposentada

`skills/loop-engineer/` é removida. Seu papel de orquestrador passa para `commands/code-task.md`.

### 2.3 Skills filhas reaproveitadas (com ajustes)

| Skill | Ajuste necessário |
|---|---|
| `jira-analyze` | Remove exigência de `Tipo` e `Projeto` como input. Passa a detectar tipo pelo campo Issue Type do Jira (heurística no título/descrição como fallback se o fetch falhar). Remove seu gate próprio — não pausa mais sozinha. |
| `fix-investigate` | Passa a gerar **exatamente 3** abordagens (hoje é "2-3"). Adiciona veredito explícito de viabilidade por abordagem. Mantém seu gate — vira o **único** gate do fluxo. |
| `branch-setup` | Sem mudança. |
| `test-validate` | Passa a ter dois papéis nomeados: **Massa de Teste 1** (antes da implementação, cobre os critérios de aceite do ticket, confirma que falha/não existe) e **Massa de Teste 2** (depois da implementação, valores diferentes/edge cases/vazios/extremos). Ganha o loop de auto-correção com `fix-implement` (máx. 5 ciclos). |
| `fix-implement` | Sem mudança na lógica; passa a poder ser invocada mais de uma vez dentro do loop de auto-correção. |
| `task-artifacts` | `task-report.md` ganha seção obrigatória de **Rationale**. Ganha um passo novo: retenção de conhecimento (3 regras/padrões aprendidos, anexados em `{projeto}/.cursor/patterns.md`). |

## 3. Fluxo

```
/code-task <link-jira>
  → [1] jira-analyze: buscar ticket, detectar tipo, ler .cursor/ do projeto
  → [2] fix-investigate: checar viabilidade, gerar 3 abordagens com impacto   [GATE — única pausa]
  → [3] branch-setup: criar branch a partir de main
  → [4] test-validate (Massa 1): testes dos critérios de aceite, confirma que falham/não existem
  → [5] fix-implement: implementar abordagem escolhida
  → [6] test-validate (Massa 2): edge cases/valores extremos
        → falhou? volta pro [5], repete (máx. 5 ciclos, senão para e pede ajuda)
  → [7] task-artifacts: task-report.md (o que foi feito + rationale + resultado dos testes) + jira-comment.md
  → [8] task-artifacts: retenção de conhecimento → {projeto}/.cursor/patterns.md
```

### 3.1 Detecção de tipo (bug/feature)

1. Campo Issue Type da página do Jira (ex.: "Bug" → bugfix, "Story"/"Task" → feature)
2. Se o fetch falhar ou o campo não for claro: heurística no título/descrição (palavras como "erro", "corrigir", "não funciona" → bug)
3. Se ainda ambíguo: perguntar ao usuário antes do passo 2

### 3.2 Retomar sessão

Se já existe `session.md` incompleto para aquele DEV-ID, o comando detecta e pergunta se quer continuar de onde parou. Não há mais atalho `continua DEV-{ID}` separado — é automático.

## 4. Armazenamento

```
{projeto}/.cursor/tasks/DEV-{ID}/
├── session.md          # etapa atual, branch, abordagem escolhida, timestamp
├── task-report.md      # o que foi feito + rationale + resultado dos testes
└── jira-comment.md     # comentário pronto para colar no Jira

{projeto}/.cursor/patterns.md   # append-only — regras/padrões aprendidos por tarefa
```

Tudo dentro do projeto-alvo. `LoopEngineer/memory/sessions/` e `LoopEngineer/memory/decisions/` deixam de ser usados por este fluxo.

## 5. Tratamento de Erros

| Situação | Comportamento |
|---|---|
| Fetch do Jira falha | Pedir para colar o texto do ticket |
| Tipo (bug/feature) ambíguo | Perguntar ao usuário antes do passo 2 |
| Branch já existe | Avisar; perguntar se reusa ou cria sufixo `-v2` |
| Massa de Teste 2 falha 5 ciclos seguidos | Parar o loop, mostrar o que foi tentado, pedir intervenção manual |
| Sem framework de teste detectado | Só guia manual, sem massa 1/2 automatizada |
| Sessão incompleta encontrada | Perguntar se retoma ou começa nova |

## 6. Critérios de Sucesso

1. `/code-task <link>` sozinho é suficiente para iniciar o fluxo — sem bloco de texto colado
2. Tipo (bug/feature) é resolvido sem input explícito na maioria dos casos
3. Usuário só é interrompido uma vez (escolha entre 3 abordagens)
4. Testes cobrindo critérios de aceite existem antes da implementação
5. Testes de edge case existem depois da implementação, com auto-correção até passar (ou parar com clareza após 5 ciclos)
6. Relatório final tem rationale explícito, não só lista de mudanças
7. Conhecimento aprendido persiste em `.cursor/patterns.md` para tarefas futuras
8. Sessão interrompida é retomável sem comando separado

## 7. Fora de Escopo

- `/code-analysis`, `/code-analysis-security`, `/code-search-bugs` (specs próprios)
- Mapa de ecossistema entre microsserviços (`memory/ecosystem/`)
- Empacotamento como plugin Claude Code (`.claude-plugin/plugin.json`)
- Modos configuráveis de gate (ex.: `--revisar`) — só o gate fixo do passo 2 por agora
- Integração automática com Jira além de leitura (não posta comentário sozinho)
