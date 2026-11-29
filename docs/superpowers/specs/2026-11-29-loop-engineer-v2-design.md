# LoopEngineer v2 — design

Data: 2026-11-29
Status: aprovado no brainstorming, aguardando revisão do spec

## Objetivo

Transformar o LoopEngineer de um fluxo preso a tarefas do Jira em um plugin do Claude Code que recebe **qualquer descrição de tarefa** (texto livre, issue do GitHub, link do Jira ou arquivo), entende o tipo e executa com o rigor de um engenheiro sênior: entende antes de mexer, propõe abordagens, implementa com testes, é verificado por alguém que não implementou e entrega commits prontos para PR.

Também organizar o `~/.claude` para que o plugin seja carregado em toda sessão.

## Decisões

| Tema | Decisão |
|---|---|
| Entrada | Qualquer descrição. O intake normaliza em uma ficha. |
| Autonomia | Um único gate, no plano. Depois dele o loop roda até o fim, com auto-correção. |
| Vendor `skills/compound-engineering/` | Removido (261 arquivos de terceiros). Quem quiser usa o plugin original pelo marketplace. |
| Estado e memória | `.loop/` na raiz do projeto, neutro entre Claude Code e Cursor. |
| Entrega | Commits atômicos (Conventional Commits) numa branch nova. Sem push, sem PR. |
| Arquitetura | Uma skill de entrada (`/loop`) com fases em `references/`, mais dois subagentes (`verifier`, `reviewer`). |

## Estrutura

```
loop-engineer/
├── .claude-plugin/
│   ├── plugin.json            v2.0.0
│   └── marketplace.json       marketplace local com um único plugin
├── skills/loop/
│   ├── SKILL.md               classifica, roteia as fases, regras globais (alvo: ≤150 linhas)
│   └── references/
│       ├── intake.md
│       ├── understand.md
│       ├── plan.md
│       ├── implement.md
│       ├── verify.md
│       ├── deliver.md
│       └── session.md
├── agents/
│   ├── verifier.md
│   └── reviewer.md
├── docs/                      specs e plans (mantidos)
└── README.md                  reescrito
```

Removidos: `skills/compound-engineering/`, as 11 skills atuais (`branch-setup`, `code-analysis`, `code-analysis-security`, `code-search-bugs`, `code-task`, `fix-implement`, `fix-investigate`, `jira-analyze`, `project-knowledge`, `task-artifacts`, `test-validate`), `bootstrap/`, `.cursor/rules/` e `memory/`. O conteúdo útil delas é reescrito nas references:

| Origem | Destino |
|---|---|
| `fix-investigate` (3 abordagens com veredito de viabilidade) | `plan.md` |
| `test-validate` (Massa 1 antes, Massa 2 de edge cases) | `implement.md` e `verify.md` |
| `task-artifacts` (rationale, retenção de padrões) | `deliver.md` |
| `jira-analyze` (detecção de tipo, retomada de sessão) | `intake.md` e `session.md` |
| `project-knowledge` | `understand.md` |
| `code-analysis`, `code-analysis-security`, `code-search-bugs` | `understand.md`, ramo de tarefas só leitura |
| `branch-setup` | `implement.md` |

## Fluxo

`SKILL.md` lê só o necessário: cada fase é um arquivo em `references/` carregado quando a fase começa.

| Tipo | Fases | Gate |
|---|---|---|
| bug, feature, refactor | intake → understand → plan → implement → verify → deliver | no plan |
| análise, auditoria, busca de bugs | intake → understand → relatório | nenhum |
| pergunta | intake → understand → resposta | nenhum |

- O intake mostra a classificação numa linha (`Tipo: bug · Escopo: src/auth · Id: DEV-123`). O usuário pode corrigir no gate.
- Tarefa pequena (um arquivo, mudança óbvia): o plan apresenta uma abordagem em vez de três; o gate continua.
- Auto-correção: falha no verify volta para o implement, no máximo 3 ciclos. No quarto, o loop para e relata o que falhou e o que tentou.

### Fases

**intake** — Identifica a fonte (texto, URL do GitHub via `gh`, URL do Jira via conector/MCP quando disponível, caminho de arquivo). Produz a ficha: título, descrição, tipo, escopo provável, id. Se a fonte não puder ser lida (Jira sem conector), pede ao usuário que cole o conteúdo.

**understand** — Lê `.loop/knowledge.md` antes de explorar código. Explora o código relevante, descobre comandos de teste/lint/build. Para tarefas que mudam código, escreve critérios de aceite verificáveis. Para análise/auditoria/busca de bugs, produz o relatório (achados com arquivo:linha, gravidade e confiança) e termina sem alterar nada.

