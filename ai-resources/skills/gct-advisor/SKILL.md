---
name: gct-advisor
description: >-
  Aciona uma consultoria técnica independente e somente leitura (segunda opinião
  estruturada) em checkpoints críticos de desenvolvimento e manutenção no TOTVS
  Protheus: (1) antes de fechar uma decisão difícil de causa raiz (`rca.md`) ou
  arquitetura com amplo raio de impacto, (2) quando travado após tentativas sem
  sucesso em MVC, transações, workareas, SQL ou `MsExecAuto`, e (3) antes de
  declarar concluída uma entrega multiarquivo. Monta um briefing imparcial com
  evidências brutas e devolve um veredito (`PROSSEGUIR`, `PROSSEGUIR COM
  AJUSTES` ou `PARAR`) sem editar arquivos. Use quando o usuário disser: pedir
  segunda opinião, consultar advisor, estou travado nesse bug Protheus, validar
  essa decisão antes de seguir, revisar meu plano antes de codar, advisor,
  gct-advisor.
license: MIT
metadata:
  domain: Protheus
  maintainer: Engenharia Protheus - Gestão de Contratos / Gestão de Receitas
  author: gustavo.sordi@totvs.com.br
  version: '1.0.0'
  category: Decision Support / Second Opinion
---

# GCT Advisor — Segunda Opinião Estruturada em Checkpoints Críticos

Fornece um contraponto rigoroso e imparcial nos momentos em que o viés de
confirmação mais custa caro em manutenção e evolução Protheus. O consultor
recebe todas as evidências necessárias para **discordar** do plano atual, analisa
sem editar nenhum arquivo e devolve um veredito acionável.

> **Posição no fluxo do MARIO:** opcional / sob demanda nos checkpoints de alta
> complexidade da **Fase 2 (Refinamento Técnico — `rca.md`)** e da **Fase 3
> (Codificação)**. Nunca é ativado silenciosamente sem pedido do usuário.

---

## Guardrails

- **Acionamento explícito:** nunca ative modo contínuo por conta própria nem
  grave arquivos de estado ocultos no repositório (nunca suje `git status`).
- **Consultor somente leitura:** o consultor não edita arquivos, não compila e
  não toma a palavra final — o agente principal continua responsável por validar
  cada sugestão contra o código real e o MCP `totvs-protheus-mcp`.
- **Proteção de segredos:** remova senhas, tokens, strings de conexão de banco
  ou dados sensíveis de clientes antes de montar o briefing.

---

## Quando consultar (Os 3 Checkpoints)

1. **Antes de decisão irreversível ou de alto impacto:**
   - Escolha entre duas causas raízes concorrentes no `rca.md` ou mudança em
     função central / `IntegratedProvider` / evento MVC compartilhado entre
     rotinas.
2. **Quando travado ou tentado a fazer contorno paliativo (*workaround*):**
   - Duas tentativas de correção falharam no mesmo ponto, comportamento
     inexplicável em `IsBlind()`/`MsExecAuto`/transação, ou tentação de colocar
     um `If` paliativo sobre o sintoma sem provar a origem.
3. **Antes de declarar concluída uma mudança complexa:**
   - Alterações que tocam múltiplos fontes, regras contábeis/financeiras ou
     contratos entre módulos, validando se faltou alguma verificação essencial.

---

## Fluxo de execução

### 1. Montar o briefing imparcial

Preencha mentalmente (ou para o subagente) a estrutura exata de
[references/briefing-template.md](references/briefing-template.md):

- Inclua trechos **literais** de código (`arquivo:função:linhas`), `git diff
  --stat`, logs de erro ou plano de query — nunca parafraseie evidências para
  favorecer sua hipótese atual.
- Liste explicitamente o que já foi investigado e **descartado** (e com qual
  prova).
- Formule a dúvida concreta, as opções em mesa e a inclinação atual.

### 2. Executar a consulta independente

- **Se o ambiente suportar subagentes somente leitura:** delegue o briefing a um
  subagente isolado de pesquisa/revisão (usando o modelo mais capaz disponível
  quando configurável), instruindo-o a desafiar premissas, checar fontes de
  verdade (`totvs-protheus-mcp` / código local) e retornar o veredito.
- **Se não houver subagente disponível na sessão:** conduza uma passagem formal
  de *advogado do diabo* em contexto limpo, testando primeiro a hipótese oposta
  à sua inclinação atual diretamente no código-fonte.

### 3. Agir sobre o veredito e reportar de forma concisa

O veredito deve ser um destes três:

- **`PROSSEGUIR`:** plano sólido e amparado pelas evidências no código.
- **`PROSSEGUIR COM AJUSTES`:** ideia central correta, mas exige correções
  pontuais (ex.: proteger `RestArea`, cobrir modo `IsBlind()`, ajustar filtro
  SQL `D_E_L_E_T_ = ' '`). Valide cada ajuste no fonte antes de recomendar.
- **`PARAR`:** premissa furada, correção atacando sintoma em vez da causa raiz
  ou conflito de requisito que exige decisão de negócio do usuário.

Entregue ao usuário um resumo direto:
1. **Veredito (`PROSSEGUIR` / `PROSSEGUIR COM AJUSTES` / `PARAR`)** em 1–2
   frases.
2. **Pontos cegos ou riscos identificados** com referência `arquivo:função:linha`.
3. **Recomendação prática imediata** para o próximo passo.
