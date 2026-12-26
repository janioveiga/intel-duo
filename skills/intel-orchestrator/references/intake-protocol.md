# Protocolo de Pre-Flight Intake (Perguntas Pré-Pesquisa + Nível Automático)

Antes de gastar buscas, PDFs ou subagentes, execute um briefing curto que
maximiza o ganho de informação por token gasto. O usuário **não precisa escolher
o nível (`N1–N7`) manualmente**: o nível é **decidido automaticamente** a partir
das respostas do intake (respeitando override explícito se o usuário digitar
`N<k>`).

## As 5 Dimensões do Intake

1. **Tipo / Natureza da Pesquisa**
   - `A) Decisão / Comparativo` (escolher entre opções, fornecedores, estratégias)
   - `B) Científica / Técnica` (evidência empírica, papers, ensaios, estado da arte)
   - `C) Pulso 30 dias / Mercado` (tendências recentes, comunidade, lançamentos, risco)
   - `D) Diagnóstico / Território novo` (mapear um assunto desconhecido com rigor)
   - `E) Auditoria de material próprio` (analisa PDFs, planilhas ou textos do usuário — **pula busca web**)
   - *Economia:* desliga motores irrelevantes (ex.: `E` corta 100% da coleta web).

2. **Objetivo Final & Custo de Errar (Porta 1 vs. Porta 2)**
   - O que você vai *fazer* com essa resposta? É **Porta 1 (irreversível / alto
     impacto financeiro, pessoal, médico ou estratégico)** ou **Porta 2
     (reversível / teste barato)**?
   - *Economia:* é o principal calibrador automático do nível (`N1–N7`).

3. **Restrições, Critérios Inegociáveis & Anti-escopo**
   - Orçamento, prazo, região/contexto (ex.: Brasil/BRL), restrições legais ou
     técnicas, e **o que NÃO entra** na pesquisa.
   - *Economia:* elimina soluções inviáveis já nas queries iniciais.

4. **Âncoras / Exemplos / O que Você Já Sabe ou Descartou**
   - Links, nomes de opções, exemplos do que considera bom/ruim, ou caminhos já
     eliminados.
   - *Economia:* corta conteúdo introdutório redundante e buscas repetidas.

5. **Formato de Saída & Papel do Crítico**
   - Resposta direta posicionada, tabela comparativa + veredito, dossiê em disco
     (`research/<slug>/`), ou **somente pesquisa** (sem opinião/posicionamento).
   - *Economia:* evita gerar dossiês extensos quando basta um veredito conciso.

---

## Matriz de Decisão Automática de Nível (`N1`–`N7`)

Após receber as respostas (ou com os defaults em `--direto`), calcule o nível
automaticamente usando os critérios abaixo — **sem abrir um segundo turno para
pedir aprovação do nível**:

| Sinais combinados das respostas | Nível escolhido | Por quê |
|---|---|---|
| Fato pontual, checagem de regra/número/recurso único; Porta 2; 1 motor basta; saída direta | **`N1`** *(0 subagentes)* | Máxima precisão com custo mínimo (~1x) |
| Decisão pequena/reversível (Porta 2); 1–2 ângulos; precisa de contra-evidência dedicada mas sem comparativo amplo | **`N2`** *(0 subagentes)* | Prova + contra-prova + *Kill Criteria* (~2x) |
| Comparativo de 2–4 opções, diagnóstico padrão ou decisão reversível relevante; 2 motores; saída em tabela/dossiê curto | **`N3`** *(0 subagentes)* | Melhor custo-benefício padrão (~3.5x) |
| Estudo denso, múltiplos critérios/motores (até 3) ou dossiê completo em disco; risco moderado/reversível; sem necessidade de isolamento frio | **`N4`** *(0 subagentes)* | Teto de rigor sem overhead de subagentes (~5x) |
| Decisão de impacto relevante (financeiro, carreira, clínica ou negócio) onde **viés de confirmação** custa caro; ou auditoria pesada de material próprio (`E`) | **`N5`** *(1 subagente `pro` frio)* | Ativa o Crítico Frio sem pagar múltiplos coletores (~7–9x) |
| Decisão importante multi-frente (2+ domínios distintos), necessidade de `citation-checker` / 2–3 PDFs ou verificação cruzada com Gate de Lacunas | **`N6`** *(2–3 subagentes)* | Coleta paralela isolada + Crítico Frio com máx. 1 retorno (~12–18x) |
| **Porta 1 irreversível de altíssimo impacto** (M&A, mudança de país, investimento grande, parecer clínico/regulatório complexo) exigindo Red-Team dedicado e análise de sensibilidade | **`N7`** *(4–6 subagentes / `/swarm`)* | Cobertura máxima + Red-Team exclusivo + 2ª/3ª ordem (~25–40x) |

