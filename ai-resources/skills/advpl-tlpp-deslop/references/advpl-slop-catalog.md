# Catálogo de Code Slop em AdvPL / TLPP (`advpl-tlpp-deslop`)

Referência rápida do que **remover** versus o que **preservar** ao limpar código
gerado por IA em fontes do TOTVS Protheus.

---

## 1. Comentários: Remover vs. Preservar

| Tipo | Exemplo típico de IA | Ação |
| --- | --- | --- |
| Narração do óbvio | `// Posiciona na tabela CN9` logo acima de `CN9->(DbSetOrder(1))` | **Remover** |
| Eco de prompt / issue no meio do código | `// Correção solicitada para ajustar o cálculo quando...` | **Remover** (essa explicação pertence ao commit/PR e ao `rca.md`, não ao meio da função) |
| Marcadores de seção artificiais | `// --- INÍCIO DA VALIDAÇÃO ---` / `// --- FIM ---` | **Remover** |
| Código comentado morto | Blocos antigos deixados como `// cQuery += ...` no hunk novo | **Remover** (o Git guarda o histórico) |
| Cabeçalho `Protheus.doc` | `/*/{Protheus.doc} NomeFuncao ... @type function /*/` | **Preservar** (enxugando apenas frases genéricas vazias dentro da descrição) |
| Restrição externa não óbvia | Comentário explicando por que uma ordem de índice ou macroexecução específica é exigida por um PE/dicionário | **Preservar** (apenas se verdadeiro e verificável) |

---

## 2. Código e Estrutura

- **Guardas redundantes de tipo/default:**
  - *Slop:* declarar `Local cFil := ""` e três linhas abaixo testar
    `If ValType(cFil) == "C"` sem nenhuma atribuição externa no caminho.
  - *Limpo:* usar `Default cParam := ""` uma única vez na entrada da função
    (conforme padrão local) e confiar no tipo interno.
- **Variáveis espelho sem valor semântico:**
  - *Slop:* criar `Local lRetornoValido := .F.`, atribuir `lRetornoValido := MinhaValid()` e logo na linha seguinte fazer `Return lRetornoValido` (quando não há `RestArea` entre elas).
  - *Limpo:* `Return MinhaValid()` (salvo quando o fonte exige variável `lRet` única para passar pelo `RestArea(aArea)` final — **nesse caso, preserve `lRet` + `RestArea`!**).
- **Armadilha clássica de *early return* no Protheus (CUIDADO):**
  - Nunca troque um `If` aninhado por `Return` antecipado se a função abriu
    `aArea := GetArea()`, `RecLock(...)` ou `Begin Transaction` acima! No
    Protheus, pular o `RestArea(aArea)` final corrompe a workarea do chamador.
- **Consistência com o fonte hospedeiro:**
  - Respeite o padrão de declaração `Local` no topo da função/método (exigência
    do compilador AdvPL/TLPP em muitos escopos) — nunca mova `Local` para dentro
    de blocos `If`/`While` como se fosse JavaScript/TypeScript.
