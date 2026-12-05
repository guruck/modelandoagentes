---
name: auth-review
description: 'Revisar código de autenticação e autorização em busca de falhas: sessão, JWT, OAuth/OIDC, RBAC, IDOR, bypass de auth e gestão de credenciais. Use ao criar/editar endpoints, middleware de auth, login, registro, reset de senha, refresh token, ou quando o usuário mencionar autenticação, autorização, login, sessão, JWT, RBAC, IDOR, permissão.'
argument-hint: '[arquivo | diretório | endpoint | "auth" inteiro — default: diff atual]'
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

# Auth Review

## Objetivo

Revisar código de autenticação e autorização identificando falhas reais
(o que é explorável) vs. desvios de best practice, com evidência
`arquivo:linha` e recomendação concreta de correção.

## Quando usar

- Diff que toque: rotas/endpoints, middleware de auth, controllers de
  login/logout/registro, refresh token, reset de senha, OAuth callback,
  guards/interceptors de segurança, models de User/Role/Permission.
- Novo endpoint adicionado (mesmo que "só leitura").
- Middleware ou guard de auth criado/modificado.
- Usuário mencionar: autenticação, autorização, login, sessão, JWT,
  token, RBAC, permissão, IDOR, auth bypass, 401, 403.
- Mudança em `.env` com vars de auth (`SECRET`, `JWT_`, `SESSION_`).

## Limites

- NÃO executar a aplicação nem fazer requests de teste (sem curl/http).
  Análise é estática — código + config + diff.
- NÃO afirmar "auth está segura" — afirmar "nenhuma falha encontrada
  nos pontos verificados", listando o que foi coberto.
- NÃO modificar código — entregar findings para correção humana ou
  skill de fix separada.
- NÃO auditar dependências — isso é `dependency-audit`.

## Princípio: superfície de ataque primeiro

Antes de mergulhar em detalhes, mapear:

1. **Onde auth é verificada**: middleware/guard/interceptor central vs.
   checks espalhados no controller (espalhado = provavelmente furado).
2. **Quais endpoints são públicos vs protegidos**: rota sem guard no
   router = revisar se deveria ser pública.
3. **Como a identidade flui**: session cookie → JWT → claim → query.
   Onde a identidade é confiável e onde é spoofável?

## Fluxo obrigatório

1. **Determinar escopo**: diff atual, paths específicos, ou módulo de auth.
2. **Mapear o fluxo de auth** (ler, não assumir):
   - Entry points: login, registro, OAuth callback, API keys, m2m tokens.
   - Verificação: onde token/sessão é validado (assinatura? exp? revogação?).
   - Autorização: onde roles/permissions são checados (por endpoint?
     por objeto? por tenant?).
   - Saída: como tokens são emitidos, renovados, revogados, expirados.
3. **Aplicar checklists** em `references/`:
   - `checklist-authn.md` — autenticação
   - `checklist-authz.md` — autorização
   - `checklist-sessao.md` — sessão/tokens
   - `padroes-por-stack.md` — idioms da stack detectada
4. **Classificar cada finding**:
   - **CRIT**: explorável diretamente (bypass auth, IDOR, secret fraco).
   - **HIGH**: condição necessária + erro de implementação.
   - **MED**: best practice violada, exploração indireta.
   - **LOW/INFO**: hardening, defesa em profundidade.
5. **Gerar relatório** no formato de Entrega esperada.

## Áreas obrigatórias de verificação

### Autenticação (authn)
- [ ] Senhas: hash com bcrypt/argon2/scrypt (NÃO md5/sha1/plain).
  Salt por usuário, work factor adequado.
- [ ] JWT: algoritmo pinned (não `none`, não aceitar `alg` do header
  sem whitelist), `exp`/`iat`/`nbf` presentes e verificados,
  `aud`/`iss` validados quando aplicável, secret forte ou RS256.
- [ ] OAuth/OIDC: `state` parameter (CSRF), `nonce` (replay),
  PKCE para public clients, redirect_uri exata (não wildcard).
- [ ] Tokens de reset/convite: single-use, TTL curto (<1h), entropia
  alta, invalidados após uso, não vazam no response.
- [ ] Rate limiting em login/reset/register (força bruta, credential
  stuffing, enumeração de usuários).
- [ ] Enumeração de usuário: mensagens de erro genéricas
  ("credenciais inválidas" vs "usuário não existe").
