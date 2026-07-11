---
name: test-validate
description: >-
  Detecta framework de testes. Fase Massa 1 (antes da implementação):
  testes dos critérios de aceite do ticket. Fase Massa 2 (depois):
  edge cases com auto-correção junto com fix-implement, até 5 ciclos.
---

# Test Validate

## Detecção de framework

| Sinal no projeto | Framework | Comando típico |
|-------------------|-----------|-----------------|
| `*.csproj` + pasta `*Tests*` | xUnit/NUnit/MSTest | `dotnet test` |
| `package.json` → jest | Jest | `npm test` ou `npx jest` |
| `package.json` → vitest | Vitest | `npx vitest run` |
| `pyproject.toml` / `pytest.ini` | pytest | `pytest` |
| `pom.xml` | JUnit/Maven | `mvn test` |
| `build.gradle` | JUnit/Gradle | `./gradlew test` |
| `composer.json` → phpunit | PHPUnit | `./vendor/bin/phpunit` |

Ler também `.cursor/conventions.md` para comando exato.

## Massa de Teste 1 (antes da implementação)

1. Rodar testes existentes da área afetada (se existirem)
2. Escrever testes que cobrem **cada critério de aceite** listado na saída de `jira-analyze` — mesmo que já existam testes parecidos, garantir que os critérios específicos do ticket estão cobertos
3. Rodar os testes novos — devem **falhar** (bug ainda presente) ou **confirmar ausência** (feature ainda não existe)
4. Manter arquivos **unstaged** — `git status` deve mostrá-los como untracked ou modified unstaged
5. **NUNCA** `git add` nos testes novos
6. Atualizar `session.md`: `fase_atual: test-validate-massa1`

## Massa de Teste 2 (depois da implementação — loop de auto-correção)

1. Re-rodar a Massa de Teste 1 — devem passar agora
2. Escrever um **segundo grupo de testes**, com valores diferentes dos da Massa 1: casos de borda, entradas vazias, valores extremos/negativos/muito grandes
3. Rodar Massa 1 + Massa 2 juntas
4. Se **todas passarem**: seguir para `task-artifacts`
5. Se **alguma falhar**:
   - Incrementar `ciclo_correcao` em `session.md`
   - Se `ciclo_correcao <= 5`: voltar para `fix-implement` com a lista de falhas, repetir a partir do passo 1 desta seção
   - Se `ciclo_correcao > 5`: **parar o loop**, mostrar o histórico de tentativas e as falhas atuais, pedir intervenção manual — não gerar artefatos finais

## Sem framework detectado

- Não inventar testes
- Gerar apenas guia manual detalhado em `test-guide.md`

## Saída

```markdown
## Testes — DEV-{ID}

- **Framework:** {name}
- **Comando:** `{cmd}`
- **Massa 1:** {N} passando, {M} falhando
- **Massa 2:** {N} passando, {M} falhando
- **Ciclos de auto-correção:** {ciclo_correcao}/5
- **Novos testes (não commitados):** {files}
```
