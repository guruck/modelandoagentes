# Padrões por stack — onde procurar auth

## Node.js / Express
- Middleware central: `app.use(authMiddleware)` vs por-rota.
- `express-session` + `connect-redis` para sessão server-side.
- `jsonwebtoken` verify — verificar options `{ algorithms: [...] }`.
- `passport.js` strategies — verificar session serialization.
- Helmet para headers; `cookie-parser` com `signedCookies`.
- Risco comum: `req.user` populado de header/query sem verify.

## Node.js / Fastify / NestJS
- Fastify: `@fastify/jwt`, decorators `@Public()` vs guard global.
- NestJS: `AuthGuard` + decorators `@UseGuards`, `APP_GUARD` global.
- Verificar se guard é global ou esquecido em rotas novas.

## Python / Django
- `django.contrib.auth` + `AuthenticationMiddleware`.
- DRF: `DEFAULT_PERMISSION_CLASSES` + `IsAuthenticated` por view.
- `permission_classes` por view — verificar overrides que abrem.
- Session auth vs JWT (djangorestframework-simplejwt).
- CSRF middleware — não desabilitar sem motivo.

## Python / FastAPI
- `Depends(get_current_user)` — verificar se é global ou por-route.
- `OAuth2PasswordBearer` vs API key scheme.
- `SecurityScopes` para permissões granulares.
- Risco: dependency com `auto_error=False` que retorna None e
  código segue sem checar.

## Java / Spring Boot
- Spring Security: `SecurityFilterChain`, `authorizeHttpRequests`.
- `@PreAuthorize` / `@Secured` em métodos — verificar SpEL injection.
- JWT filter customizado — verificar ordem na chain.
- `OncePerRequestFilter` — verificar se roda em todos os paths.
- Risco: `.permitAll()` em path amplo demais.

## Go
- `net/http` middleware chain — verificar ordem (auth antes de handler).
- `jwt-go`/`golang-jwt` — verificar `SigningMethod` validado.
- Context com claims — verificar se `r.Context()` carrega auth validada.
- Risco: `http.HandleFunc` sem middleware wrapper.

## Ruby / Rails
- `before_action :authenticate_user!` — verificar `skip_before_action`.
- `pundit`/`cancancan` para autorização — verificar policies.
- Session cookie — Rails default é encrypted+signed, verificar config.

## .NET / ASP.NET Core
- `[Authorize]` attribute + policies.
- `AddAuthentication().AddJwtBearer()` — verificar `TokenValidationParameters`.
- Risco: `[AllowAnonymous]` esquecido em endpoint sensível.

## PHP / Laravel
- `auth` middleware por rota — verificar `->withoutMiddleware()`.
- Policies/gates para autorização.
- Sanctum/Passport para API tokens.