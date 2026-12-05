# Changelog e breaking changes

## Onde encontrar

- npm: `npm view pkg repository.url` → GitHub releases/CHANGELOG.md
- PyPI: link "Project links" → repo
- Go: pkg.go.dev → links
- crates.io: "Repository" link
- Maven Central: link para SCM no POM

## O que procurar na versão target

### Breaking changes (sinais)
- Seção "Breaking Changes", "Migration Guide", "UPGRADING"
- Remoção de APIs: grep no changelog por "removed", "dropped",
  "deprecated → removed"
- Mudança de API: "renamed", "signature changed"
- Engine requirements: Node/Python/Go version mínima

### Verificação no código do projeto

Para cada API marcada como breaking:
1. `grep -r "nomeDaApi" src/` — verificar uso real.
2. Se usada: propor adaptação no relatório ANTES de aplicar.
3. Se não usada: seguro prosseguir.

## Fontes rápidas

- npm: `npm diff pkg@old..pkg@new` — mostra diff do package.json
  (não do código, mas revela bumps de deps internas).
- GitHub compare: `github.com/org/repo/compare/v1.0.0...v1.2.0`
- Endoflife.date para versões de runtime EOL.

## Quando changelog é ambíguo

- Marcar como "breaking changes não verificados" no relatório.
- Propor branch de teste + suite completa antes de merge.
- Nunca afirmar "sem breaking changes" sem evidência.