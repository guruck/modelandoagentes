# Referência de qualidade Terraform

## Organização

- Um módulo por responsabilidade clara.
- Separar contrato público de implementação interna.
- Usar arquivos de funções Terraform definidos pelo padrão adotado pelo repositório.
- Manter exemplos mínimos e executáveis.

## Variáveis

- Tipos explícitos.
- Descrição para todas as entradas públicas.
- Defaults seguros.
- Validação próxima à declaração.
- Sensibilidade marcada somente para dados que realmente precisam ser protegidos.

## Saídas

- Retornar somente dados úteis para consumidores.
- Nomear saídas pela finalidade, não pelo recurso técnico.
- Documentar cada saída.

## Versionamento

- Definir requisito mínimo de Terraform.
- Definir versão ou restrição compatível de provedores.
- Evitar atualizações não testadas em módulos compartilhados.

## Testes

Priorizar testes para:

- Validação de entradas.
- Recursos principais criados.
- Saídas essenciais.
- Comportamentos seguros por padrão.
- Cenários negativos relevantes.

## Terminologia

- `módulo raiz`: ponto de entrada executado por uma infraestrutura.
- `módulo filho`: unidade reutilizável chamada por outro módulo.
- `plano`: conjunto previsto de mudanças sem aplicação automática.
