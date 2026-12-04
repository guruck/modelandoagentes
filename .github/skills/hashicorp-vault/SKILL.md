---
name: hashicorp-vault
description: 'Projetar, revisar e validar políticas, autenticação, secrets engines, leases e auditoria do HashiCorp Vault com menor privilégio. Use para Vault, HCL, KV, AppRole, Kubernetes auth, políticas e operações controladas.'
argument-hint: 'Descreva o objetivo no Vault, ambiente, método de autenticação e engine desejada'
user-invocable: true
disable-model-invocation: false
---

# HashiCorp Vault

## Objetivo

Ajudar desenvolvedores a planejar e produzir configurações Vault seguras, reproduzíveis e revisáveis. Esta skill cobre políticas, métodos de autenticação, secrets engines, leases, auditoria e documentação, sem executar alterações reais em clusters.

## Quando usar

- Criar ou revisar uma política Vault.
- Configurar uma secrets engine em ambiente isolado.
- Planejar autenticação por AppRole, Kubernetes, JWT/OIDC ou outro método.
- Definir TTL, renovação e revogação de secrets.
- Avaliar isolamento entre ambientes e menor privilégio.
- Preparar documentação operacional e evidências de testes.
- Configurar certificados SSH ou credenciais OTP temporárias.
- Criar ou revisar roles PKI para certificados TLS ou identidade de serviço.
- Planejar emissão, renovação e revogação de certificados.

## Limites

Não executar, sem autorização humana explícita:

- `vault operator unseal` ou `vault operator rekey`.
- Alterações de políticas em ambientes reais.
- Revogação de tokens, identidades ou leases.
- Exclusão de secrets engines ou montagens.
- Rotações reais de secrets ou credenciais.
- Operações em produção ou uso de dados sensíveis.

Não use root token, recovery keys, unseal keys ou credenciais válidas em arquivos, prompts, testes ou exemplos.

## Fluxo obrigatório

1. Identificar ambiente, plataforma, método de autenticação e objetivo.
2. Verificar convenções e configurações existentes no repositório.
3. Solicitar ou registrar requisitos críticos ausentes.
4. Definir o menor conjunto necessário de:
   - namespace e cluster;
   - secrets engine e caminho;
   - identidade e método de autenticação;
   - capabilities e paths das políticas;
   - TTL, renovação e revogação;
   - auditoria e responsabilidades operacionais.
5. Criar ou alterar somente os artefatos necessários.
6. Validar políticas e documentação em ambiente isolado.
7. Testar cenários permitidos e negados.
8. Reportar riscos, premissas, limitações e ações humanas pendentes.

## Regras de segurança

- Aplicar menor privilégio a todas as políticas.
- Preferir caminhos completos a curingas globais.
- Usar `deny` ou remoção de capabilities quando a proteção depender disso.
- Evitar `path "*"`, `sudo`, `update`, `delete` ou `create` sem justificativa verificável.
- Separar identidades por ambiente e finalidade.
- Não escolher um método de autenticação sem conhecer o runtime e os requisitos.
- Tratar secrets, tokens, leases, respostas da API e dados de auditoria como sensíveis.
- Não registrar valores sensíveis em logs, outputs ou documentação.
- Planejar TTL curto, renovação controlada e revogação explícita.
- Evitar root e privilégios administrativos como padrão de desenvolvimento.
- Registrar alterações de política e excluir ativos somente após revisão.
- Limitar roles SSH por host, usuário, principal e TTL.
- Limitar roles PKI por domínio, tipo de certificado e SAN.
- Não usar certificados como substituto para autenticação forte da aplicação.
- Nunca registrar chaves privadas, certificados sensíveis ou respostas completas em logs.

## Regras de qualidade

- Usar nomes estáveis e descritivos para políticas e métodos.
- Documentar cada path, capability, engine e identidade.
- Separar política de aplicação, operação e administração.
- Validar nomes, paths e TTLs contra o ambiente suportado.
- Incluir testes positivos e negativos para cada política.
- Documentar dependências entre autenticação, engine e política.
- Não duplicar configuração em ambientes sem justificar a diferença.
- Manter exemplos mínimos e reproduzíveis.

## Estrutura recomendada

```text
vault/
├── policies/
│   └── app-read-only.hcl
├── auth/
│   └── approle.tf
├── engines/
│   └── kv.tf
├── examples/
│   └── local/
│       ├── README.md
│       └── smoke-test.md
└── README.md
```

Quando o repositório usar Terraform para gerenciar Vault, não misture recursos de infraestrutura não relacionados. Use a skill `hashicorp-terraform` para o planejamento do módulo quando necessário.

## Validação mínima

1. Confirmar que o Vault CLI ou biblioteca configurada corresponde à versão suportada.
2. Executar formatador disponível para a política HCL.
3. Validar sintaxe da política em ambiente isolado.
4. Testar acesso positivo apenas ao path necessário.
5. Testar acesso negado a paths adjacentes e operações não autorizadas.
6. Validar TTL, renovação e revogação em cenários aplicáveis.
7. Verificar logs de auditoria sem expor secrets no resultado.

Comandos sugeridos, sujeitos à disponibilidade e autorização:

```shell
vault policy fmt <arquivo>
vault policy write <nome-ficticio> <arquivo>
vault policy read <nome-ficticio>
vault token lookup
```

Não apresente o resultado como aprovado quando o cluster ou as ferramentas não puderem ser usados.

## Entrega esperada

Informar:

- Artefatos criados ou alterados.
- Métodos e engines envolvidos.
- Paths e capabilities definidos.
- TTL e política de renovação.
- Cenários positivos e negativos testados.
- Comandos executados e resultados.
- Validações indisponíveis.
- Riscos residuais e ações humanas pendentes.

## Recursos adicionais

- [Arquitetura](./references/arquitetura.md)
- [Políticas](./references/politicas.md)
- [Autenticação](./references/autenticacao.md)
- [Secrets engines](./references/secrets-engines.md)
- [Segurança operacional](./references/seguranca-operacional.md)
- [Exemplo de política](./assets/examples/read-only-kv.hcl)
- [SSH](./references/ssh.md)
- [Certificados PKI](./references/certificados.md)
