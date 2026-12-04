# Secrets engines

## Escolha

Selecione o engine pela finalidade:

- **KV**: armazenamento de pares chave/valor com versionamento.
- **Database**: credenciais transitórias geradas pelo Vault.
- **Transit**: criptografia como serviço sem exportação da chave.
- **PKI**: emissão e revogação de certificados.
- **SSH**: credenciais ou certificados para acesso SSH.

## KV

- Preferir paths específicos e nomes de aplicação.
- Diferenciar leitura de data e metadata.
- Definir retenção e destruição de versões conforme requisitos.
- Não versionar o valor real nos exemplos.

## Database

- Usar credenciais temporárias e TTL curto.
- Revisar roles de banco antes da integração.
- Separar criação, revogação e aplicação de migration privileges.

## Transit

- Definir finalidade da chave e automação de rotation.
- Evitar exportação ou compartilhamento indevido da chave.
- Registrar destinos que dependem da chave.

## SSH

- Preferir certificados SSH assinados pela CA do Vault quando suportado.
- Usar OTP somente quando certificados não forem viáveis.
- Separar roles por finalidade, principal e host.
- Definir TTL curto e extensões necessárias.
- Não entregar a chave privada em logs ou documentação.

## PKI

- Separar roots, intermediaries e roles operacionais.
- Limitar domains, SANs, tipos de uso e TTL.
- Gerar a chave privada no sistema que a utilizará.
- Planejar emissão, instalação, renovação e revogação.
- Validar a cadeia completa e o uso correto do certificado.

## Ciclo de vida

Todo secret deve possuir:

- Responsável.
- Método de acesso.
- TTL ou regra de rotação.
- Procedimento de renovação.
- Procedimento de revogação.
- Evidência de auditoria disponível.
