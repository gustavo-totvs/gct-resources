---
name: gct-qa-test-guide
description: >-
  Recomenda roteiros práticos de testes para o Q.A. (etapa de desenvolvimento,
  validação e T.A. — Teste de Aceitação) a partir da análise produzida pelo MARIO
  em `.specs/mario/{ISSUE}/` (ou do JIRA + diff da branch), priorizando os itens
  essenciais da correção, variações de borda da causa raiz e pontos de raio de
  impacto. Consulta o banco de dados SQL Server local (somente leitura) para
  identificar registros e massa de dados reaproveitável no T.A., e gera passo a
  passo operacional no TOTVS Protheus com caminho completo no menu (confirmado
  via arquivos `.xnu` ou MCP `totvs-protheus-mcp`), pré-requisitos (`SX6`,
  cadastros e `SX1`), forma de preenchimento dos campos das rotinas (aba,
  campo, valor e ação) e resultado esperado verificável. Somente leitura por
  padrão: nunca altera código-fonte, nunca modifica dados no banco, nunca
  compila e nunca commita. Use quando o usuário disser: recomendar testes para
  o QA, roteiro de teste para QA, guia de testes do mario, como testar essa
  issue no protheus, passo a passo para o QA testar, checklist de testes do QA,
  o que o QA precisa testar, massa de dados para T.A., gct-qa-test-guide.
license: MIT
metadata:
  domain: Protheus
  maintainer: Engenharia Protheus - Gestão de Contratos / Gestão de Receitas
  author: gustavo.sordi@totvs.com.br
  version: '1.0.0'
  category: Testing / QA Guidance
  depends-on: mario
---

# GCT QA Test Guide — Roteiro Prático de Testes para Q.A. no Protheus

Transforma a análise técnica e de negócio do MARIO em um **roteiro operacional
executável no SmartClient/Protheus**, garantindo que o Q.A. (ou o Dev na Fase 4
— Validação) teste exatamente os **itens essenciais** sem depender de adivinhação.

> **Diferença para `gct-tests`:** a skill `gct-tests` gera a documentação formal
> do Kanoah e o script automatizado AdvPR. A `gct-qa-test-guide` orienta o
> **teste manual guiado na interface do Protheus**, cobrindo navegação de menu,
> pré-requisitos, preenchimento de campos e verificação de resultado.

---

## Escopo e garantias

- **Somente leitura por padrão:** exibe o roteiro diretamente no chat. Só grava
  arquivo (`.specs/mario/{ISSUE}/qa-test-guide.md`) quando o usuário pedir
  explicitamente para salvar.
- **Nunca altera código-fonte**, nunca modifica registros no banco de dados
  (consultas SQL são estritamente `SELECT` somente leitura), nunca compila,
  nunca executa rotinas e nunca commita.
- **Zero invenção de metadados Protheus:** nunca invente caminho de menu, nome
  de campo (`SX3`), tabela (`SX2`), parâmetro (`SX6`), grupo de perguntas (`SX1`)
  ou opção de combo. Tudo deve ser confirmado nas fontes de verdade abaixo.

---

## Fluxo de execução

```
1. COLETAR ANÁLISE  →  2. SELECIONAR ITENS  →  3. CONFIRMAR MENU/CAMPOS  →  4. MASSA SQL (T.A.) →  5. ENTREGAR ROTEIRO
   .specs/mario/          essenciais + borda       .xnu + fonte + MCP         SELECT local        template operacional
   (ou JIRA + diff)       + raio de impacto        (sem suposição)            reaproveitável      (menu + campos + massa)
```

### Passo 1 — Coletar a análise da issue

1. Normalize o código da issue (ex.: `DTEXPRO-6805`, `GCT-1234`). Se não for
   informado, identifique pela branch atual ou pergunte ao usuário.
2. Procure os artefatos do MARIO em `.specs/mario/{ISSUE}/` e leia os que
   existirem:
   - `business-refinement.md` — regra de negócio, cenário do usuário e critérios
     de aceite.
   - `bug-spec.md` — comportamento errado vs. esperado e passos de reprodução.
   - `rca.md` — **fonte principal** para causa raiz, correção aplicada,
     condições de disparo e **raio de impacto** (outras rotinas, gatilhos,
     `MsExecAuto`, pontos de entrada).
   - `test-case.md` — cenário principal já mapeado (para alinhar, não duplicar
     esforço).
   - `side-findings.md` — ressalvas ou pontos de atenção adicionais.
3. **Se `.specs/mario/{ISSUE}/` não existir** (ex.: uso durante desenvolvimento
   avulso): consulte o JIRA via `get-jira-issue` (MCP
   `totvs-produtos-solucoes-cross-mcp`) e analise `git diff` da branch atual em
   relação à base (`master`/`main`). Avise ao usuário que o roteiro foi montado
   sem os artefatos do MARIO.

### Passo 2 — Selecionar os itens essenciais para teste

Priorize os cenários em ordem de criticidade, evitando listas genéricas ou
redundantes:

