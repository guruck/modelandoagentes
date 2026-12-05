---
name: dependency-audit
description: 'Auditar dependências do projeto em busca de vulnerabilidades conhecidas (CVEs), dependências abandonadas e licenças problemáticas. Use ao alterar package.json, requirements.txt, go.mod, Cargo.toml, pom.xml ou builds, ou quando o usuário mencionar CVE, vulnerabilidade, dependência, supply chain ou audit.'
argument-hint: '[diretório | "diff" — default: detectar manifests no repo]'
user-invocable: true
disable-model-invocation: false
allowed-tools:
  - read
  - grep
  - glob
  - exec
permissions:
  allow:
    - Exec(npm audit)
    - Exec(npm ls)
    - Exec(npx audit-ci)
    - Exec(pip-audit)
    - Exec(pip list)
    - Exec(cargo audit)
    - Exec(cargo tree)
    - Exec(go list)
    - Exec(govulncheck)
    - Exec(composer audit)
    - Exec(mvn dependency:tree)
    - Exec(gradle dependencies)
    - Exec(bundle audit)
    - Exec(git diff)
    - Exec(git status)
  ask:
    - Exec(npm install)
    - Exec(pip install)
    - Exec(go get)
    - Exec(cargo update)
    - Exec(mvn)
    - Exec(gradle)
    - Exec(bundle update)
  deny:
    - Exec(npm publish)
    - Exec(git push)
    - Exec(git commit)
triggers:
  - user
  - model
---

# Dependency Audit

## Objetivo

Identificar vulnerabilidades conhecidas, dependências desatualizadas e riscos
de supply chain nas dependências do projeto, classificá-las por risco real
(exploitabilidade, não só CVSS) e propor remediação concreta.

## Quando usar

- Diff que altere qualquer manifest/lockfile:
  `package.json`, `package-lock.json`, `yarn.lock`, `pnpm-lock.yaml`,
  `requirements.txt`, `Pipfile*`, `poetry.lock`, `go.mod`, `go.sum`,
  `Cargo.toml`, `Cargo.lock`, `pom.xml`, `build.gradle*`, `Gemfile*`,
  `composer.json`, `*.csproj`, `pubspec.yaml`.
- Novo serviço/framework adicionado ao projeto.
- Usuário mencionar: CVE, vulnerabilidade, audit, dependência, supply chain,
  OWASP, versão desatualizada.
- Antes de release/deploy.

## Limites

NÃO executar, sob nenhuma circunstância:

- `npm install`, `pip install`, `go get`, `cargo update`, `bundle update`,
  `mvn`/`gradle` que modifiquem dependências — apenas LER o estado atual.
  Qualquer atualização de dependência é proposta, nunca aplicada.
- Auditoria em modo que escreva no lockfile (`npm audit fix` altera
  package.json — requer aprovação explícita do usuário).
- Publicação ou deploy.
- Conclusões baseadas apenas em CVSS — sempre cruzar com exploitability.

## Princípio central: risco ≠ CVSS

Um CVE 9.8 numa dependência de dev não é o mesmo que CVE 7.5 em runtime.
Para cada achado, classificar:

1. **Alcançabilidade**: a função vulnerável é realmente chamada/importada?
   (grep pelo uso do pacote no código)
2. **Escopo**: dependência de produção vs devDependency vs build tool?
3. **Vetores conhecidos**: existe PoC público / exploit in-the-wild?
   (EPSS score, CISA KEV — checar se a ferramenta reporta)
4. **Transitividade**: a vuln vem de dep direta ou transitiva? Transitivas
   às vezes só se resolvem atualizando a direta.

## Ferramentas por ecossistema

Detectar manifests no repo e usar a ferramenta nativa. Detalhes e
fallbacks em `references/ecossistemas.md`.

