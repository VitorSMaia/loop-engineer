# Fase plan

Objetivo: escolher, junto com o usuário, como resolver.

## 1. Viabilidade

Antes das abordagens, um veredito de uma linha:
- `viável`
- `viável com ressalvas — <quais>`
- `inviável como descrita — <motivo>`

Inviável: pare aqui, explique o que falta e sugira o que tornaria viável. Não force abordagens.

## 2. Abordagens

- Padrão: **2 ou 3** abordagens realmente diferentes (não variações de nome).
- Tarefa pequena (um arquivo, mudança óbvia, sem decisão de design): **1** abordagem.

```markdown
## Plano — <id>

Viabilidade: <veredito>
Impacto em comportamento existente: <o que muda para quem já usa, ou "nenhum">
Alertas da fonte: <...ou "nenhum">

| # | Abordagem | O que muda | Arquivos | Risco | Esforço | Viável |
|---|---|---|---|---|---|---|
| A | | | | baixo\|médio\|alto | P\|M\|G | sim\|com ressalvas\|não |
| B | | | | | | |
| C | | | | | | |

**Recomendo <X>** porque <motivo ligado ao projeto, não genérico>.

Critérios de aceite:
1. ...

Branch: `<nome conforme references/session.md>`
```

Na recomendação, prefira a menor mudança que cumpre os critérios e segue as convenções do `knowledge.md`.

## 3. GATE

Pare e espere. O usuário pode: escolher A/B/C, pedir ajuste, corrigir o tipo ou os critérios.

Registre em `session.md`: `abordagem: <letra — texto>`, critérios finais, `fase_atual: plan`.
