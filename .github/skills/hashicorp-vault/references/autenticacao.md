# Autenticação Vault

## Seleção

Não escolher um método sem contexto. Considerar:

- Runtime da aplicação.
- Identidade disponível externamente.
- Necessidade de credenciais renováveis.
- Equilibrio entre renovação automática e revogação rápida.
- Restrição por namespace e ambiente.

## Métodos comuns

### AppRole

Adequado a cargas não humanas com identidade já integrada ao Vault. A role pode usar policies vinculadas, bind constraints e TTL controlados. Role ID e Secret ID precisam ser distribuídos com cuidado distinto.

### Kubernetes

Adequado a workloads que operam dentro do Kubernetes. Validar audiences, service accounts, namespaces e JWT esperados. Não conceder política ampla por namespace.

### JWT/OIDC

Adequado a identidades federadas ou usuárias. Validar issuer, audience, claims e grupos. Não aceitar claims amplos ou dinâmicos sem revisão.

## Regras

- Usar uma identidade por função e ambiente.
- Aplicar TTL curto coerente com o risco.
- Definir revogação e rotação antes da implantação.
- Nunca documentar Secret ID, JWT ou token válido em exemplos.
- Evitar token root em pipelines e aplicações.