| Prioridade | Categoria | O que cobrir |
| --- | --- | --- |
| **1 — Essencial** | Cenário principal | Reprodução exata do fluxo corrigido ou implementado, validando que o erro não ocorre mais e o resultado esperado acontece. |
| **2 — Essencial** | Condições da causa raiz | Variações que acionam o trecho alterado no `rca.md` (ex.: tipo de contrato, filial, moeda, parâmetro `SX6`, flag ou estado de registro). |
| **3 — Regressão** | Raio de impacto | Fluxos vizinhos ou rotinas consumidoras apontadas no `rca.md` (ex.: inclusão manual vs. `MsExecAuto`, gatilho `SX7`, rotina chamadora). |
| **4 — Negativo** | Validação / Bloqueio | Quando a correção envolve regra de bloqueio (`Help`, `MsgAlert`, validação MVC), confirmar que o sistema impede a operação inválida com a mensagem correta. |

### Passo 3 — Confirmar menu, rotina, campos e parâmetros (obrigatório)

Antes de redigir cada cenário, confirme no ambiente/código **como o Q.A. chega e
preenche** a rotina:

1. **Caminho no menu (`.xnu` / TDN):**
   - Busque o nome da rotina (ex.: `CNTA300`, `CNTA121`) nos arquivos `.xnu` do
     workspace (ou repositórios de menu configurados).
   - Se não encontrar `.xnu` localmente, consulte a documentação oficial via MCP
     `totvs-protheus-mcp` (`language-system-docs-search`).
   - Se não for possível confirmar com certeza, escreva exatamente:
     `[Caminho de menu não localizado no .xnu/TDN — confirmar no ambiente]`.
2. **Campos, abas, grids e opções:**
   - Leia o fonte da rotina alterado/afetado para identificar o modelo MVC
     (`FWFormModelStruct`, `ViewDef`, abas/pastas), campos obrigatórios ou
     relevantes e títulos/combos reais.
   - Consulte o dicionário via `totvs-protheus-mcp` (`get-dictionary-table`)
     para obter os nomes exatos dos campos (`XX_CAMPO`), descrição em tela e
     opções válidas de lista/combo quando necessário.
3. **Parâmetros (`SX6`) e Perguntas (`SX1`):**
   - Se a regra depender de `SuperGetMV`/`GetMV` ou `Pergunte(...)`, cite o
     nome exato do parâmetro ou grupo de perguntas e qual valor configurar antes
     de iniciar o teste.

### Passo 4 — Consultar massa de dados no SQL Server local (para T.A.)

Para acelerar a execução na etapa de **T.A. (Teste de Aceitação)**, verifique se
já existem registros na base SQL Server local que possam ser reaproveitados pelo
Q.A. em vez de cadastrar tudo do zero:

1. **Identifique o acesso disponível:** utilize um servidor MCP de SQL Server
   configurado ou CLI/PowerShell local (`sqlcmd` / `Invoke-Sqlcmd`) com a
   configuração já existente no ambiente. Nunca invente credenciais nem tente
   contornar restrições de acesso.
2. **Consulte estritamente em modo leitura (`SELECT TOP N`):**
   - Confirme antes o nome físico da tabela no ambiente (ex.: `{ALIAS}{EMPRESA}0`
     ou via `RetSqlName` / `SX2`).
   - Filtre sempre registros ativos (`D_E_L_E_T_ = ' '`) e considere `XX_FILIAL`
     conforme o modo de compartilhamento da tabela.
   - Busque registros que atendam exatamente às pré-condições de cada cenário
     (ex.: status, tipo, parâmetro ou vínculo com tabelas filhas).
   - **Proibido** executar `INSERT`, `UPDATE`, `DELETE`, `EXEC` com efeito
     colateral ou qualquer comando DDL.
3. **Se o SQL Server local não estiver acessível ou não houver conexão
   configurada:** não bloqueie o roteiro. Informe explicitamente a
   indisponibilidade, forneça as queries `SELECT` sugeridas (com os filtros
   necessários) para o Q.A. rodar no ambiente dele e descreva o cadastro mínimo
   caso precise criar massa nova.

### Passo 5 — Montar e entregar o roteiro

Estruture a resposta seguindo exatamente o template em
[references/qa-guide-template.md](references/qa-guide-template.md).

Regras de redação para o Q.A.:

- Escreva em **português do Brasil**, com verbos no imperativo direto
  (*"Acesse...", "Preencha...", "Clique em...", "Verifique..."*).
- Para cada campo citado, informe o **nome técnico** (`XX_CAMPO`) e, quando
  confirmado no dicionário/fonte, o **rótulo em tela** entre parênteses, além do
  **valor recomendado** e o **motivo** quando não for óbvio.
- Separe claramente **O que fazer (Passo a passo)** de **Resultado esperado**.
- Ao final, inclua uma seção curta **Evidências recomendadas para anexar na
  issue** (ex.: print da tela, mensagem, registro gravado ou log).
