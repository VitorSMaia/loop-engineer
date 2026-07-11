---
name: code-search-bugs
description: >-
  Busca por bugs no projeto-alvo: erros de lógica, edge cases não tratados,
  vazamento de recursos, código morto, contratos quebrados entre
  chamador/chamado. Relatório ranqueado por confiança — não corrige nada.
argument-hint: "[caminho/módulo opcional a focar — vazio = projeto inteiro]"
---

# /code-search-bugs

## Uso

```
/code-search-bugs [caminho ou módulo]
```

Roda dentro do projeto-alvo já aberto (workspace = projeto). Somente leitura — não cria branch, não edita código, não commita. Correção automática é papel do `/code-task`.

## Fluxo

1. Ler `.cursor/development.md` e `.cursor/architecture.md` — saber o que existe e onde procurar
2. Buscar por padrões de risco no código:
   - Exceções capturadas e ignoradas silenciosamente
   - Recursos abertos sem garantia de fechamento (arquivos, conexões, streams)
   - Condições de corrida visíveis (estado compartilhado sem lock em código concorrente)
   - Comparações/conversões de tipo suspeitas, off-by-one em loops/slices
   - Código morto ou inalcançável que sinaliza lógica quebrada
   - Contratos quebrados entre função chamadora e chamada (ex.: chamador assume que a função nunca retorna null, mas a assinatura permite)
   - `TODO`/`FIXME`/`HACK` relevantes deixados no código
3. Cruzar cada achado com os testes existentes: se não há teste cobrindo o comportamento, marcar confiança menor (não verificado em runtime) em vez de "bug confirmado"

## Saída (apresentar ao usuário e salvar em arquivo)

```markdown
## Busca de Bugs — {nome do projeto}

### Achados (por confiança)

| Confiança | Local | Cenário de falha | Sugestão |
|---|---|---|---|
| Alta\|Média\|Baixa | arquivo:linha | {input/estado} → {resultado errado/crash} | |

### TODOs/FIXMEs relevantes
{lista, se houver}
```

Salvar cópia em `.cursor/reports/bugs-{DATA}.md` (criar `.cursor/reports/` se não existir).

## Regras

- Não criar branch, não editar código, não commitar, não corrigir os achados
- Achados sem teste cobrindo o comportamento: confiança "Baixa" ou "Média", nunca "Alta" só por leitura
- Não listar estilo/formatação como bug — isso não é o escopo desta skill
