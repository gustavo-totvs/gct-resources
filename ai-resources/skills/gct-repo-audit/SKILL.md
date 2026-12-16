---
name: gct-repo-audit
description: >-
  Audita a qualidade, o consumo de contexto e a prontidão para agentes Kiro de
  repositórios de skills (`gct-resources`) ou de módulos TOTVS Protheus
  (`AGENTS.md`, `.kiro/steering/*.md`, `.kiro/skills/**` e documentação
  técnica). Mede o volume de texto sempre ativo, detecta caminhos/comandos
  defasados ou contraditórios, classifica instruções em prosa redundante,
  mecanicamente verificáveis (candidatas a script/validador) ou julgamento
  irredutível, e propõe enxugamento seguro sem remover salvaguardas
  operacionais antes que exista verificação automática real. Use quando o
  usuário disser: auditar repositório para agentes, enxugar prosa das skills e
  steerings, revisar saúde das steerings, no-prose, check agent compatibility,
  auditar consumo de contexto, gct-repo-audit.
license: MIT
metadata:
  domain: Protheus
  maintainer: Engenharia Protheus - Gestão de Contratos / Gestão de Receitas
  author: gustavo.sordi@totvs.com.br
  version: '1.0.0'
  category: Governance / Agent Readiness Audit
---

# GCT Repo Audit — Auditoria de Prontidão para Agentes e Higiene de Contexto

Mantém os arquivos de instrução de agentes (`AGENTS.md`, `.kiro/steering/*.md` e
`SKILL.md`) enxutos, verdadeiros e apoiados em verificações mecânicas, evitando
que instruções longas, repetidas ou desatualizadas degradem a precisão do MARIO
e consumam janela de contexto à toa.

> **Posição no fluxo do MARIO:** meta-skill de governança, executada
> periodicamente **fora** do fluxo de resolução de issues (sobre o
> `gct-resources` ou sobre repositórios de módulos Protheus).

---

## Regras de segurança

- **Somente leitura no diagnóstico inicial:** nunca apague regras, steerings ou
  seções de `AGENTS.md`/`SKILL.md` sem antes apresentar o inventário e receber
  aprovação explícita do usuário.
- **Proteção de salvaguardas operacionais:** nunca proponha excluir uma proibição
  de segurança ou governança (ex.: *"nunca faça push em main"*, *"nunca altere
  dicionário sem RCA"*, *"converta para CP-1252"*) com base em um script que
  ainda não existe. A prosa só sai **depois** que a trava mecânica estiver
  implementada e comprovadamente falhando diante da violação.

---

## Fluxo de execução

### 1. Inventariar superfície voltada a agentes e medir peso de contexto

1. Liste todos os arquivos de instrução no escopo:
   - **Sempre ativos no contexto:** `AGENTS.md`, `.kiro/steering/*.md`, regras
     globais locais ao workspace.
   - **Carregados por gatilho (divulgação progressiva):** `SKILL.md` (deve ser
     enxuto e focado em fluxo/decisão) versus `references/*.md` (detalhamento sob
     demanda).
2. Registre a contagem de linhas e bytes de cada arquivo sempre ativo e de cada
   `SKILL.md` que ultrapasse ~250 linhas (candidato a mover templates/tabelas
   extensas para `references/`).

### 2. Auditar prontidão e confiabilidade factual (Agent Compatibility)

Verifique mecanicamente no repositório:

- **Caminhos, scripts e referências fantasma:** todo caminho, script, pasta ou
  link citado nas instruções realmente existe no workspace?
- **Contradições entre steerings e skills:** há duas steerings (ou `README.md`
  vs. `AGENTS.md`) dando instruções conflitantes para a mesma tarefa (encoding,
  pasta de testes, servidor/tool MCP)?
- **Loop de validação disponível:** existe comando determinístico rápido para o
  agente validar suas próprias edições (como `scripts/Validate-Repository.ps1`)?

### 3. Classificar a prosa ("No-Prose Pass")

Avalie afirmações e seções relevantes em três categorias:

1. **Prosa morta ou duplicada:** repete exatamente o que um validador já bloqueia
   com mensagem autoexplicativa, ou repete o mesmo parágrafo em 3 arquivos
   diferentes.
2. **Mecanicamente verificável (ainda em prosa):** regras objetivas de formato,
   nomenclatura, frontmatter, links ou presença de seções que poderiam virar
   checagem em PowerShell/script.
3. **Julgamento irredutível / Salvaguarda operacional:** critérios de decisão
   técnica e limites de segurança que dependem de interpretação contextual —
   devem permanecer, porém redigidos de forma direta e no arquivo certo (na
   skill específica em vez do arquivo raiz sempre ativo, sempre que possível).

### 4. Entregar relatório de auditoria

Apresente:

1. **Placar de Saúde & Contexto:** tabela com arquivos sempre ativos (bytes /
   linhas), falhas factuais encontradas (caminhos quebrados, contradições) e
   oportunidades de divulgação progressiva.
2. **Candidatos à Automação:** regras hoje em prosa que podem virar checagem
   determinística.
3. **Proposta de Poda Segura:** cortes ou realocações (`SKILL.md` →
   `references/`) com estimativa de economia de bytes/linhas, aguardando
   aprovação humana antes de aplicar qualquer edição.
