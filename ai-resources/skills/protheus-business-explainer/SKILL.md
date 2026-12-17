---
name: protheus-business-explainer
description: >-
  Explica em palavras simples, com exemplo concreto do mundo real e forte
  embasamento oficial, o significado funcional, contábil, fiscal, legal ou
  operacional de regras de negócio e fluxos do TOTVS Protheus — com foco
  especial em Gestão de Contratos (`SIGAGCT`), Gestão de Receitas, Compras
  (`SIGACOM`) e Gestão de Compras Públicas (`SIGAGCP`), além de suas integrações
  com Faturamento, Financeiro, Estoque e Fiscal. Consulta obrigatoriamente a
  documentação funcional do produto (`product-docs-search`), base
  legal/tributária e de licitações (`legislation-docs-search`),
  dicionário/parâmetros e código-fonte via MCP `totvs-protheus-mcp`, separando
  fato documentado de inferência. Somente leitura: nunca altera código, nunca
  compila e nunca grava arquivos salvo pedido explícito. Use quando o usuário
  disser: me explica essa regra de negócio, para que serve esse fluxo no
  Protheus, por que esse processo existe, o que significa nota de devolução no
  contrato, como funciona esse fluxo no compras, regra de negócio de compras
  públicas, licitação no protheus, explica em palavras simples essa regra do
  ERP, qual o objetivo funcional dessa rotina, isso é regra de negócio ou
  fiscal, protheus-business-explainer.
license: MIT
metadata:
  domain: Protheus
  maintainer: Engenharia Protheus - Gestão de Contratos / Gestão de Receitas
  author: gustavo.sordi@totvs.com.br
  version: '1.0.0'
  category: Business Understanding / Domain Onboarding
---

# Protheus Business Explainer — Explicação Didática e Embasada de Regras de Negócio

Responde em **linguagem humana direta** às perguntas que o código sozinho não
explica bem: **"O que acontece na vida real de uma empresa para esse fluxo
existir?"**, **"Por que o ERP exige essas etapas?"** e **"O que muda nos saldos e
documentos do Protheus?"**.

> **Diferença para `advpl-tlpp-how-why`:** a `advpl-tlpp-how-why` explica o
> código em *runtime* (`arquivo:função:linha`) e a arqueologia de commits Git.
> A `protheus-business-explainer` explica **o domínio empresarial, contábil e
> fiscal do ERP** de forma acessível para desenvolvedores, Q.A.s e analistas,
> servindo também de apoio prévio à **Fase 1 do MARIO (Refinamento de Negócio)**
> e ao **Fluxo de Apoio**.

---

## Garantias

- **Somente leitura:** nunca edita arquivos, nunca compila e entrega a
  explicação direto no chat (só grava `.md` se o usuário pedir explicitamente).
- **Embasamento obrigatório antes de explicar:** nunca explique regra do
  Protheus apenas "de cabeça". Consulte as fontes de verdade abaixo e declare
  honestamente o que veio do TDN/legislação, o que foi confirmado no código e o
  que é inferência de domínio ERP.
- **Zero jargão solto:** sempre explique o cenário empresarial real **antes** de
  citar códigos de tabelas (`SF1`, `CN9`, `SE2`), parâmetros (`MV_*`) ou nomes
  de fontes (`.PRW`/`.TLPP`). Toda sigla técnica ou fiscal introduzida pela
  primeira vez deve vir acompanhada do seu significado prático.

---

## Fluxo de execução

```
1. ENTENDER A DÚVIDA  →  2. EMBASAR NAS FONTES  →  3. TRADUZIR P/ SIMPLES  →  4. CONECTAR AO PROTHEUS
   fluxo, conceito        TDN + Legislação +        mundo real + exemplo       módulos, saldos,
   ou issue JIRA          Dicionário + Código       concreto sem jargão        rotinas e MV_* reais
```

### Passo 1 — Enquadrar a dúvida funcional

