# Projeto AWS: bucket S3 de histórico de infraestrutura

## Objetivo

Criar um bucket S3 privado, versionado e criptografado para armazenar itens de histórico de infraestrutura. O projeto não cria lifecycle rules de exclusão automática.

## Pré-requisitos

- Terraform 1.6 ou superior.
- Provider AWS 5.x.
- Vault CLI ou acesso pelo contêiner configurado.
- AWS secrets engine habilitada no Vault.
- Role Vault/AWS autorizada para o bucket do laboratório.
- Certificado TLS válido para o Vault.
- Permissão humana para `terraform apply`.

## Preparação

Copie o exemplo fictício e ajuste somente valores aprovados:

```shell
cp terraform.tfvars.example terraform.tfvars
```

Não coloque credenciais AWS ou token Vault em `terraform.tfvars`.

## Credenciais temporárias pelo Vault

Defina variáveis na sessão protegida:

```shell
export VAULT_ADDR="https://127.0.0.1:8200"
export VAULT_CACERT="/caminho/aprovado/ca.pem"
export VAULT_TOKEN="<token-temporario>"
export VAULT_AWS_MOUNT="aws"
export VAULT_AWS_ROLE="terraform-s3-history-lab"
```

Quando o CLI Vault estiver no contêiner `hashicorp`, use:

```shell
export VAULT_CLI_DOCKER="hashicorp"
```

A execução obtém credenciais AWS temporárias com:

```text
vault read <mount>/creds/<role>
```

As credenciais são exportadas somente para o processo filho do Terraform e revogadas ao sair.

## Execução segura

```shell
./scripts/check.sh
./scripts/run-with-vault.sh plan
```

Para aplicação:

```shell
./scripts/run-with-vault.sh apply
```

O script gera um plano, solicita a confirmação literal `APLICAR` e não usa `-auto-approve`.

## Recursos criados

- Bucket S3.
- Bloqueio de acesso público.
- Ownership controls.
- Versionamento.
- Criptografia SSE-S3.

Não são criadas ACLs públicas, grants públicos, lifecycle de exclusão ou backend remoto automático.

## Laboratório com emulador

Defina no `terraform.tfvars`:

```hcl
aws_endpoint = "http://127.0.0.1:4566"
aws_region   = "us-east-1"
environment  = "lab"
```

O emulador não substitui validações contra a AWS real.

## Operações proibidas sem aprovação

- `terraform destroy`.
- Revogação ou alteração de políticas Vault.
- Alteração da role AWS.
- Aplicação em produção.
- Inclusão de lifecycle ou acesso público.

## Limitações

O projeto não configura backend remoto em S3 no primeiro bootstrap. A adoção de backend remoto exige bucket criado, configuração de conta e mecanismo de lock aprovado.
