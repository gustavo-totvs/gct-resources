# Rubrica de Manutenibilidade Severa — AdvPL / TLPP (`advpl-tlpp-thermos`)

Use estes critérios na **Lente B** da auditoria. Seja direto e exigente com a
estrutura do código, sem suavizar problemas reais de manutenibilidade em meras
sugestões estéticas.

---

## 1. Regras inegociáveis

1. **Bloqueie crescimento espaguete em rotinas legadas:**
   - Sinalize novos `If / ElseIf` ad-hoc encaixados no meio de funções já
     extensas para tratar "só mais um caso especial".
   - Quando o diff adiciona o 3º ou 4º desvio condicional paralelo sobre o mesmo
     estado, proponha extrair uma função estática coesa (`Static Function`) ou
     método privado com responsabilidade única e retorno antecipado (*early
     return*).
2. **Contenha inflação de funções e fontes gigantes:**
   - Sinalize funções que cruzem limites saudáveis de leitura ou complexidade
     ciclomática/cognitiva (SonarQube) por causa do PR, ou fontes que recebam
     blocos novos extensos que poderiam viver em função/classe dedicada.
3. **Procure movimentos de *Code Judo*:**
   - Não pare em *"dá para renomear esta variável"*. Pergunte: *"Existe uma
     forma de modelar esta condição para que ramos inteiros, flags temporárias
     ou variáveis de controle desapareçam mantendo o mesmo comportamento?"*
4. **Rejeite flags booleanas obscuras e parâmetros opcionais empilhados:**
   - Sinalize assinaturas que ganham mais um `lFlag7 := .F.` apenas para desviar
     fluxo interno quando o chamador já sabe exatamente qual operação quer.
5. **Mantenha cada regra na camada canônica:**
   - Regra de validação de negócio em MVC pertence ao modelo (`Valid` /
     `PosValid` / `FWFormModelEvent`), não espalhada em ações de `ViewDef` ou
     gatilhos de interface.
   - Reaproveite helpers canônicos já existentes no módulo (confirmados via
     busca no repositório ou `source-code-search` no `totvs-protheus-mcp`) em
     vez de duplicar consultas SQL ou posicionamentos de tabela.
6. **Tipagem e clareza em TLPP:**
   - Em fontes `.tlpp`, exija tipagem explícita em parâmetros, propriedades e
     retornos quando o restante da classe já utiliza tipos, evitando `Variant` /
     dados não tipados sem necessidade na fronteira.

---

## 2. Equilíbrio com a regra de Alteração Mínima (MARIO)

Em issues de manutenção (bugfix), o desenvolvedor não deve reescrever uma rotina
legada inteira no mesmo PR:

- **Dentro das linhas/função criadas ou alteradas pelo PR:** exija a forma mais
  limpa, direta e sem espaguete **já neste PR**.
- **No código legado vizinho não tocado pela causa raiz:** registre a
  oportunidade de *code judo* explicitamente marcada como
  `[Sugestão para side-findings.md / refatoração dedicada]`.
