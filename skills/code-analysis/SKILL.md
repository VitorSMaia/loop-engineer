---
name: code-analysis
description: >-
  Analisa e sintetiza o entendimento completo do projeto-alvo: identidade,
  arquitetura, integrações, o que já está implementado e convenções.
  Reaproveita/atualiza a base .cursor/ via project-knowledge quando necessário.
argument-hint: "[caminho/módulo opcional a focar — vazio = projeto inteiro]"
---

# /code-analysis

## Uso

```
/code-analysis [caminho ou módulo]
```

Roda dentro do projeto-alvo já aberto (workspace = projeto). Somente leitura — não cria branch, não edita código, não commita.

## Fluxo

1. Checar se `.cursor/index.md` existe e está preenchido (sem placeholders "a definir" nos campos essenciais de `project.md`/`architecture.md`)
2. Se não existir ou estiver desatualizado: invocar a skill `project-knowledge` para preencher/atualizar a base `.cursor/` antes de continuar
3. Ler, nesta ordem: `.cursor/index.md` → `project.md` → `integrations.md` → `development.md` → `architecture.md` → `conventions.md`
4. Se um argumento (caminho/módulo) foi passado, focar a síntese nessa área — mas ainda ler a base inteira para contexto
5. Sintetizar em um relatório único (não apenas colar os arquivos)

## Saída (apresentar ao usuário)

```markdown
## Análise — {nome do projeto}

### Identidade
{propósito, stack, responsabilidade — de project.md}

### Arquitetura
{módulos, camadas, diretórios-chave — de architecture.md}

### Integrações
{serviços, APIs, filas, bancos — de integrations.md}

### Já implementado
{features/endpoints principais — de development.md}

### Convenções
{padrões de código, testes — de conventions.md}

### Observações
{lacunas na base de conhecimento, se houver}
```

## Regras

- Não criar branch, não editar código, não commitar
- Não duplicar a lógica de `project-knowledge` — invocá-la quando a base estiver ausente/desatualizada, não reimplementar a leitura de projeto
- Se o argumento apontar para um módulo que não existe, informar e listar os módulos reais de `architecture.md`
