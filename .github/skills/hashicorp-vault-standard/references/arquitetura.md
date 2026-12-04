# Arquitetura Vault

## Itens a confirmar

Antes de produzir configuração:

- Ambiente e nível de criticidade.
- Namespace ou tenancy suportado.
- Modelo de cluster, HA e storage backend.
- Localização e proteção do estado do cluster.
- Mecanismo de sealing e responsabilidades operacionais.
- Relação com produção, homologação e desenvolvimento.
- Estratégia de replicação, backup e disaster recovery.

## Isolamento

- Usar identidades distintas por ambiente.
- Não reutilizar políticas administrativas entre ambientes.
- Evitar políticas que dependam de nomes reais sem parametrização.
- Separar capacidade de leitura, operação e administração.

## Operação

- Documentar responsáveis por acesso, auditoria e recuperação.
- Confirmar que permissões humanas críticas não dependem de um único agente.
- Tratar unseal, rekey e recovery como processos especiais fora da automação normal.
- Registrar ações críticas em audit device protegido.

## Limites desta referência

Esta referência não substitui um desenho aprovado pela organização. Não inventar arquitetura, endpoints ou políticas de backup a partir de contexto incompleto.
