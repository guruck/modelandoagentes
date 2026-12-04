## Executar diretamente

O contêiner deve usar:

- A mesma rede Docker do LocalStack.
- O projeto montado em `/workspace`.
- O endpoint `http://awsemul:4566`.
- Credenciais fictícias exclusivas do laboratório.

Exemplo:

```shell
docker run --rm -it \
  --entrypoint /bin/sh \
  --name terraform-runner \
  --network tools_monitoring_net \
  -v "$PWD:/workspace" \
  -w /workspace \
  -e AWS_ACCESS_KEY_ID='<credencial-temporaria>' \
  -e AWS_SECRET_ACCESS_KEY='<credencial-temporaria>' \
  -e AWS_EC2_METADATA_DISABLED=true \
  hashicorp/terraform:latest
```

Dentro dele:

```shell
terraform version
terraform fmt -check -recursive
terraform init -backend=false -input=false
terraform validate
terraform plan -input=false -var-file=terraform.tfvars -var='aws_endpoint=http://awsemul:4566'
```


## Integração com Vault

Antes de executar o script:

export VAULT_ADDR="https://hashicorp:8200"
export VAULT_CACERT="/workspace/ca.crt"
export VAULT_TOKEN="<token-provida-segura-em-varavel-ou-cofre>"
export VAULT_AWS_MOUNT="aws"
export VAULT_AWS_ROLE="session-token-localstack"
export VAULT_CLI_DOCKER="hashicorp"
export VAULT_SKIP_VERIFY=1
