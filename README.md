# Repositório de skills para IA

Projeto para criação, validação e reutilização de skills, playbooks e bases de conhecimento que ajudam agentes de IA e desenvolvedores a construir soluções seguindo padrões de segurança e qualidade.

## Piloto implementado

A primeira implementação funcional é a skill **HashiCorp Terraform**:

- Skill: [`.github/skills/hashicorp-terraform/SKILL.md`](.github/skills/hashicorp-terraform/SKILL.md)
- Plano do piloto: [`docs/piloto.md`](docs/piloto.md)
- Critérios de qualidade: [`docs/criterios-de-qualidade.md`](docs/criterios-de-qualidade.md)
- Template para novas skills: [`templates/skill-template.md`](templates/skill-template.md)

O piloto cobre planejamento, criação, revisão e validação de módulos Terraform sem executar alterações reais em infraestrutura.

## Estrutura atual

```text
.github/skills/
├── hashicorp-terraform/
│   ├── SKILL.md
│   ├── references/
│   └── assets/
├── hashicorp-vault/
│   ├── SKILL.md
│   ├── references/
│   └── assets/
└── sast-lite/
    ├── SKILL.md
    └── references/
docs/
├── piloto.md
├── criterios-de-qualidade.md
└── hashicorp/
    ├── seguranca-comum.md
    └── piloto-vault.md
checks/
├── terraform-piloto.md
└── vault-piloto.md
templates/
└── skill-template.md
```

## Como usar o piloto

1. Abra o Copilot Chat no workspace.
2. Solicite uma tarefa relacionada a Terraform.
3. Informe provedor, ambiente, requisitos e restrições.
4. Use `/hashicorp-terraform` para invocar a skill diretamente.
5. Revise o plano e as validações antes de autorizar qualquer mudança real.

## Skill HashiCorp Vault

Uma segunda skill foi criada para planejar e revisar políticas, autenticação, secrets engines, leases e auditoria do Vault:

- Skill: [`.github/skills/hashicorp-vault/SKILL.md`](.github/skills/hashicorp-vault/SKILL.md)
- Plano do piloto: [`docs/hashicorp/piloto-vault.md`](docs/hashicorp/piloto-vault.md)
- Segurança comum: [`docs/hashicorp/seguranca-comum.md`](docs/hashicorp/seguranca-comum.md)
- Checklist de validação: [`checks/vault-piloto.md`](checks/vault-piloto.md)

A skill pode ser invocada com `/hashicorp-vault`. Ela não usa credenciais reais e não executa mutações sem aprovação humana.

## Skill SAST Lite

A skill [SAST Lite](.github/skills/sast-lite/SKILL.md) faz análise estática
read-only para contextualizar findings SAST de ferramentas corporativas, como
o Veracode, e revisar manualmente fluxos potencialmente vulneráveis. Não
pressupõe CLI, integração ou formato de relatório. O uso de qualquer
integração, bem como o envio de código ou artefatos, depende de autorização e
das orientações aprovadas pela empresa. Sem resultado de scanner, a skill
declara que a análise foi manual e não a apresenta como scan automatizado.

## Regras comuns

- Nenhuma credencial real em código, exemplos ou documentação.
- Nenhuma operação destrutiva sem confirmação humana.
- Pré-requisitos e decisões incompletas devem ser explicitados.
- As verificações disponíveis devem ser executadas e registradas.
- Riscos residuais e validações não executadas devem ser informados.

## Próximos passos

1. Executar os cenários descritos nos pilotos Terraform e Vault.
2. Registrar evidências e inconsistências encontradas.
3. Ajustar as skills e os playbooks.
4. Definir testes automatizados do repositório.
5. Promover cada piloto somente após critérios de segurança e reprodutibilidade serem atendidos.
