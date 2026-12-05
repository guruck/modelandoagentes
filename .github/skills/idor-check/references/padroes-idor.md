# Padrões de IDOR — os 7 clássicos

## 1. Path param direto (mais comum)
```ts
// VULN
router.get('/users/:id', async (req, res) => {
  const user = await User.findByPk(req.params.id)
  res.json(user)  // qualquer user.id funciona
})

// FIX
const user = await User.findOne({
  where: { id: req.params.id, tenantId: req.user.tenantId }
})
if (!user) return res.status(404).json({ error: 'Not found' })
```

## 2. Body/query param
```ts
// VULN — criar recurso "para" outro usuário
router.post('/invoices', async (req, res) => {
  const invoice = await Invoice.create({
    ...req.body,  // userId: 123 vem do client!
    total: req.body.amount
  })
})

// FIX — userId SEMPRE do token
const invoice = await Invoice.create({
  userId: req.user.id,  // nunca do body
  total: req.body.amount
})
```

## 3. Nested resource (parcialmente verificado)
```ts
// VULN — verifica userId mas não orderId
router.get('/users/:userId/orders/:orderId', async (req, res) => {
  const user = await User.findByPk(req.params.userId)
  if (user.tenantId !== req.user.tenantId) return 403
  // MAS: orderId pode ser de OUTRO usuário do mesmo tenant!
  const order = await Order.findByPk(req.params.orderId)
  res.json(order)
})

// FIX — verificar JUNCTION: order pertence a userId?
const order = await Order.findOne({
  where: { id: req.params.orderId, userId: req.params.userId }
})
```

## 4. Indirect reference / ID previsível
- Auto-increment: `?id=1001`, `?id=1002` — trivial enumerar.
- MongoDB ObjectId: não sequencial mas vazável em listas.
- UUID v1 (timestamp-based): previsível.
- Hash de dados: reversível ou brute-forceable.
- **Fix**: UUID v4 + ownership check. UUID sozinho não basta.

## 5. Batch/bulk sem verificação individual
```ts
// VULN
router.post('/export', async (req, res) => {
  const ids = req.body.ids  // [1,2,3,...,999]
  const docs = await Doc.findAll({ where: { id: { in: ids } } })
  // retorna docs de QUALQUER usuário
})

// FIX — filtrar por ownership na query
const docs = await Doc.findAll({
  where: { id: { in: ids }, userId: req.user.id }
})
```

## 6. Cross-tenant via parâmetro
```ts
// VULN — tenantId vem do request
router.get('/reports/:tenantId', async (req, res) => {
  const report = await Report.findOne({ where: { tenantId: req.params.tenantId } })
})

// FIX — tenantId do token/contexto autenticado
const report = await Report.findOne({
  where: { tenantId: req.user.tenantId, id: req.params.reportId }
})
```

## 7. Referência indireta via outro recurso
```ts
// VULN — orderItem referencia order de outro usuário
router.get('/items/:itemId', async (req, res) => {
  const item = await Item.findByPk(req.params.itemId)
  const order = await Order.findByPk(item.orderId)  // orderId arbitrário
  res.json({ item, order })  // vaza order de outro user
})
```

## Padrões de query vulneráveis (grep targets)
- `findByPk(req.params` / `findById(req.params`
- `where: { id: req.params` sem `userId`/`tenantId` adicional
- `findOne({ id }` sem scope
- `Model.findAll({ where: { id: { in: req.body.ids } } })` sem ownership
- Raw SQL: `WHERE id = ${req.params.id}` (SQL injection + IDOR)
