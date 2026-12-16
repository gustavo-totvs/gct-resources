---
name: advpl-tlpp-fix-merge-conflicts
description: >-
  Resolve conflitos de merge ou rebase em repositórios TOTVS Protheus (AdvPL,
  TLPP, scripts AdvPR e casos de teste Kanoah) com edições mínimas orientadas à
  corretude, cruzando o histórico Git dos dois lados com `.specs/mario/{ISSUE}/`
  quando disponível. Trata armadilhas específicas do Protheus: declarações
  `Local` no topo da função, pares `GetArea`/`RestArea` e transações, colisão de
  numeração `CTxxx` em `tests/kanoah/` e `{Rotina}TestCase.PRW`, e preservação
  obrigatória do encoding CP-1252 nos fontes resolvidos. Nunca faz push ou tag.
  Use quando o usuário disser: resolver conflito de merge, corrigir conflitos da
  branch, fix merge conflicts, deu conflito com a master, destravar merge desse
  fonte, advpl-tlpp-fix-merge-conflicts.
license: MIT
metadata:
  domain: Protheus
  maintainer: Engenharia Protheus - Gestão de Contratos / Gestão de Receitas
  author: gustavo.sordi@totvs.com.br
  version: '1.0.0'
  category: Git Workflow / Conflict Resolution
---

# AdvPL/TLPP Fix Merge Conflicts — Resolução Segura de Conflitos no Protheus

Destrava merges e rebases em repositórios de módulos Protheus sem perder a
correção da issue, sem quebrar a alteração que entrou na `master` e sem
introduzir erros silenciosos de sintaxe AdvPL/TLPP, colisão de CTs ou corrupção
de encoding CP-1252.

> **Posição no fluxo do MARIO:** opcional / sob demanda entre a **Fase 4
> (Validação / PR)** e a **Fase 5 (Code Review / Merge)** sempre que a branch da
> issue entrar em conflito com a branch base.

---

## Guardrails invioláveis

- **Nunca deixe marcadores de conflito** (`<<<<<<<`, `=======`, `>>>>>>>`) em
  nenhum arquivo.
- **Zero refatoração oportunista:** resolva estritamente os blocos em conflito e
  suas dependências diretas (como declarações `Local` ou numeração de CT).
- **Sem conflito semântico silencioso:** se os dois lados alteraram a **mesma
  regra de negócio de formas incompatíveis**, pare, mostre as duas intenções com
  os respectivos commits/issues e peça decisão explícita ao desenvolvedor antes
  de escolher um lado.
- **Nunca execute `git push`, `git tag` ou `git push --force`** durante a
  resolução.

---

## Fluxo de execução

### 1. Mapear todos os conflitos e entender os dois lados

1. Liste os arquivos em conflito com `git status --short` (procurando estados
   `UU`, `AA`, `DU`, `UD`) e localize todos os marcadores `<<<<<<<`.
2. Para cada arquivo conflitante, entenda **por que** cada lado mudou:
   - **Lado da branch atual:** leia `.specs/mario/{ISSUE}/rca.md` e `bug-spec.md`
     (se existirem) ou `git log` da branch.
   - **Lado da branch base (`master`/`main`):** inspecione o commit que tocou
     aquelas linhas (`git log -n 3 -L <ini>,<fim>:<arquivo>` sobre a ref base)
     para não regredir uma correção recém-mergeada por outro squad/dev.

### 2. Resolver respeitando as regras específicas do Protheus

Ao unir os dois lados:

1. **Declarações `Local` e `Static` em AdvPL/TLPP:** se ambos os lados
   adicionaram variáveis `Local` na mesma função, consolide todas no **topo da
   função/método** sem nomes duplicados e mantendo a inicialização correta.
2. **Simetria de estado Protheus:** confirme que a união dos blocos manteve
   intactos os pares `GetArea()`/`RestArea()`, `RecLock()`/`MsUnlock()` e
   `Begin Transaction`/`End Transaction` em todos os fluxos de saída.
3. **Colisão de Casos de Teste (`tests/kanoah/` e `TestCase.PRW`):**
   - Muito comum duas branches criarem o mesmo número sequencial (ex.: ambas
     criaram `CT015.md` e o método `CNT300_015` em `CNTA300TestCase.PRW`).
   - Quando isso ocorrer: mantenha o `CT015` que já entrou na `master`,
     renumeere o caso de teste da branch atual para o próximo código livre
     (`CT016.md` + método `CNT300_016` + registro no construtor/`AddTestMethod`
     da classe AdvPR) e informe a renumeração no resumo!
4. **Encoding CP-1252 obrigatório:** ferramentas de merge e edições de IA podem
   gravar UTF-8 em fontes `.prw`, `.prx` e `.tlpp`. Converta os fontes Protheus
   resolvidos usando `utf8-to-cp1252-conversion` (ou valide os bytes CP-1252)
   antes de dar o arquivo por pronto. *(Arquivos `.md` em `tests/kanoah/` e
   `.specs/` permanecem em UTF-8.)*

### 3. Verificar integridade e preparar para revisão

1. Faça uma varredura final confirmando **zero** ocorrências de `<<<<<<<`,
   `=======` ou `>>>>>>>` nos arquivos tocados.
2. Revise `git diff` completo para confirmar que nenhuma linha de `master` nem
   da issue foi descartada acidentalmente.
3. Marque os arquivos resolvidos no índice (`git add <arquivos>`) apenas quando
   todos os conflitos técnicos estiverem limpos — não finalize `git commit` /
   `git rebase --continue` sem solicitação do usuário se houve decisão não
   trivial.

---

## Formato de entrega

- **Arquivos resolvidos:** lista de caminhos limpos.
- **Decisões de resolução:** explicação curta de como os dois lados foram
  preservados em cada arquivo (incluindo eventual renumeração de `CTxxx`).
- **Verificações concluídas:** ausência de marcadores, integridade de `Local` /
  `RestArea` e encoding CP-1252 (lembrando o dev de compilar e rodar o teste
  localmente na Fase 4).