| Ecossistema | Ferramenta primária | Fallback |
|---|---|---|
| Node.js | `npm audit --json` | `npx audit-ci` (CI-friendly) |
| Python | `pip-audit` | `safety check` |
| Go | `govulncheck ./...` | `go list -m all` + OSV |
| Rust | `cargo audit` | `cargo deny check` (licenças+advisories) |
| Java/Maven | `mvn org.owasp:dependency-check-maven:check` | `mvn dependency:tree` manual |
| Java/Gradle | `./gradlew dependencyCheckAnalyze` | idem |
| PHP | `composer audit` | — |
| Ruby | `bundle audit` | — |
| .NET | `dotnet list package --vulnerable` | — |
| Dart/Flutter | `dart pub outdated` + OSV | — |

Se a ferramenta nativa não estiver instalada: NÃO instalar sem permissão.
Alternativa: ler o lockfile e cruzar versões com conhecimento de CVEs
conhecidos, declarando a limitação.

## Fluxo obrigatório

1. **Detectar ecossistemas**: `glob` por manifests/lockfiles na raiz e
   subdiretórios (monorepos: auditar cada pacote).
2. **Identificar escopo do audit**:
   - Diff mudou deps? → auditar o pacote afetado + impacto em outros.
   - Pedido geral → auditar todos os manifests encontrados.
3. **Rodar ferramenta nativa** por ecossistema (read-only).
4. **Para cada CVE reportado**, aplicar `references/classificacao-cve.md`:
   - CVSS base + vetor (network? auth required?)
   - EPSS/KEV se disponível
   - Alcançabilidade real no código (grep por imports/usos)
   - Versão fix disponível? (fixed version)
5. **Checar deps problemáticas além de CVE**:
   - Pacotes abandonados (sem release >2 anos, sem manutenção).
   - Dependências duplicadas/antagonistas (ex.: duas versões de lib
     com conflito conhecido).
   - Licenças: GPL/AGPL em produto proprietário, SSPL, etc.
6. **Gerar relatório** no formato de Entrega esperada.

## Regras de segurança

- Reportar `pacote@versão`, CVE/GHSA ID, severidade, fixed version —
  nunca inventar IDs de CVE. Se incerto, marcar "verificar advisory".
- Diferenciar explicitamente: vuln confirmada por ferramenta vs.
  suspeita por análise manual.
- Não afirmar "seguro" — afirmar "nenhuma vuln conhecida encontrada
  pelas ferramentas X" com data da auditoria.
- Não modificar lockfiles. Propostas de upgrade vão no relatório.
- Não auditar `node_modules`/`vendor` inteiros — usar lockfile + audit tool.
- Resultado datado: vulnerabilidades novas surgem; declarar data/hora.

## Validação mínima

1. Todo ecossistema com manifest foi coberto ou declarado como não auditado.
2. Cada CVE tem: ID, pacote, versão afetada, versão instalada,
   severidade, fixed version, alcançabilidade avaliada.
3. Ferramentas indisponíveis declaradas explicitamente nas Limitações.
4. Ações de remediação são concretas (comando ou bump de versão exato),
   não genéricas ("atualize as deps").

## Entrega esperada

```markdown
## Dependency Audit — <escopo> (<data>)

Ecossistemas: node (npm audit), python (pip-audit), ...
Ferramentas: <lista> | Indisponíveis: <lista>

### Vulnerabilidades — runtime (produção)
| Sev | Pacote@versão | CVE/GHSA | Fix | Alcançável? | Ação |
|-----|---------------|----------|-----|-------------|------|

### Vulnerabilidades — dev/build (risco menor)
| Sev | Pacote@versão | CVE/GHSA | Fix | Nota |

### Dependências problemáticas (sem CVE)
- pacote@versão — motivo (abandonado, licença, duplicata)

### Ações recomendadas (priorizadas)
1. CRIT: bump X de a→b — motivo
2. ...

### Limitações
- ferramentas não instaladas, escopo não coberto, etc.
```

## Recursos adicionais

- [Ecossistemas e comandos](./references/ecossistemas.md)
- [Classificação de CVEs](./references/classificacao-cve.md)
- [Remediação por tipo](./references/remediacao.md)
