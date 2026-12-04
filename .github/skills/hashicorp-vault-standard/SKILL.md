---
name: hashicorp-vault-standard
description: Padroniza a integracao de APIs, microsservicos e scripts operacionais com o HashiCorp Vault em ambientes hibridos (On-Prem, AWS, Azure, Huawei Cloud) para Java/Spring, .NET e Python. Garante zero credenciais hardcoded, autenticacao nativa por ambiente, cache local de segredos e renovacao/rotacao automatica de leases. Use sempre que criar, refatorar ou revisar integracoes com bancos de dados, filas, APIs externas ou scripts que exijam credenciais.
---

# Padrao Corporativo: Integracao com HashiCorp Vault

## 1. Principios Inegociaveis (Zero Trust & Zero Hardcode)
1. **Proibido Hardcode:** Nunca insira senhas, tokens, chaves de API, connection strings com credenciais ou `VAULT_TOKEN` estatico no codigo-fonte, arquivos de configuracao (`application.yml`, `appsettings.json`, `.env`) ou pipelines.
2. **Autenticacao Nativa por Ambiente:** Nunca use tokens de longa duracao. Utilize o metodo de autenticacao correspondente a infraestrutura:
   - **Kubernetes (EKS, AKS, CCE Huawei, On-Prem K8s):** `Kubernetes Auth Method` via ServiceAccount.
   - **AWS (EC2, ECS, Lambda):** `AWS IAM Auth Method`.
   - **Azure (VMs, App Service, Functions):** `Azure Auth Method` via Managed Identity.
   - **Huawei Cloud (ECS, FunctionGraph) / On-Prem VMs:** `AppRole` com `SecretID` injetado via pipeline/orchestrator (response-wrapped e de uso unico) ou `JWT/OIDC`.
3. **Cache e Gestao de Lease (Protecao contra sobrecarga no Vault):**
   - **APIs e Microsservicos (Long-running):** Nunca busque segredos no Vault a cada requisicao HTTP ou query. Utilize **Vault Agent** (sidecar/daemon com Auto-Auth + Caching + File Template) ou bibliotecas corporativas com cache em memoria e renovacao proativa ao atingir **80% do `lease_duration`**.
   - **Scripts de Operacao (Short-lived):** Solicite **Dynamic Secrets** com TTL curto (ex.: 10 a 15 minutos), armazene em cache apenas na memoria durante a execucao do processo e invoque `revoke_self` / revogacao do lease no bloco `finally`.
4. **Resiliencia e Auto-Recuperacao:**
   - Todo pool de conexao (HikariCP, Npgsql/SqlClient, SQLAlchemy) ou cliente HTTP deve tratar erros de autenticacao (`401`/`403` ou falha de login no banco), invalidar o cache local, buscar a nova credencial no Vault e aplicar retry com backoff exponencial.

---

## 2. Arquitetura por Stack Tecnologica

### Java / Spring Boot
- **Dependencia:** `org.springframework.cloud:spring-cloud-starter-vault-config` e `spring-cloud-vault-config-databases` (para credenciais dinamicas de banco).
- **Mecanismo:** O Spring Cloud Vault gerencia automaticamente a renovacao de leases (`LifecycleAwareSessionManager`) e atualiza as propriedades do `DataSource` (HikariCP) quando a credencial dinamica gira, evitando chamadas repetidas ao cofre.
- **Referencia:** Consulte `spring-vault-application.yml` no pacote de referencia.

### .NET (C# / ASP.NET Core)
- **Dependencia:** `VaultSharp` combinada com `IMemoryCache` ou **Vault Agent** injetando `appsettings.secrets.json` com `reloadOnChange: true`.
- **Mecanismo:** Para cargas criticas, prefira o **Vault Agent** gravando arquivo em volume em memoria (`tmpfs` / `/vault/secrets/`) e o `IConfiguration` do .NET recarregando automaticamente via `IOptionsMonitor<T>`. Se usar `VaultSharp` direto, envolva a leitura em um servico Singleton com cache e timer de renovacao a 80% do TTL.
- **Referencia:** Consulte `VaultSecretCacheService.cs` no pacote de referencia.

### Python (APIs e Scripts de Operacao)
- **Dependencia:** `hvac` (HashiCorp Vault API Client).
- **Mecanismo:**
  - **APIs (FastAPI/Flask):** Singleton thread-safe que armazena o segredo, `lease_id` e timestamp de expiracao. Renova o lease antes de expirar ou reemite credencial se `renewable == False`.
  - **Scripts Operacionais:** Context manager (`with VaultDynamicSecret(...) as creds:`) que garante cache durante o script e revogacao imediata ao termino.
- **Referencia:** Consulte `vault_secret_manager.py` no pacote de referencia.

---

## 3. Fluxo de Decisao para o Agente (Devin / Claude)
Antes de gerar qualquer codigo que acesse recursos protegidos:
1. Identifique o **tipo de workload** (Microsservico continuo vs. Script/Job efemero).
2. Identifique o **ambiente de destino** (K8s, AWS, Azure, Huawei, On-Prem) para configurar o metodo de Auth correto.
3. Implemente a leitura via **Cache/Vault Agent** — jamais uma chamada direta `vault.read()` dentro de controllers, endpoints ou loops.
4. Garanta que secrets dinamicos tenham tratamento de **rotacao sem downtime** (recriacao de pool de conexao ou recarga de `IOptionsMonitor`).

## 4. Checklist Obrigatorio de Revisao (Self-Check)
- [ ] Zero credenciais, tokens ou senhas fixas no codigo ou arquivos de config?
- [ ] Metodo de autenticacao no Vault usa identidade da plataforma (K8s, IAM, Managed Identity, AppRole) em vez de `VAULT_TOKEN` fixo?
- [ ] Existe camada de cache (Vault Agent ou cache em memoria com controle de TTL/Lease) impedindo chamadas ao Vault por requisicao?
- [ ] Se for script operacional, ha revogacao explicita do lease ao finalizar a execucao?
- [ ] Existe tratamento de erro para credencial expirada com invalidacao de cache e retry?
