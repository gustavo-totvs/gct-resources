---
name: advpl-tlpp-blast-radius
description: >-
  Analisa o raio de impacto e conduz revisão adversarial em código AdvPL e TLPP do
  TOTVS Protheus, tanto sobre um diff existente (branch, working tree ou commit)
  quanto antes de alterar uma função compartilhada, classe, provider ou regra de
  dicionário. Vai além de busca textual mapeando acoplamentos invisíveis ao grep no
  Protheus (workareas, variáveis Private, transações, modo IsBlind/MsExecAuto,
  Pontos de Entrada, eventos MVC, gatilhos SX7, herança de providers e chamadores
  em outros módulos via MCP totvs-protheus-mcp), identifica o único fato que torna
  a mudança segura e descarta alertas sem rastro concreto em arquivo:função:linha.
  Somente leitura: nunca edita código, nunca compila e nunca cria arquivos no
  repositório. Use quando o usuário disser: raio de impacto, blast radius, o que
  isso pode quebrar, impacto de alterar essa função, posso mexer nesse provider,
  quem mais é afetado por essa mudança, interrogar essa branch, revisão adversarial,
  teste de estresse nesse diff, encontre pontos cegos nessa alteração,
  advpl-tlpp-blast-radius.
license: MIT
metadata:
  domain: Protheus - Gestao de Contratos (GCT)
  maintainer: Squad Gestao de Contratos
  author: gustavo.sordi@totvs.com.br
  version: '1.0.0'
  category: Impact Analysis / Adversarial Review
---

# AdvPL/TLPP Blast Radius — Raio de impacto e revisão adversarial no Protheus

Descobre o que uma alteração em AdvPL/TLPP quebra **fora das linhas editadas**,
antes que ela chegue em produção. Funciona de forma avulsa em qualquer repositório
Protheus, sem depender do fluxo do MARIO nem de artefatos em `.specs/`.

> **Princípio central:** listar chamadores diretos com busca textual não é o
> trabalho — o agente faz isso em segundos. O trabalho é achar a quebra que o `grep`
> não mostra e **provar no código o único fato que torna a mudança segura**.

---

## Dois modos de entrada

| Situação do usuário | Modo | O que é analisado |
|---|---|---|
| Já existe alteração na branch ou no working tree (*"o que meu diff pode quebrar?"*, *"interroga essa branch"*) | **Pós-alteração (Diff + Interrogatório)** | `git diff` contra a branch base (`master`/`main`) + alterações não commitadas no working tree. |
| Ainda vai codificar (*"qual o raio de impacto de alterar `CNA300RvMd`?"*, *"posso mudar esse método no `IntegratedProvider`?"*) | **Pré-alteração (Símbolo / Fronteira)** | A função, classe, método, tabela/campo ou parâmetro alvo e todos os seus consumidores diretos e indiretos. |

Garantias em ambos os modos: **somente leitura**. Nenhum fonte é editado, nenhuma
compilação é acionada e nenhum arquivo é gravado no repositório — o relatório sai
direto no chat.

---

## Escada de certeza estática (não confie na própria prosa)

Uma análise de impacto bem escrita soa convincente mesmo quando está errada. Como o
agente não executa o SmartClient para testar em produção, leve cada afirmação de
segurança o mais longe possível nesta escada e **declare honestamente onde parou**:

| Nível | Grau de certeza | Vale como prova? |
|---|---|---|
| **1 — Afirmado** | *"Não deve afetar outros fluxos."* Sem código lido. | **Zero.** Proibido entregar afirmação de nível 1. |
| **2 — Apontado** | Citou `arquivo:função:linha`, estrutura no MCP ou dicionário, mas depende de dado/parametrização de runtime não visível estaticamente. | **Parcial.** Exige indicar a verificação exata em runtime (seção *Antes do merge*). |
| **3 — Provado por caminho** | Percorreu todos os chamadores e desvios linha a linha no código real e demonstrou que o estado ruim é estruturalmente inalcançável. | **Forte (teto estático).** Basta para descartar o risco com evidência citada. |

---

## Fluxo em 5 passos

### 1. Enquadrar escopo e intenção

- No modo **Pós-alteração**, inspecione `git status --short`, `git log --oneline master..HEAD`
  (ou `origin/master..HEAD`) e leia o diff completo **mais o corpo inteiro** das
  funções/métodos tocados (do cabeçalho ao `Return`).
- No modo **Pré-alteração**, leia a função/classe alvo inteira e confirme o que o
  usuário pretende mudar nela.
- Reformule em **2 frases com suas próprias palavras**: (a) o que passa a funcionar
  diferente e (b) qual invariante os demais chamadores continuam esperando. Se a
  intenção estiver ambígua a ponto de inverter o julgamento, pergunte antes.

### 2. Encontrar o único fato que torna a mudança segura

Quase toda alteração segura em código legado depende de **um único fato estrutural**
(no máximo dois), por exemplo:

