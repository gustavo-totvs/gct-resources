---
name: gct-pr-comments
description: >-
  Coleta, cruza com o código-fonte e sintetiza os comentários de revisão do Pull
  Request ativo (via GitHub CLI `gh` ou comentários colados de plataformas
  internas), classificando cada apontamento por severidade e acionabilidade no
  contexto TOTVS Protheus (defeito/risco real, regra SonarQube/padrão AdvPL-TLPP,
  alinhamento com `.specs/mario/{ISSUE}/` ou sugestão fora do escopo de
  alteração mínima). Entrega uma lista priorizada de ações e dúvidas abertas sem
  editar arquivos automaticamente. Use quando o usuário disser: buscar
  comentários do PR, resumir comentários do PR, o que pediram no code review,
  listar apontamentos do PR, triar comentários da revisão, get-pr-comments,
  gct-pr-comments.
license: MIT
metadata:
  domain: Protheus
  maintainer: Engenharia Protheus - Gestão de Contratos / Gestão de Receitas
  author: gustavo.sordi@totvs.com.br
  version: '1.0.0'
  category: Code Review / PR Workflow
---

# GCT PR Comments — Triagem e Plano de Ação de Comentários de Pull Request

Transforma threads dispersas de Code Review em uma **lista priorizada e
verificada no código**, acelerando o ciclo de ajustes do desenvolvedor entre a
**Fase 4 (Validação / PR)** e a **Fase 5 (Code Review / Merge)** do MARIO.

---

## Garantias

- **Somente leitura na triagem:** nunca edita fontes, nunca responde comentários
  no provedor Git e nunca faz commit/push durante o levantamento.
- **Verificação técnica antes de concordar:** não aceite cegamente um comentário
  de revisão nem o descarte por suposição. Leia o trecho apontado no fonte real
  (`arquivo:linha`) e, se existir pasta `.specs/mario/{ISSUE}/`, confira o
  `rca.md` e o `bug-spec.md` para validar se o pedido respeita a causa raiz e a
  regra de alteração mínima.

---

## Fluxo de execução

### 1. Localizar o PR e obter os comentários

1. Identifique a branch atual (`git branch --show-current`) ou o número/URL de
   PR informado pelo usuário.
2. Quando o repositório utilizar GitHub e `gh` estiver autenticado:
   - Consulte os comentários gerais e de linha (`gh pr view --comments` e
     `gh api repos/{owner}/{repo}/pulls/{number}/comments`), filtrando threads
     já resolvidas/obsoletas quando identificável.
3. Se o PR estiver em outro servidor ou `gh` não estiver disponível/autenticado,
   solicite ao usuário a URL acessível ou o texto colado dos comentários — nunca
   tente contornar restrições de autenticação.

### 2. Cruzar cada comentário com o código e a especificação

Para cada comentário em aberto:

1. Leia o arquivo e a função citados no estado atual da branch (`HEAD`).
   Verifique se o ponto já foi corrigido em commit posterior ao comentário.
2. Quando o comentário citar API, campo de dicionário ou comportamento padrão do
   Protheus, confirme no repositório ou via MCP `totvs-protheus-mcp` antes de
   recomendar a ação.
3. Se houver `.specs/mario/{ISSUE}/rca.md`, verifique se a sugestão do revisor
   corrige um risco real ou se expande o escopo além da correção mínima (caso em
   que deve ser sinalizada para alinhamento ou `side-findings.md`).

### 3. Classificar por prioridade e entregar o plano

Agrupe os itens pendentes exatamente nestas quatro categorias (omitindo
categorias vazias):

1. **Bloqueantes (Corretude / Segurança / Regressão Protheus):** bugs reais,
   falta de `RestArea`/`MsUnlock`, risco em `IsBlind()`/`MsExecAuto`, transação
   ou quebra do cenário da issue.
2. **Padrão Técnico & Qualidade (SonarQube / AdvPL-TLPP / Encoding / Testes):**
   ajustes objetivos de `Protheus.doc`, tipagem TLPP, CP-1252, script AdvPR ou
   Kanoah.
3. **Fora de escopo / Alinhamento necessário:** pedidos que conflitam com o
   `bug-spec.md`/`rca.md`, ampliam o escopo de um bugfix ou exigem decisão de
   negócio com o revisor.
4. **Já resolvidos em commits recentes:** comentários cujo código alvo já foi
   alterado na branch atual (cite o arquivo e linha atuais).

Finalize com uma **Lista de Ação Numerada** pronta para execução (lembrando,
quando houver edição de `.prw`/`.prx`/`.tlpp`, da reconversão obrigatória para
CP-1252) e pergunte ao usuário quais itens deseja aplicar.
