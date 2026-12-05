# Padrões por vulnerabilidade

Esta referência ajuda a confirmar manualmente os alertas do ruleset. Um nome
de função ou padrão textual isolado não prova uma vulnerabilidade: siga o dado
desde a fonte até o sink e verifique framework, configuração e sanitização.

## SQL injection (CWE-89)

- **Fontes comuns**: parâmetros de rota/query, body, formulários, headers e
  dados persistidos originalmente recebidos de usuários.
- **Sinks**: SQL construído por concatenação/interpolação e enviado a
  `execute`, `query` ou APIs equivalentes.
- **Revisar**: se o valor controla a estrutura SQL (tabela, coluna, cláusula)
  ou apenas um valor vinculado. Parâmetros SQL protegem valores, não nomes de
  coluna; para estrutura dinâmica, exigir allowlist.
- **Correção usual**: prepared statements/query builder com placeholders e
  parâmetros separados.

```python
# Risco: entrada participa do texto da query
cursor.execute("SELECT * FROM users WHERE name = '" + name + "'")

# Preferível: query e valor separados
cursor.execute("SELECT * FROM users WHERE name = ?", (name,))
```

## Command injection (CWE-78)

- **Fontes comuns**: campos HTTP, arquivos enviados e dados externos.
- **Sinks**: shell (`os.system`, `shell=True`, `exec`) e APIs equivalentes.
- **Revisar**: se há invocação de shell, concatenação, expansão de metacaracteres
  e se argumentos permitidos são limitados por allowlist.
- **Correção usual**: evitar shell; passar executável e argumentos separados.
  Validar os argumentos contra valores permitidos para a operação.

## Cross-site scripting (CWE-79)

- **Fontes comuns**: query/body/path, conteúdo armazenado e mensagens de
  terceiros.
- **Sinks**: template/HTML construído manualmente, `innerHTML`, `outerHTML` e
  respostas servidas como HTML.
- **Revisar**: contexto de saída (HTML, atributo, URL, JavaScript, CSS), auto
  escaping ativo, template usado e se a saída é texto ou markup intencional.
- **Correção usual**: preferir APIs de texto e templates com auto escaping;
  aplicar encoding específico ao contexto. Sanitizar HTML permitido com
  biblioteca mantida e política explícita.

## Server-side request forgery (CWE-918)

- **Fontes comuns**: URL/host informado pelo usuário, webhook configurável,
  importação de URL e redirecionamentos.
- **Sinks**: clientes HTTP, downloaders, parsers que resolvem URLs ou chamadas
  de rede equivalentes.
- **Revisar**: esquema e host permitidos, resolução DNS, IPs privados/reservados,
  redirecionamentos, proxy e diferenças entre validação e conexão.
- **Correção usual**: allowlist de destinos; validar cada resolução e destino
  final; bloquear redes internas quando não forem necessárias. Não confiar só
  em regex de URL ou em validação antes de seguir redirects.

## Path traversal (CWE-22)

- **Fontes comuns**: nome de arquivo, identificador de documento e path
  recebido por request.
- **Sinks**: leitura/escrita de arquivos, extração de arquivo compactado,
  download e APIs de envio de arquivo.
- **Revisar**: canonicalização antes da checagem, separadores alternativos,
  symlinks, prefixos ambíguos e se o path final permanece sob a raiz permitida.
- **Correção usual**: construir path sob diretório fixo, canonicalizar e
  verificar o path final com comparação de componentes; preferir mapear IDs a
  nomes controlados pelo usuário.

## Desserialização insegura (CWE-502)

- **Fontes comuns**: cookies, uploads, mensagens, cache e payloads recebidos
  de serviços não confiáveis.
- **Sinks**: formatos que instanciam objetos ou executam hooks durante a
  leitura, como `pickle.loads` e configurações inseguras de YAML.
- **Revisar**: origem e integridade dos bytes, loader usado e se a biblioteca
  pode construir tipos arbitrários.
- **Correção usual**: usar formatos de dados simples (JSON, por exemplo),
  schema/validação estritos e loaders seguros. Assinatura ou criptografia não
  tornam uma origem comprometida confiável.

## Relato de evidência

Registrar a cadeia observada como:

`fonte (arquivo:linha) → transformações/validações → sink (arquivo:linha)`

Quando alguma etapa estiver fora do escopo, indicar a lacuna e classificar o
finding como potencial/inconclusivo. Não apresentar exemplos acima como prova
de que o mesmo padrão existe no código analisado.
