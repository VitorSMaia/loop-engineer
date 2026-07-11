---
name: code-analysis-security
description: >-
  Auditoria estática de segurança do projeto-alvo: dependências com CVEs
  conhecidas, segredos hardcoded, padrões de vulnerabilidade no código
  (injection, auth fraca, criptografia insegura, CORS/CSRF, path traversal).
  Não executa testes de invasão contra sistemas em produção.
argument-hint: "[caminho/módulo opcional a focar — vazio = projeto inteiro]"
---

# /code-analysis-security

## Uso

```
/code-analysis-security [caminho ou módulo]
```

Roda dentro do projeto-alvo já aberto (workspace = projeto). Somente leitura — não cria branch, não edita código, não commita.

**Escopo: análise estática de código e dependências.** Não executa ataques nem testes de invasão contra sistemas em produção — isso exige autorização explícita e infraestrutura fora do alcance desta skill.

## Fluxo

1. Ler `.cursor/project.md` e `.cursor/integrations.md` — saber stack e integrações para focar nas classes de vulnerabilidade relevantes
2. **Dependências:** localizar manifesto (`package.json`, `requirements.txt`, `*.csproj`, `pom.xml`, `go.mod`, `composer.json`). Se houver ferramenta de auditoria disponível no ambiente (`npm audit`, `pip-audit`, etc.), rodar. Senão, listar as dependências e sinalizar que a checagem de CVE precisa ser manual
3. **Segredos hardcoded:** grep por padrões de chave de API, senha, token em código-fonte e arquivos de config versionados (não em `.gitignore`)
4. **Código:** revisar as áreas indicadas por `integrations.md` (pontos de entrada HTTP, queries a banco, deserialização) buscando:
   - Injection (SQL, comando, template)
   - Auth/authz fraca ou ausente em endpoints sensíveis
   - Criptografia insegura (MD5/SHA1 para senha, chaves fracas, uso de `Math.random`/equivalente para tokens de segurança)
   - CORS/CSRF mal configurado
   - Path traversal / upload sem validação
   - Deserialização insegura de input externo

## Saída (apresentar ao usuário e salvar em arquivo)

```markdown
## Auditoria de Segurança — {nome do projeto}

**Escopo:** análise estática de código e dependências. Não inclui testes de invasão contra sistemas em produção.

### Achados

| Severidade | Local | Descrição | Por que importa | Correção sugerida |
|---|---|---|---|---|
| Critical\|High\|Medium\|Low | arquivo:linha | | | |

### Dependências verificadas
{lista + CVEs encontradas, se houver}

### Nenhum achado em
{categorias verificadas sem problema — deixa claro o que foi coberto}
```

Salvar cópia em `.cursor/reports/security-{DATA}.md` (criar `.cursor/reports/` se não existir).

## Regras

- Não criar branch, não editar código, não commitar
- Não executar exploits nem ataques reais — apenas leitura e análise estática
- Se não houver ferramenta de auditoria de dependências disponível, dizer isso explicitamente em vez de inventar resultado
