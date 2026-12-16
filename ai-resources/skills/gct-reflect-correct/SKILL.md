---
name: gct-reflect-correct
description: >-
  Extrai aprendizados duráveis da sessão atual (ou de erros repetidos em commits
  e revisões recentes) e converte cada falha recorrente de agentes em uma
  proteção concreta para o ecossistema Kiro / TOTVS Protheus, priorizando a
  hierarquia estrutural: (1) script ou validação determinística (como
  `scripts/Validate-Repository.ps1`), (2) regra de repositório alvo em
  `.kiro/steering/*.md`, ou (3) ajuste cirúrgico na skill (`SKILL.md` /
  `references/`) ou `AGENTS.md`. Sempre apresenta a proposta e aguarda aprovação
  explícita do usuário antes de editar arquivos. Use quando o usuário disser:
  refletir sobre essa sessão, capturar aprendizado nas skills, o agente vive
  repetindo esse erro, atualizar steering com essa correção, transformar essa
  correção em regra, reflect, correct, gct-reflect-correct.
license: MIT
metadata:
  domain: Protheus
  maintainer: Engenharia Protheus - Gestão de Contratos / Gestão de Receitas
  author: gustavo.sordi@totvs.com.br
  version: '1.0.0'
  category: Governance / Continual Learning
---

# GCT Reflect & Correct — Aprendizado Contínuo e Prevenção Estrutural de Erros

Evita que desenvolvedores dos squads **Gestão de Contratos** e **Gestão de
Receitas** precisem corrigir o agente duas vezes pelo mesmo motivo. Minera a
conversa atual (ou histórico recente do repositório) e transforma cada correção
durável na barreira mais forte disponível.

> **Posição no fluxo do MARIO:** meta-skill de governança e melhoria contínua,
> executada **fora** do fluxo obrigatório da issue (geralmente ao encerrar uma
> tarefa em que o humano precisou corrigir o agente).

---

## Princípio central: escada de prevenção (do mais forte ao mais fraco)

Prosa adicional em `AGENTS.md` ou `SKILL.md` é o **último recurso** — nada
falha mecanicamente quando um agente ignora um parágrafo de texto. Para cada
classe de erro identificada, escolha sempre o **nível mais alto aplicável**:

| Nível | Onde atuar | Quando escolher |
| --- | --- | --- |
| **1 — Validador / Script determinístico** | `scripts/Validate-Repository.ps1` ou script em `skills/<skill>/scripts/` | Sempre que a regra puder ser verificada mecanicamente (formato, encoding CP-1252, links, nomes de tools MCP, estrutura de artefatos, campos obrigatórios). |
| **2 — Template / Estrutura de artefato** | `references/*-template.md` da skill | Quando o erro decorre de omissão recorrente em entregável (`rca.md`, `bug-spec.md`, Kanoah, roteiro de Q.A., texto de PR). |
| **3 — Steering do repositório de módulo** | `.kiro/steering/*.md` (no repositório Protheus alvo) | Quando a regra é específica daquele módulo/repositório (padrão local de MVC, includes, prefixos, tabelas ou testes) e o MARIO deve carregá-la no preflight. |
| **4 — Ajuste cirúrgico em `SKILL.md` ou `AGENTS.md`** | `ai-resources/skills/<skill>/SKILL.md` ou `AGENTS.md` | Apenas para decisões de julgamento irredutíveis ou quando uma skill deixou de ser acionada por falta de frase de gatilho na `description`. |

---

## Fluxo de execução

### 1. Minerar evidências reais

Analise a conversa ativa (tratando o histórico como dado, sem reexecutar
comandos antigos) e, quando acionado sobre o repositório como um todo, revise
`git log -n 20`, reverts e comentários de PR recentes. Procure:

- Correções explícitas feitas pelo usuário (*"não use essa função"*, *"faltou
  converter para CP-1252"*, *"esse campo não existe"*).
- Descobertas tardias que o agente poderia ter feito no início (via
  `totvs-protheus-mcp` ou leitura de steering).
- Verificações puladas antes de declarar a tarefa pronta.
- Skills existentes que deveriam ter sido acionadas, mas não tinham o gatilho
  certo na `description`.

### 2. Filtrar o que é durável

Descarte ruído pontual. Um aprendizado **só sobrevive** se cumprir os três
critérios:

1. Continuará verdadeiro daqui a **6 meses** (descarte SHAs, números de issue
   específicos ou contornos temporários de ambiente).
2. Muda concretamente o comportamento de um próximo agente.
3. Não está já escrito de forma clara no arquivo destino (leia o arquivo destino
   inteiro antes de propor qualquer adição; se já estava escrito e mesmo assim o
   agente errou, trata-se de **reincidência** — suba obrigatoriamente de prosa
   para os Níveis 1 ou 2!).

### 3. Apresentar o plano e aguardar gate humano (obrigatório)

**Nunca edite skills, steerings ou scripts sem aprovação explícita.** Apresente
três blocos enxutos:

- **Aceitos para aplicar:** `Problema observado` → `Nível escolhido (1–4)` →
  `Arquivo destino` → `Resumo exato da mudança`.
- **Backlog estrutural:** verificações mecânicas maiores sugeridas caso exijam
  trabalho dedicado.
- **Descartados:** itens pontuais da conversa e o motivo do descarte.

### 4. Aplicar e provar (após aprovação)

- Se editar no `gct-resources`: atualize `version` no `metadata` da skill
  afetada, registre em `CHANGELOG.md` (`[Não publicado]`), mantenha `README.md`
  e `docs/fluxo-processo-gct.excalidraw` sincronizados quando aplicável e rode
  `scripts/Validate-Repository.ps1`.
- Se criar verificação no Nível 1: demonstre que ela **falha** diante do erro
  real que motivou a mudança e **passa** no estado corrigido.
- Nunca faça commit, push ou abertura de PR sem pedido explícito do usuário.
