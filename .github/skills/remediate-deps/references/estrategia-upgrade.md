# Estratégia de upgrade

## Ordem de preferência (sempre nesta ordem)

1. **Patch** (x.y.Z) — bugfixes, quase nunca quebra.
2. **Minor** (x.Y.0) — features novas, compatível por semver (na maioria).
3. **Major** (X.0.0) — breaking changes prováveis. EXIGIR análise.

## Antes de qualquer bump

1. Ler o changelog/release notes da versão target:
   - npm: `npm view pkg@version` + link do repositório
   - GitHub releases via webfetch
   - Procurar seções "Breaking", "Migration", "UPGRADING"
2. Verificar engine requirements: `npm view pkg engines`
   — a versão nova pode exigir Node mais novo.
3. Grep no código por APIs que o changelog marca como removidas.
4. Para majors: listar explicitamente o que quebra e propor
   migração ou pin alternativo.

## Um por vez, sempre

- NUNCA `npm update` ou `go get -u ./...` em massa.
- Um pacote por comando → isola falhas.
- Após cada um: testes + re-audit parcial.

## Grupos de upgrades

Quando múltiplos CVEs no mesmo pacote ou ecossistema:
- Agrupar patches/minors compatíveis num único commit lógico.
- Separar majors em commits/PRs distintos.
- Documentar no relatório qual grupo resolve qual CVE.

## Quando não há fix

Ordem de fallback:
1. Versão mais próxima sem a vuln (às vezes fix está em branch).
2. Fork mantido pela comunidade (verificar segurança do fork!).
3. Override/pin da transitiva.
4. Remover funcionalidade que usa a dep.
5. Aceitar risco documentado + compensating control.