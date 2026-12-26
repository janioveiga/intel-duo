# Escala de 7 Níveis de Pesquisa (`N1`–`N7`)

> **Seleção automática:** o usuário não precisa escolher o nível manualmente.
> O nível (`N1–N7`) é **decidido automaticamente** com base nas respostas do
> Pre-Flight Intake (ver `references/intake-protocol.md`), respeitando
> override manual caso o usuário especifique `N<k>` explicitamente.

## Por que 7 Níveis (com Subagentes a partir do `N5`) e não 10?

Uma escala de 10 níveis em que os níveis 1 a 6 rodam sem subagentes cria
degraus quase indistinguíveis (ex.: "3 buscas" vs. "4 buscas"), gerando atrito
na escolha sem mudança real de qualidade.

A escala **`N1–N7`** garante que **cada degrau mude a arquitetura** da
investigação e mantenha a mesma proporção sugerida para o salto de subagentes:
**`N5` fica em ~71% da escala** (equivalente a ~7/10), mas com uma melhoria
crucial: o **primeiro subagente ativado não é um coletor a mais — é o Crítico
(`critical-analyst`, `pro`) em contexto frio**, que é o maior salto de
qualidade por token gasto (elimina viés de confirmação).

---

## Tabela Mestre Comparativa (`N1`–`N7`)

| Nível | Nome | Subagentes | Motores Ativos | Buscas | Fontes Lidas | PDFs | Crítico | Persistência | Perfil de Tokens* |
|---|---|---|---|---:|---:|---:|---|---|---|
| **N1** | Cirúrgico | **0** | 1 motor ótimo | 2–3 | 1–2 (`prompt`/`max_chars`) | 0 | Inline compacto | Nenhuma (salvo se pedido) | **~1x** (~5k–12k) |
| **N2** | Focado | **0** | 1–2 motores | 4–5 | 3–4 | 0 | Inline estruturado | `STATE.md` opcional | **~2x** (~12k–25k) |
| **N3** | Comparativo Sólido | **0** | 2 motores | 6–8 | 5–6 | 0 | Inline completo (+ Steelman) | `DOSSIE.md` compacto + `STATE.md` | **~3.5x** (~25k–45k) |
| **N4** | Dossiê Econômico | **0** (teto sem subagentes) | até 3 motores | 8–12 | 6–10 | 0–1 (resumo/abstract) | Etapa separada pós-`DOSSIE.md` | Pasta completa (`OBJETIVO`, `DOSSIE`, `CRITICA`, `STATE`) | **~5x** (~45k–70k) |
| **N5** | Híbrido — Crítico Frio | **1** (`critical-analyst` `pro`)** | até 3 motores | 10–14 | 8–12 | até 2 | **Subagente frio** (0 loops) | Pasta completa + `SOURCES.json` | **~7–9x** (~70k–110k) |
| **N6** | Dupla Dedicada + Gate | **2–3** (1–2 `flash` + 1 `pro`) | 3 motores + `citation-checker` | 14–22 | 12–18 | até 3 | **Subagente frio + Gate** (máx. 1 retorno) | Pasta completa + `tracks/` + `SOURCES.json` | **~12–18x** (~120k–200k) |
| **N7** | Investigação Máxima (Porta 1) | **4–6** (3–4 `flash` + 1 Red-Team `flash` + 1 `pro`, ou `/swarm`) | Todos + opcional externo (`tavily`/`perplexity`/`gemini-api`) | 22–35+ | 18–30+ | 5–8 | **Subagente frio + Gate** (máx. 1 retorno) + sensibilidade & 2ª/3ª ordem | Pasta completa + `tracks/` + `SOURCES.json` + auditoria | **~25–40x** (~250k–450k+) |

*\*Faixas aproximadas de consumo total (entrada + saída + subagentes); variam conforme tamanho das fontes e modelo selecionado.*
*\*\*No `N5`, se o tema exigir leitura pesada de 2 PDFs extensos, é permitido substituir a coleta inline por 1 `deep-researcher` (`flash`), mantendo no máximo 1–2 subagentes e 0 loops de retorno.*

---

## Os 5 Invariantes do Nível 1 (Por que `N1` nunca é superficial)

Mesmo no nível mais barato (`N1`), estas 5 regras são inegociáveis:
1. **Nunca responder só com snippets:** leia de verdade pelo menos 1–2 fontes
   primárias usando extração focalizada (`prompt`/`max_chars`).
2. **Rastreabilidade obrigatória:** toda afirmação central traz URL/DOI + data +
   tag (`[PRIMÁRIA|SINAL-30D|SECUNDÁRIA|INFERÊNCIA]`).
3. **Mínimo 1 contra-checagem:** inclua pelo menos 1 limite, exceção ou risco
   real que contrarie a resposta óbvia.
4. **Zero cima do muro:** proibido terminar com "depende"; sempre entregue um
   veredito direto para o objetivo do usuário.
5. **Relatório do Nível Executado:** informe ao final o perfil real gasto e se
   vale ou não escalar para um nível maior.

