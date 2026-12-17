# Template de Explicação de Regra de Negócio (`protheus-business-explainer`)

Use esta estrutura progressiva para responder no chat. Adapte o tamanho à
complexidade da pergunta, mantendo a linguagem direta, ativa e livre de jargão
não explicado.

---

```markdown
# [Nome do Fluxo ou Conceito de Negócio]

## 1. Em palavras simples: para que isso serve?

[2 a 4 frases diretas explicando o objetivo do processo na vida real de uma
empresa, sem siglas do Protheus.]

**Exemplo prático:**
> [Situação concreta com empresa, valores/quantidades simples mostrando o antes,
> o problema acontecendo e como esse fluxo resolve.]

---

## 2. Por que esse fluxo precisa existir assim?

- **Motivo operacional / fiscal / contábil:** [Ex.: por que a legislação ou a
  auditoria contábil exige esse documento/etapa em vez de simplesmente apagar ou
  editar o registro anterior.]
- **O que aconteceria sem ele:** [Qual saldo ficaria furado — estoque errado,
  imposto pago a maior, cobrança indevida no financeiro ou saldo de contrato
  travado.]

---

## 3. O caminho funcional no ERP (efeito nos saldos)

```
[Etapa 1: Origem] ──► [Etapa 2: Evento / Documento] ──► [Etapa 3: Efeitos nos saldos]
```

1. **[Módulo / Etapa 1]:** [o que o usuário faz e o que representa no negócio]
2. **[Módulo / Etapa 2]:** [qual documento é gerado/vinculado]
3. **[Resultado nos saldos]:**
   - **Compras Públicas / Licitação (`SIGAGCP`, quando aplicável):** [ex.: altera status do edital/ata, consome saldo licitado ou gera pedido/contrato]
   - **Compras (`SIGACOM`, quando aplicável):** [ex.: libera/consome saldo do pedido de compra, registra devolução ou atualiza alçada de aprovação]
   - **Contrato / Receita (`SIGAGCT`):** [ex.: recompõe ou consome saldo da medição/planilha]
   - **Financeiro:** [ex.: gera crédito/abatimento ou estorna título]
   - **Estoque / Fiscal:** [ex.: movimenta entrada/saída conforme configuração do TES (Tipo de Entrada e Saída — regra que define impostos, estoque e financeiro da nota)]

---

## 4. Onde isso aterrissa no Protheus

- **Rotinas envolvidas:** `[CODROTINA — Nome amigável]`
- **Principais documentos / tabelas:** `[ALIAS — Nome funcional da tabela e papel no fluxo]`
- **Parâmetros (`SX6`) e cadastros decisivos:** `[MV_EXEMPLO — o que muda na regra de negócio quando ativado/alterado]`
- **Pontos de atenção na prática:** `[travas comuns confirmadas no TDN ou no código, ex.: status que impede a operação]`

---

## 5. Embasamento e fontes consultadas

- **Fato documentado (TDN / Legislação):** [referências obtidas em `product-docs-search` / `legislation-docs-search`]
- **Confirmado no código / dicionário:** [rotinas, tabelas ou `MV_*` conferidos no repositório / `totvs-protheus-mcp`]
- **Inferência de domínio (se houver):** [qualquer ponto deduzido de prática padrão de ERP que não estava explícito na documentação]
```

---

> **Dica de continuidade:** ao final, se o usuário estiver investigando um bug
> ou for alterar código nessa regra, indique em 1 linha que ele pode acionar a
> `advpl-tlpp-how-why` na rotina listada na seção 4 para ver a execução linha a
> linha no fonte.
