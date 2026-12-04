# atendimento de chamados

Para montar a peça de forma estável em uma máquina com apenas 3 GB de RAM livres, o caminho mais seguro e simples de manter é usar o Ollama rodando como serviço local acoplado ao seu script Python existente via API HTTP local.
Esse modelo evita que o seu script carregue e descarregue o modelo da memória a cada ticket, mantendo o consumo previsível (cerca de 1,4 GB a 1,7 GB de RAM total).

1. Arquitetura da Solução

O fluxo funciona em 4 etapas simples dentro da própria máquina:
1. Entrada: Seu script Python recebe o novo ticket e encontra os Top 2 ou 3 tickets similares + trecho da Base de Conhecimento.
2. Montagem do Prompt: O Python limpa textos desnecessários (assinaturas de e-mail, saudações longas) e monta um bloco de texto enxuto (máximo ~1.500 palavras).
3. Inferência Local: O Python envia esse texto via requisição HTTP (localhost:11434) para o Ollama rodando o Qwen 2.5 1.5B Instruct (ou Gemma 3 1B).
4. Saída e Validação: O modelo devolve a resposta redigida. Se o contexto for insuficiente, o modelo retorna uma tag padrão (ex: [ESCALAR_HUMANO]) para o seu script não responder errado ao usuário.

2. Plano de Implantação (Passo a Passo)


Fase 1: Preparação do Ambiente e Trava de Memória

Instale o Ollama na máquina e baixe o modelo quantizado em 4-bit:
bash
ollama pull qwen2.5:1.5b
Use o código com cuidado.
(Alternativa ainda mais leve: ollama pull gemma3:1b)
Configuração obrigatória de segurança:
• Limite de paralelismo (OLLAMA_NUM_PARALLEL=1): Garante que o servidor processe 1 ticket por vez em fila. Se chegarem 5 tickets juntos, ele não multiplica o uso de memória e não derruba a máquina.
• Limite de modelos carregados (OLLAMA_MAX_LOADED_MODELS=1): Impede que outro modelo ocupe RAM por engano.

Fase 2: Criação de um Modelo Customizado (Modelfile)

Em vez de passar configurações toda vez no código, crie um perfil fixo no Ollama travando a janela de contexto para não estourar a RAM. Crie um arquivo chamado Modelfile:
dockerfile
FROM qwen2.5:1.5b

# Trava o contexto em 2048 tokens (~1500 palavras) para economizar RAM
PARAMETER num_ctx 2048

# Temperatura baixa para evitar invenções fora da base
PARAMETER temperature 0.1

# Limita o tamanho máximo da resposta gerada
PARAMETER num_predict 400

SYSTEM """
Você é um assistente de suporte técnico.
Sua tarefa é responder à dúvida do usuário usando EXCLUSIVAMENTE as informações fornecidas em [BASE DE CONHECIMENTO] e [TICKETS SIMILARES].
Regras:
1. Seja direto, educado e objetivo.
2. Nunca invente comandos, menus ou procedimentos que não estejam no texto fornecido.
3. Se as informações fornecidas não forem suficientes para responder com certeza, responda apenas: [ENCAMINHAR_ANALISTA]
"""
Use o código com cuidado.
Depois, gere o seu modelo dedicado com o comando:
bash
ollama create suporte-leve -f Modelfile
Use o código com cuidado.

Fase 3: Integração no seu Script Python

No seu código Python atual, basta adicionar uma função que faz a chamada local (usando apenas a biblioteca nativa urllib ou requests, sem instalar bibliotecas pesadas de IA):
python
import requests

def gerar_resposta_ticket(duvida_usuario: str, base_conhecimento: str, tickets_similares: list[str]) -> str:
    # Limita a quantidade de texto para garantir que caiba nos 2048 tokens
    contexto_tickets = "\n---\n".join(tickets_similares[:2])[:2500]
    contexto_kb = base_conhecimento[:2500]

    prompt_final = f"""
[BASE DE CONHECIMENTO]
{contexto_kb}

[TICKETS SIMILARES]
{contexto_tickets}

[DÚVIDA DO USUÁRIO]
{duvida_usuario}
"""

    payload = {
        "model": "suporte-leve",
        "prompt": prompt_final,
        "stream": False
    }

    try:
        response = requests.post("http://localhost:11434/api/generate", json=payload, timeout=60)
        response.raise_for_status()
        resposta = response.json().get("response", "").strip()

        if "[ENCAMINHAR_ANALISTA]" in resposta:
            return None # Seu fluxo encaminha para fila humana

        return resposta
    except Exception as e:
        print(f"Erro na geração local: {e}")
        return None
Use o código com cuidado.

3. Cronograma Sugerido de Execução


Etapa	Foco	Entregável / Validação
1. Infraestrutura	Instalar Ollama, configurar variáveis de fila única e subir o suporte-leve.	Confirmar via monitor de recursos que a RAM usada fica abaixo de 1,8 GB.
2. Curadoria de Entrada	Ajustar seu script Python para limpar "lixo" dos tickets antigos (assinaturas, históricos de e-mail) antes de enviar.	Reduzir ruído no prompt e melhorar a precisão do modelo pequeno.
3. Teste em Sombra (Shadow Mode)	Rodar o sistema em produção sem enviar ao usuário, salvando as respostas geradas em log/banco.	Avaliar manualmente 30 a 50 respostas reais para calibrar o System Prompt.
4. Go-Live Gradual	Liberar resposta automática apenas para categorias de alta confiança (ex: score de similaridade > 85%).	Tickets de baixa confiança ou com tag [ENCAMINHAR_ANALISTA] vão direto para humanos.


Pontos de Atenção em Máquina de 3 GB

• Tempo de resposta (Latência): Rodando apenas em CPU, um modelo de 1.5B leva entre 3 a 10 segundos para gerar uma resposta completa. Como é processamento de fila de tickets (assíncrono), isso funciona muito bem.
• Higiene do texto de entrada: Modelos pequenos se confundem com textos sujos. Antes de mandar os tickets similares para o LLM, remova cabeçalhos de e-mail, avisos legais e saudações repetidas.
Se você quiser detalhar a próxima etapa, me diga:
• Qual o sistema operacional da máquina (Linux ou Windows)
• Como os tickets chegam hoje (ex: webhook, banco de dados, leitura periódica de API)
Posso te ajudar a configurar o serviço em segundo plano e o tratamento de fila ideal para o seu ambiente.
