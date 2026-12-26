# Protocolo Intel Duo — Rigor e Economia de Contexto (v1.2)

- **Pre-Flight Intake + Nível Automático:** antes de pesquisar ou acionar subagentes, faça 1 turno curto cobrindo as 5 dimensões abertas (tipo `A–E`, objetivo/Porta 1–2, restrições, o que já sabe/descartou e saída), pulando o que já foi dito (*Adaptive Skip*) e aceitando `--direto` / `vai no padrão`. **Decida o nível (`N1–N7`) automaticamente** com base nas respostas (respeitando override explícito `N<k>`), anuncie em 1 linha e execute.
- **Escala `N1–N7`:** em `N1–N4` rode com **0 subagentes**; subagentes começam só no **`N5`** (crítico frio `pro`), escalam para dupla paralela no `N6` e Red-Team exclusivo no `N7`. Respeite tetos de buscas/PDFs mesmo no `N1`, sempre lendo fontes reais com 1 contra-checagem.
- **Memória antes de busca:** antes de pesquisar um tema já iniciado, verifique `research/<slug>/STATE.md`. Nunca repita buscas já registradas.
- **Contexto limpo e separação rígida:** nunca despeje HTML bruto, PDFs inteiros ou JSONs extensos na conversa principal. Evidência vai em `DOSSIE.md`; crítica e decisão em `CRITICA.md`.
- **Rastreabilidade e posicionamento:** cite URL/DOI, data e tag (`[PRIMÁRIA|SINAL-30D|SECUNDÁRIA|INFERÊNCIA]`). Proíba "depende" sem veredito; feche toda execução com o **`Relatório do Nível Executado`**.
