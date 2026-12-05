# Fontes de input não confiável

Use esta lista para encontrar origens de dados controlados externamente.
Confirme o framework e a cadeia de chamadas no repositório; os nomes abaixo
são exemplos, não uma lista completa.

## HTTP e APIs

- Query, path/route params, body e formulários.
- Headers, cookies, nomes de host e `Origin`/`Referer`.
- Uploads, nomes de arquivo, metadados e conteúdo dos arquivos.
- Webhooks, callbacks OAuth e mensagens de filas.
- Campos de URL/destino que serão usados por clientes HTTP.

Exemplos:

- Express: `req.query`, `req.params`, `req.body`, `req.headers`.
- Flask: `request.args`, `request.form`, `request.values`, `request.json`,
  `request.headers`, `request.files`.
- Django: `request.GET`, `request.POST`, `request.headers`, uploads.
- FastAPI: parâmetros de rota/query/body, headers e arquivos.

## Outras fronteiras de confiança

- Arquivos de configuração editáveis por usuários/operadores ou carregados de
  fontes remotas.
- Dados do banco que originalmente vieram de usuários ou integrações.
- Mensagens de broker, jobs, cache e armazenamento de objetos.
- Argumentos de linha de comando e variáveis de ambiente em processos
  operacionais.
- Respostas de serviços externos e conteúdo importado.

## Cuidados ao traçar fluxo

1. Uma fonte pode chegar ao sink por variável, retorno de helper, propriedade
   de objeto ou armazenamento intermediário.
2. Um middleware pode validar autenticação sem validar o conteúdo recebido.
3. Dados persistidos não se tornam confiáveis apenas por estarem no banco.
4. Uma allowlist, parser ou sanitizador só conta se for aplicado ao valor que
   efetivamente chega ao sink e for adequado ao contexto.
5. Não rotular todo valor vindo de `request` como explorável: a regra aponta
   um fluxo potencial; a revisão manual confirma contexto, controle e impacto.
