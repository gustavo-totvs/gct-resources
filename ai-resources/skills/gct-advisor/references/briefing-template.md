# Template de Briefing para Consulta (`gct-advisor`)

Use este roteiro para alimentar o subagente consultor (ou a passagem formal de
segunda opinião) com contexto suficiente para que ele possa **discordar com
base em fatos**.

---

```markdown
## 1. Pedido original e restrições
- **Issue / Objetivo:** [pedido exato do usuário + restrições de escopo/steerings]
- **Checkpoint:** [Pré-decisão | Travado em erro | Pré-conclusão]

## 2. Fatos verificados até aqui
- **Investigado e confirmado:** [fatos com ponteiro `arquivo:função:linha` ou tool MCP consultada]
- **Tentado / Descartado:** [hipóteses já eliminadas e a evidência exata que as refutou]

## 3. Evidências brutas (sem paráfrase e sem segredos)
- **Arquivos tocados (`git status` / `git diff --stat`):** [...]
- **Trechos críticos de código / erro / log:**
  ```advpl
  [trecho literal relevante; marque cortes longos com [...]]
  ```

## 4. Decisão em aberto
- **Opções identificadas:**
  - Opção 1: [...]
  - Opção 2: [...]
- **Inclinação atual e motivo:** [...]
- **Pergunta específica ao Advisor:** "Qual premissa deste plano está mais frágil no Protheus e qual evidência no código a derrubaria?"

## 5. Formato exigido na resposta do Advisor
1. Veredito: `PROSSEGUIR`, `PROSSEGUIR COM AJUSTES` ou `PARAR`.
2. Falhas de premissa ou riscos ocultos Protheus (com `arquivo:função:linha`).
3. Ajustes concretos recomendados.
```
