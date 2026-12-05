# Sanitização e validação por contexto

Não há sanitização universal. Considere protegida uma entrada somente após
verificar que a transformação ocorre no fluxo efetivo e é compatível com o
sink e o contexto de uso.

## SQL injection

- Preferir query parametrizada/prepared statement, com valores em parâmetros
  separados do texto SQL.
- Não considerar escape manual ou remoção de aspas como proteção suficiente.
- Identificadores SQL dinâmicos (tabelas/colunas/ordenação) exigem allowlist
  de opções fixas; placeholders comuns não parametrizam identificadores.
- Query builders protegem apenas quando APIs de expressão/raw SQL não são
  usadas de forma insegura.

## Command injection

- Preferir APIs sem shell e passar argumentos em vetor, sem concatenar uma
  linha de comando.
- Validar argumentos com allowlist de valores e formato esperado.
- Escape de shell é específico ao shell e à plataforma; não presumir que
  quoting genérico basta.
- Um executável fixo não torna seguro um argumento controlável pelo usuário.

## XSS

- Preferir saída como texto (`textContent`) e templates com auto escaping.
- Encoding deve corresponder ao contexto: HTML text, atributo, URL,
  JavaScript ou CSS.
- Para markup intencional, usar sanitizador HTML mantido com allowlist
  restritiva. Encoding HTML não substitui sanitização quando se deseja
  preservar tags.
- Não desativar auto escaping nem usar APIs `raw`/`safe` sem análise do dado.

## SSRF

- Preferir allowlist explícita de esquemas e hosts/destinos necessários.
- Validar IPs após resolução DNS e controlar redirects; considerar mudanças de
  DNS entre validação e conexão.
- Bloquear loopback, link-local, redes privadas e endereços de metadata quando
  não forem destinos legítimos.
- Regex simples, bloqueio apenas por hostname ou checagem anterior ao redirect
  não demonstram proteção suficiente.

## Path traversal

- Resolver/canonicalizar o caminho final e confirmar que continua dentro da
  raiz permitida, comparando componentes de path (não prefixos textuais).
- Considerar separadores alternativos, symlinks e comportamento do sistema
  operacional.
- Preferir IDs opacos mapeados a arquivos permitidos em vez de aceitar paths
  fornecidos pelo usuário.
- Remover `../` sem canonicalização e checagem posterior não é garantia.

## Desserialização

- Usar formatos de dados simples e parsers seguros; validar estrutura,
  tamanho, profundidade e tipos esperados.
- Para YAML, usar loader seguro e verificar a versão/API concreta da
  biblioteca.
- Assinatura e criptografia protegem propriedades diferentes e não substituem
  validação de origem/autorização.
- Dados do mesmo sistema podem ter sido adulterados; não confiar apenas na
  origem aparente.

## Critérios para encerrar um alerta

Um alerta pode ser descartado como falso positivo somente com evidência da
proteção no fluxo relevante. Registrar no relatório:

- o sanitizador/validador e onde é aplicado;
- por que ele se aplica a esse sink/contexto;
- eventuais limites, caminhos alternativos ou versões/configurações não
  verificadas.

Se não for possível confirmar esses pontos estaticamente, classificar como
inconclusivo em vez de presumir proteção.
