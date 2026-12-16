---
name: advpl-tlpp-deslop
description: >-
  Remove vícios de código gerado por IA (code slop) e comentários desnecessários
  nas linhas alteradas de uma branch ou diff em AdvPL e TLPP do TOTVS Protheus,
  preservando estritamente o comportamento funcional, cabeçalhos obrigatórios
  `Protheus.doc` e o encoding CP-1252. Limpa comentários que apenas narram o
  óbvio, checagens defensivas redundantes em caminhos internos confiáveis,
  variáveis temporárias de uso único, aninhamentos evitáveis com retorno
  antecipado e desvios de estilo em relação ao fonte legado ao redor. Use quando
  o usuário disser: limpar slop do código, deslop dessa branch, remover
  comentários desnecessários do diff, limpar vícios de IA no fonte, enxugar
  esse código AdvPL, advpl-tlpp-deslop.
license: MIT
metadata:
  domain: Protheus
  maintainer: Engenharia Protheus - Gestão de Contratos / Gestão de Receitas
  author: gustavo.sordi@totvs.com.br
  version: '1.0.0'
  category: Code Hygiene / Refactoring
---

# AdvPL/TLPP Deslop — Limpeza de Code Slop e Comentários em AdvPL/TLPP

Inspeciona o diff da branch atual e elimina **ruído introduzido por geração de
IA** antes da abertura do Pull Request, deixando o código enxuto, direto e
indistinguível do estilo nativo do módulo Protheus.

> **Posição no fluxo do MARIO:** etapa leve **opcional** no fechamento da **Fase
> 3 (Codificação)**, logo antes da conversão final de encoding CP-1252 e da
> geração do `pr-text.md`.

---

## Regras de proteção (Invioláveis)

1. **Comportamento intocado:** nunca altere regra de negócio, retorno de função,
   ordem de posicionamento de workareas (`DbSelectArea`/`DbSeek`), transações ou
   assinatura pública.
2. **Escopo estrito ao diff:** limpe **somente** os trechos adicionados ou
   modificados na branch (`git diff master...HEAD` / `main...HEAD` + working
   tree). Nunca saia apagando comentários históricos ou reformatando funções
   legadas fora do escopo da issue (evita poluir `git blame` e conflitos de
   merge no TFS/Git).
3. **Preservação de `Protheus.doc` e rastreabilidade legítima:**
   - **Mantenha** blocos formais `/*/{Protheus.doc} ... /*/` exigidos pelo
     padrão TOTVS / SonarQube em funções, métodos e classes novas.
   - **Mantenha** comentários que documentam restrições externas reais que o
     código não consegue expressar sozinho (ex.: limitação de dicionário legado,
     compatibilidade de release ou Ponto de Entrada publicado), desde que
     confirmados no código.
4. **Encoding CP-1252:** todo arquivo `.prw`, `.prx` ou `.tlpp` editado deve
   permanecer (ou ser reconvertido ao final com `utf8-to-cp1252-conversion`) em
   **Windows-1252 (CP-1252)** — nunca salve fonte Protheus com acentuação UTF-8.

---

## Fluxo de execução

1. **Obter o diff:** liste os hunks alterados na branch contra a base
   (`master`/`main`) e leia as funções vizinhas de cada fonte para absorver o
   estilo local (convenção de prefixos húngaros `c`/`n`/`l`/`a`/`o`, indentação
   por tabs/espaços, maiúsculas/minúsculas de palavras-chave).
2. **Auditar contra o catálogo de slop:** classifique cada ocorrência usando
   [references/advpl-slop-catalog.md](references/advpl-slop-catalog.md):
   - Comentários narrativos ou de rastro de prompt (`// Ajuste da issue...`,
     `// Verifica se a variável é verdadeira`).
   - Guardas defensivas redundantes (`ValType(x) == "C"` repetido após a
     variável já ter sido inicializada como `""` na mesma função).
   - Variáveis intermediárias descartáveis usadas uma única vez sem ganho de
     legibilidade.
   - `If` profundamente aninhados que ficam lineares com retorno antecipado,
     desde que preservem `RestArea()` / `MsUnlock()` antes de sair!
3. **Aplicar edições mínimas:** limpe apenas o que foi provado como ruído dentro
   do diff. Atenção redobrada: **nunca** introduza `Return` antecipado antes de
   um `RestArea(aArea)` ou `MsUnlock()` obrigatório!
4. **Garantir encoding:** se a skill `utf8-to-cp1252-conversion` estiver
   disponível no workspace, acione-a apenas sobre os fontes editados; caso
   contrário, preserve rigorosamente os bytes CP-1252 originais e alerte o
   desenvolvedor.
5. **Relatar em 1–3 frases:** informe quantos comentários/trechos de slop foram
   removidos nos arquivos tocados e confirme que o comportamento e o escopo do
   diff foram preservados.
