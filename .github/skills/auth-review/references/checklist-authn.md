# Checklist — Autenticação

## Senhas
- [ ] Hash: bcrypt (cost ≥12), argon2id, ou scrypt. NUNCA md5/sha1/sha256
      sem salt, NUNCA plaintext, NUNCA reversível.
- [ ] Salt: único por usuário, gerado pelo lib (não manual).
- [ ] Política: comprimento mínimo 12+ (não composição complexa
      obrigatória — NIST 800-63B), sem truncamento silencioso.
- [ ] Comparação: timing-safe (`bcrypt.compare`, `crypto.timingSafeEqual`)
      — nunca `===` em hash.
- [ ] Migração: se encontrar hash fraco legado, flag `needs_rehash` e
      re-hash no próximo login bem-sucedido.

## JWT
- [ ] Algoritmo: whitelist no verify (`['HS256','RS256']`) — nunca
      aceitar `alg` do token sem validar. `alg: none` = CRIT.
- [ ] Confusão HS/RS: se verificar com RS256, garantir que a chave
      pública não pode ser usada como HMAC secret.
- [ ] Claims obrigatórias: `exp` (verificar!), `iat`, `iss`, `aud`
      quando aplicável, `sub`/`uid` consistente.
- [ ] Clock skew: tolerância configurada (`clockTolerance`) para `exp`.
- [ ] JTI + denylist se revogação for requisito.
- [ ] Tamanho: JWT em cookie ou header — não em URL (vaza em logs).

## OAuth 2.0 / OIDC
- [ ] `state`: obrigatório em authorization code flow (CSRF).
- [ ] `nonce`: em OIDC implicit/hybrid (replay em id_token).
- [ ] PKCE (`code_challenge`/`code_verifier`): obrigatório para public
      clients e recomendado para todos.
- [ ] `redirect_uri`: match exato pré-registrado — nunca wildcard ou
      substring match.
- [ ] Token endpoint: client_secret em body/header, nunca em URL.
- [ ] `scope`/`audience`: mínimo necessário — não pedir `openid email
      profile` se só precisa de auth.
- [ ] ID token: validar assinatura, `iss`, `aud`, `exp`, `nonce`.

## Credenciais de API / chaves
- [ ] Armazenamento: hash (SHA-256 no mínimo) — nunca plaintext no DB.
- [ ] Formato: prefixo identificador público (`pk_live_`, `sk_live_`)
      + secret — permite lookup sem expor.
- [ ] Escopo: cada key com permissões mínimas, não "tudo".
- [ ] Rotação: endpoint/processo de rotação sem downtime.
- [ ] Último uso: registrar `last_used_at` para detectar keys mortas
      ou roubadas.

## Tokens de uso único (reset, invite, email verify)
- [ ] Entropia: ≥128 bits (crypto.randomBytes, não Math.random).
- [ ] TTL: ≤1h para reset, ≤7d para invite.
- [ ] Single-use: invalida após primeiro uso (flag ou delete).
- [ ] Invalidação em massa: trocar senha → invalida TODOS os tokens
      pendentes daquele usuário.
- [ ] Não vaza: token não vai em response body de outro endpoint,
      não fica em logs de acesso.

## Rate limiting e anti-abuso
- [ ] Login: limite por IP + por conta (ex.: 5/min IP, 10/h conta).
- [ ] Reset password: limite estrito — vetor de email bombing +
  enumeração.
- [ ] Registro: limite para evitar criação em massa de contas.
- [ ] MFA verify: limite de tentativas no código (6 dígitos = 1M
  combinações — sem rate limit é brute-forceável).
- [ ] Resposta genérica: "Se o email existir, enviaremos instruções"
  — não confirma existência de conta.