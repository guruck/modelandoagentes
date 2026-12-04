# Segurança operacional Vault

## Operações críticas

Exigir aprovação humana para:

- Unseal, rekey e recovery.
- Alteração de políticas administrativas.
- Revogação global ou por identidade.
- Remoção de engine ou namespace.
- Alteração de audit devices.
- Rotação real de secrets críticos.
- Emissão ou revogação de certificados para produção.
- Configuração de CA SSH ou TrustedUserCAKeys em hosts reais.
- Alteração de roles SSH ou PKI que amplia acesso ou SAN.

## Auditoria

- Garantir que um audit device esteja ativo antes de operações sensíveis.
- Não redirecionar logs sem validar retenção e proteção.
- Não incluir payloads secretos em evidências ou respostas.
- Revisar falhas de auditoria como condição operacional relevante.

## Secrets

- Preferir retrieval just-in-time.
- Evitar tokens persistidos em arquivos ou pipelines.
- Usar mecanismos de revogação e renovação.
- Definir propriedade e prazo de vida do secret.

## Recuperação

- Guardar chaves e mecanismos de recovery conforme processo aprovado.
- Nunca reproduzir ou armazenar recovery material em documentação.
- Validar restauração em ambiente isolado.
- Revisar RPO e RTO antes de recomendar mudanças de DR.

## Incidentes

Em suspeita de vazamento:

1. Preservar evidências mínimas necessárias.
2. Revogar credenciais afetadas conforme autorização.
3. Rotacionar os secrets dependentes.
4. Identificar origem e alcance da exposição.
5. Atualizar políticas e controles preventivos.
