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

Comando exato em `conventions.md`, já lido por `jira-analyze` — não reler.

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