Identifique sobre qual processo ou conceito recai a dúvida e em qual domínio
ele se encaixa — por exemplo:

- **Gestão de Contratos (`SIGAGCT`) e Gestão de Receitas:** medição, revisão,
  caução/retenção, cronograma físico vs. financeiro, nota de devolução vinculada
  à medição.
- **Compras (`SIGACOM`):** solicitação de compra, cotação, pedido de compra,
  controle de alçadas/aprovação, documento de entrada, nota de devolução ou
  complementar e devolução de compras.
- **Gestão de Compras Públicas (`SIGAGCP`):** processo licitatório, edital,
  modalidades de licitação, ata de registro de preços, homologação, empenho e
  integração com pedidos de compra (`SIGACOM`) e contratos (`SIGAGCT`).

Se o usuário informou uma issue do JIRA, leia-a primeiro com `get-jira-issue`
(MCP `totvs-produtos-solucoes-cross-mcp`) para capturar o cenário concreto do
cliente.

### Passo 2 — Coletar embasamento nas fontes de verdade (obrigatório)

Cruze as ferramentas do MCP `totvs-protheus-mcp` e o workspace local conforme a
natureza do tema:

1. **Documentação funcional oficial (TDN):** execute `product-docs-search` para
   levantar o conceito oficial da rotina/processo, pré-requisitos e integrações
   entre módulos.
2. **Base fiscal, tributária ou legal (quando aplicável):** se o fluxo envolver
   documentos fiscais (devolução, complemento, remessa, retenção de impostos,
   estorno após faturamento) ou normas de contratação pública/licitações no
   `SIGAGCP`, execute `legislation-docs-search` para fundamentar **por que** a
   regra existe na legislação brasileira (sem presumir artigos ou prazos de
   memória).
3. **Dicionário e parâmetros:** use `get-dictionary-table` e
   `program-parameters-search` apenas para confirmar nomes reais de tabelas,
   campos de status/saldo e parâmetros `MV_*` que alteram o comportamento.
4. **Conferência de aderência no código real:** faça uma busca pontual no
   repositório aberto (ou via `source-code-search` / `get-source-symbol`) para
   confirmar se há travas ou comportamentos específicos na implementação real
   que o resumo do TDN não menciona.

> **Modo degradado:** se o MCP `totvs-protheus-mcp` não estiver respondendo na
> sessão, avise explicitamente no topo da resposta que o embasamento ficou
> restrito ao código local do workspace e marque conceitos fiscais/TDN não
> verificados localmente.

### Passo 3 — Estruturar a explicação do simples ao técnico

Siga o formato de [references/business-explanation-template.md](references/business-explanation-template.md),
respeitando estas diretrizes didáticas:

- **Comece pela dor do mundo real:** em 2–4 frases simples, diga qual problema
  real de uma empresa esse fluxo resolve, seguido de um **exemplo prático com
  números ou situação cotidiana** (*"Imagine que uma construtora contratou 100
  sacos de cimento, mediu e recebeu a nota fiscal, mas 20 vieram rasgados..."*).
- **Explique o "por que não é mais simples":** mostre a trava contábil, fiscal
  ou de auditoria que impede um atalho ingênuo (por exemplo, por que não basta
  deletar uma nota fiscal emitida ou editar um saldo já faturado na mão).
- **Mostre o efeito dominó entre módulos:** descreva em passos curtos o que
  acontece nos bastidores do negócio (Licitação/GCP, Compras, Estoque,
  Financeiro, Fiscal e saldo do Contrato/Receita).
- **Aterrisse no Protheus só no bloco final:** conecte o conceito às rotinas,
  tabelas (com nome legível ao lado da sigla, ex.: `SF1` — Cabeçalho de NF de
  Entrada) e parâmetros `MV_*` confirmados no Passo 2, separando claramente
  **Fato documentado (TDN/Legislação)**, **Confirmado no código** e
  **Inferência de domínio**.
