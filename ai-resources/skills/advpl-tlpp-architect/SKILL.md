---
name: advpl-tlpp-architect
description: >-
  Projeta a arquitetura de evoluções, novas funcionalidades, classes TLPP,
  rotinas MVC, endpoints REST ou objetos de negócio Smart View no TOTVS Protheus
  antes da escrita de código. Aplica o protocolo de simplificação de requisitos
  (questionar premissas, eliminar camadas/flags desnecessárias antes de
  otimizar), confirma APIs e dicionário via MCP `totvs-protheus-mcp`, esboça
  duas alternativas de assinaturas e fronteiras de responsabilidade e aguarda
  aprovação humana antes da implementação. Use quando o usuário disser:
  arquitetar essa feature, projetar essa rotina TLPP, desenhar essa classe ou
  API, como estruturar essa melhoria antes de codar, architect,
  advpl-tlpp-architect.
license: MIT
metadata:
  domain: Protheus
  maintainer: Engenharia Protheus - Gestão de Contratos / Gestão de Receitas
  author: gustavo.sordi@totvs.com.br
  version: '1.0.0'
  category: Architecture / Feature Design
---

# AdvPL/TLPP Architect — Desenho Arquitetural e Simplificação Pré-Código

Impede que evoluções e refatorações não triviais em AdvPL/TLPP travem no formato
errado por pular direto para a codificação. Questiona requisitos inflados,
elimina peças móveis desnecessárias e valida assinaturas e fronteiras com o
desenvolvedor **antes** de escrever a primeira linha de implementação.

> **Posição no fluxo do MARIO:** não se aplica a bugs simples de manutenção
> (onde vale a correção mínima do `rca.md`). Atua sob demanda em **melhorias,
> novas funcionalidades e refatorações estruturais** (ou como etapa prévia de
> design quando uma mudança exigir nova classe/API).

---

## Garantias

- **Para no esboço aprovado:** nunca sai codificando arquivos `.prw`/`.tlpp` na
  primeira resposta. O entregável inicial é o desenho comparativo para decisão.
- **Zero API inventada:** classes base do framework (`FWFormModelEvent`,
  `totvs.framework.treports.integratedprovider.IntegratedProvider`, annotations
  REST TLPP, etc.), tabelas e campos de dicionário devem ser confirmados no
  repositório alvo ou via MCP `totvs-protheus-mcp` (`language-system-docs-search`,
  `source-code-search`, `get-dictionary-table`).

---

## Fluxo de execução

### Passo 1 — Enxugar o requisito ("O Algoritmo", na ordem exata)

Antes de desenhar classes ou tabelas, passe o pedido pelos três filtros abaixo e
**nomeie explicitamente na resposta** o que foi questionado e o que foi cortado:

1. **Tornar o requisito menos ingênuo:** identifique premissas herdadas (*"o
   fonte antigo tinha um parâmetro para isso"*, *"talvez no futuro outro módulo
   use"*). Se uma exigência adiciona complexidade sem caso real confirmado na
   issue ou no negócio, questione-a abertamente.
2. **Eliminar etapas, flags e wrappers antes de projetar:** tente remover
   parâmetros booleanos de modo, tabelas intermediárias, classes *wrapper* de um
   único chamador ou compatibilidades especulativas. Nunca otimize nem abstraia
   algo que nem deveria existir.
3. **Simplificar o que sobreviveu:** cada estado (transação, workarea, cache,
   modelo MVC) deve ter **um único dono**, e cada operação deve ter **uma única
   porta de entrada canônica**.

### Passo 2 — Mapear as fronteiras reais no Protheus

1. Levante no código do repositório e no `totvs-protheus-mcp` quais rotinas,
   modelos MVC, providers, Pontos de Entrada, parâmetros `SX6` e tabelas `SX2` /
   `SX3` já são donos do domínio tocado.
2. Verifique as steerings locais em `.kiro/steering/*.md` (namespaces TLPP,
   nomenclatura de fontes, padrões de testes AdvPR e restrições de dicionário).

### Passo 3 — Esboçar 2 formatos candidatos e recomendar 1

Monte o esboço seguindo [references/design-sketch-template.md](references/design-sketch-template.md):

- **Opção A (Mais direta / menor superfície):** aproveita a estrutura canônica
  existente com o menor número de arquivos e conceitos novos.
- **Opção B (Desacoplada / extensível):** isola a responsabilidade em nova
  classe/serviço TLPP ou evento MVC quando o acoplamento no fonte legado seria
  prejudicial.
- Compare objetivamente: dono do estado, impacto em `IsBlind()`/`MsExecAuto`,
  testabilidade via AdvPR e custo de manutenção.
- Recomende **uma** opção e **pare no gate humano** aguardando aprovação (ou
  ajustes) antes de iniciar a implementação.
