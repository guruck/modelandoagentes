# Segurança comum HashiCorp

Esta referência define controles transversais às skills HashiCorp do repositório.

## Credenciais

- Nunca incluir credenciais válidas em código, prompts, testes ou documentação.
- Usar mecanismos externos de autenticação quando disponíveis.
- Tratar planos, estados, logs e respostas de API como possíveis fontes sensíveis.
- Não reproduzir root credentials, recovery material ou chaves privadas.

## Menor privilégio

- Conceder apenas os recursos e capacidades necessários.
- Separar identidade por ambiente e responsabilidade.
- Evitar permissões administrativas como padrão de operação.
- Justificar explicitamente exceções a regras restritivas.

## Ambientes

- Separar desenvolvimento, homologação e produção.
- Não reutilizar identificadores ou credenciais entre ambientes sem controle.
- Tratar toda mudança em produção como ação crítica.

## Operações mutáveis

Exigir autorização humana antes de:

- Aplicar infraestrutura.
- Destruir recursos.
- Alterar políticas privilegiadas.
- Revogar credenciais ou secrets.
- Executar recuperação ou operações de selo.

## Evidências

- Registrar comandos, versões e resultados relevantes.
- Sanitizar valores sensíveis antes de compartilhar evidências.
- Informar validações indisponíveis em vez de apresentá-las como aprovadas.
- Registrar premissas e decisões pendentes.
