# Template — Roteiro de Testes para Q.A. (`gct-qa-test-guide`)

Use esta estrutura ao gerar o roteiro de testes para o Q.A. (no chat ou em
`.specs/mario/{ISSUE}/qa-test-guide.md`). Remova instruções entre colchetes ao
preencher.

---

```markdown
# Roteiro de Testes Q.A. — {ISSUE}

- **Resumo da alteração:** [1–2 frases objetivas sobre o que foi corrigido/implementado]
- **Fontes consultadas:** [ex.: `.specs/mario/{ISSUE}/rca.md`, `bug-spec.md`, `git diff`, `.xnu`, `totvs-protheus-mcp`]
- **Módulo / Rotinas principais:** [ex.: `SIGAGCT` — `CNTA300`]

---

## Pré-requisitos gerais do ambiente

- **Filial / Empresa:** [informar se a regra depende de filial específica ou compartilhamento de tabela]
- **Parâmetros (`SX6`):**
  - `[MV_EXEMPLO]`: configurar com `[valor confirmado no fonte/documentação]` — [por quê]
- **Cadastros prévios necessários:**
  1. [Ex.: Possuir um registro válido na rotina X / tabela Y com status Z]

---

## Massa de dados reaproveitável (SQL Server local — T.A.)

> Registros ativos (`D_E_L_E_T_ = ' '`) identificados na base SQL Server local
> que já atendem às pré-condições dos cenários abaixo. *(Se a base local não
> estiver acessível, registrar o motivo e deixar as queries `SELECT` sugeridas.)*

| Cenário | Tabela física | Filial | Chave / Registro | Condição atendida |
| --- | --- | --- | --- | --- |
| `Cenário 1` | `[EX: CN9010]` | `[01]` | `[Número / Código]` | `[Ex.: Contrato vigente sem medição bloqueada]` |

---

## Cenário 1 — [Título curto do cenário] *(Essencial)*

- **Por que testar (vínculo com a análise):** [referência direta ao `rca.md` / `bug-spec.md`, ex.: valida a correção na função `NomeFuncao` quando o campo `X` está preenchido]
- **Acesso no Protheus:**
  - **Módulo:** `[Código e nome do módulo, ex.: 69 - Gestão de Contratos]`
  - **Caminho no Menu:** `[Atualizações > ... > ...]` *(confirmado em `{arquivo.xnu}` ou `TDN`; caso não localizado, sinalizar `[não localizado — confirmar no ambiente]`)*
  - **Rotina:** `[CODROTINA]`
  - **Ação inicial:** [Incluir / Alterar / Visualizar / Outras Ações > ...]

### Passo a passo e preenchimento dos campos

1. **[Se houver `Pergunte` / tela de parâmetros iniciais]**
   Informe os parâmetros abaixo e confirme:
   | Pergunta / Parâmetro (`SX1`) | Valor para o teste | Observação |
   | --- | --- | --- |
   | `[Pergunta 01]` | `[Valor]` | [Motivo] |

2. **[Preenchimento da rotina — Aba / Grid / Cabeçalho]**
   | Onde (Aba / Grid) | Campo (`XX_CAMPO` — Rótulo) | Como preencher | Regra / Motivo |
   | --- | --- | --- | --- |
   | `[Cabeçalho / Aba X]` | `[XX_CAMPO]` (`[Rótulo]`) | `[Valor exato ou exemplo válido]` | `[Obrigatório / Dispara gatilho / Condição da causa raiz]` |
   | `[Grid Itens]` | `[YY_CAMPO]` (`[Rótulo]`) | `[Valor]` | `[Motivo]` |

3. **[Execução / Confirmação]**
   - Clique em **Confirmar** (ou ação equivalente na rotina: `[nome do botão/opção]`).

### Resultado esperado

- **Em tela / mensagem:** [o que deve aparecer ou NÃO aparecer — ex.: gravação concluída sem erro de `Help` / exibe mensagem X]
- **Persistência / Efeito colateral:** [o que verificar na tabela/grid/status após confirmar — ex.: campo `XX_STATUS` gravado com `"A"`]

---

## Cenário 2 — [Título curto] *(Essencial — Condição de borda / Regressão de impacto)*

[Repetir a mesma estrutura para cada cenário essencial, variação da causa raiz
ou ponto de raio de impacto levantado pelo MARIO.]

---

## Evidências recomendadas para anexar na issue

- [ ] Print da tela com o preenchimento dos campos-chave (antes de confirmar).
- [ ] Print do resultado após confirmação (status atualizado / mensagem exibida).
- [ ] [Opcional: verificação em banco/APSDU ou relatório gerado, quando aplicável ao cenário.]
```

---

## Guia rápido de consulta às fontes de verdade

- **Caminho no menu:** procure o identificador da rotina (ex.: `CNTA300`) nos
  arquivos `*.xnu` disponíveis no workspace. Leia os nós `<Menu>` → `<Title>`
  ancestrais até a `<MenuItem>` da rotina para montar o caminho exato
  (`Atualizações > ... > ...`).
- **Campos e rótulos:** consulte `get-dictionary-table` no MCP
  `totvs-protheus-mcp` para a tabela alvo (`SX3`: nome do campo, título `X3_TITULO`,
  opções `X3_CBOX`) e confirme no fonte da rotina se há validação específica,
  `When` ou obrigatoriedade condicional.
- **Massa de dados (SQL Server local — T.A.):** consulte apenas com
  `SELECT TOP N` filtrando `D_E_L_E_T_ = ' '` sobre o nome físico confirmado da
  tabela (`{ALIAS}{EMPRESA}0`). Nunca execute escrita no banco e nunca exponha
  dados sensíveis desnecessários.
- **Não suposição:** se qualquer dado de menu, campo ou parâmetro não puder ser
  confirmado no repositório ou via MCP, sinalize explicitamente ao Q.A. em vez
  de preencher por memória.
