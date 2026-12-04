# Caso de uso: aplicação consumindo credenciais temporárias para PostgreSQL

**Referências:** [tutorial oficial de credenciais dinâmicas](https://developer.hashicorp.com/vault/tutorials/db-credentials/database-secrets) e [documentação do Database secrets engine](https://developer.hashicorp.com/vault/docs/secrets/databases).

## 1. Necessidade do consumidor

> “Minha aplicação precisa consultar o PostgreSQL. Não quero guardar uma senha fixa no código, na imagem ou no arquivo de configuração. Como obtenho uma credencial do Vault e mantenho a aplicação funcionando quando ela expirar?”

**Resultado esperado:** a aplicação autentica-se no Vault, recebe um usuário e uma senha temporários com permissões somente de leitura, conecta-se ao banco e trata a expiração dessas credenciais.

## 2. O que a documentação já ensina

O tutorial oficial apresenta:

- a configuração do Database secrets engine;
- a conexão com PostgreSQL;
- uma role que gera credenciais com permissões de leitura;
- uma policy que permite ler `database/creds/readonly`;
- a leitura das credenciais e seus dados de lease.

A policy de leitura usada como referência é:

```hcl
path "database/creds/readonly" {
  capabilities = ["read"]
}
```

A chamada de consumo pode ser demonstrada pela CLI:

```sh
vault read database/creds/readonly
```

Ou, pela API HTTP, considerando que o processo **já possui um token válido**:

```sh
curl \
  --header "X-Vault-Token: ${VAULT_TOKEN}" \
  "${VAULT_ADDR}/v1/database/creds/readonly"
```

A resposta inclui campos como `username`, `password`, `lease_duration` e `lease_id`. A resposta não deve ser impressa em logs da aplicação nem registrada em logs de diagnóstico.

## 3. Jornada proposta do consumidor

### Etapa A — Descobrir se este cenário serve

O desenvolvedor precisa conseguir responder:

- O segredo é uma senha fixa ou uma credencial que deve ser gerada sob demanda?
- A aplicação pode trocar suas credenciais sem intervenção manual?
- O banco é suportado pelo Database secrets engine na versão e edição utilizadas?
- O acesso necessário é somente leitura ou a aplicação precisa também gravar?

**Orientação importante:** se a aplicação não consegue lidar com a troca de credenciais, a solução exige uma conversa sobre a estratégia de conexão antes de ser habilitada para produção.

### Etapa B — Solicitar acesso

A documentação deve dizer exatamente o que pedir ao time Vault. Por exemplo:

> “Preciso que a identidade de produção de `produto-x/api` leia `database/creds/readonly` no ambiente `produção`, para acessar o PostgreSQL com permissões de leitura.”

O pedido não deve ser apenas “crie uma policy”. Deve incluir produto, ambiente, identidade da workload, finalidade e permissões desejadas.

### Etapa C — Receber o contrato de integração

O time Vault fornece ou confirma:

- endereço e ambiente do Vault;
- método de autenticação aprovado para aquela workload;
- identidade/configuração que a aplicação deve usar;
- caminho de leitura (`database/creds/readonly`);
- permissões concedidas;
- duração máxima da credencial e comportamento esperado na expiração;
- canal de suporte para falha de autenticação, autorização ou conexão.

**Decisão que a documentação não deve esconder:** o consumidor precisa saber *como obter uma identidade no Vault*. O tutorial ensina a leitura das credenciais, mas um padrão corporativo também precisa orientar qual método de autenticação usar em cada ambiente. Não se deve tratar `VAULT_TOKEN` ou AppRole como padrão universal: isso depende de como a aplicação roda e de como sua identidade é entregue com segurança.

### Etapa D — Integrar na aplicação

O exemplo da linguagem escolhida deve mostrar, sem depender de um token root:

1. autenticação usando o método aprovado;
2. leitura do caminho permitido;
3. uso de `username` e `password` na conexão com PostgreSQL;
4. proteção dos valores contra logs, tracing e mensagens de erro;
5. tratamento de falha de autenticação, falta de permissão e indisponibilidade do Vault.

A receita pode ter alternativas — por exemplo, acesso direto à API ou entrega por Vault Agent — mas deve recomendar uma opção para o ambiente em questão, em vez de deixar o desenvolvedor escolher entre várias opções sem contexto.

### Etapa E — Manter o serviço funcionando

A aplicação precisa saber o que fazer com o lease: observar sua duração, renovar quando aplicável ou obter novas credenciais antes de a atual deixar de ser válida. Também precisa atualizar a conexão ou o pool de conexões se a troca de credenciais exigir isso.

Esse comportamento deve ser testado com o driver e o padrão de conexão usados pela aplicação; não basta demonstrar que uma leitura inicial funcionou.

## 4. Divisão de responsabilidades

| Time Vault / Plataforma | Time consumidor / Produto |
|---|---|
| Configurar conexão, role e permissões mínimas no banco | Informar a identidade da workload e o acesso necessário |
| Configurar autenticação e policy para aquela identidade | Integrar autenticação e leitura na aplicação |
| Definir TTL, limites e procedimento operacional | Tratar credenciais, conexões e expiração sem expor segredos |
| Publicar endpoint, path e contrato de consumo | Validar a receita no runtime real e monitorar a aplicação |

A responsabilidade é compartilhada na validação: o time Vault confirma que o acesso configurado corresponde ao contrato; o time consumidor confirma que a aplicação usa e renova as credenciais corretamente.

## 5. O que falta para a documentação virar uma jornada

O tutorial oficial é uma boa base para aprender e testar o mecanismo. Para virar uma jornada reutilizável entre produtos, eu proporia complementar com:

- **“Quando usar / quando não usar”** e os pré-requisitos do banco e da aplicação;
- um **fluxo de solicitação de acesso**, com os dados que o consumidor deve fornecer;
- uma decisão explícita sobre **autenticação por ambiente e tipo de workload**;
- exemplos de aplicação em linguagens e runtimes realmente usados pela empresa;
- tratamento de **TTL, renovação, expiração e atualização de conexões**;
- cuidados com logs, tratamento de erro e armazenamento temporário das credenciais;
- passos de teste que comprovem tanto o acesso autorizado quanto a ausência de permissões extras;
- versão do Vault, edição, componentes e limitações conhecidos;
- instruções para diagnóstico e indicação clara de quem atende cada tipo de falha.

## 6. Como saber se a receita está pronta

Um desenvolvedor de outro produto deve conseguir seguir a receita em um ambiente de teste e demonstrar que:

- a workload autentica pelo método documentado;
- consegue obter credenciais apenas no path autorizado;
- conecta-se ao PostgreSQL com as permissões esperadas;
- não imprime as credenciais em logs;
- continua funcionando quando a credencial precisa ser renovada ou substituída;
- consegue identificar se uma falha é de autenticação, policy, Vault, banco ou aplicação.

## 7. Base futura para uma skill

Quando esse contrato e as receitas estiverem maduros, uma skill poderá ajudar o desenvolvedor a adaptar o padrão para sua linguagem ou ambiente. Para isso, ela precisará de uma fonte confiável e versionada com, no mínimo:

- cenário e pré-requisitos;
- método de autenticação aprovado;
- path e policy permitidos;
- exemplo validado;
- regras para lease e rotação;
- limitações por edição e versão;
- testes de integração e práticas proibidas.

A skill não deve inventar configurações nem substituir a decisão de acesso do time Vault. Ela deve **guiar o desenvolvedor por um padrão aprovado e gerar ou adaptar a integração dentro desse contrato**.

A proposta para discussão, portanto, é: **cada capacidade publicada pelo time Vault precisa ter duas partes inseparáveis — “como a plataforma disponibiliza” e “como a aplicação consome”**. O tutorial de credenciais dinâmicas já é um bom ponto de partida para experimentar esse formato.