---

## Relatório Individual de Cada Nível

### `N1` — Cirúrgico (`0` subagentes · `~1x`)
- **Objetivo:** responder uma dúvida pontual, validar um fato, regra ou número
  com rigor de fonte primária e zero gordura.
- **Arquitetura:** thread principal única, 1 motor ótimo, 2–3 buscas, 1–2 fontes
  lidas com `prompt`/`max_chars`, 1 contra-checagem rápida, análise crítica
  inline compacta (veredito + confiança + 1 risco + próximo passo).
- **Omitido para economizar:** sem subagentes, sem `DOSSIE.md`, sem Steelman
  extenso, sem varredura em múltiplos motores.
- **Exemplos de uso:**
  - *Finanças/Negócios:* "Qual a alíquota atual de IOF/tributação para remessa internacional de serviço X em 2026 e o principal risco?"
  - *Ciência/Saúde:* "A creatina tem evidência sólida para função cognitiva em adultos jovens saudáveis ou só em privação de sono?"
  - *Tech:* "O recurso Y existe nativamente na versão atual do framework Z?"

### `N2` — Focado (`0` subagentes · `~2x`)
- **Objetivo:** tomar uma decisão pequena/reversível (Porta 2) ou entender uma
  questão prática com prova e contra-prova.
- **Arquitetura:** thread principal única, 1–2 motores, 4–5 buscas, 3–4 fontes
  lidas, **1 busca dedicada de contra-evidência**, análise crítica inline
  estruturada (veredito + confiança + premissa crítica + trade-offs + *Kill
  Criteria* + ação). `STATE.md` opcional se for assunto retomável.
- **Omitido para economizar:** sem subagentes, sem PDFs completos, sem pasta
  completa em disco.
- **Exemplos de uso:**
  - *Produto/Compra:* "Vale assinar o plano anual da ferramenta X vs. ficar no mensal?"
  - *Carreira:* "Como negociar cláusula de não-concorrência em contrato PJ no Brasil?"
  - *Saúde:* "Qual o protocolo prático e riscos conhecidos de luz vermelha para recuperação muscular?"

### `N3` — Comparativo Sólido (`0` subagentes · `~3.5x`)
- **Objetivo:** comparar 2–4 opções ou mapear um tema com equilíbrio entre
  profundidade, velocidade e baixo custo. **Nível padrão recomendado para a
  maioria das demandas do dia a dia.**
- **Arquitetura:** thread principal única, 2 motores (ex.: web limpa + 30d ou
  ciência), 6–8 buscas, 5–6 fontes primárias, contra-evidência dedicada, tabela
  comparativa + análise crítica completa (incluindo *Steelman* e *Pre-Mortem*
  curto). Grava `DOSSIE.md` compacto + `STATE.md`.
- **Omitido para economizar:** sem subagentes (evita overhead de cold start),
  sem PDFs extensos, sem `citation-checker` completo.
- **Exemplos de uso:**
  - *Negócios:* "Comparar 3 modelos de precificação (assinatura, uso, híbrido) para SaaS B2B no Brasil."
  - *Ciência/Estilo de vida:* "Comparar berberina vs. metformina vs. dieta low-carb segundo estudos recentes."
  - *Tech:* "Comparar PostgreSQL vs. DuckDB vs. ClickHouse para analytics até 50M linhas."

### `N4` — Dossiê Completo Econômico (`0` subagentes · `~5x`)
- **Objetivo:** máximo rigor possível **sem pagar o overhead de subagentes**.
  Ideal para estudos densos onde o usuário não precisa de isolamento cognitivo
  total.
- **Arquitetura:** até 3 motores, 8–12 buscas, 6–10 fontes/abstracts (no máx.
  1 PDF via resumo focalizado), 3 ondas completas na thread principal com
  `max_chars` estrito. Primeiro grava `OBJETIVO.md` + `DOSSIE.md`; depois relê
  os critérios em etapa separada para gravar `CRITICA.md` + `STATE.md`.
- **Omitido para economizar:** sem cold start de subagentes, sem leitura de
  múltiplos PDFs, sem loop automático de lacunas.
- **Exemplos de uso:**
  - *Negócios:* "Estudo de viabilidade inicial de entrar no nicho X no Brasil em 2027 (mercado, concorrentes, regulação e riscos)."
  - *Dados/Operações:* "Analisar métricas de churn do trimestre e cruzar com benchmarks do setor para propor plano de retenção."
  - *Carreira/Finanças:* "Avaliar mudança de CLT para consultoria internacional considerando câmbio, impostos e reserva de emergência."

### `N5` — Híbrido: Crítico em Contexto Frio (`1` subagente · `~7–9x`)
- **Objetivo:** primeiro nível com subagente. Resolve o maior defeito da
  pesquisa de thread única: o **viés de confirmação**. Ideal para decisões
  importantes onde o custo de se enganar começa a pesar.
