# Exemplo fictício: role SSH

Este artefato descreve um cenário isolado e não contém dados reais.

## Objetivo

Emitir certificados SSH com TTL curto para uma role de operação.

## Role de exemplo

```text
Nome: operacao-ficticia
TTL máximo: 15m
TTL padrão: 5m
Principais permitidos: operador-exemplo
Extensões: permit-pty, permit-port-forwarding desativado por padrão
Hosts: laboratorio-ficticio
```

## Política mínima

```hcl
path "ssh/sign/operacao-ficticia" {
  capabilities = ["update"]
}
```

## Verificações

- Certificado emitido para `operador-exemplo`.
- Certificado contém TTL dentro do limite esperado.
- Principal não autorizado é recusado.
- Certificado expirado não é aceito pelo host.
- O host confia somente na CA SSH fictícia do laboratório.

Não executar com usuários, servidores ou chaves reais.
