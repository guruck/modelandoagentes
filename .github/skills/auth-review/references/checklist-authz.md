# Checklist — Autorização

## IDOR / BOLA (OWASP API1) — MAIOR RISCO
- [ ] Todo endpoint com `:id` ou resource ID verifica ownership:
  ```ts
  // ERRADO
  const user = await db.user.findById(req.params.id)
  // CERTO
  const user = await db.user.findOne({ id: req.params.id, tenantId: req.user.tenantId })
  ```
- [ ] Listagens: sempre filtra pelo escopo do usuário autenticado.
- [ ] Ações em recurso alheio: `DELETE /orders/:id` verifica se
  `order.userId === req.user.id` ou role admin.
- [ ] IDs sequenciais vs UUID: UUID dificulta enumeração mas NÃO
  substitui verificação de autorização.

## Function-level authorization (OWASP API5)
- [ ] Endpoint admin (`/admin/*`) tem guard de role — não só "está
  logado".
- [ ] Funções sensíveis (export, delete all, billing) com permissão
  explícita — não herdada de auth genérica.
- [ ] Verificação server-side: NUNCA confiar em `req.body.role`,
  `?admin=true`, header custom ou claim do client sem validar
  contra DB/serviço de auth.

## Mass assignment
- [ ] `Model.update(req.body)` ou `create(req.body)` direto = CRIT.
  Campos como `role`, `isAdmin`, `balance`, `emailVerified` injetáveis.
- [ ] Usar DTO/schema explícito: `z.object({...})`, `class-validator`,
  whitelist de atributos permitidos.
- [ ] Verificar também em endpoints de "update profile" — usuário
  pode se promover a admin se `role` for mass-assignable.

## RBAC/ABAC
- [ ] Permissões verificadas no backend em CADA request — cache de
  permissão tem TTL e invalidação.
- [ ] Role hierarchy: admin ⊃ editor ⊃ viewer — verificar que roles
  inferiores não herdam permissões indevidas.
- [ ] ABAC attributes (department, region, tenant) vêm de fonte
  confiável (token assinado, DB) — não do request.

## Multi-tenancy
- [ ] TODA query filtra por `tenantId`/`orgId` — inclusive "admin".
- [ ] JOINs entre tenants: verificar se query não vaza dados cross-tenant.
- [ ] Background jobs/queues: job carrega tenantId e re-valida.
- [ ] File storage: path inclui tenant ou verifica ownership.

## Escopo de dados
- [ ] Respostas de API não retornam campos sensíveis: `passwordHash`,
  `internalNotes`, `salary`, dados de outros usuários.
- [ ] Serialização: DTO de resposta explícito — não `res.json(user)`
  com objeto inteiro do DB.
- [ ] Search/filter: parâmetros de query não permitem bypass de
  filtros de segurança (`?role=admin`, `?tenantId=outro`).

## Time-of-check vs time-of-use (TOCTOU)
- [ ] Recurso verificado antes de ação — sem janela onde permissão
  muda entre check e uso.
- [ ] Transações DB: check + update atômicos quando crítico.