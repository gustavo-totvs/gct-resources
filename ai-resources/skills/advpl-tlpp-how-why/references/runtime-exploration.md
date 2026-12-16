# Exploração de funcionamento em runtime (Modo COMO)

Use este protocolo quando a dúvida for sobre **como o código opera hoje**, qual é a
arquitetura de uma rotina/subsistema ou **onde** uma nova responsabilidade deve ser
colocada.

---

## 1. Briefing para sub-agente somente leitura

Quando `invoke_sub_agent` (`general-task-execution`) estiver disponível, delegue a
leitura pesada com este briefing adaptado ao alvo:

```text
Você está escrevendo uma explicação arquitetural e de fluxo em runtime para um
engenheiro sênior Protheus (AdvPL/TLPP) que precisa trabalhar nesta área com
segurança.

PERGUNTA DO USUÁRIO: {pergunta}
ALVO INICIAL: {fonte, função, classe ou rotina, se informado}
WORKSPACE: {caminho do repositório}

REGRAS:
- Acesso ESTRITAMENTE somente leitura. Não altere, crie nem remova nenhum arquivo.
- Priorize os fontes locais do workspace. Use o MCP totvs-protheus-mcp para funções
  de outros módulos/framework (source-code-search, get-source-symbol,
  language-system-docs-search), árvore de chamadas (called-functions-by-programs-search),
  parâmetros SX6 (program-parameters-search) e documentação do módulo (product-docs-search).
- Nunca afirme tabela, campo, parâmetro, classe ou Ponto de Entrada por memória.
- Cite arquivo:função:linha reais para cada afirmação central.

ENTREGUE:
1. Visão geral em 2-3 frases: responsabilidade da rotina/classe e pontos de entrada.
2. Arquitetura e padrão adotado: MVC (MenuDef/ModelDef/ViewDef + FWFormModelEvent),
   procedural legado, OO/TLPP, REST, Job/Schedule ou Smart View (Menu -> Objeto de
   Negócio -> Provider).
3. Fluxo em tempo de execução passo a passo, indicando desvios críticos (parâmetros
   MV_*, modo IsBlind()/MsExecAuto, validações bloqueantes).
4. Estado, workareas e transação: tabelas lidas/gravadas, posicionamentos de alias
   que chamadores/callees assumem, Begin Transaction e RecLock.
5. Pontos de extensão (ExistBlock/ExecBlock, eventos MVC) e armadilhas não óbvias.
6. Se a pergunta for "onde colocar X": o arquivo, função/método/evento exato e o
   motivo técnico para não colocar nas camadas vizinhas.
```

Ao receber a resposta do sub-agente, revise a clareza para o contexto da conversa e
apresente ao usuário sem diluir as citações `arquivo:função:linha`.

---

## 2. Mapa rápido por arquitetura Protheus

Ao explorar (diretamente ou no sub-agente), ajuste a lente ao padrão do fonte:

| Padrão encontrado | O que rastrear obrigatoriamente |
|---|---|
| **MVC (`FWMVCDef`)** | `ModelDef()` (submodelos `AddFields`/`AddGrid`, relações `SetRelation`, `bPre`/`bPost`/`bCommit`), classes `FWFormModelEvent` instaladas via `InstallEvent` (`ModelPosVld`, `GridLinePosVld`, `BeforeTTS`, `InTTS`, `AfterTTS`) e `FWExecView` / `FWMVCWindow`. |
| **Procedural legado (`.PRW`/`.PRX`)** | Variáveis `Private` que atravessam funções sem aparecer na lista de parâmetros, workarea ativa esperada na entrada/saída (`GetArea`/`RestArea`), `MsExecAuto` (`lMsErroAuto`) e blocos `Begin Transaction`. |
| **Smart View / TReports (`.tlpp`)** | Fonte de menu (`callSmartView`/`callTReports`) → Objeto de Negócio (`getData`, `getSchema`, query principal) → Provider do módulo (`from ...IntegratedProvider`, onde geralmente mora o laço `myAliasToData` / `myProcessData`). |
| **REST / WS / TLPP** | Anotações `@Get`/`@Post`/`@Put`/`@Delete` ou `WSRESTFUL`, parsing de payload/query params, controle de filial/ambiente (`RPCSetEnv` / tenant) e códigos HTTP de retorno. |
| **Job / Schedule** | Entrada sem interface (`IsBlind()`), lock por semáforo (`LockByName`/`UnLockByName`) para evitar concorrência entre threads e gestão de ambiente/filiais no laço. |

---

## 3. Respondendo "onde código novo deve ficar?"

Quando o usuário quer saber a camada ou função certa para inserir uma regra:

1. **Identifique todos os pontos de entrada da operação:** se a rotina roda via
   tela, `MsExecAuto`, REST e Job, colocar a regra na `ViewDef` ou num callback de
   botão visual quebrará os fluxos headless — a regra pertence ao modelo
   (`ModelPosVld` / `InTTS` ou função de negócio chamada por todos os canais).
2. **Separe validação de persistência:** validações que podem recusar a operação
   ficam fora ou antes da gravação; efeitos colaterais em outras tabelas que exigem
   atomicidade ficam dentro da transação (`InTTS` ou `Begin Transaction`), sem
   nenhuma chamada de UI dentro dela.
3. **Justifique os vizinhos descartados:** diga não apenas onde colocar, mas o que
   quebraria se o código fosse colocado nos 1 ou 2 lugares tentadores porém errados.
