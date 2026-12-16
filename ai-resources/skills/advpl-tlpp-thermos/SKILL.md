---
name: advpl-tlpp-thermos
description: >-
  Executa auditoria dupla e rigorosa (modo Thermos) sobre as alterações de uma
  branch ou diff em AdvPL e TLPP do TOTVS Protheus, combinando duas lentes
  independentes: (1) Corretude, segurança e riscos operacionais Protheus
  (transações, workareas, locks RecLock/MsUnlock, SQL injection em TcGenQry /
  Embedded SQL, modo IsBlind/MsExecAuto e regressões de contrato) e (2)
  Manutenibilidade severa contra degradação estrutural em fontes legados
  (crescimento de condicionais espaguete, inflação de funções gigantes, flags
  ad-hoc, vazamento de camada MVC/provider e violação de complexidade
  SonarQube). Somente leitura: nunca altera código, nunca compila e nunca
  commita. Use quando o usuário disser: rodar thermos, auditoria thermos,
  thermo-nuclear review, revisão profunda de manutenibilidade, auditar qualidade
  e segurança dessa branch, deep review dessa branch, advpl-tlpp-thermos.
license: MIT
metadata:
  domain: Protheus
  maintainer: Engenharia Protheus - Gestão de Contratos / Gestão de Receitas
  author: gustavo.sordi@totvs.com.br
  version: '1.0.0'
  category: Code Review / Maintainability & Security Audit
---

# AdvPL/TLPP Thermos — Auditoria Dupla de Corretude/Segurança e Manutenibilidade

Conduz uma revisão profunda e sem concessões sobre o diff de uma branch Protheus,
avaliando simultaneamente **o que pode falhar ou abrir brecha em produção** e
**o quanto a mudança degrada (ou simplifica) a saúde estrutural do fonte**.

> **Posição no fluxo do MARIO:** opcional / sob demanda na **Fase 5 (Code
> Review)** para PRs médios/grandes, refatorações ou alterações em rotinas
> legadas críticas, complementando a revisão adversarial padrão.

---

## Garantias

- **Somente leitura:** nunca edita arquivos, nunca compila, nunca executa
  rotinas e nunca cria commits.
- **Zero achismo:** todo apontamento exige evidência concreta em
  `arquivo:função:linha` e consulta ao código real (ou ao MCP
  `totvs-protheus-mcp` para funções/dicionário fora do repositório). Apontamentos
  hipotéticos sem rastro são descartados antes da síntese.

---

## Fluxo de execução

1. **Delimitar o escopo:** obtenha o diff da branch atual contra a base
   (`git diff master...HEAD` ou `main...HEAD`, somado ao working tree) ou os
   arquivos indicados pelo usuário, lendo o corpo completo das funções tocadas
   para não julgar linhas fora de contexto.
2. **Executar as duas lentes de auditoria** (em subagentes paralelos somente
   leitura quando o ambiente suportar, ou em duas passagens independentes antes
   da síntese):
   - **Lente A — Corretude, Segurança e Operação Protheus:**
     - Vazamento de `GetArea()`/`RestArea()`, ponteiro desposicionado em loop
       `DbSkip()`, ou ausência de `MsUnlock()` em todos os caminhos após
       `RecLock()`.
     - Desbalanceamento de `Begin Transaction` / `DisarmTransaction()` /
       `End Transaction` ou interface visual (`MsgInfo`, `Help` bloqueante)
       dentro de transação ou sem guarda `IsBlind()` em fluxos `MsExecAuto`.
     - Concatenação insegura de parâmetros externos em `TcGenQry`,
       `FWPreparedStatement` ou filtros SQL sem bind/sanitização.
     - Quebra de assinatura pública, retorno esperado por Ponto de Entrada ou
       contrato de modelo MVC / objeto de negócio Smart View.
   - **Lente B — Manutenibilidade Severa (Code Judo):**
     - Aplique integralmente a rubrica em
       [references/maintainability-rubric.md](references/maintainability-rubric.md).
     - Identifique crescimento de condicionais espaguete, funções/arquivos
       ultrapassando limites saudáveis, flags booleanas ad-hoc e oportunidades de
       *code judo* (reorganizar para eliminar ramos inteiros sem mudar o
       comportamento externo, respeitando o escopo da issue).
3. **Sintetizar e desduplicar:**
   - Cruze os achados das duas lentes. Achados apontados por ambas sobem de
     prioridade.
   - Separe claramente o que cabe na **alteração mínima da issue atual** do que
     deve ser registrado como **débito técnico / `side-findings.md`** (para não
     incentivar refatoração fora de escopo em bugfix).

---

## Formato do relatório

1. **Veredito Unificado:** `APROVADO`, `APROVADO COM RESSALVAS ESTRUTURAIS` ou
   `BLOQUEADO` (em 1–2 frases diretas).
2. **Achados Críticos — Corretude & Segurança (Lente A):** lista priorizada com
   `arquivo:função:linha`, cenário concreto de falha e correção mínima.
3. **Achados Estruturais — Manutenibilidade & Code Judo (Lente B):** lista
   priorizada com `arquivo:função:linha`, por que degrada o fonte e qual
   simplificação estrutural elimina a complexidade (indicando se cabe no PR
   atual ou em `side-findings.md`).
4. **Incertezas remanescentes:** apenas o que depende de dicionário/ambiente não
   visível estaticamente.
