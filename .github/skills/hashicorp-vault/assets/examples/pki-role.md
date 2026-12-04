# Exemplo fictício: role PKI

Este artefato descreve um cenário isolado e não contém dados reais.

## Objetivo

Emitir certificados de servidor TLS para um domínio fictício.

## Role de exemplo

```text
Nome: servidor-ficticio
Domínio permitido: app.exemplo.local
Subdomínios: permitidos apenas para nomes do laboratório
TTL máximo: 24h
Key usages: DigitalSignature, KeyEncipherment
Server auth: habilitada
Client auth: desabilitada
```

## Política mínima

```hcl
path "pki/issue/servidor-ficticio" {
  capabilities = ["update"]
}

path "pki/cert/ca" {
  capabilities = ["read"]
}
```

## Verificações

- O SAN corresponde ao domínio permitido.
- O issuer pertence à cadeia esperada.
- A validade não excede o TTL da role.
- Um domínio fora do padrão é negado.
- Certificados expirados ou revogados são rejeitados conforme o ambiente.

Não emitir certificados para domínios ou serviços reais durante o piloto.
