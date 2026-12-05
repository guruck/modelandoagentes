# Resposta a vazamento confirmado

Quando um achado for classificado como REAL:

1. **Não rotacionar automaticamente.** A rotação pode quebrar produção.
2. **Estimar escopo**:
   - Está só no working tree? → remover antes do commit, sem exposição.
   - Já commitado localmente? → `git log -p -S "<prefixo8>"` para ver há quanto
     tempo e em quantos commits.
   - Pushado? → assumir comprometido. Histórico + possíveis forks/clones.
3. **Recomendar ao usuário (decisão humana)**:
   a. Rotacionar/revogar a credencial NO PROVEDOR (console/claw).
   b. Remover do código e trocar por referência a secret manager/env var.
   c. Se pushado: avaliar `git filter-repo` + force-push coordenado,
      ou aceitar que o valor antigo está morto (já rotacionado).
4. **Nunca** incluir o valor do secret em tickets, PRs ou relatórios —
      descrever tipo e localização apenas.
5. Registrar no relatório: "VAZAMENTO CONFIRMADO — requer ação humana
   imediata: rotação + possível limpeza de histórico".