**plan** — Duas ou três abordagens, cada uma com: o que muda, arquivos, risco, esforço, veredito de viabilidade. Recomenda uma. **Gate**: o usuário escolhe ou ajusta.

**implement** — Verifica working tree limpo. Cria a branch `<tipo>/<id>-<slug>` a partir da branch atual. Com testes no projeto: escreve primeiro os testes dos critérios (Massa 1), vê falharem, implementa até passarem. Commits atômicos em Conventional Commits, sem linhas de atribuição.

**verify** — Roda testes, lint e build descobertos. Chama `verifier` e `reviewer` em paralelo. Achado bloqueante do reviewer ou critério ❌ do verifier volta para o implement (conta um ciclo). Sugestões vão para o resumo.

**deliver** — Resumo final: o que mudou, por quê (rationale da abordagem), evidência de verificação, sugestões não aplicadas, texto pronto para descrição de PR. Acrescenta ao `knowledge.md` o que aprendeu. Marca a sessão como concluída.

## Estado (`.loop/`)

```
.loop/
├── knowledge.md
└── tasks/<id>/
    ├── session.md
    └── report.md      só em tarefas só leitura
```

- `<id>`: id do Jira ou issue quando existir (`DEV-123`, `gh-42`); para texto livre, `AAAA-MM-DD-<slug>`.
- `session.md` guarda: ficha, tipo, critérios, abordagem escolhida, `fase_atual`, `ciclos`, branch, log curto por fase. Cada fase atualiza ao terminar.
- Retomada: sessão incompleta com o mesmo id → pergunta se continua da `fase_atual`.
- `knowledge.md`: criado no primeiro understand (stack, comandos reais, estrutura, convenções). O deliver só acrescenta. Acima de ~150 linhas, o deliver consolida.
- Na primeira execução num projeto, pergunta uma vez se `.loop/` vai para o `.gitignore` e grava a resposta no `knowledge.md`.

## Subagentes

Só rodam em tarefas que mudam código.

**verifier** — Entrada: critérios de aceite, comandos de teste, nome da branch. Não recebe o raciocínio da implementação. Roda os comandos e devolve, para cada critério, ✅ ou ❌ com a evidência (comando e trecho da saída). Sem testes no projeto, monta e executa uma checagem reproduzível (script ou comando) e marca "sem cobertura automatizada".

**reviewer** — Entrada: `git diff <base>...HEAD` e `knowledge.md`. Devolve achados ordenados por gravidade (`bloqueante`, `sugestão`) com arquivo:linha e uma frase de justificativa. Cobre correção, segurança e simplicidade. Não edita arquivos.

## Erros e limites

- Comando de teste desconhecido: procura em `package.json`, `Makefile`, `composer.json`, `pyproject.toml`; se não achar, pergunta uma vez e grava no knowledge.
- Working tree sujo no início do implement: para e pergunta (stash, seguir em cima, cancelar). Nunca descarta mudanças.
- Nunca, sem pedido explícito: push, abrir PR, comentar no Jira/GitHub, `git reset --hard`, apagar arquivos fora do escopo da tarefa.
- Estouro de ciclos ou branch já existente: para e relata.

## Testes do plugin

1. `claude plugin validate` no repo, mais conferência do frontmatter da skill e dos agents.
2. Três cenários de fumaça com `claude -p` numa cópia descartável do `webhook-receiver`:
   - pergunta ("como a assinatura é validada?"): resposta, nenhum arquivo alterado, nenhuma branch;
   - análise ("procure bugs em src/"): relatório, nenhum arquivo alterado;
   - tarefa pequena (feature `GET /health`), com a abordagem já informada na entrada para passar pelo gate em modo headless: branch criada, commits, testes verdes, resumo.
3. Resultados registrados no plan. Eval formal com `claude plugin eval` fica para depois.

## Organização do `~/.claude`

- Instalar o plugin via marketplace local: `/plugin marketplace add ~/Projects/loop-engineer` e `/plugin install loop-engineer@loop-engineer`.
- `~/.claude/CLAUDE.md`: manter a regra dos grupos da barra lateral e acrescentar uma seção curta de preferências: responder em português; commits em Conventional Commits sem atribuição de IA; nunca push ou PR sem pedido; usar `/loop` para tarefas de código.
- `settings.json`, plugins sincronizados e permissões: sem mudança.

## Fora de escopo

- Modos de autonomia configuráveis (`--auto`, `--step`).
- Push e abertura de PR.
- Suíte de eval formal.
- Suporte a outras ferramentas além de Claude Code (o `.loop/` é neutro, mas não haverá regras do Cursor).
