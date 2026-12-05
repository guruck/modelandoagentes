# Casos especiais de IDOR

## 1. Multi-tenant SaaS
```ts
// O cenário mais comum de IDOR em produção
// User do tenant A acessa dados do tenant B

// VULN — tenantId do JWT não é verificado na query
router.get('/invoices/:id', async (req, res) => {
  const invoice = await Invoice.findByPk(req.params.id)
  // invoice.tenantId pode ser OUTRO tenant!
})

// FIX — SEMPRE filtrar por tenantId do contexto
const invoice = await Invoice.findOne({
  where: { id: req.params.id, tenantId: req.user.tenantId }
})
```

## 2. Nested resources
```ts
// /orgs/:orgId/teams/:teamId/members/:memberId
// Vulnerável se:
// - Verifica orgId mas não teamId
// - Verifica teamId mas não memberId
// - Verifica memberId mas teamId é de outro org

// FIX — verificar a CADEIA completa ou usar ORM com joins
const member = await Member.findOne({
  where: { id: memberId },
  include: [{
    model: Team,
    where: { id: teamId, orgId: req.params.orgId }  // verifica pai
  }]
})
```

## 3. Indirect IDOR via referência
```ts
// Recurso A é do usuário, mas referencia recurso B de outro
// Ex.: Comment → Post → User

router.get('/comments/:commentId', async (req, res) => {
  const comment = await Comment.findByPk(req.params.commentId)
  const post = await Post.findByPk(comment.postId)  // postId arbitrário?
  res.json({ comment, post })  // vaza post de outro user
})
```

## 4. IDOR em background jobs / filas
```ts
// Job criado por user A, processado async — user B pode consultar status?
router.get('/jobs/:jobId', async (req, res) => {
  const job = await Job.findByPk(req.params.jobId)
  // job.userId !== req.user.id → vaza status/resultado
})
```

## 5. IDOR em file storage
```ts
// S3/GCS: path inclui userId mas não é verificado
router.get('/download', async (req, res) => {
  const file = await File.findByPk(req.query.fileId)
  const url = s3.getSignedUrl('getObject', {
    Bucket: 'docs',
    Key: file.path  // path pode apontar para arquivo de outro tenant
  })
})
```

## 6. IDOR em API versioning
```ts
// /api/v1/users/:id e /api/v2/users/:id podem ter guards diferentes
// Verificar se TODAS as versões aplicam ownership check.
```

## 7. IDOR via GraphQL
```graphql
# query { user(id: "123") { email posts { title } } }
# Resolver busca por id sem check de ownership
# Verificar resolvers individualmente — não há middleware automático.
```

## 8. IDOR em microserviços
```ts
// Serviço A valida auth, passa userId para serviço B
// Serviço B confia no userId do header sem re-validar
// Verificar: o ID no request interno é o do usuário autenticado
// ou pode ser spoofado por quem chama o serviço?
```

## 9. Soft-delete e resources "deletados"
```ts
// Recurso soft-deleted ainda acessível por ID direto
// Verificar: queries incluem WHERE deleted_at IS NULL
// E ownership check mesmo para recursos "inativos".
```

## 10. Export/share links
```ts
// Link público de compartilhamento: /shared/:token
// Token é previsível? Tem expiry? Pode ser enumerado?
// Ownership check no momento do acesso, não só na criação.
```
