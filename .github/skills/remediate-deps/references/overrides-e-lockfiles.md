# Overrides e lockfiles

## npm — overrides (package.json)

```jsonc
{
  "overrides": {
    "lodash": "4.17.21",              // todas as instâncias
    "foo": { "bar": "1.2.3" }          // só quando bar é dep de foo
  }
}
```

- Disponível desde npm 8.3.
- `npm install` regenera lockfile com a versão forçada.
- Verificar compatibilidade: override força versão que pode quebrar
  o pacote que a requer (range incompatível → npm pode reclamar
  com ERESOLVE; `--legacy-peer-deps` NÃO é solução — é dívida).

## yarn — resolutions

```jsonc
{ "resolutions": { "lodash": "4.17.21", "foo/bar": "1.2.3" } }
```

## pnpm — overrides / pnpm.patchedDependencies

```jsonc
{ "pnpm": { "overrides": { "lodash": "4.17.21" } } }
```

Patch files para fixes customizados: `pnpm patch <pkg>`.

## Python — constraints

```bash
# constraints.txt — forçar versão sem mudar requirements
pip install -c constraints.txt -r requirements.txt
```

Poetry:
```toml
[tool.poetry.dependencies]
pkg = { version = ">=2.0.0,<3.0.0", optional = true }
```

## Go — replace

```go
replace github.com/vuln/pkg => github.com/vuln/pkg v1.2.3
// ou fork verificado:
replace github.com/vuln/pkg => github.com/maintainer/pkg v0.9.0
```

⚠️ `replace` com fork exige auditar o fork — supply chain risk.
Preferir versão upstream quando existir.

## Cargo — [patch]

```toml
[patch.crates-io]
vulnerable-crate = { git = "...", rev = "..." }
```

## Regras para overrides

- SEMPRE documentar: qual CVE, por que override e não bump,
  quando remover (link para issue de tracking).
- Override que força versão fora do range requerido → testar
  explicitamente a funcionalidade que usa o pacote.
- Revisar overrides a cada release — remover os obsoletos.