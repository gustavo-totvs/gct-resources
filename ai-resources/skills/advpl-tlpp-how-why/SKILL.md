---
name: advpl-tlpp-how-why
description: >-
  Investiga código AdvPL e TLPP do TOTVS Protheus em modo somente leitura para
  explicar como uma rotina, classe ou subsistema funciona em runtime (modo COMO),
  resgatar nos registros históricos por que o código foi escrito daquela forma
  separando fato citado de inferência (modo POR QUÊ), ou ensinar o funcionamento e
  a motivação combinados de forma progressiva (modo COMPLETO). Protege a janela de
  contexto delegando leituras extensas a sub-agentes somente leitura e cruza Git
  (blame, log -S, log -L), issues e changesets do JIRA e documentação oficial via
  MCP totvs-protheus-mcp. Nunca altera código-fonte, nunca compila e nunca grava
  artefatos no repositório salvo pedido explícito. Use quando o usuário disser:
  como funciona essa rotina, como X funciona, explica o fluxo de, onde devo colocar
  esse código, qual fonte é dono disso, por que esse código é assim, por que existe
  esse if, de onde veio essa regra, isso foi feito de propósito ou é bug, arqueologia
  desse trecho, me ensine essa rotina, me ajude a entender esse subsistema,
  advpl-tlpp-how-why.
license: MIT
metadata:
  domain: Protheus - Gestao de Contratos (GCT)
  maintainer: Squad Gestao de Contratos
  author: gustavo.sordi@totvs.com.br
  version: '1.0.0'
  category: Code Understanding / Investigation
---

# AdvPL/TLPP How & Why — Investigação de funcionamento e histórico no Protheus

Entende código Protheus **antes** de qualquer edição, revisão ou parecer. Opera
sempre em **somente leitura** e obriga toda afirmação a vir ancorada em evidência
verificável (`arquivo:função:linha`, commit, issue do JIRA ou documentação oficial).

```
Pergunta do usuário
   │
   ├── "como funciona / onde fica?" ────────► Modo COMO (runtime + camadas)
   │                                            └─ sub-agente read-only no código local + MCP
   │
   ├── "por que é assim / de onde veio?" ───► Modo POR QUÊ (arqueologia histórica)
   │                                            └─ git log -L/-S + JIRA/changesets + TDN
   │
   └── "me ensine / visão completa" ────────► Modo COMPLETO (COMO + POR QUÊ em paralelo)
                                                └─ explicação progressiva + diagramas incrementais
```

## Escopo e garantias

| | |
|---|---|
| **Entrada** | Nome de fonte/rotina (`CNTA300`, `backoffice.sv.*`), função/método, trecho (`arquivo:linha`), parâmetro (`MV_*`) ou dúvida de arquitetura/negócio. |
| **Saída** | Explicação estruturada **no chat**, com citações reais e grau de certeza explícito. |
| **Não faz** | Não edita `.prw/.prx/.prg/.tlpp/.ch`, não compila, não abre SmartClient e não cria arquivos `.md` no repositório (a menos que o usuário peça explicitamente para salvar). |

---

## Passo 1 — Selecionar o modo

Escolha pelo objetivo real da pergunta. Se o escopo estiver levemente ambíguo,
declare sua interpretação em uma linha e investigue — não bloqueie com perguntas
desnecessárias em trabalho somente leitura.

| Modo | Quando usar | Reference obrigatória |
|---|---|---|
| **COMO** | Entender fluxo em tempo de execução, ciclo MVC/procedural/Smart View, aliases/workareas tocados, parâmetros consumidos ou decidir em qual camada/função código novo deve entrar. | [runtime-exploration.md](references/runtime-exploration.md) |
| **POR QUÊ** | Descobrir o motivo de uma condição, constante, workaround, validação ou desvio aparente; saber se um comportamento veio de requisito fiscal/negócio, correção antiga ou acidente histórico. | [historical-archaeology.md](references/historical-archaeology.md) |
| **COMPLETO** | Onboarding em rotina grande, subsistema com várias peças móveis ou pedido do tipo *"me ensine X"* / *"convença-me de como e por que isso opera assim"*. Carrega e combina os dois modos. | ambas as references |

Dica de combinação: quando o código parecer confuso ou cheio de desvios legados,
rode **POR QUÊ** junto com **COMO** — no Protheus, o histórico de issues e
legislação frequentemente explica estruturas que parecem arbitrárias à primeira
vista.

---

## Passo 2 — Proteger a janela de contexto

Fontes legados do Protheus costumam ter milhares de linhas. Ler vários `.PRW`/`.PRX`
inteiros na conversa principal degrada o raciocínio para os turnos seguintes.

- **Quando a ferramenta de sub-agente estiver disponível** (`invoke_sub_agent` com
  `general-task-execution`): delegue a varredura bruta a um sub-agente **somente
  leitura** passando o briefing da reference correspondente. No modo **COMPLETO**,
  despache um sub-agente para **COMO** e outro para **POR QUÊ** em paralelo no mesmo
  turno.
- **Quando não houver sub-agente na sessão:** execute os mesmos passos diretamente,
  mas localize primeiro os símbolos exatos via busca textual/LSP antes de ler faixas
  de linhas — nunca despeje arquivos inteiros de milhares de linhas sem necessidade.

