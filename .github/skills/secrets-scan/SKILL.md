---
name: secrets-scan
description: 'Detectar, classificar e reportar credenciais, tokens e secrets hardcoded em código, diffs e histórico git. Use antes de commits, ao revisar código novo ou quando o usuário mencionar senha, token, chave, credencial ou .env.'
argument-hint: '[arquivo | diretório | "diff" | "historico" — default: git diff unstaged+staged]'
user-invocable: true
disable-model-invocation: false
allowed-tools:
  - read
  - grep
  - glob
  - exec
permissions:
  allow:
    - Exec(git diff)
    - Exec(git status)
    - Exec(git log)
    - Exec(git show)
    - Exec(gitleaks detect)
    - Exec(gitleaks version)
  ask:
    - Exec(gitleaks detect --log-opts)
    - Exec(git log -p)
  deny:
    - Exec(git push)
    - Exec(rm *)
    - Exec(git commit)
triggers:
  - user
  - model
---

# Secrets Scan

## Objetivo

Encontrar credenciais, tokens, chaves privadas e secrets expostos em código antes
de commit ou merge, classificá-los por severidade e entregar um relatório
acionável — sem nunca expor os valores encontrados.

## Quando usar

- Antes de qualquer commit ou PR.
- Ao criar/editar arquivos `.env*`, configs, workflows CI, scripts de deploy.
- Ao revisar diffs que adicionem strings longas de alta entropia.
- Quando o usuário mencionar: senha, token, chave, credencial, API key, `.env`,
  secret, vazamento, exposição.
- Após merge de branch de feature para main.

## Limites

NÃO executar, sob nenhuma circunstância:

- Rotação, revogação ou invalidação de secrets reais.
- Reescrita de histórico git (`filter-branch`, `filter-repo`, force-push).
- Qualquer chamada de rede para validar se uma credencial é válida.
- Exibição do valor completo de um secret no output, logs ou relatório.
- Commit ou push — a skill é somente leitura.

Se um vazamento real for confirmado, PARAR e acionar o fluxo de
`references/resposta-a-vazamento.md` em vez de tentar corrigir sozinho.

## Fontes de dados (ordem de varredura)

1. **Diff atual** — `git diff HEAD` (unstaged + staged). É o caso mais comum.
2. **Arquivos indicados** — se o usuário passar path, varrer diretamente.
3. **Histórico git** — somente quando explicitamente pedido ("historico") ou
   quando o diff indicar que um secret já foi commitado antes.
4. **Varredura ampla** — `gitleaks detect` no diretório, se disponível.

## Ferramentas

- Preferir `gitleaks` se instalado (`gitleaks version` para checar). Ele cobre
  140+ provedores com baixa taxa de falso positivo.
- Fallback: `grep` com os padrões de `references/padroes-deteccao.md`.
- NUNCA instalar ferramentas novas sem autorização. Se nenhuma estiver
  disponível, usar apenas grep/read e declarar a limitação no relatório.

## Fluxo obrigatório

1. **Determinar escopo**: diff atual, paths específicos ou histórico.
2. **Coletar candidatos**:
   - Se `gitleaks` disponível: `gitleaks detect --source <path> --no-git
     --report-format json --report-path /tmp/gitleaks-report.json` (diff)
     ou sem `--no-git` para histórico.
   - Sempre complementar com grep nos padrões críticos (gitleaks não cobre
     tudo, ex.: senhas em connection strings genéricas).
3. **Triagem de cada achado** (ver `references/triagem-falsos-positivos.md`):
   - Real: credencial plausível em contexto de produção.
   - Falso positivo: placeholder (`EXAMPLE`, `changeme`, `xxx`, `<...>`),
     valor de teste, documentação.
   - Ambíguo: reportar como "revisar manualmente".
4. **Verificar exposição histórica**: se secret está em arquivo já commitado,
   assumir que está comprometido — checar se aparece em diffs antigos
   (`git log -p -S "<prefixo-do-secret>"` — usar apenas os primeiros 8
   caracteres, NUNCA o valor completo).
5. **Gerar relatório** no formato de Entrega esperada.

## Padrões de detecção (resumo — catálogo completo nas references)

Critérios para grep manual quando gitleaks indisponível:

- **Alta confiança** (sempre reportar):
  - Chaves privadas: `-----BEGIN (RSA |EC |OPENSSH |PGP )?PRIVATE KEY-----`
  - AWS: `AKIA[0-9A-Z]{16}`, `ASIA[0-9A-Z]{16}`
  - GitHub: `ghp_[A-Za-z0-9]{36}`, `github_pat_[A-Za-z0-9_]{82}`, `gho_`, `ghu_`, `ghs_`, `ghr_`
  - Slack: `xox[baprs]-[A-Za-z0-9-]+`
  - Google API: `AIza[0-9A-Za-z_-]{35}`
  - Stripe: `[sr]k_(live|test)_[0-9A-Za-z]{16,}`
  - JWT completo: `eyJ[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,}`
- **Média confiança** (reportar com contexto):
  - Connection strings com senha: `(postgres|mysql|mongodb|redis|amqp)://[^:]+:[^@]+@`
  - Atribuições: `(password|passwd|pwd|secret|api_key|apikey|token)\s*[:=]\s*["'][^"']{8,}["']`
  - Arquivos `.env` com valores não-placeholder.
- **Baixa confiança** (só com contexto suspeito):
  - Hex/base64 longos (>32 chars) em variáveis com nome sensível.

Ignorar sempre: `*.md` de documentação com exemplos marcados, arquivos em
`test/fixtures/` com valores `fake|test|dummy|example`, `.example`/`.sample`.

## Regras de segurança

- Reportar `arquivo:linha`, tipo do secret e provedor — NUNCA o valor.
  Truncar para no máximo os 4 primeiros caracteres + `…` se necessário
  para identificação (ex.: `AKIA…`).
- Ao rodar `git log -S`, usar apenas prefixo do secret, nunca o valor completo
  (o comando vai para o histórico do shell).
- Não executar o secret encontrado (não colar em curl, não testar login).
- Não commitar arquivo de relatório com achados — usar `/tmp/` ou excluir
  do stage. O relatório final vai apenas no chat.
- Se o achado for `.env` real commitado: recomendar remoção do histórico +
  rotação imediata, e parar — decisão é humana.

## Validação mínima

1. Confirmar que o escopo foi efetivamente varrido (diff não vazio? paths
   existem?).
2. Todo achado deve ter: caminho, linha, tipo, severidade, justificativa.
3. Declarar ferramentas usadas e limitações (ex.: "grep manual, sem gitleaks").
4. Distinguir explicitamente: achados confirmados vs. precisam revisão humana.

## Entrega esperada

```markdown
## Secrets Scan — <escopo> (<data>)

Ferramentas: gitleaks X.Y | grep manual
Escopo: diff HEAD | paths | histórico

### Achados confirmados
| Sev | Arquivo:Linha | Tipo | Ação |
|-----|---------------|------|------|
| CRIT | src/config/db.ts:42 | Postgres connection string c/ senha | Remover + rotacionar |

### Requer revisão humana
- path:linha — motivo da ambiguidade

### Falsos positivos descartados
- path:linha — motivo (placeholder/teste/doc)

### Ações recomendadas
1. ...
2. ...

### Limitações
- ...
```

## Recursos adicionais

- [Padrões de detecção](./references/padroes-deteccao.md)
- [Triagem de falsos positivos](./references/triagem-falsos-positivos.md)
- [Resposta a vazamento confirmado](./references/resposta-a-vazamento.md)
- [Config gitleaks opcional](./assets/gitleaks.toml)