**Regras de desempate e ajuste:**
- **Regra da parcimônia:** em caso de dúvida entre dois níveis adjacentes, escolha o **menor** (economiza tokens) e indique no `Relatório do Nível Executado` se vale escalar.
- **Tipo `E` (material próprio):** nunca sobe acima de `N5` (pois não há coleta web paralela), usando `N1–N3` para análises diretas e `N5` quando o impacto exigir subagente `critical-analyst` em contexto frio.
- **Override manual:** se o usuário escrever explicitamente um nível (ex.: `N2`, `N6`, `N4 direto`), respeite o nível pedido pelo usuário.
- **Anúncio em 1 linha:** ao iniciar a execução, informe em 1 linha:
  > *"Nível definido automaticamente: `N<k>` (<Nome> · `<0..6>` subagentes · ~`<Nx>`) — motivo: `<critérios das respostas>`."*

---

## Regras de Execução (Anti-Fricção)

- **Adaptive Skip (regra de ouro):** NUNCA pergunte o que o usuário já informou
  no prompt. Liste em 1 linha como *"Entendido:"* e pergunte apenas as dimensões
  abertas (normalmente 2 a 4 linhas curtas).
- **Defaults explícitos:** proponha um valor padrão entre colchetes em cada
  pergunta aberta.
- **Atalho sempre visível:** finalize o bloco de intake com:
  > *"Responda curto (ex.: `A, Porta 2, até R$ 5k, já descartei X`) ou diga `vai no padrão` — eu escolho o nível ideal (`N1–N7`) automaticamente com base nisso."*
- **Um único turno de intake:** nunca faça duas rodadas de perguntas. Recebeu
  a resposta → calcula o nível automaticamente → executa.

## Regras de Bypass

- `--direto`, `vai no padrão` ou `N<k> direto` → infere os defaults, calcula
  (ou usa) o nível e executa imediatamente.
- Prompt já completo (tipo, objetivo/Porta 1–2, restrições claros) → pula o
  intake, anuncia o nível calculado automaticamente em 1 linha e executa.
- **Retomada via `STATE.md`:** não refaz o intake; confirma apenas o **delta**
  e calcula automaticamente o nível necessário para esse complemento.
- **Invocação como subagente:** pula o intake completamente.

---

## Exemplos de Intake Enxuto

### Exemplo 1 — Prompt vago do usuário
> *"Quero pesquisar suplementos para sono e foco."*

**Intake gerado (sem pedir nível):**
> Antes de gastar buscas, confirme o recorte (com base nisso eu defino o nível ideal automaticamente):
> 1. **Tipo:** `B) Científica/Técnica` (estudos humanos, dose e segurança)? `[padrão: B]`
> 2. **Objetivo / Custo de errar:** uso pessoal contínuo (Porta 2 ajustável)? `[padrão: uso pessoal + foco em segurança]`
> 3. **Restrições:** teto mensal, medicamentos atuais ou disponibilidade no Brasil? `[padrão: disponível no BR]`
> 4. **Já sabe / descartou:** já usa ou eliminou algo (ex.: melatonina, magnésio)? `[padrão: nenhum]`
> 5. **Saída:** ranking posicionado + protocolo prático ou só mapa de evidências? `[padrão: tabela + veredito]`
>
> *Responda curto (ex.: `B, já uso magnésio, máx R$ 150`) ou diga `vai no padrão`.*

**Resposta do usuário:** *"B, uso pessoal, já tomo magnésio, máx R$ 150, quero tabela + veredito"*
**Abertura da execução:**
> *Nível definido automaticamente: **`N3` (Comparativo Sólido · 0 subagentes · ~3.5x)** — comparativo científico reversível (Porta 2) com restrição de preço/BR e saída em tabela + veredito.*

### Exemplo 2 — Prompt já bem contextualizado
> *"Preciso decidir entre contratar PJ ou CLT para um dev sênior em 2027, orçamento total R$ 22k/mês, empresa no Simples Nacional (SP)."*

**Intake gerado (Adaptive Skip — pergunta só o que falta):**
> **Entendido:** Tipo `A` (Decisão/Comparativo) · Teto R$ 22k/mês · Simples Nacional (SP) · Horizonte 2027.
> Só 2 pontos rápidos para eu calibrar o nível e o recorte:
> 1. **Custo de errar:** contratação estratégica de longo prazo com risco trabalhista (Porta 1) ou teste de 3–6 meses (Porta 2)? `[padrão: longo prazo / alto impacto]`
> 2. **Âncoras:** já tem anexo do Simples (Fator R / Anexo III vs. V) ou alguma opção já descartada? `[padrão: comparar cenários comuns]`
>
> *Responda curto ou diga `vai no padrão`.*
