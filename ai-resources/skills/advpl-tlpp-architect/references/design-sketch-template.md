# Template de Esboço Arquitetural — AdvPL / TLPP (`advpl-tlpp-architect`)

Estrutura padrão para apresentar o desenho antes de escrever código de produção.

---

```markdown
# Esboço Arquitetural — [Título / Issue]

## 1. Simplificação de Requisitos (O Algoritmo)

- **Premissa questionada:** [Qual requisito implícito ou complexidade herdada foi posta à prova e por quê]
- **O que foi eliminado do desenho:** [Flags, wrappers, parâmetros ou camadas descartadas para manter a solução enxuta]
- **Invariante e dono do estado:** [Quem abre/fecha transação, quem controla modelo MVC / workarea e qual é a fonte única de verdade]

---

## 2. Fronteiras e Contratos Tocados (Confirmados)

- **Fontes / Classes existentes:** `[arquivo:classe/função]`
- **Tabelas / Parâmetros (`SX2`/`SX3`/`SX6`):** `[confirmados no repositório ou totvs-protheus-mcp]`
- **Modos de execução suportados:** `[Interface SmartClient / MsExecAuto (IsBlind) / REST / Smart View]`

---

## 3. Alternativas de Desenho

### Opção A — [Nome curto, ex.: Extensão direta no Evento MVC existente]
- **Assinaturas / Métodos propostos:**
  ```tlpp
  // Apenas assinaturas, tipos de entrada/saída e contratos — sem corpo completo
  ```
- **Vantagens:** [...]
- **Trade-offs:** [...]

### Opção B — [Nome curto, ex.: Serviço TLPP dedicado consumido pelo Modelo e REST]
- **Assinaturas / Métodos propostos:**
  ```tlpp
  // Apenas assinaturas, namespaces, tipos e contratos
  ```
- **Vantagens:** [...]
- **Trade-offs:** [...]

---

## 4. Recomendação e Gate

- **Escolha recomendada:** `Opção [A/B]` — [justificativa em 2 frases focada em menor carga cognitiva, único dono de estado e facilidade de teste AdvPR].
- **Próximo passo:** Aprovar o formato escolhido para prosseguir com as tasks/implementação (ou apontar ajustes de contrato).
```
