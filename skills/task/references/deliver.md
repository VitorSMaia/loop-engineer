# Fase deliver

Objetivo: entregar algo que o usuário revisa em dois minutos e transforma em PR sem reescrever.

## 1. Resumo no chat

```markdown
## <id> — <título>

**Branch:** `<branch>` (a partir de `<base>`) · <n> commits · sem push

### O que mudou
- <mudança> — `arquivo`

### Por que assim
<2-4 frases: a abordagem escolhida e por que ela venceu as outras>

### Verificação
- test: `<cmd>` → <resultado>
- <critério 1> ✅ — <evidência curta>
- Revisão independente: aprovada · <n> sugestões

### Sugestões não aplicadas
- <arquivo:linha — sugestão> (ou "nenhuma")

### Descrição para o PR
<bloco pronto para colar: contexto, mudança, como testar>
```

Sem testes automatizados no projeto: escreva "sem cobertura automatizada" na verificação.

## 2. Conhecimento

Acrescente ao `.loop/knowledge.md` só o que vai ajudar a próxima tarefa e ainda não está lá: comando novo, convenção confirmada, armadilha encontrada. Não reescreva o que existe.

Se o arquivo passar de ~150 linhas, consolide: junte duplicados, remova o que ficou desatualizado, mantenha as seções.

## 3. Fechar a sessão

`session.md`: `fase_atual: deliver`, `status: concluida`, `atualizado`.

Se `versionar_loop: sim`, commite `.loop/` com `docs(loop): update knowledge for <id>` (depois de fechar a sessão).

Lembre o usuário que push e PR ficam com ele.
