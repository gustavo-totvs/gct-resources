# GCT Resources — Instruções para agentes

Este repositório **não contém código de produto**: versiona **skills e agentes**
(Markdown/JSON) consumidos pelo Kiro nos squads **Gestão de Contratos** e **Gestão
de Receitas** (Engenharia Protheus — TOTVS), além de scripts de apoio e documentação.
Nenhuma tarefa aqui compila, executa ou publica software Protheus.

> Convenções de código AdvPL/TLPP (dicionário, MVC, Smart View, SonarQube,
> compilação) pertencem aos repositórios de módulo. Quando uma skill gerar código
> AdvPL/TLPP, carregue essas convenções no próprio `SKILL.md` ou em `references/`.

## Idioma

Português do Brasil em todo conteúdo: skills, documentação, mensagens de commit,
respostas no chat e revisões. Exceção: identificadores técnicos (nomes de funções,
classes, tabelas, campos, parâmetros) e termos de programação, que permanecem na
forma original.

## Estrutura do repositório

```
ai-resources/
├── skills/<nome-da-skill>/
│   ├── SKILL.md          # obrigatório — frontmatter + corpo da skill
│   ├── references/*.md   # opcional — conteúdo carregado sob demanda
│   └── scripts/*         # opcional — scripts determinísticos de apoio
└── agents/
    ├── <nome>.agent.md   # frontmatter YAML + corpo em Markdown
    └── <nome>.json       # formato JSON equivalente do agente
docs/                 # diagramas e material de apoio
scripts/
└── Validate-Repository.ps1  # lint determinístico e sincronizador de agentes
.specs/dex/           # uso exclusivo das skills dex-spec-manage / dex-spec-plan
.dex/sync.json        # fontes de skills sincronizadas pela extensão Dex
```

`.kiro/agents` e `.kiro/skills` são **ignorados pelo Git** (`.gitignore`): são
instalados localmente pela extensão Dex e nunca devem ser versionados aqui.

Não leia nem escreva em `.specs/dex/` fora das skills `dex-spec-manage` e
`dex-spec-plan`, conforme `.specs/dex/readme.md`.

## Convenções de autoria de skills

- Uma skill por pasta. O nome da pasta usa **kebab-case** e deve ser idêntico ao
  campo `name` do frontmatter.
- O `SKILL.md` começa com frontmatter YAML contendo, no mínimo, `name`,
  `description` e `license`, mais o bloco `metadata` (`domain`, `maintainer`,
  `author`, `version`, `category` e `depends-on` quando houver dependência de
  outra skill). Siga o formato já usado pelas skills existentes.
- A `description` é o único gatilho de ativação: descreva **o que a skill faz** e
  termine com as frases de acionamento reais, no formato
  `Use quando o usuário disser: ...`. Sem os gatilhos, a skill não é encontrada.
- Aplique **divulgação progressiva**: o `SKILL.md` traz o fluxo e as decisões;
  detalhamento longo (templates, tabelas de referência, exemplos extensos) vai
  para `references/*.md`, referenciado por caminho relativo a partir do `SKILL.md`.
- Prefira delegar transformações determinísticas a um script em `scripts/` em vez
  de descrever a transformação em prosa para o agente executar à mão.
- Ao alterar o comportamento de uma skill, atualize a `version` no `metadata` e
  registre a mudança no `CHANGELOG.md`.

## Precisão do conteúdo

Skills instruem agentes que agem sobre repositórios de produto, então conteúdo
impreciso vira erro em código real.

- Não invente classes, métodos, funções, parâmetros, tabelas ou campos do Protheus.
  Quando a skill precisar citar uma API, ela deve instruir a consulta às fontes de
  verdade (documentação oficial / MCP `totvs-protheus-mcp`) em vez de fixar
  conhecimento presumido no texto.
- Não documente caminhos, comandos ou arquivos que você não verificou neste
  repositório.
- Ao editar uma skill existente, leia o arquivo inteiro antes de alterar: preserve
  o fluxo e o vocabulário já estabelecidos.

## Manutenção da documentação (obrigatório)

