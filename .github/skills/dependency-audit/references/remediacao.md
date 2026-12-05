# Remediação por tipo de vulnerabilidade

## Upgrade direto (caso ideal)
- Patch/minor bump: `npm install pkg@^x.y.z` — verificar changelog.
- Se lockfile existe: atualizar lockfile, não só manifest.
- `npm audit fix` / `pip install -U` — SOMENTE com aprovação do usuário
  (modifica deps). Apresentar como comando sugerido, não executar.

## Upgrade com breaking change
- Listar o que quebra (changelog/migration guide do pacote).
- Propor branch dedicada + testes.
- Alternativa: pin temporário + compensating control.

## Transitivas sem fix direto
- `npm ls <pkg>` → quem depende dela.
- Opções: bump da dependente direta, `overrides`/`resolutions`
  (npm/yarn), `[patch]` (poetry), `replace` (go.mod),
  `dependencyManagement` (Maven/Gradle).
- Documentar o override como dívida técnica — remover quando possível.

## Sem fix disponível
- Avaliar: remover dep, isolar uso, WAF/regras compensatórias,
  aceitar risco documentado.
- Adicionar ao relatório como "risco aceito requer decisão".

## Dependência abandonada (sem CVE)
- Verificar: último commit/release, issues sem resposta,
  fork mantido pela comunidade.
- Propor substituto maduro ou plano de migração.

## Licença problemática
- GPL/AGPL em produto fechado → risco legal.
- SSPL (MongoDB antigo), BUSL → avaliar com jurídico.
- Propor alternativa MIT/Apache ou aceitar com registro.

## Apresentação de comandos
Sempre mostrar o comando EXATO sugerido:
  npm install lodash@4.17.21 --save-exact
Nunca: "atualize as dependências".