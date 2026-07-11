# /code-analysis, /code-analysis-security, /code-search-bugs — Design Spec

> Documentação estática para humanos — nenhuma skill lê este arquivo em runtime. Não referenciar a partir de `skills/`.

**Data:** 2026-07-11
**Status:** Aprovado
**Autor:** João Maia + Claude

## 1. Visão Geral

Três comandos de análise somente-leitura, complementares ao `/code-task` (que implementa mudanças). Todos seguem o mesmo padrão de plugin já usado por `skills/code-task/SKILL.md`: `skills/{nome}/SKILL.md` com `argument-hint` opcional. Nenhum deles cria branch, edita código ou commita — a saída é sempre um relatório.

### Decisões de escopo

| Decisão | Escolha |
|---|---|
| Entrada | `argument-hint` opcional — caminho/módulo a focar; vazio = projeto inteiro |
| Onde roda | Dentro do projeto-alvo já aberto (mesmo modelo do `/code-task`) |
| Mutação | Nenhuma — somente leitura, sem git, sem edição |
| Base de conhecimento | Consultam `.cursor/` antes de explorar código, como as outras skills |
| Persistência | Relatório sempre mostrado no chat; cópia salva em `.cursor/reports/{comando}-{DATA}.md` |
| `/code-analysis-security` escopo | Auditoria estática (código + dependências) — **não** pentest ao vivo contra infraestrutura/URLs de produção |

## 2. `/code-analysis`

**Reaproveita o motor de `project-knowledge`** (skill já existente) em vez de duplicar lógica de leitura de projeto.

### Fluxo

1. Checar se `.cursor/index.md` existe e parece atual (não tem placeholders "a definir" nos campos essenciais)
2. Se não existir ou estiver desatualizado: invocar `project-knowledge` para preencher/atualizar a base
3. Ler `.cursor/*.md` (mesma ordem de `jira-analyze`: index → project → integrations → development → architecture → conventions)
4. Sintetizar em um relatório único, indo além dos arquivos individuais

### Saída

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

## 3. `/code-analysis-security`

### Fluxo

1. Ler `.cursor/` (stack, integrações — para saber quais classes de vulnerabilidade são relevantes)
2. Verificar dependências: procurar arquivo de manifesto (`package.json`, `requirements.txt`, `*.csproj`, `pom.xml`, `go.mod`, `composer.json`) e sinalizar pacotes com CVEs conhecidas (se houver ferramenta disponível no ambiente — ex.: `npm audit`, `pip-audit`; senão, listar dependências para checagem manual)
3. Grep por padrões de segredo hardcoded: chaves de API, senhas, tokens em código-fonte e arquivos de config versionados
4. Revisar código nas áreas indicadas por `integrations.md` (pontos de entrada HTTP, queries a banco, deserialização) buscando:
   - Injection (SQL, comando, template)
   - Auth/authz fraca ou ausente em endpoints sensíveis
   - Criptografia insegura (MD5/SHA1 para senha, chaves fracas)
   - CORS/CSRF mal configurado
   - Path traversal / upload sem validação
   - Deserialização insegura de input externo

### Saída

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
{categorias verificadas sem problema, para deixar claro o que foi coberto}
```

Salvar cópia em `.cursor/reports/security-{DATA}.md`.

## 4. `/code-search-bugs`

### Fluxo

1. Ler `.cursor/development.md` e `architecture.md` (saber o que existe e onde)
2. Buscar por padrões de risco no código:
   - Exceções capturadas e ignoradas silenciosamente
   - Recursos abertos sem garantia de fechamento (arquivos, conexões, streams)
   - Condições de corrida visíveis (estado compartilhado sem lock em código concorrente)
   - Comparações/conversões de tipo suspeitas, off-by-one em loops/slices
   - Código morto ou inalcançável que sinaliza lógica quebrada
   - Contratos quebrados entre função chamadora e chamada (ex.: chamador assume que função nunca retorna null, mas a assinatura permite)
   - `TODO`/`FIXME`/`HACK` relevantes deixados no código
3. Cruzar com testes existentes: um comportamento sem nenhum teste cobrindo é sinalizado com confiança menor (não verificado em runtime), não como bug confirmado

### Saída

```markdown
## Busca de Bugs — {nome do projeto}

### Achados (por confiança)

| Confiança | Local | Cenário de falha | Sugestão |
|---|---|---|---|
| Alta\|Média\|Baixa | arquivo:linha | {input/estado} → {resultado errado/crash} | |

### TODOs/FIXMEs relevantes
{lista, se houver}
```

Salvar cópia em `.cursor/reports/bugs-{DATA}.md`.

## 5. Estrutura de arquivos

```
skills/
├── code-analysis/SKILL.md          (novo)
├── code-analysis-security/SKILL.md (novo)
└── code-search-bugs/SKILL.md       (novo)
```

Cada `SKILL.md` segue o mesmo formato de frontmatter de `skills/code-task/SKILL.md` (name, description, argument-hint).

## 6. Fora de Escopo

- Execução de exploits reais contra sistemas em produção (testes de invasão ao vivo)
- Correção automática dos achados (isso é papel do `/code-task`)
- Integração com scanners de terceiros além dos já instalados no ambiente (ex.: não instala `npm audit`/`pip-audit` se não existir)
- Agendamento/execução periódica automática desses comandos