- [ ] MFA: não bypassável por parâmetro, código com TTL + tentativas
  limitadas, backup codes hasheados.

### Autorização (authz)
- [ ] **IDOR**: todo acesso a recurso por ID verifica ownership/tenant —
  `GET /users/:id` retorna só se for o próprio ou admin?
- [ ] **Escopo de função**: `isAdmin`/`role` verificado server-side,
  nunca confiando em flag do client (`?admin=true`, header, body).
- [ ] **Mass assignment**: `req.body` vai direto para `update()`?
  (atributos `role`, `isAdmin`, `balance` injetáveis?)
- [ ] **RBAC/ABAC**: permissões verificadas no ponto de acesso, não
  só na UI (endpoint direto sem UI também protegido?).
- [ ] **Multi-tenant**: queries sempre filtram por `tenant_id`/
  `org_id` — inclusive em endpoints "admin".
- [ ] **BOLA/Function-level**: nível de acesso por objeto E por função
  (OWASP API1/API5).

### Sessão e tokens
- [ ] Cookies de sessão: `HttpOnly`, `Secure`, `SameSite=Lax|Strict`,
  sem `Domain` amplo demais, path restrito.
- [ ] JWT em localStorage vs cookie httpOnly — se localStorage,
  avaliar XSS como vetor de roubo.
- [ ] Refresh tokens: rotação a cada uso, detecção de reuso
  (token family invalidation), binding a dispositivo quando possível.
- [ ] Logout/revogação: blacklist ou versionamento de token —
  JWT sem revogação não pode ser deslogado de verdade.
- [ ] Expiração adequada: access token curto (5-15min), refresh
  rotacionado, sessões absolutas com TTL máximo.

### Integrações e bordas
- [ ] API keys: hash no banco (não plaintext), prefixo público +
  secret, escopo por key, rotação suportada.
- [ ] Webhooks: verificação de assinatura (HMAC), timestamp anti-replay.
- [ ] m2m/service tokens: credenciais separadas de user tokens,
  audience restrita.
- [ ] Impersonation/admin override: auditado, requer re-auth,
  TTL curto.

## Regras de segurança

- Toda finding DEVE ter `arquivo:linha` + snippet do código problemático.
- Distinguir: "vulnerabilidade confirmada" vs "padrão de risco" vs
  "recomendação de hardening".
- Não recomendar "usar JWT" ou "adicionar OAuth" genérico — apontar
  o problema específico e a correção específica para ESTA stack.
- Não reportar o que o framework já resolve por padrão sem verificar
  (ex.: Django CSRF middleware já ativo ≠ finding).
- Ao encontrar auth bypass, verificar se é alcançável por request
  real (não só teórico) antes de classificar CRIT.
- Nunca incluir secrets/tokens reais do código no relatório — descrever.

## Validação mínima

1. Fluxo de auth mapeado e documentado no relatório (mesmo que breve).
2. Cada finding: severidade + evidência + correção sugerida.
3. Seções "verificado e OK" listadas — cobertura importa tanto
   quanto findings.
4. Stack detectada declarada (Express/Fastify/Django/Spring/etc.).

## Entrega esperada

```markdown
## Auth Review — <escopo> (<data>)

Stack: <detectada> | Escopo: <diff/paths/módulo>

### Fluxo de auth mapeado
- Entry: <login em src/auth/login.ts:XX>
- Verificação: <middleware em src/middleware/auth.ts:XX>
- Autorização: <guard em ...>

### Findings
| Sev | Arquivo:Linha | Categoria | Problema | Correção |
|-----|---------------|-----------|----------|----------|
| CRIT | src/routes/users.ts:45 | IDOR | GET /users/:id sem check | verificar req.user.id === :id ou role |

### Verificado e OK
- Senhas com bcrypt cost 12 ✓
- Cookies HttpOnly+Secure+SameSite ✓
- JWT com exp e verificação de assinatura ✓

### Não coberto / limitações
- Testes de penetração não executados (análise estática)
- Config de produção não disponível
```

## Recursos adicionais

- [Checklist autenticação](./references/checklist-authn.md)
- [Checklist autorização](./references/checklist-authz.md)
- [Checklist sessão e tokens](./references/checklist-sessao.md)
- [Padrões por stack](./references/padroes-por-stack.md)
