# Checklist — Sessão e tokens

## Cookies de sessão
- [ ] `HttpOnly`: JS não lê (mitiga XSS → session theft).
- [ ] `Secure`: só HTTPS.
- [ ] `SameSite`: `Lax` mínimo, `Strict` para ações sensíveis.
- [ ] `Path` e `Domain`: restritos ao necessário.
- [ ] `Max-Age`/`Expires`: TTL definido, não sessão eterna.
- [ ] Session ID: regenerado no login (session fixation).
- [ ] Session store: server-side (Redis/DB) para revogação real —
  JWT puro não tem revogação sem denylist.

## JWT lifecycle
- [ ] Access token: TTL curto (5-15 min) — limita janela de roubo.
- [ ] Refresh token: TTL longo mas rotacionado a cada uso.
- [ ] Refresh rotation: cada uso emite novo, invalida antigo.
- [ ] Refresh reuse detection: se token antigo é reusado → family
  inteira invalidada (token foi roubado).
- [ ] Logout: invalida refresh token server-side + access token
  na denylist (se TTL curto, pode aceitar exp natural).
- [ ] Binding: refresh token vinculado a device/IP quando possível.

## Armazenamento no client
- [ ] localStorage/sessionStorage: vulnerável a XSS — se usar,
  garantir CSP estrita + sanitização. Preferir cookie httpOnly.
- [ ] Memory only (JS variable): mais seguro mas perde no refresh.
- [ ] Nunca em URL, logs, analytics, error tracking.

## Concorrência e edge cases
- [ ] Múltiplas abas: refresh token não pode ser consumido duas
  vezes (race condition → falso positivo de reuse detection).
- [ ] Clock skew entre issuer e verifier.
- [ ] Token em mobile/offline: estratégia de refresh definida.

## Revogação
- [ ] "Deslogar de todos dispositivos" funciona de verdade.
- [ ] Ban/deactivate user → tokens existentes invalidam (verificar
  `isActive`/`tokenVersion` no verify, não só na emissão).
- [ ] Mudança de senha → invalida sessões/tokens antigos.
