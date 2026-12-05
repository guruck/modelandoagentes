# Classificação de CVEs

Para cada vulnerabilidade encontrada, produzir esta análise:

## 1. Severidade base
- CVSS v3/v4 score + vetor (ex.: `CVSS:3.1/AV:N/AC:L/PR:N/UI:N/S:U/C:H/I:H/A:H`)
- Interpretar o vetor: `AV:N` (network) + `PR:N` (no auth) + `UI:N` = pior caso.
- `AV:L` ou `PR:H` reduz significativamente o risco prático.

## 2. Exploração ativa
- CISA KEV (Known Exploited Vulnerabilities) → exploração confirmada in-the-wild.
  Se a ferramenta reportar KEV, elevar prioridade máxima.
- EPSS score (probability of exploitation) — >0.5 = provável exploração.
- PoC público no GitHub → exploração trivialmente reproduzível.

## 3. Alcançabilidade no código (FAZER SEMPRE)
- `grep` pelo pacote no código-fonte.
- A função/módulo vulnerável é importado/chamado?
  Ex.: CVE no `lodash.merge` mas projeto só usa `lodash/debounce` → risco baixo.
- Se incerto → marcar "alcançabilidade não verificada" e recomendar revisão.

## 4. Contexto de exposição
- A dep roda em: frontend público, backend interno, build time, dev only?
- Dados que a dep manipula são sensíveis (auth, crypto, parsing de input)?
- Dep está em container/imagem que vai para produção?

## 5. Versão fix
- Confirmar que a fixed version existe e é compatível
  (semver: patch bump ideal; major bump = breaking changes prováveis).
- Se não há fix: avaliar mitigação (config, WAF rule, remover dep).

## Priorização final
| Prioridade | Critério |
| P0 — imediato | KEV/EPSS alto + alcançável + runtime + sem fix |
| P1 — esta sprint | CVSS ≥7 + alcançável + runtime |
| P2 — próximo ciclo | CVSS ≥7 mas dev-only ou não alcançável |
| P3 — backlog | CVSS <7 ou inalcançável |