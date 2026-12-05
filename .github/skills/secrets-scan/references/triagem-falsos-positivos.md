# Triagem de falsos positivos

Para cada candidato, aplicar nesta ordem:

1. **É placeholder?** Regex de exclusão:
   `(?i)(example|sample|dummy|fake|test|changeme|your[_-]|xxx|\*{3,}|<[a-z_-]+>|todo|placeholder|redacted|\.\.\.)`
   → descartar, mas listar na seção "falsos positivos" do relatório.

2. **Está em contexto de documentação/teste?**
   Path contém: `docs/`, `*.md`, `test/`, `tests/`, `fixtures/`, `examples/`,
   `*.example`, `*.sample`, `*.template`, `vendor/`, `node_modules/`.
   → severidade reduzida; reportar só se for chave real em doc (acontece).

3. **É valor público por design?**
   Publishable keys (Stripe `pk_`, Firebase web apiKey, Sentry DSN público)
   NÃO são secrets — mas devem ser restritas por domínio/referrer.
   → classificar como "INFO — verificar restrição", não CRIT.

4. **Entropia**: para genéricos, calcular entropia de Shannon.
   <3.5 → provável palavra/frase, FP. >4.5 → provável secret real.

5. **Ambíguo** → seção "requer revisão humana", nunca descartar silenciosamente.