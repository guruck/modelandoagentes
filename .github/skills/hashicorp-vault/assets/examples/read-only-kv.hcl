# Política fictícia para leitura de uma única aplicação no KV v2

path "secret/data/equipe-exemplo/app-exemplo" {
  capabilities = ["read"]
}

path "secret/metadata/equipe-exemplo/app-exemplo" {
  capabilities = ["list"]
}
