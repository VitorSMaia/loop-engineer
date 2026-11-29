# Sessão e memória

## Id da tarefa

| Fonte | Id |
|---|---|
| Link do Jira | a chave do ticket (`DEV-123`) |
| Issue do GitHub | `gh-<número>` (`gh-42`) |
| Texto livre ou arquivo | `AAAA-MM-DD-<slug>` com slug de até 5 palavras em kebab-case |

## Arquivos

```
.loop/
├── knowledge.md
└── tasks/<id>/
    ├── session.md
    └── report.md        só em tarefas só leitura
```

## Formato de `session.md`

```markdown
# Sessão <id>

- id: <id>
- fonte: <url, caminho ou "texto">
- tipo: bug|feature|refactor|analise|auditoria|bugs|pergunta
- escopo: <pastas/arquivos prováveis>
- status: em_andamento|concluida|interrompida
- fase_atual: intake|understand|plan|implement|verify|deliver
- ciclos: 0
- base: <branch de onde a branch da tarefa saiu>
- branch: <nome ou null>
- abordagem: <texto da abordagem escolhida ou null>
- comandos: test=<cmd>; lint=<cmd ou ->; build=<cmd ou ->
- atualizado: <ISO 8601>

## Critérios de aceite
1. ...

## Log
- <fase>: <uma linha do que foi feito>
```

## Retomada

No começo do intake, se `.loop/tasks/<id>/session.md` existir com `status: em_andamento` ou `interrompida`:
- pergunte se continua da `fase_atual` ou recomeça;
- continuar: leia a sessão e pule para a fase salva;
- recomeçar: sobrescreva a sessão.

## Primeira execução no projeto

Se `.loop/` não existir:
1. Crie `.loop/`.
2. Pergunte uma vez: "Versionar `.loop/` no git ou adicionar ao `.gitignore`?"
3. Se for ignorar, acrescente a linha `.loop/` ao `.gitignore` (não commite essa mudança sozinho; ela entra no primeiro commit da tarefa, se houver).
4. Grave a resposta no topo de `.loop/knowledge.md`: `- versionar_loop: sim|não`.
