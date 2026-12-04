#!/bin/sh
set -eu

usage() {
  cat <<'EOF'
Uso:
  sh scripts/run-with-vault.sh plan
  sh scripts/run-with-vault.sh apply

Variáveis obrigatórias:
  VAULT_AWS_MOUNT  Mount da AWS secrets engine
  VAULT_AWS_ROLE   Role AWS configurada no Vault
  VAULT_TOKEN      Token temporário fornecido pelo operador

Variáveis opcionais:
  VAULT_ADDR       Endereço do Vault
  TF_VARS_FILE     Arquivo tfvars, padrão terraform.tfvars
  VAULT_CLI_DOCKER Executa vault CLI em um contêiner já existente
  VAULT_SKIP_VERIFY=1  Permite TLS sem validação somente em laboratório
EOF
}

if [ "${1:-}" != "plan" ] && [ "${1:-}" != "apply" ]; then
  usage
  exit 2
fi

ACTION=$1
SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
PROJECT_DIR=$(CDPATH= cd -- "$SCRIPT_DIR/.." && pwd)
cd "$PROJECT_DIR"

[ -n "${VAULT_AWS_MOUNT:-}" ] || { echo "Erro: defina VAULT_AWS_MOUNT." >&2; exit 1; }
[ -n "${VAULT_AWS_ROLE:-}" ] || { echo "Erro: defina VAULT_AWS_ROLE." >&2; exit 1; }
[ -n "${VAULT_TOKEN:-}" ] || { echo "Erro: defina VAULT_TOKEN na sessão protegida." >&2; exit 1; }
VAULT_ADDR=${VAULT_ADDR:-https://127.0.0.1:8200}

LEASE_ID=
RESPONSE_FILE=
PLAN_FILE=

json_value() {
  key=$1
  file=$2

  if command -v jq >/dev/null 2>&1; then
    jq -r "$key" "$file" 2>/dev/null
  else
    case "$key" in
      .lease_id)
        sed -n 's/.*"lease_id"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' "$file" | head -n 1
        ;;
      .data.access_key)
        sed -n 's/.*"access_key"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' "$file" | head -n 1
        ;;
      .data.secret_key)
        sed -n 's/.*"secret_key"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' "$file" | head -n 1
        ;;
      .data.security_token)
        sed -n 's/.*"security_token"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' "$file" | head -n 1
        ;;
      *)
        return 1
        ;;
    esac
  fi
}

vault_read() {
  path=$1
  output=$2

  if command -v vault >/dev/null 2>&1; then
    VAULT_ADDR="$VAULT_ADDR" VAULT_TOKEN="$VAULT_TOKEN" \
      vault read -format=json "$path" >"$output"
  elif [ -n "${VAULT_CLI_DOCKER:-}" ] && command -v docker >/dev/null 2>&1; then
    docker exec \
      -e VAULT_ADDR="$VAULT_ADDR" \
      -e VAULT_TOKEN="$VAULT_TOKEN" \
      "$VAULT_CLI_DOCKER" vault read -format=json "$path" >"$output"
  elif command -v wget >/dev/null 2>&1; then
    if [ "${VAULT_SKIP_VERIFY:-0}" = "1" ]; then
      wget -q --no-check-certificate -O "$output" \
        --header "X-Vault-Token: $VAULT_TOKEN" \
        "$VAULT_ADDR/v1/$path"
    else
      wget -q -O "$output" \
        --header "X-Vault-Token: $VAULT_TOKEN" \
        "$VAULT_ADDR/v1/$path"
    fi
  else
    echo "Erro: vault CLI, Docker com Vault ou wget não está disponível." >&2
    return 1
  fi
}

