O funcionário deve utilizar as duas skills em sequência:

1. `/hashicorp-vault` para planejar e testar o acesso às credenciais AWS.
2. `/hashicorp-terraform` para criar o bucket S3 e configurar o backend.

## Fluxo recomendado

### 1. Descobrir o modelo de credenciais no Vault

A IA deve começar perguntando ou verificando:

- Existe secrets engine AWS configurada no Vault?
- Ele usa `assume-role`, `sts` ou credenciais estáticas?
- Qual mount e role do Vault devem ser utilizados?
- Qual conta e região AWS estão autorizadas?
- Qual TTL máximo das credenciais temporárias é permitido?
- Qual política Vault o funcionário pode utilizar?

O ideal é ter no Vault uma AWS secrets engine configurada com roles diferentes por finalidade:

- `terraform-state-admin`: criação inicial do backend.
- `terraform-state-read-only`: leitura ou planejamento.
- `terraform-state-manager`: uso operacional posterior.

Exemplo conceitual:

```text
aws/
└── roles/
    └── terraform-state-admin
        ├── account: conta AWS autorizada
        ├── role_arn: papel AWS dedicado
        ├── ttl: curto
        └── permissions: gerenciamento somente do backend S3
```

Não é adequado reutilizar uma credencial administrativa da AWS ou um usuário humano.

### 2. Obter credenciais temporárias pelo Vault

A configuração deve preferir credenciais transitórias do Vault:

```shell
vault read aws/creds/terraform-state-admin
```

Essa operação gera:

- `access_key`
- `secret_key`
- `security_token`, quando a role assume uma role STS
- TTL e lease

A IA não deve imprimir a resposta completa no terminal ou em documentos. O funcionário deve consumir essas credenciais por um processo seguro, como:

- Vault Agent.
- Integração CI/CD com identidade OIDC/Kubernetes.
- Script temporário que carrega credenciais no ambiente.
- Variables process-level obtidas pelo pipeline.

Não usar:

```shell
export AWS_ACCESS_KEY_ID="..."
export AWS_SECRET_ACCESS_KEY="..."
export AWS_SESSION_TOKEN="..."
```

dentro de arquivos versionados ou logs.

### 3. Criar o bucket com menor privilégio

No Terraform, a IA deve primeiro produzir um plano contendo:

- Bucket S3 com nome globalmente único.
- Criptografia SSE-S3 ou KMS.
- Bloqueio de acesso público.
- Versionamento obrigatório.
- Proteção contra exclusão quando aplicável.
- Tags de identificação.
- Regras de ciclo de vida somente com aprovação.
- Recursos destrutivos explicitados.

Exemplo simplificado:

```hcl
terraform {
  required_version = ">= 1.6.0, < 2.0.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.region
}
```

```hcl
resource "aws_s3_bucket" "terraform_state" {
  bucket = var.state_bucket_name
}
```

Os recursos adicionais devem bloquear toda entrada pública e habilitar criptografia e versionamento.

### 4. Configurar a autenticação AWS no Terraform

Quando o Terraform for executado localmente em ambiente controlado:

```hcl
provider "aws" {
  region = var.region
}
```

O provider pode receber as credenciais temporárias por variáveis de ambiente:

```shell
export AWS_ACCESS_KEY_ID="<temporario>"
export AWS_SECRET_ACCESS_KEY="<temporario>"
export AWS_SESSION_TOKEN="<temporario>"
```

Essas variáveis devem existir apenas na sessão protegida.

No CI/CD, a identidade pode ser obtida diretamente pelo Vault usando uma integração segura, sem que o secret seja persistido no repositório.

### 5. Criar primeiro o bucket sem backend

A inicialização desse bucket exige uma exceção ao fluxo normal:

- Usar backend local inicialmente.
- Criar o bucket e os recursos de segurança.
- Revisar o plano.
- Aplicar somente com aprovação humana.
- Migrar o state para o próprio bucket posteriormente.

Exemplo de backend posterior:

```hcl
terraform {
  backend "s3" {
    bucket       = "empresa-terraform-state-exemplo"
    key          = "bootstrap/prod/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
  }
}
```

Para IAM condicional, recomenda-se incluir uma tabela de lock DynamoDB ou outro mecanismo suportado pela organização. Isto evita que dois processos alterem o mesmo state simultaneamente.

No estado remoto:

- `terraform.tfstate` deve ser criptografado.
- O bucket não deve aceitar escrita pública.
- O acesso deve exigir identidade AWS controlada.
- O state deve conter dados sensíveis e ser tratado como artefato crítico.
- O pipeline deve sanitizar logs e planos.

### 6. Planejar o acesso Vault necessário

A política Vault pode ser semelhante a:

```hcl
path "aws/creds/terraform-state-admin" {
  capabilities = ["read"]
}
```

Para operações administrativas adicionais, usar uma policy separada. Não conceder acesso amplo a `aws/*`, políticas administrativas ou revogação global.

A identidade do funcionário deve:

- Ter TTL curto.
- Pertencer ao ambiente de homologação ou laboratório.
- Não utilizar token root.
- Não receber permissões de produção sem aprovação.
- Renovar ou revogar o lease ao término da tarefa.

### 7. Testar antes da aplicação

Executar, nesta ordem:

```shell
vault status
vault policy fmt <arquivo>
terraform fmt -check -recursive
terraform init -backend=false
terraform validate
terraform plan
```

O plano deve ser analisado pela IA para identificar:

- Recursos públicos.
- Políticas AWS excessivas.
- Recursos destrutivos.
- Falta de versionamento.
- Falta de criptografia.
- Riscos de rotatividade.
- Mudanças no backend.
- Secrets expostos.

### 8. Execução humana

Os gates obrigatórios são:

- Credenciais temporárias obtidas no Vault.
- Política Vault limitada.
- Role AWS limitada.
- Bucket privado.
- Criptografia ativa.
- Versionamento ativo.
- Plano Terraform revisado.
- Confirmação explícita do responsável.
- Aplicação registrada.
- Lease da credencial revogado ao término.

O novo funcionário pode usar a IA para gerar o plano e revisar o código, mas não deve permitir que ela:

- Executar `terraform apply` automaticamente.
- Executar `terraform destroy`.
- Imprimir credenciais AWS.
- Alterar o backend silenciosamente.
- Promover credenciais de laboratório para produção.
- Usar permissões administrativas permanentes.

## Entrega esperada da integração

O funcionário deve entregar:

- Código Terraform do bucket.
- Política Vault utilizada.
- Role AWS associada no Vault.
- Procedimento de obtenção temporária das credenciais.
- Plano Terraform revisado.
- Evidência de validação sem secrets.
- Configuração segura do backend S3.
- Responsável pelas permissões e revogação.


