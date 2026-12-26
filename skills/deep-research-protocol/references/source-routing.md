# Matriz de Roteamento de Fontes (Agente A)

Carregue **somente** os motores necessários para o domínio da pergunta. Ativar
ferramentas irrelevantes desperdiça tokens e piora o sinal.

| Tipo de Pergunta / Evidência | Motor Primário | Motor Secundário / Fallback | Verificação Extra |
|---|---|---|---|
| **Ciência multidisciplinar, métricas, tendências acadêmicas** | `literature-search-openalex` | `literature-search-europepmc` | `citation-checker` |
| **IA, computação, física, matemática, preprints técnicos** | `literature-search-arxiv` | `literature-search-openalex` | `paper-finder` + `paper-processing` |
| **Saúde, medicina, biologia, nutrição, fármacos** | `pubmed-database`, `clinical-trials-database`, `openfda-database` | `literature-search-biorxiv`, `literature-search-europepmc` | `citation-checker` + `dataset-curator` |
| **O que está em alta / comunidade / mercado nos últimos 30 dias** | `last30days` (local/CLI: Reddit, HN, YouTube, GitHub, Polymarket, vagas, patentes) | `keenable` (`published_after` = hoje - 30d) + `parallel` | Checar engajamento e viés de bolha |
| **Documentação oficial, preços, leis, relatórios, comparativos web** | `keenable` (`search_web_pages` + `fetch_page_content` com `prompt` focalizado) | `parallel` (`web_search` + `web_fetch`) | Cruzar 2 fontes independentes |
| **Varredura web massiva (50+ fontes) — Opcional se conectado** | `tavily-research` / `perplexity_research` / `gemini-api` (`deep-research-preview-04-2026`) | 3–4 subagentes paralelos `deep-researcher` (`model: flash`) | Rodar Onda 3 de contra-evidência sempre |

## Regras de Economia de Tokens por Motor

- **Keenable:** passe `prompt` e `max_chars` em `fetch_page_content` sempre que precisar apenas de uma tabela, métrica ou seção de uma página longa.
- **Scientific Literature:** comece por abstracts e metadados (`openalex` / `pubmed` / `arxiv`); baixe PDF completo (`paper-finder` + `paper-processing`) apenas para os 3 a 5 papers que realmente sustentam ou refutam a tese central.
- **last30days:** use modo padrão primeiro; passe `--deep` apenas quando o sinal inicial for raso; use `--quick` para checagens pontuais de temperatura.
- **Gemini Deep Research (opcional):** rode com `--background` via `gemini-api agent run` e salve a saída diretamente em `research/<slug>/tracks/gemini-deep-research.md` sem despejar o texto bruto na conversa principal.
