---
name: gct-pr-review-guide
description: >-
  Prepara uma branch ou Pull Request do TOTVS Protheus para revisão rápida e sem
  atrito, gerando um guia de leitura do diff ordenado por importância técnica
  (separando lógica core AdvPL/TLPP de mudanças mecânicas, encoding CP-1252,
  scripts AdvPR, casos Kanoah e artefatos `.specs/`), apontando onde o revisor
  deve concentrar atenção e, apenas quando solicitado, propondo limpeza do
  histórico de commits com verificação estrita de identidade da árvore Git.
  Somente leitura por padrão: nunca altera comportamento do código nem reescreve
  histórico sem autorização explícita. Use quando o usuário disser: deixar o PR
  fácil de revisar, guia de revisão desse PR, organizar diff para code review,
  anotar o diff para o revisor, make pr easy to review, gct-pr-review-guide.
license: MIT
metadata:
  domain: Protheus
  maintainer: Engenharia Protheus - Gestão de Contratos / Gestão de Receitas
  author: gustavo.sordi@totvs.com.br
  version: '1.0.0'
  category: Code Review / PR Readability
---

# GCT PR Review Guide — Guia de Leitura de Diff e Preparação de PR para Revisão

Complementa o `gct-pr-text` organizando **como o revisor deve ler o Pull
Request**. Em vez de obrigar o revisor a percorrer arquivos em ordem alfabética,
agrupa o diff por relevância cognitiva, separa lógica de negócio de artefatos
auxiliares e destaca exatamente os hunks que merecem escrutínio.

> **Posição no fluxo do MARIO:** opcional entre o fim da **Fase 3
> (Codificação)** / **Fase 4 (Validação)** e a **Fase 5 (Code Review)**,
> especialmente útil em PRs que tocam múltiplos fontes, script AdvPR e Kanoah.

---

## Guardrails

- **Comportamento intocado:** nunca esconda alteração de lógica sob pretexto de
  organização para review.
- **Somente leitura por padrão:** gere o mapa de leitura no chat (ou anexe como
  seção complementar ao texto do PR quando pedido).
- **Histórico Git protegido:** nunca execute `git rebase -i`, `git reset` ou
  `git push --force` sem que o usuário peça explicitamente **e** aprove o plano
  antes. Quando autorizado a reorganizar commits, capture antes
  `git rev-parse HEAD^{tree}` e comprove ao final que o hash da árvore permaneceu
  idêntico byte a byte.

---

## Fluxo de execução

### 1. Inspecionar a branch e o diff

1. Compare a branch atual contra a base (`git diff --stat master...HEAD` ou
   `main...HEAD` e `git log --oneline base..HEAD`).
2. Se existir `.specs/mario/{ISSUE}/` (como `rca.md` e `bug-spec.md`), leia-os
   para ancorar o guia na intenção real da mudança.
3. Identifique problemas de revisabilidade:
   - Alterações de regra de negócio misturadas com formatação/encoding em muitas
     linhas.
   - Arquivos não relacionados à issue incluídos por engano no diff (sinalize
     imediatamente!).
   - PR grande demais que deveria ser fatiado em vez de apenas anotado.

### 2. Categorizar os arquivos em camadas de leitura

Agrupe todos os arquivos alterados na ordem ideal em que um revisor Protheus
deve lê-los:

1. **Núcleo da Mudança (Lógica Core AdvPL / TLPP):** funções/métodos onde a
   causa raiz foi corrigida ou a regra nova vive. Cite `arquivo:função:linhas` e
   explique em 1 linha o que mudou e qual invariante observar (transação,
   `RestArea`, `IsBlind`, SQL).
2. **Integrações, Fronteiras e Contratos:** chamadas entre fontes, modelos MVC,
   providers Smart View, parâmetros `SX6` ou Pontos de Entrada tocados.
3. **Cobertura de Testes (`tests/kanoah/` e `TestCase.PRW`):** caso de teste
   Kanoah (`CTxxx.md`) e método AdvPR correspondente, indicando qual cenário do
   núcleo cada um exercita.
4. **Mudanças Mecânicas / Documentação Auxiliar:** ajustes puros de cabeçalho
   `Protheus.doc`, encoding, includes ou artefatos de apoio — para que o revisor
   possa conferi-los rapidamente sem gastar energia principal neles.

### 3. Entregar o Guia do Revisor

Produza um bloco Markdown enxuto pronto para colar no PR (ou usar na abertura da
revisão):

- **Por onde começar (Roteiro de 3 passos para o revisor):** sequência exata de
  leitura das funções principais.
- **Mapa de arquivos por camada:** tabela `Camada | Arquivo / Função | O que validar`.
- **Pontos de atenção / Riscos conhecidos:** trechos sutis (ex.: motivo de manter
  determinada ordem de índice, impacto verificado em `MsExecAuto`) para evitar
  falsos alarmes ou omissões.
- **Alertas de higiene do PR** *(se encontrados)*: commits ruidosos, arquivos
  intrusos no diff ou recomendação de fatiamento.
