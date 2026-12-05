---
name: idor-check
description: 'Detectar falhas de IDOR/BOLA: endpoints que acessam recursos por ID sem verificar ownership, tenant ou permissão do objeto. Use ao criar/editar rotas com parâmetros de recurso, queries por ID, ou quando o usuário mencionar IDOR, BOLA, acesso indevido, enumeração de recursos ou OWASP API1.'
argument-hint: '[arquivo | diretório | rota — default: diff atual]'
user-invocable: true
disable-model-invocation: false
allowed-tools:
  - read
  - grep
  - glob
  - exec
permissions:
  allow:
    - Exec(git diff)
    - Exec(git status)
    - Exec(git log)
    - Exec(git show)
    - Exec(find)
    - Exec(tree)
  deny:
    - Exec(rm *)
    - Exec(git push)
    - Exec(git commit)
    - Exec(curl *)
    - Exec(wget *)
triggers:
  - user
  - model
---

# IDOR Check

## Objetivo

Encontrar falhas de Insecure Direct Object Reference (IDOR) / Broken Object
Level Authorization (BOLA) — situações em que um usuário autenticado
acessa, modifica ou exclui recursos de outro usuário/tenant apenas por
conhecer ou adivinhar o identificador.

Esta skill é READ-ONLY: produz findings com evidência, não corrige código.

## Quando usar

- Diff que adicione/modifique rotas com `:id`, `:userId`, `:orderId`,
  `:tenantId`, `:fileId`, `:docId`, etc. — qualquer parâmetro que
  identifique um recurso.
- Handlers/controllers que fazem `findById`, `findOne`, `getById`,
  `WHERE id = ?` sem filtro adicional.
- Endpoints de listagem, export, download, compartilhamento.
- Queries ORM que buscam por ID sem scope de usuário/tenant.
- Usuário mencionar: IDOR, BOLA, acesso indevido, enumeração, OWASP API1.

## Diferença para auth-review

`auth-review` cobre autenticação E autorização amplamente (sessão, JWT,
RBAC, mass assignment). `idor-check` é um deep-dive cirúrgico em UM tipo
de falha: o recurso é do usuário certo? Use quando:

- O diff é grande e você quer foco em IDOR especificamente.
- APIs com muitos endpoints de recurso (CRUD por ID).
- Pós-incidente: suspeita de enumeração de IDs em produção.
- Complemento: rodar `idor-check` DEPOIS de `auth-review` para garantir
  que os checks de ownership foram verificados um a um.

## Limites

- Análise estática apenas — sem requests de teste.
- Não afirmar "sem IDOR" sem listar endpoints verificados.
- UUIDs não são proteção — `findById(uuid)` sem ownership check é
  IDOR igual (só mais difícil de enumerar).
- IDs em body/query param (`?orderId=`) são tão IDOR quanto em path.

## Os 7 padrões de IDOR (detalhes em references/padroes-idor.md)

1. **Path param sem check**: `GET /users/:id` → busca por id, retorna.
2. **Body/query param**: `POST /orders` com `userId` no body → cria
   pedido para outro usuário.
3. **Nested resource**: `/users/:userId/orders/:orderId` — verifica
   userId mas não orderId (ou vice-versa).
4. **Indirect reference**: ID sequencial, hash previsível, ou ID de
   outro sistema (MongoDB ObjectId, auto-increment).
5. **Batch/bulk**: `/export?ids=1,2,3,4,5` — processa lista sem
   verificar ownership de cada item.
6. **Multi-step**: recurso criado por usuário A, depois acessado por
   B via ID compartilhado em URL/log.
7. **Cross-tenant**: `tenantId` no path/body sem validação — usuário
   do tenant A acessa tenant B.

## Fluxo obrigatório

1. **Determinar escopo**: diff, paths, ou módulo de rotas.
2. **Enumerar endpoints com identificadores de recurso**:
   - `grep` por padrões de rota: `:id`, `:userId`, `:orderId`,
     `findById`, `findOne`, `where.*id`, `params.`, `req.body.*Id`.
   - Mapear TODAS as rotas que recebem identificador de recurso.
