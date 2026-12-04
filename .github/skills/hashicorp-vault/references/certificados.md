# Certificados com HashiCorp Vault

## Uso da PKI

A secrets engine PKI pode emitir certificados para identidade de serviço, TLS interno, usuários ou workloads. Ela não deve ser usada como repositório público de certificados sem controles e responsabilidades definidas.

## Modelo recomendado

Separar a PKI em camadas:

- Root PKI offline ou com acesso administrativo restrito.
- Intermediate PKI montada para emissão operacional.
- Roles específicas por domínio, ambiente e finalidade.
- Autoridades de revogação protegidas.
- Renovação automática antes da expiração.

## Roles

Cada role precisa declarar somente os DNS names ou allow patterns necessários:

- `allowed_domains`.
- `allow_subdomains` apenas quando necessário.
- `allow_bare_domains` somente quando formalmente permitido.
- TTL máximo da role.
- Client ou server certificate conforme uso.
- Uso de key usages compatível com TLS.

Não criar uma role com domains genéricos como `*` sem um requisito e uma revisão formal.

## Fluxo seguro

1. Identificar serviço, ambiente e SANs.
2. Gerar uma chave privada no sistema da aplicação.
3. Criar uma CSR com identidade explícita.
4. Assinar por uma role específica.
5. Instalar o certificado e a cadeia esperada.
6. Instalar a chave privada em armazenamento protegido.
7. Renovar antes da expiração.
8. Revogar quando a chave ou identidade deixa de ser confiável.

## Validações mínimas

- Subject e SAN correspondem ao serviço.
- Issuer pertence à cadeia esperada.
- Datas de emissão e expiração são válidas.
- Key usages correspondem ao uso.
- Extended key usages correspondem a servidor ou cliente.
- Basic constraints e cadeia são coerentes.
- Revogação ou OCSP são testáveis quando aplicáveis.

## Renovação

- Renovar por tempo restante seguro, não por data fixa inesperada.
- Garantir que o segredo novo pode ser ativado sem indisponibilidade.
- Usar reload ou restart controlado.
- Validar que o serviço apresenta a cadeia completa.
- Registrar emissão, renovação e revogação na auditoria.

## Segurança

- Nunca guardar chave privada em logs ou prompts.
- Não reutilizar uma chave privada entre ambiente e finalidade sem aprovação.
- Não emitir certificados com TTL excessivo por conveniência.
- Não conceder acesso amplo à role PKI.
- Tratar resposta de emissão como dado sensível durante a janela operacional.
- Não usar certificados como substituto para identidade forte quando a aplicação exige autenticação mútua.

## Revogação e incidentes

Quando uma chave ou certificado estiver exposto:

1. Revogar o certificado afetado, mediante autorização.
2. Emitir uma nova identidade com nova chave privada.
3. Atualizar o serviço e validar conectividade.
4. Confirmar que o certificado antigo não é mais aceito.
5. Registrar causa, alcance e dependências.