A raiz mantém três arquivos: `AGENTS.md`, `README.md` e `CHANGELOG.md`, além do
diagrama de fluxo em `docs/fluxo-processo-gct.excalidraw`. Toda mudança que
afete o que o repositório oferece, seu fluxo de trabalho ou como ele é usado
exige a atualização dos arquivos correspondentes **na mesma tarefa**.

### `README.md`

Atualize quando:

- uma skill for adicionada, renomeada ou removida — ajuste a tabela de skills
  **e** a árvore de estrutura;
- a forma de instalar ou acionar as skills mudar (extensão Dex, cópia manual,
  frases de gatilho);
- requisitos, ferramentas suportadas ou licença mudarem.

Documente apenas o que existe de fato. **Nunca invente** comandos, requisitos ou
funcionalidades: leia os arquivos afetados (por exemplo, a `description` no
frontmatter de cada `ai-resources/skills/*/SKILL.md`) e descreva o comportamento real.

### `docs/fluxo-processo-gct.excalidraw`

Em **toda modificação feita no projeto** (adição, alteração ou remoção de skills,
agentes, fases, integrações MCP ou fluxo do processo), atualize o diagrama
`docs/fluxo-processo-gct.excalidraw` **na mesma tarefa** para mantê-lo alinhado
ao processo real do repositório, preservando o layout limpo (sem sobreposição de
elementos nem estouro de texto).

### `CHANGELOG.md`

Padrão [Keep a Changelog](https://keepachangelog.com/pt-BR/1.1.0/), com as
categorias `Adicionado`, `Modificado`, `Corrigido`, `Removido` e `Segurança`,
usadas somente quando aplicáveis.

- Registre toda mudança relevante em `## [Não publicado]`, na própria tarefa que a
  produziu.
- Versões publicadas usam data **mensal**: `## [1.0.0] - 2026-09`. **Nunca** use
  dia (`YYYY-MM-DD`).
- Não reescreva o histórico existente sem solicitação; aplique o formato acima às
  entradas novas e às editadas no trabalho atual.

## Validação automatizada (obrigatório ao concluir alterações)

Antes de encerrar qualquer tarefa neste repositório, execute o validador:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\Validate-Repository.ps1
```

Ao editar `ai-resources/agents/<nome>.agent.md`, regenere o `.json` equivalente a
partir dele (fonte única de verdade) em vez de editar o JSON à mão:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\Validate-Repository.ps1 -SyncAgents
```

| Regra | Mecanismo que impõe (`Validate-Repository.ps1`) |
| --- | --- |
| Pasta da skill em `kebab-case` = `name` do frontmatter | `SKILL-KEBAB`, `SKILL-FM-NAME` |
| Frontmatter obrigatório (`description` com `Use quando...`, `license`, `metadata` SemVer) | `SKILL-FM*`, `SKILL-TRIGGER`, `SKILL-SEMVER` |
| Nenhum arquivo órfão em `references/` ou `scripts/` da skill | `SKILL-ORPHAN` |
| Paridade exata `<nome>.agent.md` ↔ `<nome>.json` e ausência de `allowedTools` no Kiro | `AGENT-SYNC`, `AGENT-PAIR`, `KIRO-ALLOWED-TOOLS` |
| Links Markdown relativos íntegros e sem caminhos pré-`ai-resources/` | `BROKEN-LINK`, `STALE-PATH` |
| Bloqueio de servidores e tools MCP depreciados (substituídos pelo `totvs-protheus-mcp`) | `LEGACY-MCP`, `LEGACY-TOOL` |
| `README.md` sincronizado (tabela `## Skills` e árvore `## Estrutura`) | `README-SKILL-TABLE`, `README-GHOST-SKILL`, `README-TREE*` |
| `CHANGELOG.md` no padrão Keep a Changelog com datas mensais `YYYY-MM` | `CHANGELOG-UNRELEASED`, `CHANGELOG-DATE`, `CHANGELOG-CATEGORY` |

## Git e segurança

- Preserve conteúdo existente: complemente, não sobrescreva.
- Não crie commits, tags, releases ou publicações sem pedido explícito do usuário.
- Nunca faça push direto em `main`.
