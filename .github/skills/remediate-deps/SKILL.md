---
name: remediate-deps
description: 'Aplicar remediação de vulnerabilidades de dependências: bumps de versão, overrides de transitivas, pins temporários e mitigação documentada. Use após dependency-audit, quando o usuário pedir para corrigir CVEs ou atualizar dependências vulneráveis.'
argument-hint: '[CVE/pacote | "tudo do audit" | path do manifest — default: último relatório de audit]'
user-invocable: true
disable-model-invocation: false
allowed-tools:
  - read
  - grep
  - glob
  - exec
  - edit
  - webfetch
permissions:
  allow:
    - Exec(git diff)
    - Exec(git status)
    - Exec(git log)
    - Exec(npm ls)
    - Exec(npm outdated)
    - Exec(npm view)
    - Exec(pip index)
    - Exec(pip show)
    - Exec(cargo tree)
    - Exec(go list)
    - Exec(bundle outdated)
    - Exec(composer show)
  ask:
    - Exec(npm install)
    - Exec(npm audit fix)
    - Exec(pip install)
    - Exec(pip install -U)
    - Exec(go get)
    - Exec(go mod tidy)
    - Exec(cargo update)
    - Exec(cargo add)
    - Exec(bundle update)
    - Exec(composer update)
    - Exec(mvn versions:use-latest-versions)
    - Exec(gradle dependencies)
    - Write(package.json)
    - Write(package-lock.json)
    - Write(yarn.lock)
    - Write(pnpm-lock.yaml)
    - Write(requirements*.txt)
    - Write(poetry.lock)
    - Write(go.mod)
    - Write(go.sum)
    - Write(Cargo.toml)
    - Write(Cargo.lock)
    - Write(Gemfile*)
    - Write(composer.json)
    - Write(composer.lock)
    - Write(pom.xml)
    - Write(build.gradle*)
    - Write(*.csproj)
  deny:
    - Exec(npm publish)
    - Exec(git push)
    - Exec(git commit)
    - Exec(rm *)
    - Write(.github/workflows/**)
    - Write(.npmrc)
triggers:
  - user
---

# Remediate Deps

## Objetivo

Corrigir vulnerabilidades de dependências encontradas pelo `dependency-audit`:
aplicar bumps de versão adequados, overrides de transitivas, pins temporários
e documentar riscos aceitos — sempre com validação e confirmação humana.

## Quando usar

- Após relatório do `dependency-audit` com achados P0/P1.
- Usuário pedir: "corrige o CVE do X", "atualiza as deps vulneráveis",
  "resolve o audit".
- Antes de release quando o audit apontou findings.

## Limites

Esta skill MODIFICA dependências — diferente do audit, que é read-only.

NÃO executar sem aprovação explícita do usuário (o `ask` nas permissions
força isso, mas reforçar no fluxo):

- Qualquer comando que altere manifest ou lockfile.
- `npm audit fix` sem `--dry-run` prévio.
- Upgrades de major version sem análise de breaking changes.
- `go get -u` / `cargo update` em massa sem escopo definido.
- Remoção de dependência que esteja em uso no código (verificar com grep
  antes — remover dep importada quebra o build).

NUNCA:

- Commit ou push — entregar working tree modificado para revisão.
- Publicar pacotes.
- Modificar `.npmrc`, registries ou configurações de auth.
- Ignorar um CVE via `.nsprc`, `audit-ci.json` ou equivalente SEM
  justificativa documentada no relatório.

## Princípio: menor mudança que resolve

Para cada vulnerabilidade, escolher a estratégia menos invasiva:

1. **Patch/minor bump** da própria dep → sempre preferir.
2. **Bump da dependente direta** (transitiva) → se não quebrar.
3. **Override/resolution** → última opção, documentar como dívida técnica.
4. **Pin temporário + mitigação** → quando não há fix compatível.
5. **Aceitar risco documentado** → quando nenhuma opção é viável.

NUNCA pular direto para override sem tentar bump primeiro.

## Fluxo obrigatório

1. **Obter o escopo**:
   - Se usuário passou CVE/pacote → focar nele.
   - Se "tudo do audit" → usar o último relatório de dependency-audit
     (pedir ao usuário se não estiver na conversa).
   - Se path do manifest → auditar dependências daquele pacote.
2. **Snapshot do estado atual**:
   - `git status` + `git diff` — registrar o que já está modificado
     (não misturar mudanças do usuário com as da skill).
   - Versões atuais: `npm outdated`, `pip list --outdated`, etc.
3. **Para cada vulnerabilidade**, na ordem de prioridade do audit:
   a. Identificar versão fix mínima (`npm view pkg@version`,
      changelog do pacote, advisory GHSA).
   b. Avaliar breaking changes entre versão atual e fix
      (`references/changelog-check.md`).
   c. Verificar se a dep é usada no código: `grep` por imports.
   d. Escolher estratégia conforme "Princípio: menor mudança".
   e. Apresentar plano ANTES de executar:
      "Vou rodar `npm install lodash@4.17.21` — bump patch, sem breaking
      changes segundo changelog. Proceder?"
4. **Executar upgrades um por vez** (não em massa):
   - Rodar comando de upgrade.
   - Verificar lockfile atualizado (`git diff` no lockfile).
   - Rodar validação do projeto (testes/lint/build — detectar comandos
     no package.json/Makefile/CI config).
5. **Re-auditar**: rodar a ferramenta de audit novamente para confirmar
   que o CVE foi resolvido e nenhum novo surgiu.
6. **Relatório final** no formato de Entrega esperada.

## Estratégias de correção

Detalhes em `references/estrategia-upgrade.md` e
`references/overrides-e-lockfiles.md`.

### Bump direto
```shell
npm install lodash@4.17.21          # patch exato
npm install lodash@^4.17.21         # range
pip install 'requests>=2.31.0,<3'   # range
go get github.com/pkg@v1.2.3
cargo add serde@1.0.200
```

### Transitivas (npm)
```jsonc
// package.json
"overrides": { "lodash": "4.17.21" }   // força versão p/ toda árvore
```
OU `resolutions` (yarn) — equivalente.

### Transitivas (Python)
```toml
# poetry.toml ou pyproject.toml
[tool.poetry.dependencies]
pkg-vulneravel = ">=2.0.0,<3.0.0"   # constraint que força versão segura
```

### Transitivas (Go)
```go
// go.mod — replace para fork ou versão específica
replace github.com/vuln/pkg => github.com/vuln/pkg v1.2.3
```

### Sem fix disponível
Documentar no relatório:
- Mitigação compensatória (config, WAF, validação extra no código).
- Risco aceito com justificativa.
- Issue/upstream link para tracking.

## Regras de segurança

- **Nunca** usar `--force`, `--legacy-peer-deps` ou flags que contornam
  resolução de deps sem documentar o motivo.
- **Nunca** trocar de registry ou adicionar registry não-oficial.
- Verificar integridade: se lockfile tem `resolved` URLs, confirmar que
  apontam para registry oficial.
- Após cada upgrade, `git diff` no manifest — confirmar que só as deps
  pretendidas mudaram (npm install pode atualizar transitivas).
- Não remover deps sem grep confirmando zero imports no código
  (incluindo imports dinâmicos e requires).
- Não atualizar Node/python version no `.nvmrc`/`runtime` junto —
  fora de escopo.

## Validação mínima

1. Todo CVE alvo foi re-auditado e confirmado resolvido (ou documentado
   como não resolvido com motivo).
2. Testes do projeto passaram (ou falhas pré-existentes documentadas).
3. `git diff` mostra apenas mudanças de deps pretendidas.
4. Nenhum `.npmrc`, registry ou config de auth foi tocado.
5. Breaking changes avaliados e documentados para majors.

## Entrega esperada

```markdown
## Remediate Deps — <escopo> (<data>）

### Sumário
- Vulnerabilidades endereçadas: X de Y
- Upgrades aplicados: N | Overrides: M | Riscos aceitos: K

### Alterações aplicadas
| Pacote | De → Para | Tipo | CVE resolvido | Breaking? |
|--------|-----------|------|---------------|-----------|

### Overrides / pins temporários
- pacote@versão — motivo, dívida técnica, como remover

### Riscos aceitos (não corrigidos)
- pacote@versão — CVE, justificativa, mitigação

### Validação executada
- Comandos rodados e resultados (testes, lint, build, re-audit)

### Pendências para o usuário
- Revisar diff, rodar suite completa, aprovar commit

### Limitações
- ...
```

## Recursos adicionais

- [Estratégia de upgrade](./references/estrategia-upgrade.md)
- [Overrides e lockfiles](./references/overrides-e-lockfiles.md)
- [Changelog e breaking changes](./references/changelog-check.md)
- [Auditoria de deps (skill complementar)](../dependency-audit/SKILL.md)