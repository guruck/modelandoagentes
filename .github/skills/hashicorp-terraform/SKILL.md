---
name: hashicorp-terraform
description: 'Criar, revisar e validar módulos ou configurações Terraform seguindo práticas de segurança, qualidade e menor privilégio. Use para Terraform, HCL, módulos reutilizáveis, planos, testes e validações de infraestrutura.'
argument-hint: 'Descreva o módulo ou configuração Terraform desejada, ambiente e restrições'
user-invocable: true
disable-model-invocation: false
---

# HashiCorp Terraform

## Objetivo

Auxiliar desenvolvedores a planejar, criar, revisar e validar peças Terraform de forma segura e reproduzível. Esta skill cobre módulos reutilizáveis e configurações raiz, sem substituir a aprovação humana para mudanças em infraestrutura.

## Quando usar

- Criar um módulo Terraform novo.
- Adaptar uma configuração existente.
- Revisar um plano para identificar riscos.
- Produzir documentação e testes de módulo.
- Validar formato, sintaxe, segurança e convenções.

## Quando não executar ações

Não aplique, destrua ou altere infraestrutura apenas com instruções desta skill. Não execute `terraform apply`, `terraform destroy` ou comandos equivalentes sem autorização explícita do usuário e confirmação do plano esperado.

## Fluxo obrigatório

1. Identificar o provedor, ambiente, versão mínima do Terraform e resultado esperado.
2. Verificar padrões existentes no repositório antes de definir convenções novas.
3. Perguntar ou registrar decisões para requisitos críticos ausentes.
4. Planejar o módulo antes de escrever arquivos:
   - Recursos e dependências.
   - Variáveis sensíveis e obrigatórias.
   - Validações de entrada.
   - Saídas úteis.
   - Compatibilidade de provedores.
5. Criar ou alterar somente os arquivos necessários.
6. Documentar suposições, decisões e limites.
7. Executar validações disponíveis sem acessar infraestrutura real.
8. Entregar um resumo com alterações, riscos e pendências.

## Regras de segurança

- Nunca incluir credenciais, tokens, chaves privadas ou dados reais.
- Preferir variáveis marcadas como `sensitive` para dados sensíveis.
- Não registrar valores sensíveis em saídas, logs ou exemplos.
- Aplicar menor privilégio a identidades, políticas e regras de rede.
- Usar backends remotos seguros quando o contexto exigir persistência de estado.
- Não adicionar regras `0.0.0.0/0`, usuários administrativos ou permissões amplas sem justificativa explícita.
- Usar versões fixadas ou intervalos controlados para Terraform e provedores.
- Preservar recursos críticos com salvaguardas, quando suportadas pelo provedor.
- Tratar estados e planos como artefatos sensíveis.
- Não assumir que variáveis não informadas podem usar valores adequados ao ambiente.

## Regras de qualidade

- Organizar módulos com `main.tf`, `variables.tf`, `outputs.tf`, `versions.tf` e `README.md`.
- Usar nomes descritivos em `snake_case` para variáveis e recursos.
- Validar variáveis com `validation` sempre que houver restrições claras.
- Marcar variáveis de ambiente com defaults somente quando seguros e previsíveis.
- Evitar recursos e variáveis não utilizados.
- Usar `for_each` em vez de `count` quando cada instância tiver identidade estável.
- Preferir módulos menores com interfaces explícitas.
- Não usar caminhos absolutos, IDs da organização ou nomes de conta reais.
- Não gerar documentação duplicando o código sem explicar finalidade e uso.

## Estrutura recomendada

```text
module/
├── main.tf
├── variables.tf
├── outputs.tf
├── versions.tf
├── README.md
└── examples/
    └── basic/
        ├── main.tf
        ├── variables.tf
        └── README.md
```

## Validação mínima

Executar os verificadores disponíveis nesta ordem:

1. `terraform fmt -check -recursive`.
2. `terraform init -backend=false` em exemplos simples ou ambientes isolados.
3. `terraform validate`.
4. Linters disponíveis, como `tflint`.
5. Análise de segurança disponível, como `checkov` ou `tfsec`.
6. Testes do módulo disponíveis no repositório.

Não declarar aprovação completa quando uma validação não puder ser executada.

## Plano e revisão

Antes de recomendar uma aplicação:

- Resumir adições, alterações e destruições previstas.
- Identificar recursos críticos, dados sensíveis e substituições.
- Exibir premissas e lacunas do ambiente.
- Pedir revisão explícita antes de qualquer aplicação.
- Tratar `terraform plan` como leitura revisável, não como autorização automática.

## Saída esperada

Informar:

- Arquivos criados ou modificados.
- Decisões técnicas tomadas.
- Premissas necessárias.
- Comandos executados e resultados.
- Validações não disponíveis.
- Riscos residuais.
- Próxima ação que exige intervenção humana.

## Recursos adicionais

- [Playbook do módulo](./references/playbook-modulo.md)
- [Padrões de segurança](./references/seguranca.md)
- [Critérios de qualidade](./references/qualidade.md)
- [Exemplo de estrutura](./assets/examples/basic-module.txt)
