---
name: sast-lite
description: 'Analisar código estaticamente em busca de padrões de SQL injection, command injection, XSS, SSRF, path traversal e desserialização insegura. Use ao criar ou alterar handlers, consultas, integrações HTTP ou processamento de arquivos.'
argument-hint: '[arquivo | diretório | "diff" — default: diff atual]'
user-invocable: true
disable-model-invocation: false
allowed-tools:
  - read
  - grep
  - glob
  - exec
permissions:
  allow:
    - Exec(git diff)
    - Exec(git status)
  deny:
    - Exec(curl *)
    - Exec(wget *)
    - Exec(git push)
    - Exec(git commit)
    - Exec(rm *)
triggers:
  - user
  - model
---

# SAST Lite

## Objetivo

Encontrar fluxos potencialmente vulneráveis entre entradas não confiáveis e
operações sensíveis, com evidência `arquivo:linha`, contexto e correção
específica para a stack. A skill faz análise estática e é somente leitura.

## Quando usar

- Diff que altere handlers HTTP, consultas SQL, chamadas a processos,
  renderização de HTML, clientes HTTP ou operações com paths de arquivos.
- Código que desserialize dados externos ou recebidos do usuário.
- Usuário mencionar SAST, Veracode, SQL injection, command injection, XSS,
  SSRF, path traversal ou desserialização insegura.
- Revisão de segurança de um arquivo, diretório ou diff.

## Limites

- NÃO executar a aplicação, payloads, exploits, requests HTTP ou testes contra
  sistemas locais/remotos.
- NÃO instalar ferramentas ou baixar regras/configurações.
- NÃO enviar código-fonte, relatórios ou artefatos ao Veracode sem autorização
  explícita e sem seguir a integração aprovada pela empresa.
- NÃO presumir CLI, API, formato de relatório, configuração ou acesso ao
  Veracode; esses detalhes dependem do fluxo corporativo.
- NÃO modificar código nem arquivos do projeto; entregar recomendações.
- NÃO afirmar que o projeto está seguro ou que a varredura é completa.
- NÃO duplicar auditoria de dependências (`dependency-audit`), credenciais
  (`secrets-scan`) ou autorização por objeto (`idor-check`).

## Escopo das verificações

- SQL injection: entrada externa alcançando SQL dinâmico sem parâmetros.
- Command injection: entrada externa alcançando execução de comandos.
- XSS: entrada externa chegando a um contexto HTML/DOM sem encoding adequado.
- SSRF: entrada externa controlando URL ou destino de uma conexão de saída.
- Path traversal: entrada externa controlando path de leitura/escrita.
- Desserialização insegura: dados não confiáveis chegando a desserializadores
  perigosos.

O scanner corporativo, como o Veracode, é a fonte de resultados automatizados
quando um relatório ou saída aprovada é fornecida. Esta skill interpreta e
contextualiza esses resultados; não presume uma integração ou substitui o
scanner.

## Fluxo obrigatório

1. **Definir o escopo**:
   - Argumento com arquivo/diretório: verificar somente esses caminhos.
   - `diff`: considerar mudanças staged e unstaged em relação ao `HEAD`.
   - Sem argumento: usar o diff atual; se estiver vazio, pedir ou identificar
     um escopo explícito antes de ampliar a análise.
2. **Identificar stack e fluxo**:
   - Detectar linguagem, framework e pontos de entrada relevantes.
   - Mapear entrada → transformações/validações → sink.
   - Consultar `references/fontes-de-input.md` e
     `references/padroes-por-vuln.md`.
3. **Usar os resultados SAST disponíveis**:
   - Se o usuário fornecer findings ou relatório Veracode, registrar os dados
     disponíveis: produto/scanner, identificação e data do scan, severidade
     original, categoria/CWE, arquivo/linha e trace.
   - Não exigir formato específico de relatório nem presumir CLI/API.
   - Se não houver resultado automatizado, fazer revisão estática manual e
     declarar explicitamente que não houve scan Veracode nem outra varredura.
   - Usar uma integração Veracode somente quando o usuário solicitar e a
     empresa tiver aprovado o método de acesso e o tratamento do código.
4. **Validar cada candidato manualmente**:
   - Ler a cadeia completa entre fonte e sink, incluindo helpers,
     middleware, validações e configuração relevante.
   - Avaliar se a sanitização é correta para o contexto, usando
     `references/sanitizacao-ok.md`.
   - Descartar ou marcar como inconclusivo quando a evidência não provar o
     fluxo; não tratar o alerta do scanner como confirmação automática.
5. **Classificar e relatar**:
   - `HIGH`: fluxo plausível para operação perigosa com controle externo e
     impacto significativo.
   - `MED`: fluxo potencial ou mitigação/contexto parcialmente verificado.
   - `LOW/INFO`: hardening ou padrão suspeito sem exploração demonstrada.
   - Preservar a severidade original do Veracode separada da avaliação
     contextual da skill.
   - Não declarar explorabilidade confirmada sem evidência estática suficiente;
     não fazer validação dinâmica.

## Regras de qualidade e segurança

- Todo finding deve citar `arquivo:linha`, fonte, sink e o trecho de fluxo
  relevante.
- Descrever a correção adequada ao contexto: parâmetros SQL, APIs sem shell,
  encoding contextual, validação de destino, restrição de diretório ou
  desserialização segura.
- Distinguir `confirmado pelo fluxo estático`, `potencial` e `requer revisão`.
- Verificar sanitizadores do framework antes de reportar. Nome de função como
  `sanitize`, `escape` ou `validate` não prova que a proteção é adequada.
- Não incluir secrets, dados pessoais ou conteúdo sensível em snippets ou no
  relatório.
- Não alterar arquivos nem salvar relatórios dentro do repositório.

## Validação mínima

1. Declarar escopo, stack e fonte dos resultados: relatório Veracode,
   outro scanner aprovado ou revisão manual.
2. Confirmar quais categorias e arquivos foram revisados.
3. Para cada alerta, registrar fonte → transformações → sink ou explicar por
   que o fluxo não pôde ser confirmado.
4. Declarar categorias não cobertas, limitações e arquivos não analisados.
5. Se nenhum resultado de scanner foi fornecido, não apresentar a revisão
   manual como resultado de uma varredura automatizada.

## Saída esperada

```markdown
## SAST Lite — <escopo> (<data>)

Stack: <linguagem/framework> | Fonte: <Veracode, outro scanner aprovado ou revisão manual>
Arquivos revisados: <número> | Categorias cobertas: <lista>

### Findings
| Sev original | Sev contextual | ID Veracode | Arquivo:Linha | Categoria | Fluxo observado | Correção |
|-------------|----------------|--------------|---------------|-----------|-----------------|----------|
| <severidade> | HIGH | <ID ou n/a> | src/route.py:42 | SQL injection | request.args → concatenação → execute | usar query parametrizada |

### Revisado sem finding
- <arquivo/categoria> — <verificação resumida>

### Inconclusivos
- <arquivo:linha> — <o que faltou verificar>

### Limitações
- <categorias/stack/arquivos não cobertos; validação dinâmica não executada>
```

## Recursos adicionais

- [Padrões por vulnerabilidade](./references/padroes-por-vuln.md)
- [Fontes de input](./references/fontes-de-input.md)
- [Sanitização válida](./references/sanitizacao-ok.md)
- [Auth Review](../auth-review/SKILL.md)
- [IDOR Check](../idor-check/SKILL.md)
