# Políticas Vault

## Princípios

- Uma política deve representar um papel e uma necessidade, não uma coleção ampla de permissões.
- Usar paths completos, suportados por prefixos somente quando necessário.
- Conceder somente as capabilities exigidas pelo fluxo.
- Separar leitura, escrita, atualização e destruição.
- Documentar a finalidade de cada path.

## Capabilities comuns

- `read`: leitura de dados já existentes.
- `list`: listagem de metadados ou nomes.
- `create` e `update`: criação ou alteração conforme o endpoint.
- `delete`: remoção controlada.
- `sudo`: acesso privilegiado raro que exige justificativa.

## Padrão seguro

```hcl
path "secret/data/equipe/exemplo" {
  capabilities = ["read"]
}

path "secret/metadata/equipe/exemplo" {
  capabilities = ["list"]
}
```

## Casos a evitar

- `path "*"` com múltiplas capabilities.
- Política administrativa usada por uma aplicação comum.
- Uso de `sudo` para simplificar endpoints de operação.
- Capability `delete` sem fluxo de revogação definido.
- Caminhos globais que permitam outros times ou namespaces.

## Testes

Para cada política, definir:

- Um path permitido e a capability esperada.
- Um path adjacente negado.
- Uma operação negada por capability.
- O impacto de listagem ou metadata quando estiver habilitada.
