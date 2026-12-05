# Como verificar se ownership é checado

## Sinais de VERIFICAÇÃO CORRETA (OK)

### 1. Filtro na query
```ts
// OK — ownership no WHERE
User.findOne({ where: { id: params.id, userId: req.user.id } })

// ORM scope global
// tenant-scoped plugin já filtra automaticamente
```

### 2. Check explícito após fetch
```ts
// OK — verifica depois de buscar
const doc = await Doc.findByPk(req.params.id)
if (doc.userId !== req.user.id && req.user.role !== 'admin') {
  return res.status(403).json({ error: 'Forbidden' })
}
```

### 3. Middleware/guard de autorização
```ts
// OK — middleware verifica antes do handler
router.get('/docs/:id', ownershipMiddleware, handler)
// ownershipMiddleware: busca doc, compara userId, popula req.doc
```

### 4. Policy object (Pundit, CASL, etc.)
```ruby
# Rails/Pundit
authorize @document  # policy verifica user.can?(:read, @document)
```

### 5. JWT claim + query scope
```ts
// OK — userId do JWT vai para query
const orders = await Order.findAll({ where: { userId: req.user.sub } })
```

## Sinais de FALHA (vuln)

- `findByPk`/`findById` sem `userId`/`tenantId` no where
- Handler usa `req.params.id` direto sem check intermediário
- `req.body.userId`/`tenantId` usado sem comparar com `req.user`
- ORM com scope global DESABILITADO ou não configurado
- `res.json(resource)` retorna objeto completo sem filtrar campos

## Como confirmar no código

Para cada endpoint suspeito, responder:
1. De onde vem o ID? (params, body, query, JWT claim)
2. O ID é usado em query? (findBy, where, raw SQL)
3. A query inclui filtro de ownership? (userId, tenantId, ownerId)
4. Se não inclui, há check DEPOIS do fetch antes do response?
5. O response retorna dados do recurso ou só confirma existência?

Se 3=NO e 4=NO → IDOR confirmado.
Se 3=NO mas 4=YES → verificar se check é robusto (timing-safe,
cobre todos os casos, não bypassável por role claim do client).
