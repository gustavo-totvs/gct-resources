# Fase 5 — Code review (revisão adversarial e raio de impacto)

**Objetivo:** tentar refutar a correção antes da entrega humana, mantendo apenas
descobertas comprovadas por rastro concreto no código real e validando o raio de
impacto além do diff.

**Entrega:** relatório estruturado **apenas no chat** (nenhum arquivo criado,
nenhum código alterado sem pedido explícito).

---

## 1. Enquadrar a intenção

Antes de olhar estilo ou detalhes locais, reconstrua e declare em **2 a 3 frases**
com suas próprias palavras:

1. qual defeito a mudança resolve (a partir de `business-refinement.md`,
   `bug-spec.md` e `rca.md`, quando existirem em `.specs/mario/{ISSUE}/`, ou dos
   commits e da issue no JIRA quando a fase 5 for acionada de forma avulsa);
2. qual comportamento **não** podia mudar nos demais fluxos da rotina.

Se a intenção não puder ser determinada nem pelos artefatos nem pelo diff, pare e
pergunte ao usuário antes de revisar.

---

## 2. Coletar o escopo real

Como o MARIO não commita na fase 3, o escopo costuma estar inteiro ou parcialmente
no working tree:

1. Rode `git status --short` e identifique alterações commitadas na branch
   (`git diff master...HEAD`, ou `origin/master...HEAD`) **e** alterações não
   commitadas (`git diff HEAD` e arquivos untracked relevantes).
2. **Leia as funções alteradas por inteiro** (do cabeçalho ao `Return`), não apenas
   as linhas do hunk. Bugs de regressão em AdvPL/TLPP quase sempre moram na interação
   entre o trecho novo e o código ao redor.
3. Releia a seção **"Steerings aplicáveis"** do `mario.status.md` (quando existir)
   para cobrar as regras específicas do repositório alvo.

---

## 3. Revisão adversarial ("quebre esta mudança")

Adote postura adversarial: assuma que a correção tem um ponto cego e tente
encontrar um cenário concreto que a quebre. Se a skill `code-review` estiver
instalada no workspace, acione-a sobre o diff, mas **submeta todo achado** (dela e
seu) ao protocolo abaixo.

### Onde a busca textual para no Protheus

Procure ativamente falhas que não aparecem olhando só para as linhas editadas:

- **Posicionamento de workarea e alias corrente:** `Return`, `Loop` ou `Exit`
  adicionados antes de `RestArea()`, troca de alias ativo sem restaurar o anterior,
  ou desposicionamento de registro (`EOF()` / `Recno()`) esperado pelo chamador.
- **Transação e locks:** `RecLock` sem `MsUnlock`, `Return` prematuro dentro de
  `Begin Transaction ... End Transaction`, chamada de UI (`MsgInfo`, `Help` visual,
  `FWAlert*`) dentro de transação.
- **Execução sem interface (`IsBlind()`):** diálogo, pergunta ou componente visual
  acionado quando a rotina roda via `MsExecAuto`, Schedule/Job, REST ou script
  AdvPR.
- **Acoplamentos indiretos:** Pontos de Entrada (`ExistBlock`/`ExecBlock`) antes ou
  depois do ponto alterado, eventos MVC (`FWFormModelEvent`: `ModelPosVld`,
  `BeforeTTS`, `InTTS`), gatilhos (`SX7`), validações (`X3_VALID`) e chamadas
  dinâmicas (`&` / `FindFunction`).
- **SQL e dicionário:** query sem `D_E_L_E_T_ = ' '`, sem `FWxFilial`/`xFilial`,
  concatenação vulnerável sem `FWExecStatement`/`ChangeQuery`, ou uso de variável
  reservada `cFilial`.
- **Coerência com o teste e encoding:** o script AdvPR em `{Rotina}TestCase.PRW`
  realmente falha sem a correção e passa com ela? Algum fonte tocado ficou em UTF-8
  em vez de CP-1252?

### Filtro de sobrevivência

Como o MARIO não compila nem executa o código, **prosa plausível não basta**. Uma
descoberta só sobrevive se trouxer os quatro elementos:

1. **Local exato:** `arquivo:função:linha` verificados no workspace.
2. **Gatilho concreto:** estado de entrada (parâmetro `MV_*`, condição de dados,
   modo `IsBlind()`, retorno de função) que alcança o caminho.
3. **Mecanismo da falha:** o passo a passo da execução linha a linha até o estado
   incorreto.
4. **Violação:** como o resultado quebra a intenção declarada, uma invariante do
   Protheus ou uma regra objetiva de steering / SonarQube crítico.

**Descarte** tudo o que não passar nesse filtro: preferências pessoais de estilo,
sugestões de refatoração oportunista, riscos abstratos ("pode causar problemas no
futuro") e hipóteses cujo caminho de execução você verificou e viu que não ocorre.
**"Nenhuma descoberta verificada" é um resultado válido** quando a correção é
sólida — nunca infle o review com achados fracos para parecer minucioso.

---

## 4. Validar o raio de impacto

Confronte o diff real com o **fato central de segurança** registrado no `rca.md`
(ou identifique-o agora, se não houver `rca.md`):

- Declare o único fato (ou os dois fatos) de que depende a segurança da mudança
  para os demais fluxos da rotina.
- Classifique até onde você conseguiu prová-lo estaticamente:
  - **Provado no código (nível 3):** todos os chamadores/caminhos relevantes foram
    percorridos com `arquivo:linha` e o caso ruim não é alcançável.
  - **Apontado mas dependente de runtime (nível 2):** o código indica segurança, mas
    depende de estado de dicionário/banco/execução real — liste o teste mínimo que o
    humano deve rodar na fase 4 antes do merge.
  - **Não provado:** há caminho aberto ou ambíguo — trate como descoberta.

---

## 5. Formato da resposta no chat

Aplique higiene textual direta (sem cacoetes de IA, sem gerúndios vazios, sem
preâmbulo elogioso, uma ideia por frase) e entregue exatamente estas seções:

```markdown
## Code Review — {ISSUE ou branch}

**Intenção:** {reformulação objetiva do que a mudança resolve e do que deve preservar}

**Fato central de segurança:** {declaração do fato} — **Grau de certeza:** {Provado no código (nível 3) | Dependente de runtime na fase 4 (nível 2) | Não provado}, com evidência em `{arquivo}:{linha}`.

### Descobertas verificadas

1. **{Título objetivo da falha}** (`{arquivo}:{função}:{linha}`)
   - **Gatilho e caminho:** {estado de entrada e sequência linha a linha}
   - **Impacto:** {o que quebra em relação à intenção ou regra obrigatória}

*(ou: `Nenhuma descoberta verificada.`)*

### Verificados e descartados

- `{ponto verificado}` (`{arquivo}:{linha}`) — seguro porque {motivo concreto em uma linha}.

### Antes do merge (validação humana)

- {checagem ou cenário específico que só a compilação/execução real confirma}
```

Regras finais:

- Não publique comentário em PR, não crie arquivo em `.specs/` e não edite código
  para corrigir o que encontrou sem pedido explícito do usuário.
