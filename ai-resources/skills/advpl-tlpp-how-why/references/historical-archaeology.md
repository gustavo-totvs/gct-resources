# Arqueologia histórica no Protheus (Modo POR QUÊ)

Use este protocolo quando a pergunta for sobre **motivação, intenção original,
origem de um número/parâmetro/condição** ou para distinguir **regra intencional de
defeito legado**.

Ler apenas o código atual e imaginar um motivo plausível **é proibido** neste modo:
qualquer dev experiente inventa uma justificativa convincente para um `If` estranho,
mesmo quando ele nasceu de um bug ou de uma exigência revogada há anos.

---

## 1. Rastrear o commit de origem (não o último toque)

No Protheus, `git blame` simples na linha frequentemente cai em commit de conversão
de encoding (`UTF-8` ↔ `CP-1252`), ajuste de SonarQube ou indentação. Atravesse
esses commits até achar **quem introduziu a lógica**:

```powershell
# Histórico evolutivo de uma faixa de linhas ou função inteira (ignora espaço em branco)
git log -L <linha_ini>,<linha_fim>:<caminho/do/fonte> -w

# Quem introduziu ou removeu um identificador, parâmetro MV_* ou expressão específica
git log -S "<simbolo_ou_expressao>" -p -- <caminho/do/fonte>

# Blame ignorando whitespace e detectando código movido/copiado entre linhas/arquivos
git blame -w -C -L <linha_ini>,<linha_fim> -- <caminho/do/fonte>

# Mensagem completa e diff completo de um commit suspeito
git show --stat <sha>
git show <sha> -- <caminho/do/fonte>
```

Se o trecho já existia no commit inicial do repositório Git (migração antiga do
TFS/TFVC sem histórico anterior no Git), registre esse limite explicitamente: *"presente
desde o commit inicial do repositório Git (`<sha>`, `<data>`)"* e busque pistas nos
comentários de cabeçalho/histórico do próprio fonte e no JIRA/TDN.

---

## 2. Cruzar com JIRA, changesets do TFS e TDN

Mensagens de commit e comentários no código Protheus costumam trazer dois formatos
de rastreabilidade:

- **Chave JIRA:** `DTEXPRO-1234`, `DFCONT-456`, `DSFIN-789`, `GCT-100`.
- **Nota de check-in TFS:** `ID da task: {sub-tarefa}\{issue}` ou par numérico
  `123456\123450`.

Para cada chave encontrada:

1. **JIRA (`totvs-produtos-solucoes-cross-mcp`):** chame `get-jira-issue` com a
   chave (e `include_changesets: true` quando útil). Leia `summary`, `description`,
   `comments` e `zendesk_ticket` — é ali que fica o cenário real do cliente que
   motivou o `If`. Se o identificador for de sub-tarefa, suba até a issue `parent`.
2. **Changesets associados:** quando precisar ver outros fontes alterados na mesma
   entrega histórica, use `get-jira-issue-changesets` e `get-changeset-diffs`.
3. **Documentação oficial e legislação (`totvs-protheus-mcp`):**
   - `product-docs-search` — DTs publicadas no TDN citando a rotina, o parâmetro
     `MV_*` ou a chave da issue.
   - `language-system-docs-search` — restrição ou contrato do framework TOTVS que
     exigiu aquele contorno.
   - `legislation-docs-search` — regra fiscal, tributária ou legal que originou a
     fórmula ou exceção.

---

## 3. Escala obrigatória de evidência na resposta

Separe visualmente na resposta o que veio dos registros do que é leitura técnica:

| Categoria | Quando usar | Como apresentar |
|---|---|---|
| **Fato registrado** | Escrito explicitamente na mensagem de commit, na issue/ticket do JIRA, em DT do TDN ou em texto legal. | Cite a fonte exata (`commit <sha> de <data>`, `issue <CHAVE>`, `TDN: <título/URL>`) e resuma ou transcreva o trecho que explica o motivo. |
| **Inferência técnica** | Nenhum texto explica diretamente o porquê, mas o diff da época ou a interação com outras rotinas aponta uma razão técnica forte. | Marque com **`[Inferência]`** e mostre os fatos do código/diff nos quais ela se apoia. |
| **Sem registro** | O código já nasceu assim no corte inicial do Git e não há menção em comentários, JIRA ou TDN. | Declare sem rodeios: *"Os registros disponíveis (Git, JIRA e TDN) não documentam o motivo original de X."* |

Quando a pergunta do usuário incluir *"esse motivo ainda vale?"* ou *"posso remover/alterar?"*,
verifique no código atual se a condição que originou o trecho ainda existe e sugira
acionar `advpl-tlpp-blast-radius` antes de remover qualquer proteção legada.
