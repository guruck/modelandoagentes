# Política fictícia: somente leitura da role AWS usada pelo Terraform
path "aws/creds/terraform-s3-history-lab" {
  capabilities = ["read"]
}
