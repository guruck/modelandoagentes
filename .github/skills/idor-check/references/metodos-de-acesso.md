# Métodos de acesso — o que verificar por verbo

## GET — leitura
- **Risco**: enumeração de dados de outros usuários.
- **Verificar**: ownership check antes de `res.json()`.
- **Pior caso**: `GET /users/1` retorna email, telefone, dados
  sensíveis de qualquer usuário sequencial.

## POST — criação
- **Risco**: criar recurso "em nome de" outro usuário.
- **Verificar**: `userId`/`ownerId`/`tenantId` SEMPRE do token
  autenticado, NUNCA do body/query.
- **Pior caso**: `POST /payments` com `userId: 999` cobra cartão
  de outro usuário.

## PUT/PATCH — atualização
- **Risco**: modificar dados de outro usuário.
- **Verificar**: fetch + ownership check antes do update.
- **Pior caso**: `PATCH /users/123` com `{ email: 'attacker@x.com' }`
  sequestra conta.

## DELETE — exclusão
- **Risco**: destruir dados de outro usuário (irreversível).
- **Verificar**: idem PUT + soft-delete não vaza existência.
- **Pior caso**: `DELETE /documents/456` apaga docs de outra empresa.

## HEAD — metadados
- **Risco**: mesmo handler que GET — vaza existência/tamanho.
- **Verificar**: se GET é protegido, HEAD também deve ser.

## Bulk/batch endpoints
- **Risco**: processa lista de IDs sem verificar cada um.
- **Verificar**: `WHERE id IN (...) AND userId = ?` — não só `IN`.

## WebSocket/realtime
- **Risco**: subscrever em canal de outro usuário.
- **Verificar**: `join room:userId` valida que socket.userId === room.userId.

## File upload/download
- **Risco**: path traversal + IDOR (`/files/../../etc/passwd` ou
  `/download?fileId=outro_user_file`).
- **Verificar**: fileId → ownership no DB antes de servir.

## Export/relatório
- **Risco**: gera arquivo com dados de múltiplos usuários.
- **Verificar**: query de export filtra por userId do token.