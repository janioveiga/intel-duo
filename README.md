# Intel Duo (`v1.2.0`)

**Dupla de agentes para Google Antigravity focada em pesquisa profunda multi-fonte, análise crítica multi-domínio com posicionamento firme e economia real de tokens.**

O `intel-duo` substitui respostas genéricas e sessões caras por um sistema coordenado em torno de **2 agentes especialistas**, **4 skills modulares**, **regras enxutas** e **1 hook leve de retomada de estado**:

- **Agente A (`deep-researcher`, tier `flash`):** coleta evidências primárias em 3 ondas (frentes disjuntas → leitura real de fontes → contra-evidência obrigatória), roteando sob demanda entre literatura científica, pulso dos últimos 30 dias, extração web limpa e motores opcionais de Deep Research.
- **Agente B (`critical-analyst`, tier `pro`):** audita dossiês ou dados brutos (de **qualquer domínio** — negócios, ciência, saúde, finanças, carreira, operações, dados ou software) em **contexto frio**, expõe vieses e lacunas e entrega veredito claro com trade-offs, *Steelman*, *Pre-Mortem*, *Kill Criteria* e plano de ação.

---

## Sumário

1. [Arquitetura e Fluxo de Cooperação](#arquitetura-e-fluxo-de-cooperação)
2. [Pre-Flight Intake e Decisão Automática de Nível](#pre-flight-intake-e-decisão-automática-de-nível)
3. [Escala Calibrada de 7 Níveis (`N1`–`N7`)](#escala-calibrada-de-7-níveis-n1n7)
4. [Economia de Tokens e Memória Persistente](#economia-de-tokens-e-memória-persistente)
5. [Estrutura do Repositório](#estrutura-do-repositório)
6. [Plugins e Skills da Stack](#plugins-e-skills-da-stack)
7. [Guia de Instalação](#guia-de-instalação)
8. [Como Usar no Dia a Dia](#como-usar-no-dia-a-dia)
9. [Modelos Recomendados no Antigravity](#modelos-recomendados-no-antigravity)

---

## Arquitetura e Fluxo de Cooperação

Em vez de criar um 3º agente gerente (que reprocessa tokens e gera efeito telefone sem fio), a coordenação acontece na **conversa principal** via skill `intel-orchestrator`. Os dados pesados ficam isolados em disco (`research/<slug>/`) e nos subagentes descartáveis.

```mermaid
flowchart TD
    U["Usuário (Pedido)"] --> O["Conversa Principal (Skill: intel-orchestrator)"]
    O -->|"Passo 0: Checa memória"| M["research/slug/STATE.md + OBJETIVO.md"]
    O -->|"Passo 1: Pre-Flight Intake (5 dimensões, Adaptive Skip)"| I["Decisão Automática de Nível (N1–N7)"]

    I -->|"N1–N4 (0 subagentes)"| S["Execução direta rigorosa na thread<br/>(tetos de busca/fetch + crítica inline)"]
    I -->|"N5 (1 subagente)"| H["Coleta + DOSSIE.md → Subagente critical-analyst (pro, frio, 0 loops)"]
    I -->|"N6–N7 (2–6 subagentes)"| A["Subagentes deep-researcher (flash) paralelos<br/>+ Red-Team exclusivo no N7"]

    A --> D["DOSSIE.md + SOURCES.json + tracks/*.md"]
    D -->|"Contexto frio (sem histórico do Agente A)"| B["Subagente critical-analyst (pro)"]
    B -->|"Gate de Lacunas (máx. 1 retorno)"| G{"Lacuna fatal?"}
    G -->|"Sim (1 rodada cirúrgica)"| A
    G -->|"Não / Fechado"| C["CRITICA.md + Atualiza STATE.md"]
    S & H & C --> R["Entrega posicionada + Relatório do Nível Executado"]
```

---

## Pre-Flight Intake e Decisão Automática de Nível

Antes de gastar buscas ou subagentes, o sistema faz **1 único turno curto** cobrindo apenas o que ainda não foi dito (*Adaptive Skip*) em **5 dimensões**:

1. **Tipo / Natureza (`A–E`):**
   - `A)` Decisão / Comparativo
   - `B)` Científica / Técnica
   - `C)` Pulso 30 dias / Mercado
   - `D)` Diagnóstico / Território novo
   - `E)` Auditoria de material próprio (**pula 100% da busca web**)
2. **Objetivo Final & Custo de Errar:** **Porta 1** (irreversível / alto impacto) vs. **Porta 2** (reversível / teste barato).
3. **Restrições, Critérios Inegociáveis & Anti-escopo:** orçamento, prazo, região (ex.: Brasil/BRL) e o que **não** entra.
4. **Âncoras / Exemplos / O que Você Já Sabe ou Descartou:** corta conteúdo introdutório e buscas redundantes.
5. **Formato de Saída & Papel do Crítico:** resposta direta posicionada, tabela + veredito, dossiê em disco ou somente pesquisa.

Com base nas respostas, o sistema **decide o nível (`N1–N7`) automaticamente**, anuncia o nível e o motivo em 1 linha e começa imediatamente — sem turno extra de confirmação.

- **Regra da parcimônia:** no empate entre dois níveis, escolhe o menor e avisa no relatório final se vale escalar.
- **Atalhos:** `vai no padrão`, `--direto` (pula o briefing) ou `N<k>` / `N<k> direto` (override manual de nível).
- **Uso isolado:** chamar `deep-researcher` ou `critical-analyst` diretamente também aciona um mini-intake rápido + nível automático (pulado automaticamente quando invocados como subagentes pelo orquestrador).

---

## Escala Calibrada de 7 Níveis (`N1`–`N7`)

Subagentes começam apenas no **`N5`** (~71% da escala), começando pelo **Crítico em contexto frio** — o maior salto de qualidade por token gasto, pois elimina o viés de confirmação.

| Nível | Nome | Subagentes | Motores Ativos | Buscas | Fontes Lidas | PDFs | Crítico | Persistência | Perfil de Tokens* |
|---|---|---|---|---:|---:|---:|---|---|---|
| **N1** | Cirúrgico | **0** | 1 motor ótimo | 2–3 | 1–2 (`prompt`/`max_chars`) | 0 | Inline compacto | Nenhuma (salvo se pedido) | **~1x** (~5k–12k) |
| **N2** | Focado | **0** | 1–2 motores | 4–5 | 3–4 | 0 | Inline estruturado | `STATE.md` opcional | **~2x** (~12k–25k) |
| **N3** | Comparativo Sólido | **0** | 2 motores | 6–8 | 5–6 | 0 | Inline completo (+ *Steelman*) | `DOSSIE.md` compacto + `STATE.md` | **~3.5x** (~25k–45k) |
| **N4** | Dossiê Econômico | **0** (teto sem subagente) | até 3 motores | 8–12 | 6–10 | 0–1 (resumo) | Etapa separada pós-`DOSSIE.md` | Pasta completa | **~5x** (~45k–70k) |
| **N5** | Híbrido — Crítico Frio | **1** (`critical-analyst` `pro`) | até 3 motores | 10–14 | 8–12 | até 2 | **Subagente frio** (0 loops) | Pasta completa + `SOURCES.json` | **~7–9x** (~70k–110k) |
| **N6** | Dupla Dedicada + Gate | **2–3** (1–2 `flash` + 1 `pro`) | 3 + `citation-checker` | 14–22 | 12–18 | até 3 | **Subagente frio + Gate** (máx. 1 retorno) | Pasta + `tracks/` + `SOURCES.json` | **~12–18x** (~120k–200k) |
| **N7** | Investigação Máxima (Porta 1) | **4–6** (3–4 `flash` + 1 Red-Team `flash` + 1 `pro`, ou `/swarm`) | Todos + opcional externo | 22–35+ | 18–30+ | 5–8 | **Subagente frio + Gate** + sensibilidade & 2ª/3ª ordem | Pasta + `tracks/` + `SOURCES.json` | **~25–40x** (~250k–450k+) |

*\*Estimativas aproximadas de consumo total (entrada + saída + subagentes).*

### Os 5 Invariantes desde o `N1` (por que o nível baixo nunca é superficial)
1. **Nunca responder só com snippets:** leitura real de ao menos 1–2 fontes primárias com extração focalizada.
2. **Rastreabilidade obrigatória:** URL/DOI + data + tag (`[PRIMÁRIA|SINAL-30D|SECUNDÁRIA|INFERÊNCIA]`).
3. **Mínimo 1 contra-checagem:** sempre aponta ao menos 1 limite, exceção ou risco real.
4. **Proibido ficar em cima do muro:** sempre entrega veredito claro para o objetivo declarado.
5. **Relatório do Nível Executado:** toda resposta fecha com um mini-bloco informando nível, critérios de escolha, motores usados/desligados, subagentes, buscas, fontes lidas, perfil de consumo e se vale escalar.

---

## Economia de Tokens e Memória Persistente

- **Progressive Disclosure:** `SKILL.md` enxutos (< 5.5 KB) e `rules/AGENTS.md` com ~1.3 KB; protocolos longos (`intake-protocol.md`, `research-levels.md`, `source-routing.md`, `frameworks.md`) ficam em `references/` e só entram em contexto quando acionados.
- **Checkpoint em disco (`research/<slug>/STATE.md`):** retomadas em dias ou chats seguintes leem apenas `STATE.md` (~500–800 tokens) e executam somente o delta.
- **Hook `SessionStart` ([session-state-hint.sh](./scripts/session-state-hint.sh)):** detecta automaticamente dossiês `research/*/STATE.md` ativos no workspace e injeta apenas 1 linha de ponteiro no início da sessão (zero custo nos turnos seguintes).
- **Subagentes descartáveis (`flash`):** HTML, PDFs e JSONs extensos morrem dentro do subagente; apenas extratos citados sobem para a conversa principal.

---

## Estrutura do Repositório

```text
intel-duo/
├── plugin.json                                           # Manifesto oficial Antigravity (v1.2.0)
├── hooks.json                                            # Hook SessionStart
├── README.md                                             # Documentação completa
├── scripts/
│   └── session-state-hint.sh                             # Detecta research/*/STATE.md no início da sessão
├── rules/
│   └── AGENTS.md                                         # Regras curtas sempre ativas (~1.3 KB)
├── agents/
│   ├── deep-researcher.md                                # Agente A (tier flash)
│   └── critical-analyst.md                               # Agente B (tier pro)
└── skills/
    ├── intel-orchestrator/
    │   ├── SKILL.md                                      # Orquestrador principal (v1.2)
    │   └── references/
    │       ├── intake-protocol.md                        # 5 dimensões + Matriz de Nível Automático
    │       └── research-levels.md                        # Fichas N1–N7 + Template de Relatório
    ├── deep-research-protocol/
    │   ├── SKILL.md                                      # Protocolo 3 ondas com tetos por nível
    │   └── references/
    │       └── source-routing.md                         # Roteamento por domínio/motor
    ├── critical-decision-analysis/
    │   ├── SKILL.md                                      # Auditoria fria, Gate e posicionamento
    │   └── references/
    │       └── frameworks.md                             # Frameworks multi-domínio
    └── context-memory-keeper/
        └── SKILL.md                                      # Política de persistência N1–N7 e STATE.md
```

---

## Plugins e Skills da Stack

| Plugin / Pacote | Papel | Custo / Chave | Obrigatório? |
|---|---|---|---|
| **`intel-duo`** *(este repositório)* | Agentes A & B, orquestração, intake, níveis `N1–N7`, memória e hook | Gratuito | **Sim** |
| **`scientific-literature`** (Antigravity Marketplace) | arXiv, PubMed, OpenAlex, Europe PMC, bioRxiv, ClinicalTrials, openFDA, `paper-finder`, `paper-processing`, `dataset-curator`, `citation-checker` | Gratuito (`OPENALEX_API_KEY` gratuita opcional) | **Sim** |
| **`keenable`** (Antigravity Marketplace) | Busca web para agentes + leitura de URLs em Markdown limpo (`prompt`/`max_chars`/data) | **100% gratuito / keyless** | **Sim** |
| **`parallel`** (Antigravity Marketplace) | `web_search` + `web_fetch` como segunda via web limpa | **100% gratuito / keyless** | **Sim** |
| **`last30days`** (`mvanhorn/last30days-skill`) | Pulso dos últimos 30 dias (Reddit, HN, GitHub, YouTube, Polymarket, vagas, patentes) | Grátis nas fontes base; chaves opcionais p/ X, TikTok/IG completos, LinkedIn | **Sim (local/CLI)** *(fallback automático via `keenable` no Remote)* |
| **`superpowers`** (Antigravity Marketplace) | Disciplina de paralelismo e verificação | Gratuito | Recomendado |
| **`tavily` / `perplexity` / `gemini-api`** | Deep Research em nuvem para investigações massivas (`N7`) | Requer API key | Opcional (encaixe pronto) |

---

## Guia de Instalação

### 1. Instalar no Antigravity Local (App / CLI)

```bash
# 1. Plugins base do Marketplace / GitHub
agy plugin install scientific-literature
agy plugin install https://github.com/keenableai/keenable-antigravity
agy plugin install https://github.com/parallel-web/parallel-antigravity-plugin

# 2. Skill open-source last30days + yt-dlp (Python 3.12+)
npx skills add mvanhorn/last30days-skill -g
python3 -m pip install -U yt-dlp

# 3. Instalar o Intel Duo direto deste repositório (ou de um clone local)
git clone https://github.com/janioveiga/intel-duo.git
agy plugin validate --strict ./intel-duo
agy plugin install ./intel-duo
agy plugin list
```

### 2. Usar também no Antigravity Remote Agents (Web / Mobile)

1. Conecte no **Marketplace** os plugins `scientific-literature`, `keenable`, `parallel` e `superpowers`.
2. Copie `agents/`, `skills/`, `rules/` e `hooks.json` para `.agents/` na raiz do repositório conectado ao seu projeto (ou use as 4 skills salvas na sua conta do Antigravity).
3. Quando `last30days` não estiver disponível na nuvem, o protocolo faz **fallback automático** para `keenable` (`published_after` = últimos 30 dias) + `parallel`.

---

## Como Usar no Dia a Dia

- **Fluxo completo com briefing + nível automático (padrão):**
  > *"Use o `intel-orchestrator`: quero pesquisar [tema ou decisão]."*
- **Pulando o briefing (nível automático pelos dados do prompt):**
  > *"Use o `intel-orchestrator` `--direto`: quero decidir entre [A] e [B] para [objetivo], orçamento [X], já descartei [Y]."*
- **Forçando um nível específico (override manual):**
  > *"`intel-orchestrator` `N3 direto`: compare [A vs B] considerando [restrições]."*
- **Só o Agente A (sem opinião):**
  > *"Use o `deep-researcher` para investigar [tema]."*
- **Só o Agente B (auditoria crítica de PDFs/planilhas/dados próprios):**
  > *"Use o `critical-analyst` nestes dados considerando meu objetivo [Y]."*
- **Retomada econômica em outro dia ou conversa:**
  > *"Retome `research/<slug>/STATE.md` considerando agora [nova variável]."*

---

## Modelos Recomendados no Antigravity

| Papel | Modelo recomendado | Motivo |
|---|---|---|
| **Conversa Principal (`intel-orchestrator`)** | **Orchestrator** ou **Gemini Neon** (`Thinking High`) | Planeja frentes sem redundância, calibra o nível e coordena o handoff. |
| **Agente A (`deep-researcher`, subagentes)** | **Gemini Helium** (`model: flash`) | Rápido e econômico para leitura paralela de alto volume. |
| **Agente B (`critical-analyst`, subagente frio)** | **Gemini Neon** (`High`/`Extra`) ou **Gemini Carbon** (`model: pro`) | Raciocínio profundo para detectar vieses, pesar trade-offs e sustentar o veredito. |

---

## Licença

MIT