- *"O novo curto-circuito só dispara quando `nRecCndAnt == 0`, estado que só existe
  em medições incluídas na revisão atual; para todas as demais, o fluxo executa as
  mesmas linhas de antes."*
- *"O método sobrescrito pertence exclusivamente a `BillsReceivableSmartViewBusinessObject`
  e nenhum outro objeto de negócio herda dessa classe."*

Gaste energia provando ou refutando esse fato central até o **Nível 3**, em vez de
escrever uma lista genérica de riscos hipotéticos. Se o fato central cair, a mudança
não é segura.

### 3. Olhar onde o `grep` para no Protheus

Carregue [protheus-hidden-couplings.md](references/protheus-hidden-couplings.md) e
verifique sistematicamente os acoplamentos invisíveis aplicáveis ao código tocado:

- workarea ativa, ponteiro de registro e `GetArea`/`RestArea` em todos os retornos;
- variáveis `Private` herdadas pela pilha de chamadas;
- escopo transacional (`Begin Transaction`, `RecLock`, ausência de UI na transação);
- canais sem interface (`IsBlind()`, `MsExecAuto`, Schedule/Job, REST, AdvPR);
- Pontos de Entrada (`ExecBlock`), eventos MVC (`FWFormModelEvent`), gatilhos
  (`SX7`), macro-substituição (`&`) e `FindFunction`;
- herança em `IntegratedProvider` / superclasses TLPP e **chamadores em outros
  módulos** (consultados via `called-functions-by-programs-search` e
  `source-code-search` no MCP `totvs-protheus-mcp`).

Uma busca no workspace e no MCP que retorna **zero chamadores externos** também é
evidência — registre a consulta feita.

### 4. Interrogatório adversarial ("quebre esta mudança")

Carregue [adversarial-review.md](references/adversarial-review.md). Assuma que há um
ponto cego e tente construir um cenário real que quebre a alteração.

- Para mudanças amplas (função `*XFUN*`, provider herdado por vários relatórios,
  modelo MVC central ou diff em múltiplos fontes), despache sub-agentes somente
  leitura em paralelo (`invoke_sub_agent`, quando disponível) com lentes adversariais
  separadas, conforme a reference.
- Aplique o **filtro de sobrevivência**: só entra como risco/descoberta o que tiver
  `arquivo:função:linha` real + gatilho concreto + passo a passo da falha + violação
  da intenção. Descarte palpites de estilo e riscos abstratos sem mecanismo.

### 5. Entregar o relatório no chat

Aplique higiene textual rigorosa (voz ativa, uma ideia por frase, zero gerúndios
finais vazios como *"garantindo..."*, zero vocabulário artificial de IA) e responda
neste formato:

```markdown
## Raio de Impacto — {alvo ou branch}

- **Intenção e mudança:** {o que muda, incluindo efeitos implícitos fora do hunk}
- **O único fato que a torna segura:** {declaração do fato}
  - **Grau de certeza:** {Nível 3 — Provado no código | Nível 2 — Dependente de runtime | Não provado (insegura)}
  - **Prova:** `{arquivo}:{função}:{linha}` — {resumo objetivo da verificação}

### Riscos e descobertas verificadas

1. **{Título objetivo da quebra}** (`{arquivo}:{função}:{linha}`)
   - **Como quebra:** {gatilho de entrada + sequência linha a linha}
   - **Probabilidade e gravidade:** {baixa/média/alta — impacto concreto no dado ou processo}
   - **Como verificar:** {checagem ou cenário específico}

*(ou: `Nenhum risco verificado além do escopo esperado.`)*

### Verificados e descartados

- **{Acoplamento verificado}** (`{arquivo}:{linha}` ou consulta MCP `{tool}`) — seguro porque {motivo em uma linha}.

### Antes do merge (verificação mínima em runtime)

- {O menor caso de teste AdvPR ou reprodução no SmartClient capaz de comprovar o fato central e pegar a regressão real}
```

---

## Regras invioláveis

- **Nunca invente chamadores, funções, tabelas, campos, parâmetros ou Pontos de
  Entrada:** confirme cada símbolo no workspace ou no MCP `totvs-protheus-mcp`.
- **Honestidade sobre lacunas:** se o MCP estiver indisponível e não for possível
  saber se outros módulos do RPO chamam uma `Function` pública, declare essa
  limitação explicitamente e rebaixe o grau de certeza para **Nível 2**.
- **Zero ruído estilístico:** este relatório trata de **segurança comportamental e
  regressão**, não de formatação ou renomeação cosmética.

## Arquivos de referência

- **[protheus-hidden-couplings.md](references/protheus-hidden-couplings.md)** —
  catálogo de acoplamentos invisíveis ao `grep` em AdvPL/TLPP e como verificá-los no
  código e no MCP.
- **[adversarial-review.md](references/adversarial-review.md)** — protocolo de
  interrogatório adversarial, divisão em lentes paralelas para sub-agentes e filtro
  de sobrevivência de descobertas.
