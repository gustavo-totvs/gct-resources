# Changelog

Todas as mudanças relevantes deste projeto são registradas neste arquivo.

O formato segue [Keep a Changelog](https://keepachangelog.com/pt-BR/1.1.0/) e o
versionamento segue [Semantic Versioning](https://semver.org/lang/pt-BR/).
As datas das versões publicadas usam o formato mensal `YYYY-MM`.

## [Não publicado]

### Modificado

- `AGENTS.md`: enxugada prosa redundante de raiz, corrigido o caminho legado
  `skills/*/SKILL.md` para `ai-resources/skills/*/SKILL.md`, adicionada a seção de
  validação automatizada com a tabela de regras impostas por `Validate-Repository.ps1`
  e incluída a obrigatoriedade de atualizar `docs/fluxo-processo-gct.excalidraw` em
  toda modificação do projeto.
- `README.md`: adicionada seção `Validação do repositório` com o comando do validador.
- Skill `mario` (1.3.0) e agente `MARIO Agent` (`mario.agent.md` e `mario.json`): a fase 2
  passa a exigir análise explícita de raio de impacto no `rca.md` (fato central de
  segurança com grau de certeza estática e checagem de acoplamentos Protheus além de
  busca textual); a fase 5 ganha protocolo próprio de revisão adversarial e validação de
  raio de impacto; e o fluxo de apoio passa a aplicar diretrizes de higiene textual
  contra vícios de IA no parecer técnico e na sugestão de resposta.
- Skill `advpl-tlpp-performance-analysis` (1.2.0): incorporado checklist de validação
  empírica de medições (limitador físico nomeado, teto de ganho pela Lei de Amdahl,
  paridade de aquecimento de cache do SGBD, confirmação de linhas emitidas sem erro e
  veredito explícito de medição inconclusiva) no pipeline, em `prerequisites.md` e em
  `perf-analysis-template.md`.
- Skill `gct-pr-text` (1.2.0): ampliadas as diretrizes de redação técnica e higiene
  textual contra vícios de IA (voz ativa com sujeito técnico explícito, uma ideia por
  frase, condição antes do efeito e eliminação de gerúndios finais vazios e vocabulário
  artificial) no corpo do PR e no bloco de check-in do TFS.
- Skill `gct-sdd` (1.1.0): adicionada a seção `Trilha de decisões e evidências` ao
  `rca.md` (e `spec.md`), com auditoria bloqueante dos ponteiros `arquivo:linha` antes
  do commit e destaque de pontos de atenção para revisão humana no relatório consolidado.
- Referências de MCP atualizadas nas skills `mario`, `gct-sdd`, `gct-tests`, `gct-pr-text` e
  `advpl-tlpp-performance-analysis`, nos agentes `mario` e no `AGENTS.md`: o servidor
  `advpl-tlpp-mcp-docs` passa a ser `totvs-protheus-mcp` (`get-jira-issue` é do
  `totvs-produtos-solucoes-cross-mcp`), `code-search` virou `source-code-search` e
  `get-code-chunks` virou `get-source-symbol`/`get-source-file`.
- `gct-tests`: campos do `get-jira-issue` corrigidos para `issue_type` e `comments`.
- `gct-sdd`: documentados os parâmetros `include_*` do `get-jira-issue` e o download de anexos.

### Adicionado

- Skill `protheus-business-explainer` (1.0.0) — explica em linguagem simples e com
  exemplo prático a motivação funcional, contábil, fiscal e legal de fluxos e regras de
  negócio do Protheus (GCT, Gestão de Receitas, Compras `SIGACOM` e Gestão de Compras
  Públicas `SIGAGCP`), embasada em TDN (`product-docs-search`), legislação
  (`legislation-docs-search`), dicionário e código (`references/business-explanation-template.md`).
  `README.md` e `docs/fluxo-processo-gct.excalidraw` atualizados.
- Skill `gct-qa-test-guide` (1.0.0) — recomenda roteiros práticos de testes para o
  Q.A. (desenvolvimento, validação e T.A.) a partir da análise do MARIO
  (`.specs/mario/{ISSUE}/` ou JIRA + diff), consultando o SQL Server local (somente
  leitura) para identificar massa de dados reaproveitável e detalhando itens
  essenciais, variações de borda, raio de impacto, caminho completo no menu
  (`.xnu`/TDN), preenchimento de campos e resultado esperado, com template em
  `references/qa-guide-template.md`. `README.md` atualizado.
- Script `scripts/Validate-Repository.ps1` — validador determinístico do repositório e
  sincronizador de agentes (`-SyncAgents`), impondo mecanicamente frontmatters e SemVer
  das skills, gatilhos `Use quando...`, ausência de arquivos órfãos em `references/` e
  `scripts/`, paridade `<nome>.agent.md` ↔ `<nome>.json`, proibição de `allowedTools` no
  Kiro, integridade de links Markdown, bloqueio de servidores/tools MCP depreciados e
  sincronia com `README.md` e `CHANGELOG.md`.
- Skill `advpl-tlpp-how-why` (1.0.0) — investigação somente leitura de código AdvPL/TLPP
  em três modos: funcionamento em runtime e decisão de camadas (`COMO`, com
  `references/runtime-exploration.md`), arqueologia histórica cruzando `git log -L/-S`,
  `git blame`, issues/changesets do JIRA e TDN com separação entre fato registrado,
  inferência e ausência de registro (`POR QUÊ`, com
  `references/historical-archaeology.md`), e explicação didática progressiva combinando os
  dois (`COMPLETO`). `README.md` atualizado.
- Skill `advpl-tlpp-blast-radius` (1.0.0) — análise avulsa de raio de impacto e revisão
  adversarial em AdvPL/TLPP (pré-alteração sobre símbolo/provider ou pós-alteração sobre
  diff/branch), com escada de certeza estática, catálogo de acoplamentos invisíveis ao
  `grep` no Protheus (`references/protheus-hidden-couplings.md`) e protocolo de
  interrogatório adversarial com filtro de sobrevivência em `arquivo:função:linha`
  (`references/adversarial-review.md`). `README.md` atualizado.
- Reference `ai-resources/skills/mario/references/phase-5-code-review.md` na skill
  `mario`, detalhando o protocolo da fase 5 (enquadramento de intenção, revisão
  adversarial com filtro de evidência em `arquivo:função:linha` e validação do raio de
  impacto). `README.md` atualizado com o novo arquivo na árvore de estrutura.
- `CHANGELOG.md` na raiz do repositório, para registrar o histórico de mudanças.
- `AGENTS.md` com as instruções de agente deste repositório: escopo (repositório de
  skills, sem código de produto), idioma, estrutura, convenções de autoria de skills,
  precisão de conteúdo e manutenção de `README.md` e `CHANGELOG.md`.
- Skill `gct-sdd` — orquestra em paralelo a documentação de múltiplas issues do JIRA,
  criando `bug-spec.md` e `rca.md` em branches isoladas, uma por issue.
- Skill `gct-tests` — cria caso de teste de regressão (Kanoah / Adaptavist) e script
  AdvPR a partir de uma issue do módulo Gestão de Contratos (SIGAGCT).
- Skill `advpl-tlpp-performance-analysis` — análise comparativa de performance entre
  relatório legado (AdvPL/TLPP) e Smart View / TReports, a partir de LogProfiler e
  plano de execução da query do objeto de negócio.
- Skill `gct-pr-text` — redige o texto do Pull Request a partir das alterações da
  branch atual em relação à master, incluindo o resumo para check-in no TFS.
- Skill `mario` — conduz a resolução de uma issue de manutenção (bug) do Protheus em
  6 fases, executando refinamento de negócio, refinamento técnico e codificação com
  aprovação humana ao final de cada fase, gravando todos os artefatos em
  `.specs/mario/{ISSUE}` e delegando às skills `advpl-tlpp-sdd`, `gct-tests`,
  `tdn-technical-doc-writer` e `gct-pr-text`.
- Pasta `agents/` na raiz, novo tipo de recurso do repositório, com o agente
  `mario.agent.md` (identidade, fluxo das 6 fases e gates). A instalação é manual,
  por cópia para `.kiro/agents/` do repositório alvo, porque a extensão Dex
  sincroniza somente a pasta `skills`.
- `agents/mario.json` — versão em JSON do agente MARIO Agent, formato exigido pelo
  Kiro, equivalente ao `mario.agent.md` (campos `name` e `description` mais o corpo
  Markdown no campo `prompt`).
- Steering `mario-agent-sync` (em `.kiro/steering/`) instruindo a manter
  `mario.agent.md` e `mario.json` sempre sincronizados na mesma tarefa.
- Documento `docs/protheus-ia.excalidraw` com o fluxo de uso do Dex.
- Fluxo de apoio na skill `mario` (1.2.0), para issues de issuetype `Apoio` e
  `Apoio - Cliente`: 2 fases, cada uma com gate humano, sem alterar código-fonte.
  A fase 1 gera `support-request.md` (o que foi entendido, o que não foi entendido,
  dúvidas ao usuário e, só quando o código-fonte não basta, uma seção de testes a
  serem feitos no sistema); a fase 2 gera `support-response.md` (parecer técnico e
  a seção "Sugestão de resposta" em tom de e-mail corporativo pouco formal e
  amigável). Reference nova `references/flow-support.md`. As skills de bug não são
  bloqueantes neste fluxo, e o MARIO nunca publica a resposta no JIRA nem por
  e-mail.

### Modificado

- `README.md`: catálogo de skills e árvore de estrutura atualizados para incluir
  `advpl-tlpp-performance-analysis` e `gct-pr-text`.
- `README.md`: seção de agentes, skill `mario` no catálogo, pasta `agents/` na árvore
  de estrutura e instruções de instalação do agente.
- Skill `gct-pr-text` (1.1.0): a gravação do texto do PR em arquivo, quando pedida
  explicitamente, deixa de ser contrariada pela tabela de escopo e pelo checklist
  final — o arquivo passa a ser adicional à entrega no chat, não substituto dela.
- Agente renomeado de `MARIO` para `MARIO Agent` no `mario.agent.md` e no
  `mario.json`, para que o agente tenha nome distinto da skill `mario`. `README.md`
  atualizado (catálogo de agentes, árvore de estrutura e instalação).
- Skill `mario` (1.1.0): passa a ler as steerings do repositório alvo
  (`.kiro/steering/*.md`) no preflight, classificá-las por `inclusion` (antecipando
  as `fileMatch`), extrair as regras concretas para a nova seção "Steerings
  aplicáveis" do `mario.status.md` e repassá-las às skills delegadas (`gct-tests`,
  `advpl-tlpp-sdd`, `tdn-technical-doc-writer`) em bloco de regras que prevalece
  sobre os defaults delas. A declaração do `ancestor_id` no `technical-doc.md`
  passou a ser condicional: resolvido pela convenção quando uma steering o fixa, só
  pendência quando nenhuma steering resolve o valor.
- Skill `mario` (1.2.0): deixa de ser exclusiva de manutenção (bug) e passa a
  escolher entre dois fluxos pelo issuetype do JIRA, decidido no preflight (novo
  item "Seleção do fluxo"). As seis fases viraram o "fluxo de manutenção"; o
  preflight de skills bloqueantes, a branch de trabalho e as delegações passaram a
  ser explicitamente escopados a esse fluxo; o `mario.status.md` ganhou a linha
  `Fluxo` e a árvore de artefatos passou a listar os arquivos de cada fluxo. A
  `description` do frontmatter e os gatilhos foram ampliados para cobrir apoio.
- Agente MARIO Agent (`mario.agent.md` e `mario.json`) atualizado em paralelo à
  skill: `description`, tabela de fluxos, pré-requisitos, proibições e acionamento
  passam a refletir os dois fluxos.

### Corrigido

- Paridade entre `ai-resources/agents/mario.agent.md` e `ai-resources/agents/mario.json`:
  restauradas no `.agent.md` as especificações de escopo por fluxo que estavam presentes
  apenas no `.json` desde a introdução do fluxo de apoio, regenerando o `.json` a partir
  de uma fonte única de verdade.
- Skill `gct-pr-text` (1.2.1): alinhadas a linha `Não faz` da tabela de escopo e o item
  final do checklist com a regra de gravação sob pedido explícito do usuário.
- Agente MARIO Agent (`mario.agent.md` e `mario.json`) não enxergava as ferramentas
  do MCP `advpl-tlpp-mcp-docs`, embora o servidor funcione no agente default. Como
  agente customizado, ele não herda os servidores do `mcp.json` sem declaração
  explícita. Adicionados os campos `includeMcpJson: true` e `tools: ["*"]` em ambos
  os formatos, mantendo a paridade. O auto-aprovar das tools do MCP continua vindo do
  bloco `autoApprove` do `mcp.json`, sem `allowedTools` no agente — esse campo fazia o
  Kiro deixar de listar o agente no IDE.
