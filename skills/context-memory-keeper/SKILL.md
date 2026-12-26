---
name: context-memory-keeper
description: >-
  Mantém estado compacto e persistente de pesquisas e análises em
  research/<slug>/ (OBJETIVO.md, STATE.md, DOSSIE.md, CRITICA.md, SOURCES.json)
  alinhado à escala N1–N7 para evitar retomadas caras, re-pesquisas
  desnecessárias e estouro de tokens entre sessões.
---

# Context Memory Keeper (Alinhado à Escala `N1–N7`)

Padronize a memória em disco para que qualquer retomada (mesmo semanas depois,
em outro chat) custe menos de ~1.000 tokens de contexto inicial — gravando em
disco apenas o proporcional ao nível da pesquisa.

## Política de Persistência por Nível

| Nível | O que gravar em `research/<slug>/` |
|---|---|
| **N1** | **Nada** (resposta direta na conversa, salvo se o usuário pedir para salvar). |
| **N2** | `STATE.md` **opcional** (apenas se o tema parecer retomável). |
| **N3** | `DOSSIE.md` compacto + `STATE.md`. |
| **N4** | Pasta completa: `OBJETIVO.md`, `DOSSIE.md`, `CRITICA.md`, `STATE.md`. |
| **N5** | Pasta completa + `SOURCES.json`. |
| **N6–N7** | Pasta completa + `SOURCES.json` + `tracks/*.md` (uma frente por subagente). |

## Estrutura Completa por Tema (`N4–N7`)

```text
research/<slug>/
├── OBJETIVO.md      # Pergunta central, tipo (A–E), objetivo, restrições, Porta 1/2, anti-escopo
├── STATE.md         # Checkpoint ultra-compacto (<= 40 linhas) — lido primeiro em toda retomada
├── DOSSIE.md        # Evidências rastreáveis, contra-evidências, lacunas e questões críticas
├── CRITICA.md       # Auditoria, veredito posicionado, trade-offs, Kill Criteria e plano de ação
├── SOURCES.json     # Índice estruturado de fontes (id, title, url_or_doi, date, type, reliability_note)
└── tracks/          # Notas intermediárias de subagentes paralelos (nunca re-lidas na íntegra no chat principal)
```

## Formato Obrigatório de `STATE.md` (Máximo 40 linhas)

```markdown
# Estado — <Título do Tema>
- **Slug:** `<slug>`
- **Última atualização:** YYYY-MM-DD
- **Fase atual:** `MAPEAMENTO` | `PESQUISA` | `AUDITORIA` | `CONCLUIDO`
- **Nível executado:** `N<k>` — <Nome> (Tipo `<A–E>`, Loops de lacunas: `<0|1>`)
- **Orçamento/Fontes:** `<X>` buscas · `<Y>` fontes lidas · `<Z>` PDFs · `<0..6>` subagentes
- **Objetivo (1 linha):** ...

## Frentes já cobertas (NÃO re-pesquisar sem motivo)
- [x] Frente 1 — resumo em 1 linha (`tracks/frente-1.md` ou `DOSSIE.md`)

## Decisão / Veredito Atual
- **Posição:** ... (Confiança: Alto/Médio/Baixo)
- **Kill Criteria:** ...

## Pendências / Próximas Variáveis (se retomar)
- [ ] ...
```

## Regras de Retomada Econômica
1. **Leia apenas `STATE.md` primeiro** (e `OBJETIVO.md` se precisar rever restrições). Só abra seções específicas de `DOSSIE.md` ou `CRITICA.md` afetadas pelo delta.
2. **Não refaça o intake completo na retomada:** confirme só o delta novo e o nível (`N1–N7`) desejado.
3. **Nunca releia `tracks/*.md`** a menos que o usuário peça auditoria de uma fonte específica.
4. **Atualize `STATE.md` ao final de cada entrega `N3+`** (ou `N2` quando criado).
