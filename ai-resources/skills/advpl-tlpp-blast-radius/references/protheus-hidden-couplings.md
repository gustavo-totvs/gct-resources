# Onde o `grep` para no Protheus — Catálogo de acoplamentos invisíveis

Em AdvPL e TLPP, uma alteração de três linhas pode quebrar fluxos distantes que
**nunca mencionam o nome do arquivo editado** em uma busca textual simples. Use este
mapa no Passo 3 para inspecionar apenas as categorias pertinentes ao código tocado.

---

## 1. Estado global implícito: Workareas e ponteiros

Diferente de linguagens com escopo isolado por conexão/objeto, funções Protheus
compartilham a sessão de workareas da thread:

- **Alias corrente trocado:** a função chama `DbSelectArea("CND")` (ou abre uma query
  com alias novo) e retorna sem restaurar a área ativa anterior — o chamador que
  fazia `FieldGet` ou acessava campos sem alias explícito passa a ler outra tabela.
- **Ordem de índice ou ponteiro alterado:** `DbSetOrder()`, `DbSeek()` ou `DbSkip()`
  na mesma tabela que o chamador estava percorrendo em um `While !EOF()`. Mesmo com
  `GetArea()`, verifique se a área **específica** da tabela movida também foi salva
  (`CN9->(GetArea())`) antes do seek secundário e restaurada em **todos** os
  caminhos de saída (inclusive `Return` antecipado, `Loop` e `Exit`).
- **Fechamento prematuro de alias:** `(cAlias)->(DbCloseArea())` sobre alias cujo
  nome veio por parâmetro ou variável compartilhada.

---

## 2. Variáveis `Private` e `Public` na pilha de chamadas

Rotinas legadas frequentemente comunicam estado sem parâmetros explícitos:

- Variáveis clássicas de ambiente/rotina: `INCLUI`, `ALTERA`, `cCadastro`, `aRotina`,
  `aHeader`, `aCols`, `N`, `lMsErroAuto`, `lMsHelpAuto`, `lAutoErrNoFile`, `aParam`.
- **O que checar:** se a função alterada lê ou sobrescreve uma variável que não está
  declarada como `Local` nem como `Static`, rastreie quem na pilha acima a declara
  como `Private` — e o que acontece quando a função é chamada a partir de um novo
  canal (REST, Job, AdvPR) onde essa `Private` **não existe** (`Variable does not
  exist` em runtime).

---

## 3. Transação, locks e interface visual

- **`RecLock` órfão ou fora de simetria:** novo `Return` ou desvio condicional entre
  `RecLock("XXX", ...)` e `MsUnlock()` mantém o registro travado no banco/TopConnect.
- **UI dentro de `Begin Transaction`:** adicionar `MsgInfo`, `MsgYesNo`, `FWAlert*`
  ou `Help` visual dentro de transação segura locks de banco enquanto aguarda clique
  do usuário (causando deadlocks em produção) e falha em execução headless.
- **`DisarmTransaction()` sem `Break` (ou vice-versa):** desarma a transação mas
  continua executando gravações fora dela, ou aborta o bloco deixando estado em
  memória inconsistente com o banco revertido.

---

## 4. Canais sem interface (`IsBlind()`)

Uma rotina Protheus raramente roda só pela tela do SmartClient. Verifique se o
trecho alterado pode ser alcançado via:

- **`MsExecAuto` / `FWMVCRotAuto`** (integrações, importações e rotinas de outros
  módulos);
- **Jobs / Schedules** (`Prepare Environment` / execução agendada sem tela);
- **APIs REST / WebServices**;
- **Suítes automatizadas AdvPR (`FWTestHelper`)**.

Qualquer diálogo, `Pergunte(..., .T.)` forçando tela ou dependência de objeto visual
(`oView` diferente de `Nil` num `ModelPosVld`, por exemplo!) quebra esses quatro
canais de uma vez. Em MVC, `oModel` existe sem `oView`: nunca assuma
`FWViewActive()` não nulo dentro de regras de modelo.

---

## 5. Chamadas indiretas, extensibilidade e dicionário

| Mecanismo | Por que o `grep` local perde | Como rastrear |
|---|---|---|
| **Chamadores em outros módulos do RPO** | Uma `Function` pública (não `Static`) em `SIGAGCT` pode ser chamada por `SIGAFIN`, `SIGACOM` ou `SIGAFAT` em outro repositório. | Consulte `called-functions-by-programs-search` e `source-code-search` no MCP `totvs-protheus-mcp`. |
| **Chamada dinâmica (`&` / `FindFunction` / reflexão)** | O nome é montado em string (`"CNTA" + cCod`, `ExecBlock`, `&(cFunc)`). | Busque prefixos do nome da função, registros em arrays de configuração e chamadas `FindFunction("NOME")`. |
| **Pontos de Entrada (`ExistBlock` / `ExecBlock`)** | Clientes personalizam o comportamento antes/depois do trecho alterado e dependem dos parâmetros `PARAMIXB` e das workareas posicionadas naquele instante. | Verifique todo `ExecBlock` na função: a mudança altera tipo/ordem do array passado, o retorno esperado ou o registro posicionado na tabela principal? |
| **Eventos MVC (`FWFormModelEvent`)** | Regras instaladas por `oModel:InstallEvent(...)` rodam em `ModelPosVld`, `GridLinePosVld`, `BeforeTTS`, `InTTS` e `AfterTTS` sem chamada direta no código procedural. | Procure todas as classes `from FWFormModelEvent` associadas ao `ModelDef` da rotina (inclusive localizações por país). |
| **Dicionário (`SX3`, `SX6`, `SX7`, `SIX`)** | Gatilhos (`SX7`), validações (`X3_VALID`) e inicializadores (`X3_RELACAO`) disparam ao preencher campos via modelo ou `ExecAuto`; parâmetros `MV_*` mudam por filial. | Consulte `program-parameters-search` e dicionário/SQL via MCP quando a mudança alterar ordem de preenchimento de campos ou semântica de `MV_*`. |

---

## 6. Herança transversal em TLPP e Smart View

Em objetos de negócio do Smart View e classes base TLPP:

1. Abra a cláusula `class ... from <SuperClasse>`.
2. Se a mudança for no **Provider do módulo** (ex.: `*IntegratedProvider`) ou em
   classe utilitária compartilhada, busque no workspace todos os `.tlpp` que herdam
   dela (`from <SuperClasse>`). Um ajuste no laço de extração ou no schema do
   provider altera dezenas de relatórios simultaneamente.
3. Verifique também pastas de **Localizações** (`Localizacoes/`): objetos de negócio
   ou eventos localizados (MI/ARG/MEX/COL) podem herdar da classe padrão e
   sobrescrever — ou depender da assinatura exata de — métodos internos.
