# LoopEngineer

Plugin do Claude Code que conduz uma tarefa de engenharia do começo ao fim, como um engenheiro sênior faria: entende antes de mexer, decide com você uma única vez e entrega algo verificado por quem não implementou.

```
/loop corrigir timeout no login quando o token expira
/loop https://github.com/acme/api/issues/42
/loop https://empresa.atlassian.net/browse/DEV-1234
/loop procure bugs em src/payments
/loop como funciona a validação de assinatura?
```

## Instalar

```
/plugin install loop-engineer --marketplace joaovitorsmaia1/loop-engineer
```

Desenvolvimento local, a partir de um clone:

```
/plugin marketplace add ~/Projects/loop-engineer
/plugin install loop-engineer@loop-engineer
```

Depois de instalado, o comando aparece como `/loop` (ou `/loop-engineer:loop`).

## Como funciona

| Tipo de tarefa | O que acontece |
|---|---|
| bug, feature, refactor | entende → propõe abordagens → **você escolhe** → implementa com testes → verificação independente → resumo pronto para PR |
| análise, auditoria, busca de bugs | entende → relatório (não altera código) |
| pergunta | entende → resposta com `arquivo:linha` |

- **Um único gate:** você escolhe a abordagem uma vez; o resto roda sozinho.
- **Testes primeiro** quando o projeto tem testes.
- **Verificação independente:** um subagente confere cada critério de aceite rodando os comandos; outro revisa o diff como num PR. Nenhum dos dois vê o raciocínio de quem implementou.
- **Auto-correção:** até 3 ciclos entre implementação e verificação; depois disso, para e explica.
- **Entrega:** commits em Conventional Commits numa branch nova. Push e PR ficam com você.

## Estado no projeto

```
.loop/
├── knowledge.md            stack, comandos, convenções e armadilhas aprendidas
└── tasks/<id>/session.md   progresso da tarefa (permite retomar)
```

Na primeira execução o loop pergunta se `.loop/` deve ser versionado ou ignorado.

## Estrutura do plugin

```
skills/loop/SKILL.md         entrada e roteamento
skills/loop/references/      uma instrução por fase, lida só quando a fase começa
agents/verifier.md           confere critérios com evidência
agents/reviewer.md           revisa o diff
```

## Documentação

- [Design v2](docs/superpowers/specs/2026-11-29-loop-engineer-v2-design.md)
