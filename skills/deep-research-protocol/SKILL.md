---
name: deep-research-protocol
description: >-
  Protocolo de pesquisa profunda multi-fonte calibrado em 7 níveis (N1–N7), com
  mapeamento disjunto, coleta primária seletiva, contra-evidência obrigatória
  e tetos rígidos de buscas/tokens. Use para investigar temas combinando
  scientific-literature, last30days, keenable/parallel e motores opcionais.
---

# Deep Research Protocol (Agente A — Escala `N1–N7`)

Execute pesquisas com rigor desde o `N1` e orçamento controlado. Consulte
[references/source-routing.md](./references/source-routing.md) para escolher
**somente** os motores do tipo de pesquisa (`A–E`).

## Passo 0 — Mini-Intake + Nível Automático (somente se acionado direto, sem `intel-orchestrator`)
Se você foi chamado direto pelo usuário (e não como subagente com `OBJETIVO.md`
e nível já definidos), pergunte em 1 turno curto antes de buscar (pulando o que
já estiver claro ou se vier `--direto`):
- **Tipo** (`A` Decisão, `B` Científica, `C` 30d/Mercado, `D` Diagnóstico, `E` Material próprio)
- **Objetivo & Custo de errar** (Porta 1 irreversível vs. Porta 2 reversível)
- **Restrições / O que já sabe ou descartou**

Com base nessas respostas, **decida automaticamente o nível (`N1–N7`)** (respeitando
override explícito se o usuário escrever `N<k>`), anuncie em 1 linha o nível e
o motivo e inicie. Se `research/<slug>/STATE.md` existir, leia apenas `STATE.md`
e `OBJETIVO.md` e pesquise **somente o delta**.

## Passo 1 — Obedecer Tetos Rígidos por Nível

| Nível | Motores | Buscas | Fontes lidas (`prompt`/`max_chars`) | PDFs | Contra-evidência | Persistência |
|---|---|---:|---:|---:|---|---|
| **N1** | 1 ótimo | 2–3 | 1–2 | 0 | 1 contra-checagem rápida | Não (salvo se pedido) |
| **N2** | 1–2 | 4–5 | 3–4 | 0 | 1 busca dedicada | `STATE.md` opcional |
| **N3** | 2 | 6–8 | 5–6 | 0 | 1–2 buscas dedicadas | `DOSSIE.md` compacto + `STATE.md` |
| **N4** | até 3 | 8–12 | 6–10 | 0–1 (resumo) | Onda 3 completa | Pasta completa |
| **N5** | até 3 | 10–14 | 8–12 | até 2 | Onda 3 completa | Pasta completa + `SOURCES.json` |
| **N6** | 3 + `citation-checker` | 14–22 | 12–18 | até 3 | Onda 3 em frentes disjuntas | Pasta + `tracks/` + `SOURCES.json` |
| **N7** | Todos + opcional externo | 22–35+ | 18–30+ | 5–8 | **Subagente Red-Team exclusivo** | Pasta + `tracks/` + `SOURCES.json` |

## Passo 2 — Onda 1: Plano de Frentes Disjuntas
- Em `N1–N2`, use 1 única frente direta (economia máxima).
- Em `N3–N5`, quebre em 2–3 frentes sem sobreposição.
- Em `N6–N7`, quebre em frentes paralelas isoladas (`tracks/<frente>.md`).
- **Carregue apenas** a skill específica necessária para o domínio (ex.: nunca
  carregue todas as skills científicas de uma vez).

## Passo 3 — Onda 2: Coleta Real (Snippets Não Bastam)
- Leia o texto real das fontes principais (`fetch_page_content` com `prompt` e
  `max_chars` no Keenable, `web_fetch` no Parallel, ou `paper-finder` +
  `paper-processing` em artigos dentro do teto de PDFs do nível).
- **Anti-alucinação científica (`N6–N7`, ou `N5` crítico):** rode
  `citation-checker` nas referências centrais.
- **Fallback automático do `last30days`:** se indisponível no ambiente, use
  `keenable` (`published_after` = hoje - 30 dias) + `parallel` mirando
  discussões reais (Reddit, HN, GitHub) e registre no relatório.

## Passo 4 — Onda 3: Contra-Evidência Obrigatória
- **`N1`:** ao menos 1 contra-ponto/limite/exceção real em fonte confiável.
- **`N2–N6`:** buscas dedicadas (`limitations`, `failures`, `criticism`,
  estudos negativos, conflitos de interesse, custos ocultos).
- **`N7`:** frente/subagente exclusivo de Red-Team dedicado apenas a derrubar
  os achados da Onda 2.

## Passo 5 — Rotulagem & Saída Enxuta
- Marque cada afirmação central com `[PRIMÁRIA]`, `[SINAL-30D]`, `[SECUNDÁRIA]`
  ou `[INFERÊNCIA]`, **data** e **URL/DOI**.
- Quando gravar em disco (`N3+`), estruture `DOSSIE.md` com: *Resumo dos Fatos*,
  *Achados por Frente*, *Contra-Evidências/Contradições*, *Lacunas*, *Questões
  Críticas para o Agente B*; e `SOURCES.json` no `N5+`.
- Na resposta ao chamador, entregue apenas sumário compacto (<= 400 palavras) +
  questões críticas + caminhos gravados + mini-dados para o **`Relatório do
  Nível Executado`** (buscas, fontes lidas, PDFs, motores usados e desligados).
