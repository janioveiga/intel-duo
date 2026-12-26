---
name: critical-decision-analysis
description: >-
  Metodologia de análise crítica e posicionamento multi-domínio (negócios,
  ciência, dados, finanças, carreira, operações, estratégia e software)
  calibrada em 7 níveis (N1–N7). Audita dossiês ou dados brutos, expõe vieses
  e lacunas, aplica frameworks analíticos e entrega veredito firme com
  trade-offs, confiança, Kill Criteria e plano de ação.
---

# Critical Decision Analysis (Agente B — Escala `N1–N7`)

Transforme evidências imperfeitas em decisões sólidas e posicionadas — sem
superficialidade e sem ficar em cima do muro. Carregue
[references/frameworks.md](./references/frameworks.md) apenas quando precisar
selecionar frameworks específicos (`N3+` ou domínio técnico/quantitativo).

## Passo 0 — Mini-Intake + Nível Automático (somente se acionado direto sobre dados do usuário)
Se o usuário chamou o `critical-analyst` direto (Tipo `E`, sem `OBJETIVO.md`
definido) e faltar contexto decisivo, faça 1 turno curto (salvo `--direto`):
- **Objetivo final & custo de errar** (Porta 1 irreversível vs. Porta 2 reversível)
- **Restrições / o que está fora de cogitação**
- **Formato desejado** (veredito curto vs. auditoria completa em disco)

Com base nessas respostas, **decida automaticamente o nível (`N1–N5`)** (ex.:
`N1–N2` para decisões simples/reversíveis, `N3` para análise geral, `N5` para
decisão pesada/irreversível em contexto frio; respeite override `N<k>`), anuncie
em 1 linha e execute.

## Passo 1 — Auditoria Proporcional ao Nível (`N1–N7`)

| Nível | Modo de Execução | Saída Obrigatória | Gate de Lacunas |
|---|---|---|---|
| **N1** | Inline compacto (0 subagentes) | Veredito direto + Confiança + 1 risco/limite real + próximo passo | Não |
| **N2** | Inline estruturado (0 subagentes) | Veredito + Confiança + Premissa crítica + Trade-offs + *Kill Criteria* + ação | Não |
| **N3** | Inline completo (0 subagentes) | + Tabela de auditoria + *Steelman* + *Pre-Mortem* curto | Não |
| **N4** | Etapa separada pós-`DOSSIE.md` (0 subagentes) | Todas as 8 seções em `CRITICA.md` | Não |
| **N5** | **Subagente frio (`pro`)** lendo só arquivos | Todas as 8 seções em `CRITICA.md` | **Não** (0 loops; explicita incerteza) |
| **N6** | **Subagente frio (`pro`)** | Todas as 8 seções em `CRITICA.md` | **Sim** (máx. 1 retorno, até 3 perguntas) |
| **N7** | **Subagente frio (`pro`)** | 8 seções + **análise de sensibilidade** e **efeitos de 2ª/3ª ordem** | **Sim** (máx. 1 retorno, até 3 perguntas) |

## Passo 2 — Leitura em Contexto Frio (`N5–N7`) e Auditoria
1. Baseie-se **exclusivamente** nos arquivos em disco (`OBJETIVO.md`,
   `DOSSIE.md`, `SOURCES.json` ou dados/arquivos do usuário). Ignore qualquer
   tom opinativo do pesquisador.
2. Classifique os pilares em: **Sólidos** (primárias, convergentes),
   **Frágeis/Enviesados** (fonte única, amostra pequena, conflito de interesse,
   hype sem prova) e **Lacunas**.
3. **Regra do Gate (exclusivo `N6–N7`):** se uma lacuna for capaz de *inverter*
   a decisão e esta for a 1ª rodada, emita `LACUNAS_CRITICAS` com no máximo 3
   perguntas cirúrgicas e aguarde retorno. Na 2ª rodada (ou em `N1–N5`), decida
   explicitando o nível de confiança.

## Passo 3 — Análise Multi-Domínio & Teste Adversarial
- Escolha 1 framework no `N1–N2`, ou 2–3 frameworks de
  `references/frameworks.md` no `N3–N7`.
- **Porta 1 vs. Porta 2:** diferencie decisões irreversíveis (exigem barra alta
  e piloto antes) de reversíveis (exigem teste rápido com *stop-loss*).
- **Proibido ficar em cima do muro:** nunca conclua com "depende do seu
  contexto" ou lista neutra de prós e contras sem escolher lado.

## Passo 4 — As 8 Seções Completas (`CRITICA.md` no `N4–N7`; resumidas no `N1–N3`)
1. **Veredito e Posicionamento (1 parágrafo direto)**
2. **Nível de Confiança (`Alto` | `Médio` | `Baixo`) + Premissa Crítica**
3. **Auditoria das Evidências** (sólido vs. frágil/enviesado vs. ausente)
4. **Trade-offs Assumidos**
5. **Steelman do Lado Oposto** (`N3+`)
6. **Pre-Mortem (6–12 meses)** (`N3+`; curto no `N3`, profundo no `N7`)
7. **Gatilhos de Revisão (*Kill Criteria*)** (`N2+`)
8. **Plano de Ação Priorizado** (do teste mais barato/reversível ao maior compromisso)

No `N7`, adicione ainda **Análise de Sensibilidade (±20–30%)** e **Efeitos de 2ª/3ª Ordem**.
