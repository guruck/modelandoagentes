# Protótipo de apoio ao analista

Aplicação local para experimentar o fluxo de recuperação de contexto e revisão
humana. Usa dados fictícios e executa o modelo GGUF localmente por meio de
`llama-cpp-python`.

## Executar

Na raiz do repositório:

```bash
.venv/bin/python atendimento/prototipo/app.py
```

Abra <http://127.0.0.1:8000>. Para encerrar, use `Ctrl+C` no terminal.

As dependências Python são `llama-cpp-python` e `huggingface-hub`. Para instalá-las
em um ambiente virtual:

```bash
.venv/bin/python -m pip install -r atendimento/prototipo/requirements.txt
```

O modo padrão é uma demonstração: recupera exemplos por sobreposição lexical e
usa um rascunho fixo dos dados fictícios. Ele não carrega o modelo e não
representa o classificador de tickets existente.

Na primeira solicitação com contexto válido usando **Qwen local via llama.cpp**,
o protótipo baixa automaticamente o arquivo GGUF
`qwen2.5-1.5b-instruct-q4_k_m.gguf` do repositório
`Qwen/Qwen2.5-1.5B-Instruct-GGUF` para `atendimento/modelos/`, então carrega-o
na memória. O arquivo tem aproximadamente 1,12 GB. Não é necessário instalar ou
iniciar o Ollama.

O contexto está limitado a 2048 tokens, com até 350 tokens reservados para a
resposta e 128 tokens de margem para a estrutura do prompt. A pergunta tem
limite de 256 tokens; o espaço restante prioriza a base de conhecimento e,
depois, os tickets semelhantes.

## Limites e segurança

- Use somente os exemplos fictícios fornecidos ou conteúdo devidamente
  anonimizado. Não use credenciais reais nem dados pessoais.
- O servidor escuta apenas em `127.0.0.1`; não o exponha à rede.
- O botão de revisão apenas atualiza a tela. Não envia, fecha nem grava chamados.
- Não há persistência de tickets, rascunhos ou decisões de revisão.
- A busca lexical é somente uma demonstração; não é uma medida de confiança.
- Chamados semelhantes são referências históricas. A base de conhecimento é
  a única fonte de fatos usada para gerar a resposta.
- O rascunho do modelo exige revisão humana e não deve ser tratado como
  procedimento operacional aprovado.
- O modelo é baixado do Hugging Face na primeira geração e permanece em
  `atendimento/modelos/`, diretório ignorado pelo `.gitignore` da raiz.

## Verificações

```bash
.venv/bin/python -m unittest discover -s atendimento/prototipo -v
```

## Próxima integração

Substituir a busca demonstrativa pelo classificador e pela base aprovados,
integrar a exibição ao fluxo interno dos analistas e definir retenção,
autorização e métricas antes de qualquer piloto com chamados reais.
