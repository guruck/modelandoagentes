# ==============================================================================
# Padrao Corporativo: Vault Agent (Sidecar K8s ou Daemon VM On-Prem/Huawei/Cloud)
# Resolve autenticacao automatica, cache local de segredos e renovacao de leases
# ==============================================================================
pid_file = "/tmp/vault-agent.pid"

vault {
  address = "https://vault.empresa.internal:8200"
  retry {
    num_retries = 5
  }
}

# 1. Auto-Auth (descomente o bloco correspondente ao ambiente da aplicacao)
auto_auth {
  method "kubernetes" {
    mount_path = "auth/kubernetes"
    config = {
      role = "meu-microsservico-role"
    }
  }

  # Exemplo para VMs On-Prem / Huawei Cloud via AppRole:
  # method "approle" {
  #   mount_path = "auth/approle"
  #   config = {
  #     role_id_file_path                   = "/etc/vault/role_id"
  #     secret_id_file_path                 = "/etc/vault/secret_id"
  #     remove_secret_id_file_after_reading = true
  #   }
  # }

  sink "file" {
    config = {
      path = "/vault/secrets/.vault-token"
      mode = 0600
    }
  }
}

# 2. Cache local de segredos e leases (evita chamadas repetidas ao cluster Vault)
cache {
  use_auto_auth_token = true
}

listener "tcp" {
  address     = "127.0.0.1:8100"
  tls_disable = true
}

# 3. Injecao de segredos renovados automaticamente em disco/memoria (tmpfs)
template {
  source      = "/vault/templates/db-creds.ctmpl"
  destination = "/vault/secrets/db-creds.json"
  perms       = "0600"
  # Opcional: sinaliza a aplicacao para recarregar config quando a senha girar
  # exec {
  #   command = ["pkill", "-HUP", "app"]
  # }
}
