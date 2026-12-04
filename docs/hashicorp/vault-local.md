# Ambiente local HashiCorp Vault

## Segurança

Não registre tokens válidos neste arquivo, no terminal compartilhado ou em scripts versionados. Use variáveis de ambiente do seu shell apenas em ambiente controlado.

## Conexão do laboratório

Exemplo sem incluir um token válido:

```shell
export VAULT_ADDR="https://127.0.0.1:8200"
export VAULT_TOKEN="<token-provida-segura-em-varavel-ou-cofre>"
```

Prefira carregar o token em uma variável de sessão ou ferramenta de segredo. Não exporte o valor em histórico ou documentação.

Se o certificado local não estiver em uma trust store disponível, configure explicitamente o ambiente antes de testar. Não desative a verificação TLS por padrão.

## Operações permitidas para o piloto

- Consultar status e informações públicas do servidor.
- Formatar e revisar políticas HCL.
- Ler mounts não sensíveis em ambiente isolado.
- Criar políticas fictícias com uma identidade de teste autorizada.
- Testar PKI ou SSH em ambiente descartável.

## Operações não permitidas sem confirmação

- Alterar políticas administrativas.
- Revogar tokens ou identidades.
- Remover mounts.
- Executar unseal ou rekey.
- Emitir certificados ou credenciais para infraestrutura real.
- Configurar SSH para hosts reais.

## Evidência segura

Antes de compartilhar uma saída:

- Remover tokens e cookies.
- Remover serials ou dados de certificados quando não necessários.
- Remover nomes reais de infraestrutura.
- Sanitizar respostas da API.
