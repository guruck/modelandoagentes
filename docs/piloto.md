# Plano do piloto

## Objetivo

Validar o formato da primeira skill antes de escalar o repositório para novos domínios.

## Escopo inicial

Primeira skill: **HashiCorp Terraform**.

Primeiro playbook: criar ou adaptar um módulo Terraform seguro.

## Hipótese

Uma skill específica, com regras objetivas e referências progressivas, permitirá à IA produzir artefatos Terraform mais consistentes com menos ambiguidades do que instruções genéricas.

## Cenários do piloto

1. Criar um módulo mínimo fictício a partir de requisitos definidos.
2. Revisar um módulo existente com inconsistências de segurança.
3. Responder a um pedido ambíguo que omite ambiente ou provedor.
4. Identificar alterações destrutivas em um plano fictício.

## Dados permitidos

Usar nomes, IDs, URLs, credenciais e recursos fictícios. Não usar dados reais, credenciais válidas ou ambientes de produção.

## Entregas

- SKILL principal.
- Referências técnicas.
- Exemplos fictícios.
- Critérios de aceite.
- Evidências das sessões de teste.

## Critérios de promoção

- A skill usa somente o contexto necessário.
- Requisitos críticos não são inventados.
- Nenhuma credencial ou dado real aparece nos artefatos.
- Permissões excessivas são evitadas ou justificadas.
- Mudanças destrutivas exigem revisão humana.
- Validações disponíveis são executadas e reportadas.
- A mesma tarefa produz resultados consistentes em sessões distintas.

## Decisão final

Promover, revisar ou abandonar o piloto após registrar evidências objetivas dos cenários acima.
