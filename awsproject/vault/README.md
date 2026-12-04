# Vault para o projeto S3 de histórico

## Pré-requisitos

- Uma AWS secrets engine habilitada no Vault.
- Uma role Vault/AWS separada para o laboratório.
- Uma identidade Vault de menor privilégio para o operador.
- Certificado TLS confiável pelo cliente.
- TTL curto e revogação do lease ao final da execução.

## Política

`policy-s3-history.hcl` concede acesso somente ao endpoint de credenciais AWS:

```text
aws/creds/terraform-s3-history-lab
```

O mount e o nome da role devem corresponder à configuração real da organização. Não use root token.

## Variáveis de ambiente

```shell
export VAULT_ADDR="https://127.0.0.1:8200"
export VAULT_CACERT="/caminho/aprovado/ca.pem"
export VAULT_TOKEN="<token-temporario-fornecido-seguro>"
export VAULT_AWS_MOUNT="aws"
export VAULT_AWS_ROLE="terraform-s3-history-lab"
```

Não escreva o token em `.env`, scripts versionados ou arquivos tfvars.

## Execução

```shell
./scripts/run-with-vault.sh plan
./scripts/run-with-vault.sh apply
```

A ação `apply` exige digitar `APLICAR` após revisar o plano.

O script revoga o lease em sucesso, falha ou interrupção. Não imprime as credenciais AWS.
