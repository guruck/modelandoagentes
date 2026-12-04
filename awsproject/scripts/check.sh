#!/bin/sh
set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
PROJECT_DIR=$(CDPATH= cd -- "$SCRIPT_DIR/.." && pwd)
cd "$PROJECT_DIR"

errors=0

if command -v terraform >/dev/null 2>&1; then
  terraform fmt -check -recursive || errors=$((errors + 1))
else
  echo "Aviso: terraform não está disponível neste ambiente." >&2
fi

if command -v vault >/dev/null 2>&1; then
  for file in vault/*.hcl; do
    [ -f "$file" ] || continue
    vault policy fmt "$file" >/dev/null || errors=$((errors + 1))
  done
elif [ -n "${VAULT_CLI_DOCKER:-}" ] && command -v docker >/dev/null 2>&1; then
  for file in vault/*.hcl; do
    [ -f "$file" ] || continue
    docker exec -i "$VAULT_CLI_DOCKER" sh -lc \
      'cat >/tmp/vault-policy.hcl && vault policy fmt /tmp/vault-policy.hcl; status=$?; rm -f /tmp/vault-policy.hcl; exit $status' \
      <"$file" >/dev/null || errors=$((errors + 1))
  done
elif command -v wget >/dev/null 2>&1; then
  VAULT_ADDR=${VAULT_ADDR:-https://127.0.0.1:8200}

  if [ "${VAULT_SKIP_VERIFY:-0}" = "1" ]; then
    if wget -q --no-check-certificate -O /dev/null "${VAULT_ADDR%/}/v1/sys/health"; then
      echo "Aviso: Vault acessível; o CLI Vault não está disponível neste contêiner, portanto policy fmt não pôde ser executado." >&2
    else
      echo "Aviso: Vault não respondeu em $VAULT_ADDR; policy fmt não pôde ser executado." >&2
    fi
  elif wget -q -O /dev/null "${VAULT_ADDR%/}/v1/sys/health"; then
    echo "Aviso: Vault acessível; o CLI Vault não está disponível neste contêiner, portanto policy fmt não pôde ser executado." >&2
  else
    echo "Aviso: Vault não respondeu ou o certificado TLS não foi confiável em $VAULT_ADDR." >&2
  fi
else
  echo "Aviso: nem Vault CLI, Docker nem wget estão disponíveis; policy fmt não pôde ser executado." >&2
fi

if grep -RInE 'hvs\.[A-Za-z0-9]+|AKIA[A-Z0-9]{16}|ASIA[A-Z0-9]{16}' \
  --exclude=check.sh --exclude-dir=.terraform . >/dev/null 2>&1; then
  echo "Erro: possível token ou credencial encontrado no projeto." >&2
  errors=$((errors + 1))
fi

if [ "$errors" -eq 0 ]; then
  echo "check: ok"
else
  echo "check: $errors erro(s)" >&2
  exit 1
fi
