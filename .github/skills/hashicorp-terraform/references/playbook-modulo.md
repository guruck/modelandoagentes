# Playbook: criar módulo Terraform seguro

## Entradas necessárias

- Provedor e recursos esperados.
- Ambiente ou contexto de uso.
- Requisitos funcionais.
- Restrições de rede e identidade.
- Versão mínima do Terraform.
- Convenções já existentes no repositório.

## Fluxo

### 1. Descoberta

Reunir contexto sem inventar valores. Listar informações ausentes que possam alterar arquitetura ou segurança.

### 2. Contrato do módulo

Definir:

- Variáveis obrigatórias e opcionais.
- Tipos e restrições.
- Valores sensíveis.
- Saídas necessárias.
- Dependências entre recursos.
- Compatibilidade de provedores.

### 3. Implementação

Criar somente recursos necessários ao objetivo. Separar infraestrutura comum de decisões específicas por ambiente.

### 4. Documentação

Registrar:

- Propósito.
- Exemplos fictícios e reproduzíveis.
- Entradas e saídas.
- Pré-requisitos.
- Requisitos de permissões.
- Comportamentos destrutivos ou substituições conhecidas.

### 5. Validação

Executar formatação, validação, lint e testes disponíveis. Revisar os resultados e corrigir falhas relacionadas ao artefato antes da entrega.

### 6. Entrega

Não executar mudanças reais. Apresentar o plano ou comandos sugeridos para execução pelo responsável autorizado.

## Gates

A entrega não pode ser considerada concluída enquanto houver:

- Erro de sintaxe ou validação.
- Secretos explícitos ou prováveis.
- Permissão excessiva sem justificativa.
- Interface ambígua.
- Recursos destrutivos não documentados.
- Diferenças não explicadas entre ambientes.
- Validações críticas não executadas sem registro claro.