3. **Para cada endpoint**, verificar `references/verificacao-ownership.md`:
   - O handler busca o recurso E verifica ownership/tenant/role?
   - OU confia que o ID no request já é do usuário certo?
   - ORMs com global scopes (tenant plugin, acts_as_tenant) —
     verificar se o scope está realmente aplicado.
4. **Classificar severidade**:
   - CRIT: leitura/escrita de dados sensíveis de outro usuário.
   - HIGH: escrita (update/delete) de recurso alheio.
   - MED: enumeração possível mas dados não sensíveis.
   - LOW: IDOR teórico, mitigado por UUID + rate limit.
5. **Gerar relatório** no formato de Entrega esperada.

## Verificações obrigatórias

### Por verbo HTTP
- [ ] GET (leitura): ownership check antes de retornar dados?
- [ ] POST (criação): `userId`/`tenantId`/`ownerId` vem do token
      autenticado ou do body? Se do body → CRIT.
- [ ] PUT/PATCH (update): verifica que recurso pertence ao caller?
- [ ] DELETE: idem — delete de recurso alheio = CRIT.
- [ ] HEAD/OPTIONS: mesmo handler que GET — verificar se vaza.

### Por tipo de identificador
- [ ] Auto-increment/seq: enumerável — exige ownership check.
- [ ] UUID: não enumerável mas IDOR igual — check obrigatório.
- [ ] Hash/slugs: previsíveis ou em URLs compartilhadas.
- [ ] IDs compostos: `userId:resourceId` — verificar ambos.
- [ ] Indirect (FK): recurso referencia outro recurso — verificar
  cadeia completa.

### Casos especiais (references/casos-especiais.md)
- [ ] Batch endpoints: cada ID da lista verificado?
- [ ] Nested resources: ownership de TODOS os níveis?
- [ ] File/media: path ou ID de arquivo verifica tenant?
- [ ] Export/download: gera arquivo com dados do usuário certo?
- [ ] WebSocket/realtime: canal/room verifica membership?
- [ ] Background jobs: job ID acessível verifica ownership?

## Regras de segurança

- Toda finding DEVE ter `arquivo:linha` + o código exato do handler
  ou query.
- Mostrar o fluxo: "request → param → query → response" para provar
  que não há check intermediário.
- Distinguir "sem verificação de ownership" (vuln) de "verificação
  em middleware/guard" (OK) — ler a cadeia completa antes de reportar.
- Para ORM com soft-delete/tenant-scope global, verificar se o scope
  está configurado — não assumir que existe.
- Nunca incluir dados reais de outros usuários no relatório — descrever
  o tipo de dado exposto.
- IDOR em endpoint admin pode ser intencional (superadmin vê tudo) —
  verificar se há role check antes de classificar.

## Validação mínima

1. Lista de endpoints com resource ID foi enumerada (mesmo que "0
   encontrados" seja o resultado).
2. Cada endpoint tem veredito: OK / finding / não verificável.
3. Findings têm evidência de código + cenário de exploração.
4. Cobertura declarada: quantos endpoints verificados de quantos
   identificados.

## Entrega esperada

```markdown
## IDOR Check — <escopo> (<data>)

Endpoints com resource ID: X encontrados | Verificados: Y

### Findings
| Sev | Rota/Handler | Arquivo:Linha | Tipo de IDOR | Dados expostos | Correção |
|-----|--------------|---------------|--------------|----------------|----------|
| CRIT | GET /users/:id | src/routes/users.ts:23 | Path param sem ownership | perfil, email | adicionar where userId = req.user.id |

### Verificados OK
- GET /orders/:id — ownership check em order.userId ✓

### Não verificáveis
- endpoint X — ORM scope não identificado, requer revisão manual

### Padrão sistêmico
- [ ] Todos os endpoints de :id verificam ownership (X/Y OK)
```

## Recursos adicionais

- [Padrões de IDOR](./references/padroes-idor.md)
- [Verificação de ownership](./references/verificacao-ownership.md)
- [Métodos de acesso](./references/metodos-de-acesso.md)
- [Casos especiais](./references/casos-especiais.md)
