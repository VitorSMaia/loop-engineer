# Fase understand

Objetivo: saber o suficiente para agir sem chutar.

## 1. Conhecimento acumulado

Se `.loop/knowledge.md` existir, leia inteiro antes de abrir código. Ele diz stack, comandos e armadilhas já conhecidas.

Se não existir, ou tiver só a linha `versionar_loop`, preencha com o modelo abaixo (mantendo `versionar_loop`), a partir do que descobrir neste passo:

```markdown
# Conhecimento do projeto

- versionar_loop: sim|não

## Stack
- <linguagem, framework, versão relevante>

## Comandos
- test: <cmd>
- lint: <cmd ou ->
- build: <cmd ou ->

## Estrutura
- <pasta>: <papel em uma frase>

## Convenções
- <padrão de nomes, organização, estilo observado>

## Armadilhas
- <coisas que já morderam alguém>
```

## 2. Descobrir comandos

Procure, nesta ordem, e use o primeiro que existir:

| Arquivo | Onde olhar |
|---|---|
| `package.json` | `scripts.test`, `scripts.lint`, `scripts.build` |
| `Makefile` | alvos `test`, `lint`, `build` |
| `composer.json` | `scripts.test`; senão `vendor/bin/pest` ou `vendor/bin/phpunit` |
| `pyproject.toml` / `pytest.ini` | `pytest` |
| `go.mod` | `go test ./...` |
| `Cargo.toml` | `cargo test` |
| `*.csproj` / `*.sln` | `dotnet test` |
| `pom.xml` / `build.gradle` | `mvn test` / `./gradlew test` |

Não achou o comando de teste: pergunte uma vez e grave em `knowledge.md`. Projeto sem testes: grave `test: -`.

Grave os comandos em `session.md` (`comandos:`).

## 3. Explorar o código

- Comece pelo escopo da ficha. Sem escopo: `git ls-files` + grep pelos termos da tarefa (nomes de erro, endpoints, entidades).
- `git log --oneline -10 -- <arquivo>` nos arquivos centrais para ver mudanças recentes.
- Leia o código que a tarefa toca e quem chama esse código. Pare quando conseguir explicar o fluxo de ponta a ponta.
- Liste o comportamento existente que a tarefa altera ou remove (endpoint, campo, assinatura pública, formato de saída, config) e quem depende dele.

## 4. Saída por tipo

### bug, feature, refactor

Escreva critérios de aceite **verificáveis** (cada um vira um teste ou um comando com saída esperada). Comece pelos critérios informados na ficha.

```markdown
## Critérios de aceite
1. <comportamento observável> — verificado por <teste ou comando>
```

Bug: inclua um critério que reproduz o defeito. Refactor: inclua "comportamento externo inalterado — suíte existente passa".

Grave em `session.md` e siga para plan.

### pergunta

Responda direto, citando `arquivo:linha`. Não crie branch, não altere arquivos fora de `.loop/`. Marque a sessão `status: concluida`.

### analise

Relatório em `.loop/tasks/<id>/report.md` e no chat:

```markdown
## Análise — <projeto ou escopo>

### Visão geral
<o que é, para quem, stack — 3-5 frases>

### Arquitetura
<camadas/módulos e como conversam>

### Fluxos principais
1. <fluxo> — <arquivos>

### Riscos e dívidas
- <item> — `arquivo:linha`
```

### auditoria

Análise estática apenas: não execute ataques nem testes de invasão.

1. Dependências: rode a ferramenta do ecossistema se existir (`npm audit --omit=dev`, `composer audit`, `pip-audit`). Se não existir, liste as dependências e diga que a checagem de CVE não foi feita.
2. Segredos: grep por chaves, tokens e senhas em arquivos versionados (`git ls-files`), incluindo histórico recente (`git log -p -5`). Cite `arquivo:linha` e mascare o valor (só os 4 primeiros caracteres).
3. Código: entradas HTTP, queries, deserialização, upload, auth/authz, CORS/CSRF, criptografia.

```markdown
## Auditoria — <escopo>

Escopo: análise estática de código e dependências.

| Severidade | Local | Problema | Por que importa | Correção sugerida |
|---|---|---|---|---|

### Verificado sem achados
- <categorias cobertas>
```

### bugs

Procure erros de lógica, edge cases sem tratamento, recursos que vazam, condições de corrida, erros engolidos.

```markdown
## Bugs encontrados — <escopo>

| Confiança | Local | Problema | Cenário que quebra |
|---|---|---|---|
| alta\|média\|baixa | `arquivo:linha` | | <entrada → resultado errado> |
```

Liste só o que consegue descrever com um cenário concreto. Ordene por confiança.

Para `analise`, `auditoria` e `bugs`: salve o relatório, marque `status: concluida` e termine. Não altere código.
