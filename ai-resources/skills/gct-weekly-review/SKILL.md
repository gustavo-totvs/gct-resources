---
name: gct-weekly-review
description: >-
  Gera uma síntese executiva e rastreável das entregas realizadas no repositório
  em um período (última semana, sprint ou intervalo informado), por autor ou de
  todo o squad, a partir exclusivamente do histórico real de commits e diffs do
  Git. Extrai chaves de issues JIRA citadas nos commits e classifica o trabalho
  em Manutenção/Bugfix, Automação de Testes (Kanoah/AdvPR), Débito
  Técnico/Performance e Evoluções. Somente leitura: nunca altera arquivos nem
  cria commits. Use quando o usuário disser: resumo semanal de entregas, o que
  eu entreguei essa semana, resumo da sprint para daily ou review, weekly
  review, what did i get done, levantamento de commits do período,
  gct-weekly-review.
license: MIT
metadata:
  domain: Protheus
  maintainer: Engenharia Protheus - Gestão de Contratos / Gestão de Receitas
  author: gustavo.sordi@totvs.com.br
  version: '1.0.0'
  category: Productivity / Delivery Synthesis
---

# GCT Weekly Review — Síntese Semanal e de Sprint a partir do Histórico Git

Consolida em segundos o que foi efetivamente entregue por um desenvolvedor ou
pelo squad (Gestão de Contratos / Gestão de Receitas) para **Sprint Review,
status semanal, 1:1 ou retrospectiva**, apoiando cada item em commits reais e
chaves de issues rastreáveis.

> **Posição no fluxo do MARIO:** utilitário paralelo de visibilidade do time,
> totalmente independente do fluxo por issue e sempre **somente leitura**.

---

## Guardrails

- **Somente leitura:** nunca edita arquivos, nunca faz fetch/push forçado e
  nunca inventa entregas fora do histórico real do Git.
- **Evidência estrita em commits e diffs:** se um commit tiver mensagem genérica
  (ex.: `"ajustes"` ou `"fix"`), inspecione `git show --stat <sha>` antes de
  classificá-lo, em vez de adivinhar o conteúdo.

---

## Fluxo de execução

### 1. Definir filtro de autor e janela de tempo

1. **Período:** use o intervalo pedido pelo usuário (ex.: `"últimos 14 dias"`,
   `"desde 2026-12-01"`). Se não especificado, use os **últimos 7 dias**
   (`--since="7 days ago"`).
2. **Escopo de autoria:**
   - Se o usuário pediu *"o que **eu** fiz / entreguei"*: obtenha `git config
     user.email` (e `user.name`). Se não estiver configurado no repositório,
     pergunte qual autor filtrar antes de prosseguir.
   - Se o usuário pediu o resumo **do squad / repositório**: colete todos os
     autores no período sobre o contexto da branch principal (`master`/`main`)
     ou `--all` quando pedido para incluir branches em andamento.
3. Exclua commits puros de merge (`--no-merges`) para não contar entregas em
   duplicidade.

### 2. Coletar e enriquecer os dados

1. Execute `git log --no-merges --since="<período>" --pretty=format:"%h|%ad|%an|%s" --date=short`.
2. Para grupos de commits sobre a mesma issue ou rotina, consolide-os em **uma
   única entrega lógica** (evitando listar 5 commits intermediários da mesma
   branch como 5 entregas distintas).
3. Extraia automaticamente chaves de issues mencionadas nas mensagens ou nomes
   de arquivo (ex.: `DTEXPRO-*`, `DFCONT-*`, `GCT-*`, `DSERCTR-*`) e identifique
   rotinas/artefatos tocados (`--stat` quando necessário).

### 3. Entregar a síntese executiva

Formate o resumo em Português do Brasil, enxuto e pronto para compartilhar:

1. **Cabeçalho do Período:** intervalo analisado, filtro (autor ou squad) e
   volume consolidado (commits analisados → entregas agrupadas).
2. **Destaques Principais (3 a 6 bullets):** uma linha objetiva por entrega
   relevante, iniciando pela chave da issue (quando houver) e rotina/recurso
   afetado, seguida do impacto técnico/funcional real.
3. **Distribuição por Natureza do Trabalho:**
   - **Manutenção / Bugfix:** correções funcionais em rotinas Protheus.
   - **Qualidade & Automação de Testes:** novos casos Kanoah (`CTxxx.md`),
     scripts AdvPR (`TestCase.PRW`) ou roteiros de T.A.
   - **Performance & Débito Técnico:** otimizações SQL/Smart View, refatorações,
     documentação ou ferramentas/skills internas.
   - **Evoluções / Novas Funcionalidades:** recursos líquidos novos entregues.
