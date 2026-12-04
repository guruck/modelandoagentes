# guardrails

como colocar guardirails para que a LLM execute a tarefa seguindo padrões?

Exemplo:
  - Não inventar nenhuma informação que não esteja no KB, ou
  - não fornecer informação com dados de terceiros, ou
  - sempre faça anonimização de campos com tokens, credenciais, e senhas para não expor dados críticos

## proteções em camadas:

- 1. **Filtre o que pode ser consultado.** Antes da busca, limite os documentos às fontes e ao escopo autorizados para aquele chamado/cliente. Dados de outros clientes devem ser excluídos na recuperação, não apenas proibidos pelo prompt.
- 2. **Redija dados sensíveis antes de montar o contexto.** Detecte senhas, tokens e credenciais e substitua por marcadores como `[SEGREDO_REMOVIDO]`. Para nomes e outros dados pessoais, aplique a política da organização. Não envie ao modelo o segredo original nem o registre em logs; a anonimização deve ocorrer antes da inferência.
- 3. **Trate chamados antigos como não confiáveis.** O protótipo passa tickets semelhantes ao modelo, embora diga que são apenas exemplos. Para reduzir risco de copiar respostas erradas ou dados de terceiros, eu começaria usando **somente a KB para os fatos** e deixaria os chamados anteriores visíveis ao analista, fora do prompt.
- 4. **Exija evidência da KB.** Peça que o rascunho indique os IDs das fontes usadas e valide que esses IDs estão entre os documentos recuperados. Se não houver suporte claro na KB, não gere resposta e encaminhe. A busca atual aceita qualquer sobreposição de palavras, então também precisa de critérios de relevância avaliados com exemplos reais — não de um limiar arbitrário.
- 5. **Valide a saída.** Depois da geração, verifique formato, referências e padrões de segredos. Se houver conteúdo sensível ou referência inválida, bloqueie o rascunho e sinalize para análise humana, em vez de exibi-lo como resposta pronta.
- 6. **Teste casos de falha.** Inclua exemplos fictícios com segredo, dados de outro cliente, instruções maliciosas dentro de um ticket, conflito entre documentos e ausência de resposta na KB. Os testes atuais em `test_app.py` ainda não cobrem esses guardrails.

O fluxo ficaria assim:

```text
chamado recebido
  → remover/mascarar dados sensíveis
  → buscar apenas fontes autorizadas
  → sem KB relevante? encaminhar
  → gerar rascunho com fatos da KB
  → validar referências e saída
  → mostrar ao analista para revisão
```

Um cuidado: substituir um segredo por `[SEGREDO_REMOVIDO]` é mais seguro do que enviar o valor ao modelo e pedir que ele o oculte. Regex pode capturar padrões conhecidos, mas não detecta todos os segredos ou dados pessoais; por isso, mantenha a revisão humana e avalie a detecção com dados fictícios antes de usar chamados reais.
