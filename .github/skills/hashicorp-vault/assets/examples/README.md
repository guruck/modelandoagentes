# Exemplos HashiCorp Vault

Todos os exemplos são fictícios e não devem ser usados diretamente em produção.

- `read-only-kv.hcl`: política mínima para leitura de um único secret KV v2.
- `ssh-role.md`: cenário fictício para emissão de certificado SSH.
- `pki-role.md`: cenário fictício para emissão de certificado TLS por PKI.

Estes cenários são documentação de planejamento. Não configuram mounts, roles, hosts ou certificados reais.

## Validação

A sintaxe pode ser verificada com o Vault CLI em ambiente isolado:

```shell
vault policy fmt read-only-kv.hcl
vault policy write app-exemplo-read-only read-only-kv.hcl
vault policy read app-exemplo-read-only
```

Não execute estes comandos em produção. Confirme o contexto e a autorização antes de qualquer alteração.
