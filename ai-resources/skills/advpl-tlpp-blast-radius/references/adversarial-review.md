# Protocolo de Interrogatório Adversarial ("Quebre esta mudança")

Use no Passo 4 para testar a resistência de um diff ou de uma mudança planejada.
Revisões comuns tendem a concordar com o autor porque leem o código pela ótica do
caminho feliz; o interrogatório inverte o incentivo: **o objetivo é encontrar uma
execução válida que viole a intenção**, e descartar impiedosamente qualquer alerta
que não se sustente no código real.

---

## 1. Quando paralelizar em lentes adversariais

- **Mudança localizada** (1 função `Static`, 1 objeto de negócio isolado, diff
  curto): execute você mesmo as duas lentes abaixo em sequência.
- **Mudança ampla ou de fronteira** (`Function` pública chamada fora do fonte,
  provider herdado, modelo MVC central, alteração transacional em múltiplas tabelas):
  quando `invoke_sub_agent` (`general-task-execution`) estiver disponível, despache
  **2 sub-agentes somente leitura em paralelo**, um por lente, e consolide apenas os
  achados que sobreviverem à sua verificação final.

### Lente A — Estado interno, transação e canais headless

Foco exclusivo em quebrar a função por dentro e na fronteira imediata:

- posicionamento de workarea e `GetArea`/`RestArea` em todos os `Return`/`Exit`/`Loop`;
- variáveis `Private` ausentes fora da tela padrão e variáveis não inicializadas (`Nil`);
- simetria `RecLock`/`MsUnlock`, escopo de `Begin Transaction` e UI em transação;
- execução via `IsBlind()`, `MsExecAuto`, MVC sem `View`, Schedule e REST;
- filtros SQL obrigatórios (`D_E_L_E_T_ = ' '`, `FWxFilial`/`xFilial`, bind parameters
  em `FWExecStatement` / `ChangeQuery`).

### Lente B — Contrato externo, herança e regressão de negócio

Foco exclusivo em quebrar os consumidores ao redor do diff:

- chamadores no repositório e em outros módulos (via MCP `totvs-protheus-mcp`);
- subclasses/localizações que herdam da classe ou método alterado;
- contratos de Pontos de Entrada (`PARAMIXB` e área posicionada antes do `ExecBlock`);
- combinações de parâmetros `MV_*` (habilitado vs. desabilitado, vazio, por filial);
- casos de borda de dados Protheus: filial compartilhada vs. exclusiva, moeda
  estrangeira, revisão/parcela inicial vs. intermediária, registro deletado ou saldo
  zero.

---

## 2. Briefing para sub-agente adversário

```text
Você é um revisor adversário somente leitura analisando uma mudança em AdvPL/TLPP.
Seu trabalho é TENTAR QUEBRAR esta mudança dentro da sua lente: {Lente A | Lente B}.

INTENÇÃO DECLARADA: {intenção em 2 frases}
ESCOPO: {arquivos/diff ou símbolo alvo}

REGRAS ESTRITAS:
- Acesso somente leitura. Não edite, crie nem remova arquivos.
- Prove cada descoberta percorrendo o código real linha a linha: informe o título,
  o arquivo:função:linha exatos, o estado/gatilho de entrada que aciona o caminho,
  a sequência passo a passo até a falha e como o resultado viola a intenção.
- Deixe de fora TUDO o que você não provou no código: preferências de estilo,
  nomenclatura, refatorações desejáveis e riscos vagos ("pode dar problema se no
  futuro alguém mudar X").
- Se você investigou uma suspeita e confirmou no código que ela está protegida,
  liste-a em "Verificados e descartados" com o arquivo:linha da proteção.
- "Nenhuma descoberta verificada" é um resultado válido e esperado quando o código
  resiste ao ataque. Nunca invente achados para preencher lista.
```

---

## 3. Filtro de sobrevivência e consolidação

Antes de apresentar qualquer descoberta ao usuário (venha de você ou de um
sub-agente), reconfira o arquivo e a linha citados no workspace:

1. **O `arquivo:função:linha` existe e faz o que o achado diz?** Se a linha citada
   já possui uma guarda (`If`, `RestArea`, `Default`) que impede a falha, mova o item
   para **Verificados e descartados**.
2. **O gatilho é alcançável?** Se o estado ruim já foi barrado por uma pré-condição
   obrigatória do único chamador possível (Nível 3), descarte o alerta e registre a
   pré-condição como parte da prova de segurança.
3. **Viola a intenção ou uma invariante real do Protheus?** Achados cosméticos não
   sobrevivem.
4. **Unifique pela causa raiz:** se duas falhas decorrem do mesmo `RestArea` faltante
   ou da mesma condição sem guarda para `IsBlind()`, reporte uma única descoberta
   com seus dois efeitos.
