---
name: branch-setup
description: >-
  Cria branch a partir de main com padrão bugfix/ ou feature/.
  Usa checkout normal, sem worktree.
---

# Branch Setup

## Entrada

- `DEV-{ID}` extraído da tarefa
- Tipo: `bug` → prefixo `bugfix/` | `feature` → prefixo `feature/`
- Título da tarefa (para gerar slug)

## Gerar slug

1. Pegar título da tarefa
2. Remover acentos
3. Lowercase
4. Substituir espaços e caracteres especiais por `-`
5. Truncar em 40 caracteres
6. Remover `-` no início/fim

Exemplo: "Corrige login timeout" → `corrige-login-timeout`

## Branch final

```
{prefixo}DEV-{ID}-{slug}
```

Exemplo: `bugfix/DEV-1234-corrige-login-timeout`

## Comandos (executar no workspace aberto)

```bash
git fetch origin main
git checkout main
git pull origin main
git checkout -b {branch}
git branch --show-current
```

## Branch já existe

Se `git checkout -b` falhar por branch existente:

1. Informar ao usuário
2. Perguntar: usar existente OU criar com sufixo `-v2`

## Regras

- Base sempre `main`
- Não commitar, não pushar (regra global do fluxo `/code-task`)
- Não usar worktree
- Confirmar branch ativa antes de prosseguir