Prioridade de leitura do código:

1. **Workspace local primeiro** — é o código real da branch aberta.
2. **MCP `totvs-protheus-mcp` como complemento e validação** —
   `called-functions-by-programs-search` (árvore de chamadas),
   `program-parameters-search` (parâmetros `SX6`/`MV_*`),
   `language-system-docs-search` (framework/TLPP), `product-docs-search` (regras do
   módulo no TDN), `legislation-docs-search` (base legal/fiscal) e
   `source-code-search` / `get-source-symbol` (funções de outros módulos fora do
   repositório aberto).

---

## Passo 3 — Executar a investigação conforme o modo

### Modo COMO

Siga [runtime-exploration.md](references/runtime-exploration.md). Entregue um modelo
mental com o qual um engenheiro sênior não familiarizado com a rotina consiga
trabalhar nela com segurança:

1. **Papel e fronteira:** o que a rotina/classe faz e quem a aciona (Menu, MVC,
   `MsExecAuto`, Job/Schedule, REST, Smart View ou função interna).
2. **Caminho em runtime:** a sequência real de execução com `arquivo:função:linha`,
   destacando desvios por parâmetro (`MV_*`) ou modo sem interface (`IsBlind()`).
3. **Estado e dados:** tabelas principais, índices (`SIX`), workareas que precisam
   permanecer posicionadas, tabelas temporárias (`FWTemporaryTable`) e escopo de
   transação (`Begin Transaction` / `RecLock`).
4. **Pontos de extensão e armadilhas:** Pontos de Entrada (`ExistBlock`/`ExecBlock`),
   eventos MVC (`FWFormModelEvent`), gatilhos relevantes e efeitos colaterais não
   óbvios.
5. **Onde código novo deve ficar** (quando essa for a pergunta): indique o arquivo,
   a função/evento exato e por que as camadas vizinhas seriam o lugar errado.

### Modo POR QUÊ

Siga [historical-archaeology.md](references/historical-archaeology.md). Responda a
partir dos **registros**, nunca inventando motivação pela aparência do código atual:

1. Rastreie o trecho até o commit que **introduziu a lógica** (atravessando commits
   posteriores de formatação, conversão de encoding ou refatoração mecânica).
2. Extraia chaves de issue ou IDs de check-in TFS (`{sub-tarefa}\{issue}`) das
   mensagens de commit e comentários do fonte, e consulte o JIRA
   (`get-jira-issue` com `include_changesets: true`, `get-jira-issue-changesets`) e
   o TDN.
3. Classifique **toda** conclusão em uma destas três categorias explícitas:
   - **Fato registrado:** o que o autor, a issue do JIRA, o TDN ou a norma legal
     escreveram textualmente (cite SHA/data, código da issue ou URL/título do TDN).
   - **Inferência técnica:** dedução sua a partir do código e do contexto da época —
     rotulada explicitamente como inferência.
   - **Sem registro histórico:** o que os commits, o JIRA e a documentação **não**
     respondem. *"Nenhum registro documenta o porquê deste valor"* é um achado
     válido e obrigatório quando o rastro secou.

### Modo COMPLETO (ensino progressivo)

Combine as descobertas de **COMO** e **POR QUÊ** em uma explicação didática:

- **Comece pela menor resposta completa** (2 a 3 frases diretas dizendo o que é,
  como opera e por que tem esse formato) antes de abrir detalhes.
- **Construa diagramas Mermaid de forma progressiva** quando o fluxo envolver 3 ou
  mais peças móveis: mostre primeiro o fluxo principal limpo e depois o detalhe de
  transação, herança ou desvio legado, em vez de um único diagrama gigante e
  ilegível no final.
- **Preserve intactos os graus de certeza do modo POR QUÊ:** nunca transforme uma
  inferência ou lacuna histórica em afirmação categórica para deixar o texto mais
  fluido.

---

## Regras invioláveis e higiene textual

- **Nada por memória:** não afirme existência ou assinatura de função, classe,
  tabela, campo (`SX3`), índice (`SIX`), parâmetro (`SX6`) ou Ponto de Entrada sem
  conferir no código do workspace ou no MCP `totvs-protheus-mcp`.
- **Somente leitura:** nenhum fonte editado, nenhuma compilação, nenhum arquivo
  criado em `.specs/`.
- **Prosa limpa (anti-IA):** escreva em português direto, voz ativa e uma ideia por
  frase. Elimine gerúndios finais vazios (*"garantindo..."*, *"assegurando..."*),
  vocabulário artificial (*ademais, crucial, fundamental, panorama, evidenciar*),
  preâmbulos elogiosos e rótulos teatrais (*"o insight crucial aqui é..."*).

## Arquivos de referência

- **[runtime-exploration.md](references/runtime-exploration.md)** — protocolo e
  briefing de sub-agente para mapear arquitetura, runtime, MVC/Smart View e
  workareas no modo **COMO**.
- **[historical-archaeology.md](references/historical-archaeology.md)** — comandos
  Git (`log -L`, `log -S`, `blame`), cruzamento com JIRA/TFS e escala de evidência
  histórica para o modo **POR QUÊ**.
