---
name: intel-orchestrator
description: >-
  Orquestra na conversa principal a dupla deep-researcher (Agente A) e
  critical-analyst (Agente B) usando perguntas pré-pesquisa (Pre-Flight Intake)
  e escala calibrada de 7 níveis (N1–N7, com subagentes só a partir do N5) para
  maximizar profundidade e economia de tokens em research/<slug>/. Use sempre que
  o usuário pedir pesquisa profunda, comparativo, análise crítica ou retomada de
  dossiê existente.
---

# Intel Orchestrator (v1.2 — Pre-Flight Intake + Nível Automático `N1–N7`)

Coordene **Agente A (`deep-researcher`)** e **Agente B (`critical-analyst`)**
na conversa principal sem criar um 3º agente gerente.

## Passo 0 — Checar Memória Antes de Tudo
1. Defina um `<slug>` curto em kebab-case (`research/<slug>/`).
2. Se existir `research/<slug>/STATE.md`:
   - Leia **apenas** `STATE.md` e `OBJETIVO.md` (~500–800 tokens).
   - Não refaça o intake completo: confirme só o **delta** novo e calcule o
     nível (`N1–N7`) automaticamente para esse complemento.

## Passo 1 — Pre-Flight Intake (5 Dimensões) + Decisão Automática de Nível
Antes de disparar buscas ou subagentes, leia
[references/intake-protocol.md](./references/intake-protocol.md) e pergunte em
**1 turno curto** apenas as dimensões abertas (*Adaptive Skip*):
1. **Tipo (`A–E`)** — desliga motores irrelevantes (ex.: `E` pula web).
2. **Objetivo & Custo de Errar** (Porta 1 irreversível vs. Porta 2 reversível).
3. **Restrições & Anti-escopo** (orçamento, prazo, região, o que NÃO entra).
4. **Âncoras / Exemplos / O que já sabe ou descartou**.
5. **Formato de Saída & Papel do Crítico**.

- **Decisão automática do nível (`N1–N7`):** o usuário **não** precisa escolher
  o nível. Após receber as respostas (ou os defaults), aplique a **Matriz de
  Decisão Automática** em `references/intake-protocol.md` (regra da parcimônia
  no empate; override manual se o usuário escrever `N<k>`), anuncie em 1 linha
  o nível escolhido + motivo e inicie imediatamente — sem um 2º turno de
  confirmação.
- **Regra de bypass:** se o usuário escrever `--direto`, `vai no padrão`,
  `N<k> direto`, ou já trouxer todas as informações essenciais, pule as
  perguntas, anuncie o nível calculado automaticamente em 1 linha e execute.
- Após definir o nível, se `N >= 4` (ou retomável), grave `research/<slug>/OBJETIVO.md`.

## Passo 2 — Roteador Estrito por Nível (`N1–N7`)
Consulte [references/research-levels.md](./references/research-levels.md) e
obedeça o orçamento exato do nível escolhido:

- **`N1` (Cirúrgico · 0 subagentes · ~1x):** 1 motor ótimo, 2–3 buscas, 1–2
  fontes lidas (`prompt`/`max_chars`), 1 contra-checagem rápida, crítica inline
  compacta (veredito + confiança + 1 risco + próximo passo). Sem disco salvo se pedido.
- **`N2` (Focado · 0 subagentes · ~2x):** 1–2 motores, 4–5 buscas, 3–4 fontes
  lidas, 1 busca dedicada de contra-evidência, crítica inline estruturada
  (veredito + premissa crítica + trade-offs + *Kill Criteria* + ação). `STATE.md` opcional.
- **`N3` (Comparativo Sólido · 0 subagentes · ~3.5x):** 2 motores, 6–8 buscas,
  5–6 fontes primárias, contra-evidência + tabela comparativa + Steelman +
  Pre-Mortem curto. Grava `DOSSIE.md` compacto + `STATE.md`.
- **`N4` (Dossiê Econômico · 0 subagentes · ~5x):** até 3 motores, 8–12 buscas,
  6–10 fontes (máx. 1 PDF via resumo focalizado), 3 ondas na thread com
  `max_chars`. Grave `DOSSIE.md` primeiro; depois execute análise crítica em
  etapa separada gerando `CRITICA.md` + `STATE.md`.
- **`N5` (Híbrido · 1 subagente · ~7–9x):** 1º limiar de subagente. Coleta na
  thread (10–14 buscas, até 2 PDFs — ou 1 `deep-researcher` `flash` se PDFs
  pesados) e grave `OBJETIVO.md`, `DOSSIE.md`, `SOURCES.json`. Invoque **1
  subagente `critical-analyst` (`model: "pro"`) em contexto frio** (sem histórico
  de busca, **0 loops de retorno**).
- **`N6` (Dupla Dedicada + Gate · 2–3 subagentes · ~12–18x):** dispare 1–2
  `deep-researcher` (`model: "flash"`) em frentes disjuntas paralelas
  (`tracks/*.md`) + `paper-processing` (até 3 PDFs) + `citation-checker` (se
  científico). Consolide `DOSSIE.md`/`SOURCES.json` e invoque `critical-analyst`
  (`model: "pro"`) em contexto frio. Se retornar `LACUNAS_CRITICAS`, rode no
  máximo **1 ciclo cirúrgico** e acorde o mesmo subagente via `send_message`.
- **`N7` (Investigação Máxima / Porta 1 · 4–6 subagentes ou `/swarm` · ~25–40x):**
  3–4 frentes disjuntas paralelas (`deep-researcher` `flash`) + **1 subagente
  exclusivo Red-Team / Contra-Evidência (`flash`)** + motores externos se
  conectados (`tavily`/`perplexity`/`gemini-api`) + até 5–8 PDFs +
  `citation-checker` completo + `critical-analyst` (`pro`) em contexto frio
  com Gate (máx. 1 retorno), sensibilidade e efeitos de 2ª/3ª ordem.

> **Invariantes desde o `N1`:** nunca responder só com snippets; sempre citar
> URL/DOI + data + tag (`[PRIMÁRIA|SINAL-30D|SECUNDÁRIA|INFERÊNCIA]`); sempre
> incluir contra-evidência/limite real; nunca ficar em cima do muro.

## Passo 3 — Checkpoint e Relatório do Nível
1. Atualize `research/<slug>/STATE.md` (`N3+`, ou `N2` se retomável).
2. Entregue o resultado posicionado (com links para arquivos gravados, quando houver).
3. Feche **toda** resposta com o bloco **`Relatório do Nível Executado`**
   definido em `references/research-levels.md`.
