# Ecossistemas — comandos e quirks

## Node.js
- `npm audit --json` → JSON parseável; `--omit=dev` para só produção.
- Monorepo: rodar por workspace (`npm audit --workspace=<pkg>`).
- `npm audit` reporta transitivas mas fix nem sempre existe —
  `npm ls <pkg>` para ver quem puxa a dep vulnerável.
- `npx audit-ci` falha o build em CI com threshold configurável —
  útil quando a skill for usada em pipeline.
- `npm audit signatures` verifica integridade de registry (opcional).

## Python
- `pip-audit` (prefira sobre `safety`) — usa OSV.dev, cobre PyPI.
- Com `requirements.txt`: `pip-audit -r requirements.txt`
- Com poetry/pipenv: rodar na raiz do projeto resolve o lockfile.
- venv não ativado: `pip-audit` pode auditar o env errado —
  verificar `which python` antes.

## Go
- `govulncheck ./...` — análise call-graph real (sabe se a função
  vulnerável é alcançável). Requer Go 1.18+.
- Módulos: `go list -m -json all` para inventário completo.

## Rust
- `cargo audit` — RustSec advisory database.
- `cargo deny check advisories,bans,licenses,sources` — mais completo.

## Java
- Maven: `mvn org.owasp:dependency-check-maven:check -DfailBuildOnCVSS=7`
  (baixa NVD localmente — pode demorar na 1ª execução).
- `mvn dependency:tree -Dverbose` para transitivas.
- Gradle: plugin `org.owasp.dependencycheck`.

## .NET
- `dotnet list package --vulnerable --include-transitive`

## PHP/Ruby/Dart
- `composer audit`, `bundle audit`, `dart pub outdated`.

## Quirks gerais
- Lockfile ausente → auditar manifest e avisar que resoluções podem
  diferir do instalado.
- Multi-ecossistema no mesmo repo → auditar cada um, relatório único.
- Submódulos git → auditar separadamente ou declarar fora de escopo.