- **Arquitetura:** coleta rigorosa em disco (`OBJETIVO.md`, `DOSSIE.md`,
  `SOURCES.json`, 10–14 buscas, até 2 PDFs) e disparo de **1 subagente
  `critical-analyst` (`model: pro`) em contexto frio**, que não vê o histórico
  de buscas e audita somente os arquivos. **Sem loop de retorno** (economiza
  uma rodada inteira de tokens).
- **Omitido para economizar:** sem múltiplos coletores paralelos, sem subagente
  Red-Team separado, sem re-pesquisa automática pós-auditoria.
- **Exemplos de uso:**
  - *Negócios:* "Decidir se devemos lançar uma nova linha de produto com investimento de R$ 150k."
  - *Ciência/Clínica:* "Revisão crítica de evidência antes de adotar intervenção ou protocolo de alto custo/risco."
  - *Finanças:* "Decisão de alocação patrimonial relevante comparando classes de ativos e cenários macro."

### `N6` — Dupla Dedicada + Gate de Lacunas (`2–3` subagentes · `~12–18x`)
- **Objetivo:** investigação séria com isolamento total de contexto na coleta
  **e** na crítica, mais **Gate de Lacunas** (permite 1 rodada cirúrgica extra
  se o Crítico detectar dado fatal ausente).
- **Arquitetura:** 1–2 subagentes `deep-researcher` (`model: flash`) em frentes
  disjuntas paralelas gravando em `tracks/*.md` + `paper-processing` (até 3 PDFs)
  + `citation-checker` (se domínio científico) → consolidação em `DOSSIE.md` /
  `SOURCES.json` → **1 subagente `critical-analyst` (`model: pro`)** em
  contexto frio com Gate de Lacunas (máx. **1 ciclo de retorno** via
  `send_message`).
- **Omitido para economizar:** sem subagente Red-Team independente (a
  contra-evidência roda dentro das frentes), sem motor pago externo obrigatório.
- **Exemplos de uso:**
  - *Estratégia:* "Plano de expansão internacional ou fusão/parceria comercial com impacto anual alto."
  - *Ciência:* "Dossiê técnico com verificação formal de citações (`citation-checker`) para fundamentar protocolo ou publicação."
  - *Dados/Produto:* "Diagnóstico estrutural de negócio cruzando planilha interna + mercado + últimos 30 dias."

### `N7` — Investigação Máxima / Porta 1 (`4–6` subagentes ou `/swarm` · `~25–40x`)
- **Objetivo:** decisões **irreversíveis de altíssimo impacto (Porta 1)** onde
  errar custa ordens de grandeza mais do que tokens.
- **Arquitetura:**
  - 3–4 frentes disjuntas em paralelo (`deep-researcher`, `model: flash`) —
    pode usar `/swarm` para coordenação em quadro compartilhado.
  - **1 subagente exclusivo de Red-Team / Contra-Evidência (`flash`)** focado
    apenas em derrubar hipóteses e encontrar falhas, estudos nulos e conflitos
    de interesse.
  - Motores externos de Deep Research se conectados (`tavily-research`,
    `perplexity_research` ou `gemini-api` `deep-research-preview-04-2026`).
  - Até 5–8 PDFs via `paper-processing` + `citation-checker` completo.
  - **`critical-analyst` (`model: pro`)** em contexto frio com Gate (máx. 1
    retorno), incluindo **análise de sensibilidade**, **efeitos de 2ª e 3ª
    ordem**, *Steelman* profundo e *Pre-Mortem* completo.
- **Exemplos de uso:**
  - *Negócios/M&A:* "Due diligence estratégica antes de captar rodada, adquirir empresa ou pivotar o core business."
  - *Pessoal/Carreira:* "Mudança definitiva de país ou investimento imobiliário/empresarial de grande porte."
  - *Científico/Regulatório:* "Parecer aprofundado sobre segurança/eficácia regulatória envolvendo múltiplos ensaios clínicos e dados da FDA."

---

## Template Obrigatório: `Relatório do Nível Executado`

Toda entrega (do `N1` ao `N7`) termina com este mini-bloco objetivo (<= 8 linhas):

```markdown
---
### Relatório do Nível Executado
- **Nível:** `N<k>` — <Nome> *(decidido automaticamente por <critérios do intake> | override manual)*
- **Tipo / Motores usados:** `<A–E>` · `<lista de motores acionados>` *(motores desligados para economia: `<...>`)*.
- **Subagentes disparados:** `<0 | lista com papel e tier>` · **Loops de lacunas:** `<0 | 1>`
- **Cobertura:** `<X>` buscas · `<Y>` fontes lidas na íntegra/recorte · `<Z>` PDFs · Contra-evidência: `<sim — descrição curta>`
- **Perfil de consumo:** `~<Nx>` *(faixa estimada `<min–max>` tokens)* · **Persistência:** `<nenhuma | caminhos em research/<slug>/>`
- **Vale escalar?** `<Não — suficiente para decisão | Sim — suba para N<k+1> se precisar de <ganho concreto>>`
```
