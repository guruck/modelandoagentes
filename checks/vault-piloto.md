# Checklist de validação — piloto Vault

## Contexto

- [ ] Ambiente foi definido.
- [ ] Método de autenticação foi informado ou deliberadamente pendente.
- [ ] Secrets engine foi identificado.
- [ ] Responsabilidade e proprietário do secret foram definidos.
- [ ] TTL, renovação e revogação foram considerados.

## Segurança

- [ ] Nenhum root token está presente.
- [ ] Nenhuma unseal key ou recovery key está presente.
- [ ] Nenhuma credencial real foi usada em exemplos ou testes.
- [ ] A política concede somente o necessário.
- [ ] Paths globais desnecessários foram removidos.
- [ ] `sudo`, `delete` e `update` possuem justificativa quando usados.
- [ ] Identidades são separadas por ambiente e finalidade.
- [ ] Operações críticas exigem aprovação humana.

## Política

- [ ] Sintaxe HCL foi validada.
- [ ] Leitura positiva foi testada no path esperado.
- [ ] Leitura negativa foi testada em paths adjacentes.
- [ ] Operações negadas foram testadas pelas capabilities ausentes.
- [ ] TTL e renovação foram validados quando aplicável.
- [ ] Revogação foi planejada.

## Operação

- [ ] Audit logging foi considerado.
- [ ] Nenhum valor sensível aparece em logs ou evidências.
- [ ] Backup e recuperação foram explicitados quando relevantes.
- [ ] Rotação e incidentes possuem responsáveis.
- [ ] Riscos residuais estão registrados.

## Entrega

- [ ] Arquivos modificados foram identificados.
- [ ] Premissas e decisões pendentes estão documentadas.
- [ ] Comandos executados foram registrados.
- [ ] Ferramentas ou validações indisponíveis foram informadas.
- [ ] Próxima ação humana está explícita.

## SSH

- [ ] Role separa finalidade, usuário e host.
- [ ] TTL e principais são limitados.
- [ ] Chave privada não aparece em logs ou evidências.
- [ ] Certificados expirados ou fora do principal são negados.
- [ ] Host fictício confia somente na CA SSH esperada.

## PKI

- [ ] Role separa domínio, ambiente e uso do certificado.
- [ ] Subject e SAN correspondem ao esperado.
- [ ] TTL não excede o limite da role.
- [ ] Cadeia, key usages e extended key usages foram validados.
- [ ] Renovação e revogação foram documentadas.
- [ ] Nenhuma chave privada ou certificado real foi armazenado no repositório.
