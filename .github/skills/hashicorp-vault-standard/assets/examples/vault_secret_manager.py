# ==============================================================================
# Padrao Corporativo: Python Cache & Lease Manager para HashiCorp Vault (hvac)
# Suporta APIs (cache em memoria + renovacao a 80% do TTL) e Scripts (auto-revoke)
# ==============================================================================
import os
import threading
import time
from contextlib import contextmanager
from dataclasses import dataclass
from typing import Any, Dict, Optional

import hvac


@dataclass
class CachedSecret:
    data: Dict[str, Any]
    lease_id: str
    renewable: bool
    expires_at: float
    renew_at: float


class VaultSecretManager:
    def __init__(self) -> None:
        vault_addr = os.environ.get("VAULT_ADDR")
        if not vault_addr:
            raise RuntimeError("Variavel VAULT_ADDR obrigatoria.")

        self.client = hvac.Client(url=vault_addr)
        self._cache: Dict[str, CachedSecret] = {}
        self._lock = threading.Lock()
        self._authenticate()

    def _authenticate(self) -> None:
        method = os.environ.get("VAULT_AUTH_METHOD", "KUBERNETES").upper()
        role = os.environ.get("VAULT_ROLE", "default-role")

        if method == "KUBERNETES":
            with open("/var/run/secrets/kubernetes.io/serviceaccount/token", "r", encoding="utf-8") as f:
                jwt = f.read()
            self.client.auth.kubernetes.login(role=role, jwt=jwt)
        elif method == "AWS_IAM":
            import boto3
            session = boto3.Session()
            creds = session.get_credentials().get_frozen_credentials()
            self.client.auth.aws.iam_login(
                access_key=creds.access_key,
                secret_key=creds.secret_key,
                session_token=creds.token,
                role=role,
            )
        elif method == "AZURE":
            # Obtem token via Azure Instance Metadata Service (IMDS)
            import urllib.request, json
            req = urllib.request.Request(
                "http://169.254.169.254/metadata/identity/oauth2/token?api-version=2018-02-01&resource=https://management.azure.com/",
                headers={"Metadata": "true"},
            )
            with urllib.request.urlopen(req, timeout=3) as resp:
                jwt = json.loads(resp.read().decode())["access_token"]
            self.client.auth.azure.login(role=role, jwt=jwt)
        elif method == "APPROLE":
            # Ideal para Huawei Cloud ECS / VMs On-Premise
            self.client.auth.approle.login(
                role_id=os.environ["VAULT_ROLE_ID"],
                secret_id=os.environ["VAULT_SECRET_ID"],
            )
        else:
            raise ValueError(f"Metodo de autenticacao Vault nao suportado: {method}")

    def get_dynamic_db_credentials(self, db_role: str, mount_point: str = "database") -> Dict[str, Any]:
        cache_key = f"db:{mount_point}:{db_role}"
        now = time.time()

        entry = self._cache.get(cache_key)
        if entry and now < entry.renew_at:
            return entry.data

        with self._lock:
            entry = self._cache.get(cache_key)
            if entry and now < entry.renew_at:
                return entry.data

            # Tenta renovar o lease antes de pedir nova credencial
            if entry and entry.renewable and now < entry.expires_at and entry.lease_id:
                try:
                    renewed = self.client.sys.renew_lease(lease_id=entry.lease_id)
                    ttl = renewed["lease_duration"]
                    entry.expires_at = time.time() + ttl
                    entry.renew_at = time.time() + (ttl * 0.8)
                    return entry.data
                except Exception:
                    pass  # Se falhar renovacao, gera nova credencial abaixo

            # Busca nova credencial dinamica
            resp = self.client.secrets.database.generate_credentials(
                name=db_role, mount_point=mount_point
            )
            ttl = resp["lease_duration"]
            now = time.time()
            self._cache[cache_key] = CachedSecret(
                data=resp["data"],
                lease_id=resp["lease_id"],
                renewable=resp["renewable"],
                expires_at=now + ttl,
                renew_at=now + (ttl * 0.8),
            )
            return resp["data"]

    def invalidate(self, db_role: str, mount_point: str = "database") -> None:
        self._cache.pop(f"db:{mount_point}:{db_role}", None)

    @contextmanager
    def ephemeral_db_credentials(self, db_role: str, mount_point: str = "database"):
        """Uso exclusivo para Scripts Operacionais: busca credencial e revoga ao terminar."""
        resp = self.client.secrets.database.generate_credentials(
            name=db_role, mount_point=mount_point
        )
        lease_id = resp["lease_id"]
        try:
            yield resp["data"]
        finally:
            if lease_id:
                try:
                    self.client.sys.revoke_lease(lease_id=lease_id)
                except Exception:
                    pass
