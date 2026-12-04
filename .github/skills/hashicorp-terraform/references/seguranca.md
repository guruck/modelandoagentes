# Referência de segurança Terraform

## Credenciais e estado

- Usar provedores autenticados por mecanismos externos ao código.
- Não versionar arquivos `*.tfstate`, planos ou credenciais.
- Não colocar credenciais em variáveis padrão, exemplos ou comentários.
- Considerar o estado como dado sensível e proteger o backend.

## Rede e identidade

- Preferir regras específicas a regras permissivas.
- Evitar CIDRs públicos sem necessidade explícita.
- Aplicar autenticação forte e menor privilégio.
- Evitar políticas `*` em ações ou recursos sem justificativa.
- Registrar a origem e finalidade das permissões amplas.

## Dados e saídas

- Marcar variáveis e saídas sensíveis com `sensitive = true` quando apropriado.
- Evitar retornar chave privada, senha ou token em saída.
- Não logar valores sensíveis em pipelines ou arquivos de evidência.

## Ciclo de vida

- Usar `prevent_destroy` ou mecanismos equivalentes para recursos críticos.
- Revisar substituições, exclusões e alterações que não podem ser revertidas.
- Separar ambientes e identidades.
- Exigir aprovação humana para `apply` e `destroy`.
