---
name: fix-implement
description: >-
  Implementa solução aprovada com mudança mínima. Não commita.
---

# Fix Implement

## Pré-condição

Solução aprovada pelo usuário. Testes preparados (se aplicável).

## Procedimento

1. Implementar **somente** o escopo aprovado
2. Mudança mínima — sem refatoração fora do escopo
3. Listar cada arquivo alterado com resumo da mudança

## Saída

```markdown
## Implementação — DEV-{ID}

| Arquivo | Alteração |
|---------|-----------|
| | |

**Próximo passo:** re-rodar testes (skill test-validate)
```

## Regras

- Não commitar, não pushar, não postar no Jira (regras globais do fluxo `/code-task`)
- Não refatorar código adjacente
- Se encontrar bloqueio, parar e informar
