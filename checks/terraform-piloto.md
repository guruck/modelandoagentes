# Checklist de validação — piloto Terraform

## Segurança

- [ ] Nenhum segredo ou credencial real está presente.
- [ ] Nenhum endpoint, conta ou identificador real foi usado como exemplo.
- [ ] Permissões são compatíveis com menor privilégio.
- [ ] Regras públicas ou CIDRs amplos possuem justificativa.
- [ ] Saídas sensíveis estão protegidas.
- [ ] Operações destrutivas foram identificadas.
- [ ] A execução de `apply` ou `destroy` exige aprovação humana.

## Estrutura

- [ ] Arquivos de entrada, implementação e saída estão separados.
- [ ] Variáveis públicas possuem descrição e tipo.
- [ ] Saídas públicas possuem descrição.
- [ ] Requisitos de Terraform e provedores estão fixados.
- [ ] Recursos não utilizados foram removidos.

## Validação

- [ ] `terraform fmt -check -recursive` executado ou registrado como indisponível.
- [ ] `terraform init -backend=false` executado ou registrado como indisponível.
- [ ] `terraform validate` executado ou registrado como indisponível.
- [ ] Linters executados quando disponíveis.
- [ ] Análises de segurança executadas quando disponíveis.
- [ ] Testes do módulo executados quando disponíveis.

## Entrega

- [ ] Premissas estão documentadas.
- [ ] Decisões pendentes estão separadas das concluídas.
- [ ] Alterações previstas estão resumidas.
- [ ] Riscos residuais estão registrados.
- [ ] Próximos passos humanos estão explícitos.
