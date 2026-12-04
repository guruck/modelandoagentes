# SSH com HashiCorp Vault

## Quando usar

A secrets engine SSH pode emitir dois tipos principais de acesso:

- Credencial OTP: senha temporária para autenticação com a extensão do Vault SSH Helper.
- Certificado SSH: chave assíncrona assinada pela CA do Vault, com identidade, TTL e extensões controladas.

Para acesso interativo em infraestrutura, preferir certificados SSH assinados. Para clientes que não suportam certificados, avaliar OTP com cuidado e apenas quando necessário.

## Modelo recomendado

1. Criar uma CA SSH dedicada em mount específico.
2. Configurar um signer para certificados do usuário ou da máquina.
3. Definir roles por finalidade e não por pessoa.
4. Limitar usuários, grupos de sistema, TTL e princípios permitidos.
5. Distribuir a chave pública, não a chave privada.
6. Configurar os hosts para confiar na chave pública da CA.
7. Revogar ou encurtar a validade de credenciais conforme o incidente.

## Roles

Cada role deve declarar:

- Tipo de certificado ou credencial.
- Usuário ou padrão de usuário permitido.
- Extensões e comportamentos permitidos.
- TTL máximo e TTL padrão.
- Chaves públicas ou fontes permitidas.
- Ambiente e responsabilidade da identidade.

Não usar um role amplo para todos os servidores. Separar:

- Administração.
- Operação.
- Aplicações.
- Ambientes.
- Hosts com requisitos diferentes.

## Policy Vault mínima

```hcl
path "ssh/sign/operacao" {
  capabilities = ["update"]
}

path "ssh/verify" {
  capabilities = ["update"]
}
```

A capacidade `update` deve existir somente no endpoint usado pelo fluxo. Não conceder acesso amplo a `ssh/*`.

## Configuração dos hosts

Os servidores SSH devem instalar a chave pública da CA em seu TrustedUserCAKeys. Exemplos devem usar nomes fictícios:

```text
TrustedUserCAKeys /etc/ssh/trusted_user_ca.pub
```

Testar se:

- O certificado válido permite o principal esperado.
- Um principal não autorizado é negado.
- Um certificado expirado é negado.
- Uma chave não assinado pela CA é negada.
- Certificados emitidos por outro role não apresentam privileges além do autorizado.

## Segurança

- Nunca registrar conteúdo da chave privada ou secret key.
- Não usar a key signing role de administração para credenciais de aplicação.
- Limitar TTL conforme risco e janela operacional.
- Inabilitar usuários comuns com shell ou sudo desnecessários.
- Revogar antes de substituir certificados por modelos novos.
- Registrar auditoria sem imprimir o certificado completo em logs.

## Ciclo de vida

1. Gerar ou receber uma chave pública temporária.
2. Solicitar assinatura somente na role apropriada.
3. Validar principal, TTL e extensões.
4. Registrar a sessão na auditoria disponível.
5. Encerrar a sessão.
6. Renovar apenas quando o fluxo exigir.
7. Revogar ou deixar o TTL expirar conforme a política.