vault_revoke() {
  lease_id=$1

  if [ -z "$lease_id" ]; then
    return 0
  fi

  if command -v vault >/dev/null 2>&1; then
    VAULT_ADDR="$VAULT_ADDR" VAULT_TOKEN="$VAULT_TOKEN" \
      vault lease revoke "$lease_id" >/dev/null 2>&1 || true
  elif [ -n "${VAULT_CLI_DOCKER:-}" ] && command -v docker >/dev/null 2>&1; then
    docker exec \
      -e VAULT_ADDR="$VAULT_ADDR" \
      -e VAULT_TOKEN="$VAULT_TOKEN" \
      "$VAULT_CLI_DOCKER" vault lease revoke "$lease_id" >/dev/null 2>&1 || true
  elif command -v wget >/dev/null 2>&1; then
    if [ "${VAULT_SKIP_VERIFY:-0}" = "1" ]; then
      wget -q --no-check-certificate --post-data="{\"lease_id\":\"$lease_id\"}" \
        --header "X-Vault-Token: $VAULT_TOKEN" \
        --header "Content-Type: application/json" \
        -O /dev/null "$VAULT_ADDR/v1/sys/leases/revoke" >/dev/null 2>&1 || true
    else
      wget -q --post-data="{\"lease_id\":\"$lease_id\"}" \
        --header "X-Vault-Token: $VAULT_TOKEN" \
        --header "Content-Type: application/json" \
        -O /dev/null "$VAULT_ADDR/v1/sys/leases/revoke" >/dev/null 2>&1 || true
    fi
  fi
}

cleanup() {
  set +e
  unset AWS_ACCESS_KEY_ID AWS_SECRET_ACCESS_KEY AWS_SESSION_TOKEN AWS_SECURITY_TOKEN

  if [ -n "$LEASE_ID" ]; then
    vault_revoke "$LEASE_ID"
  fi

  [ -z "$RESPONSE_FILE" ] || rm -f "$RESPONSE_FILE"
  [ -z "$PLAN_FILE" ] || rm -f "$PLAN_FILE"
}
trap cleanup EXIT HUP INT TERM

RESPONSE_FILE=$(mktemp)

if ! vault_read "${VAULT_AWS_MOUNT}/creds/${VAULT_AWS_ROLE}" "$RESPONSE_FILE"; then
  echo "Erro: não foi possível obter credenciais AWS temporárias do Vault." >&2
  exit 1
fi

ACCESS_KEY=$(json_value '.data.access_key' "$RESPONSE_FILE")
SECRET_KEY=$(json_value '.data.secret_key' "$RESPONSE_FILE")
SECURITY_TOKEN=$(json_value '.data.security_token' "$RESPONSE_FILE")
LEASE_ID=$(json_value '.lease_id' "$RESPONSE_FILE")

if [ -z "$ACCESS_KEY" ] || [ -z "$SECRET_KEY" ] || [ -z "$LEASE_ID" ]; then
  echo "Erro: resposta do Vault não contém access_key, secret_key ou lease_id." >&2
  exit 1
fi

export AWS_ACCESS_KEY_ID=$ACCESS_KEY
export AWS_SECRET_ACCESS_KEY=$SECRET_KEY
if [ -n "$SECURITY_TOKEN" ] && [ "$SECURITY_TOKEN" != "null" ]; then
  export AWS_SESSION_TOKEN=$SECURITY_TOKEN
else
  unset AWS_SESSION_TOKEN
fi

unset ACCESS_KEY SECRET_KEY SECURITY_TOKEN
rm -f "$RESPONSE_FILE"
RESPONSE_FILE=

TF_VARS_FILE=${TF_VARS_FILE:-terraform.tfvars}
TF_ARGS=-input=false
if [ -f "$TF_VARS_FILE" ]; then
  TF_ARGS="$TF_ARGS -var-file=$TF_VARS_FILE"
fi

case "$ACTION" in
  plan)
    terraform plan $TF_ARGS
    ;;
  apply)
    PLAN_FILE=$(mktemp)
    terraform plan -out="$PLAN_FILE" $TF_ARGS
    echo
    echo "Revise o plano acima antes de continuar."
    printf "Confirmar terraform apply? Digite APLICAR: "
    read -r CONFIRMATION
    if [ "$CONFIRMATION" != "APLICAR" ]; then
      echo "Aplicação cancelada pelo operador."
      exit 0
    fi

    terraform apply -input=false "$PLAN_FILE"
    rm -f "$PLAN_FILE"
    PLAN_FILE=
    ;;
esac
