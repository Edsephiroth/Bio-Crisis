# Bio Crisis: Dark Metropolis — Registro Oficial de Decisões

> **Critério de fechamento (Cora + Tifa):** Decisão autoral registrada + especificação verificável + teste no jogo (quando aplicável).  
> **Autoridade:** Ed decide todas; Cora (Arte), Tifa (Auditoria & Specs) e Jill (Godot 4.3) preparam, executam e validam.

---

## Rodada 1 — Decisões P0 (11/11 Aprovadas em 30/11/2026)

| ID | Prioridade | Tema | Decisão Oficial do Ed | Data | Status |
| :--- | :---: | :--- | :--- | :---: | :---: |
| **G1** | P0 | Escopo da Etapa 1 | Fechar Etapa 1 como **Prólogo Jogável** (Salão de Gala, Corredor, Hall + Executiva Deformada e Garçom Espástico). **Exceção:** o **Mutante Alfa** NÃO fica no Hall — será encontrado no **Terraço**, revelando naturalmente que ele matou o dono do cinto. Biomas II–V e Entidade Alada ficam para a Etapa 2. | 30/11/2026 | **Aprovada** |
| **G2** | P0 | Fonte única da verdade | **Um único arquivo oficial** ([BIBLIA_OFICIAL_BIO_CRISIS.md](BIBLIA_OFICIAL_BIO_CRISIS.md)) + este Registro de Decisões. Duplicata `GAME_DESIGN.md` removida e dossiê `PESQUISA_BATALHA_PE1_PE2.md` movido para `docs/archive/`. | 30/11/2026 | **Aprovada** |
| **L2** | P0 | O "desconhecido" & Mistério do Felix | **Remover o "desconhecido"** (a arma e o cinto vêm do denunciante da claraboia). O mistério do jogo passa para **Felix**: veste uniforme de funcionário comum da ONG, mas na verdade é um **executivo**; ora ajuda Elisabeth, ora faz "besteiras" propositais para usá-la e obter provas para barganhar uma vaga no círculo central da W&P (o clube dos **Partners**). Revelação apenas no **plot twist final**. | 30/11/2026 | **Aprovada** |
| **L3** | P0 | Personagens jogáveis (**revisada em 07/12/2026**) | **Elisabeth** é a protagonista principal e **Felix** é o **único outro personagem jogável** (coprotagonista até a revelação de suas verdadeiras intenções, regido por `L2`). **Agatha**, **Lucia** e **Emilly** permanecem como **NPCs** no produto narrativo; o seletor de personagens no Salão é **ferramenta interna de teste**, não elenco final. | 07/12/2026 | **Aprovada (Revisada)** |
| **L4** | P0 | Linha do tempo & Gatilho da claraboia | O denunciante (dono do cinto) foi atacado pelo **Mutante Alfa** no terraço; sem conseguir usar o artefato para conter a contaminação, transformou-se em um **Deformado `D-00`** e despencou pela claraboia, dando início aos eventos do baile. | 30/11/2026 | **Aprovada** |
| **M1** | P0 | Peças herdadas de Parasite Eve | **Aprovado a princípio** reconceituar (função + nome) para identidade 100% própria (ex.: *Modificação*, *Kit de Armeiro*, *Kit de Precisão*, *Créditos de Emergência*, munição por calibre, acessório físico, Lock-On), removendo vestígios de PE no código (`M2`). | 30/11/2026 | **Aprovada** |
| **M3** | P0 | Painel de recursos (HUD Web/Mobile) | **Evitar HUD lotada preservando a termodinâmica (proposta da Cora aprovada):** integrar **Bateria (`BAT`)** e **Calor (`HEAT`)** em **1 único componente visual** no HUD sem fundir suas funções mecânicas — `BAT` = recurso energético de médio/longo prazo; `HEAT` = restrição operacional imediata (ações consecutivas). | 30/11/2026 | **Aprovada** |
| **M4** | P0 | Sensação-alvo da Carga Bacteriana | **Aprovada a meta de 4 a 6 minutos até a crise sem tratamento** e **dilema real de bateria** entre `CRIO-AUTO` (conter-se) vs. `CRIO-SHOCK` (paralisar inimigo). Constantes extraídas para `src/data/combat_balance.json` (`I1`) para testes reais. | 30/11/2026 | **Aprovada** |
| **M5** | P0 | Fim do ATB e Pausa Tática | **Confirmado:** combate em tempo real é o único sistema de combate. Cortar ATB, esfera de alcance e pausa tática legada do código e do `README.md`. | 30/11/2026 | **Aprovada** |
| **A1** | P0 | Personagem armada (sprites) | Por limitação prática de separação de camadas na geração atual, **tentar primeiro criar os sprites com as armas embutidas** (revisável caso o volume de animações bloqueie o cronograma). | 30/11/2026 | **Aprovada** |
| **A2** | P0 | Aditivo de Direção Artística v3.1 (Cora) | **Aprovado integralmente:** Graus `D-00` a `D-X`, paleta de referência, tese visual, dois níveis de fidelidade (arte-chave/cutscene vs. sprite de jogo) e critérios técnicos de aceite de assets. | 30/11/2026 | **Aprovada** |

---

## Decisões de Auditoria — Rodadas 001 e 002 (02/12/2026)

| ID | Prioridade | Tema | Decisão Oficial do Ed | Data | Status |
| :--- | :---: | :--- | :--- | :---: | :---: |
| **D-A1** | P0 | Tiro sob golpe & impacto físico de erro (`BC-002` / `A-03`) | Ao sofrer dano durante o disparo antes do frame de contato: variação realista em `combat_balance.json` (`flinch_shot`: **50% cancela** sem gastar munição, perdendo o cooldown; **50% dispara no susto** com precisão `×0,25`, dano `×0,70` e desvio `0,38 rad`). Troca de arma, morte e mudança de sala sempre cancelam. Erros de tiro **não** exibem texto `"ERROU!"`: mostram impacto físico na parede (faísca/reboco) ou no chão (marca/poeira). | 02/12/2026 | **Aprovada** |
| **D-A2** | P1 | Rajada interrompida sob golpe (`R-02`) | Dano cancela o restante da rajada enfileirada; apenas as balas que efetivamente já saíram são descontadas do pente. | 02/12/2026 | **Aprovada** |
| **D-A3** | P1 | Linha de visão, lock e `overpen` (`BC-007` / `R-01` / `R-04`) | Paredes bloqueiam todos os ataques (incluindo faca em área e Crio-Shock). Lock travado **cai** quando a visada é perdida. Perfuração múltipla (`overpen`) é natural no rifle 5.56mm e modificação raríssima de bancada nas demais armas de fogo. | 02/12/2026 | **Aprovada** |
| **D-A4** | P1 | Persistência de sala e save (`R-10` / `R-13` / `R-21`) | Inimigos mortos permanecem mortos e perigos ambientais detonados permanecem ativados ao reentrar na sala ou recarregar save. Save com `hp > max_hp` ou `battery > max_battery` é **rejeitado** (recorrendo ao backup). | 02/12/2026 | **Aprovada** |
| **D-A5** | P1 | Loadout inicial em fase de testes (`BC-017`) | Manter as 4 armas liberadas no início enquanto o sistema de batalha ainda está em ajuste; a restrição da pauta do Fórum entra no fechamento do prólogo. | 02/12/2026 | **Aprovada** |
| **D-A6** | P1 | Precisão em rajada (`BC-018`) & tiro desviado contra perigo (`BC-015`) | Rajadas (SMG/burst) sorteiam acerto **bala a bala** (com impacto físico no erro de cada projétil). Tiro desviado contra perigo ambiental resolve precisão reduzida (`×0,25`) igual a inimigo: no erro gasta 1 bala sem detonar e gera impacto físico. | 02/12/2026 | **Aprovada** |
| **D-A7** | P1 | Nomes definitivos (`A-02` / `M1`) & ícones `Pe1_` (`A-01`) | Confirmados **Créditos de Emergência (`CR`)**, **Kit de Armeiro** e **Kit de Precisão** na UI no lugar de `BP`/`Tool`/`SuperTool`. Criar primeiro o catálogo completo de itens para entregar a lista consolidada de ícones de uma vez para a Cora refazer. | 02/12/2026 | **Aprovada** |
| **D-A8** | P2 | Tempos do Faro da Executiva (playtest) | Testar os tempos propostos pela Cora em `combat_balance.json` (`0,30 / 0,70 / 0,45 / 0,65 / 1,10 s`), comparando em playtest real. | 02/12/2026 | **Em playtest** |

---

## Decisões Pós-Auditoria 004 & Abertura Experimental v0.2 (07/12/2026)

> *Nota de governança:* IDs provisórios abaixo registram decisões expressas do **Ed** já implementadas com teste (`e54a09d`, `1976edb`, `3ad47e7`) ou ratificadas na abertura v0.2; a **Tifa** atribui/cruza os IDs definitivos do Registro na Auditoria 005. Propostas da Cora/Tifa não ratificadas (ex.: profissões de Daisy/Dylan, resolvedor completo do trio) permanecem explicitamente marcadas como *Em deliberação*.

| Ref. | Prioridade | Tema | Decisão Oficial do Ed | Data | Status |
| :--- | :---: | :--- | :--- | :---: | :---: |
| **D-A9 (Rat.)** | P0 | Balística física, direção de rajada & Fogo Amigo (`C4-B01..B10`) | O primeiro corpo/perigo na trajetória intercepta o tiro; perfuração aplica queda progressiva (`100% → 72% → 61,2% → ...`). Quando o alvo morre no meio de uma rajada, **mantém a direção original (`shot_dir`)** sem redirecionar automaticamente. Erros sorteados continuam acertando apenas parede/chão (`C4-B04`). **Fogo amigo físico** e dano ambiental atingem NPCs aliados na linha de tiro/explosão. | 07/12/2026 | **Implementada com teste** |
| **D-M1 (Rat.)** | P0 | `CRIO-AUTO` com piso residual & Safe Room sem auto-cura HP (`C4-M02`) | **Purga total (`0%`) é exclusiva da Estação + Cartucho de Purga**: `CRIO-AUTO` contém/reduz Manna até o piso residual de `5%` sem zerar sozinho. **Safe Room não regenera HP automaticamente** (`hp_regen_per_sec = 0.0`, revisável em playtest); cura de HP via Medkit / Extrato Vegetal. | 07/12/2026 | **Implementada com teste** |
| **D-P1 (Rat.)** | P0 | Persistência Biológica Híbrida, Relógio em Safe Room & Save v4 (`C4-P01..P13`) | Modelo **híbrido** com predominância de marcos narrativos + relógio complementar dedicado (`world_eligible_sec`), **congelado dentro de Safe Rooms**, menus, diálogos e cutscenes. IDs individuais estáveis (`WorldState`), preservação de HP dos vivos, mortos permanentes com recompensa única, evolução *off-screen* sem *pop-in*, barreira de IA da Safe Room (`C4-P13`), salas de *Ma* sem auto-spawn (`C4-P10`) e **Save v4** com migração v2/v3 → v4 e validação antes de `reset_run()`. | 07/12/2026 | **Implementada com teste** |
| **D-P2 (Rat.)** | P1 | Proteção & estabilização de NPCs sobreviventes (`C4-P11`) | Elisabeth pode usar os itens à disposição para manter sobreviventes a salvo: **Extrato Vegetal VitaTable** estabiliza `D-00` (contenção, sem apagar `bio_grade = "D-00"`) e **Medkit** cura trauma físico. Morte ou conversão `D-00 → D-01` de NPC é permanente e **nunca** causa Game Over em Elisabeth. | 07/12/2026 | **Implementada com teste** |
| **AB-01..05** | P0 | Abertura v0.2: Banquetes, Recusas & Proteção às Crianças | Banquete privado da Aurelia precede a festa (descoberto na exploração). Daisy, Dylan e Tommy ingerem as carnes normalmente; Elisabeth (extração de sisos) e Emilly (preferência alimentar) recusam por motivos cotidianos. **Crianças fora da sede** durante a crise (coral *Seeds of Life* aparece via transmissão); **zero violência contra crianças** no jogo. | 07/12/2026 | **Aprovada (Roteiro)** |
| **AB-06..09** | P1 | Abertura v0.2: Trilha, Ocupações, Trio 1/1/1 & Produção | Rock inicial expressa urgência/pânico na eclosão. **Daisy e Dylan são irmãos** e abandonam a ocupação esportiva anterior *(novas profissões pendentes)*. **Regra autoral do Trio (Dylan, Tommy, Marco):** exatamente 1 sobrevivente, 1 morto e 1 Deformado *(permutação única A–F e critérios híbridos em deliberação antes de codar)*. Planta é guia; produção sequencial na ordem de passagem narrativa. | 07/12/2026 | **Aprovada (Parcial / Em deliberação)** |

---

## Decisões REV 1.1 — Safe Rooms, Save Points, Medkits, Bancada T08 & Protagonistas (08/12/2026)

> *Regra de governança documental (Cora + Tifa):* Separação estrita entre **`[AUTOR]`** (decisões ratificadas pelo Ed) e **`[PROPOSTA]` / `[PENDENTE]`** (parâmetros experimentais ou conteúdos não fechados pelo Ed).

| Ref. | Origem | Prioridade | Tema | Regra / Decisão Consolidada | Status |
| :--- | :---: | :---: | :--- | :--- | :---: |
| **SR-01 / TS-02** | `[AUTOR]` | P0 | Separação **Save Point (Relógio de Ponto)** vs. **Safe Room** | **Save Point (Relógio de Ponto)** permite apenas gravação manual gratuita, **sem** benefícios de Safe Room (sem pausa de Manna, sem recarga de `BAT`/`HEAT`, sem congelar `world_eligible_sec`, sem barreira de IA). Bloqueado sob dano recente ou inimigo hostil próximo com linha de visão limpa (`A01–A03`). Texto legado `"SAVE TO MEMORY CARD"` banido. | **Implementada com teste (`R-41`)** |
| **SR-02 / A05** | `[AUTOR]` | P0 | **Autosave independente** restrito a Safe Rooms | O jogo grava em **slot de Autosave separado** (`bio_crisis_autosave.json`) **exclusivamente** na entrada assentada em Safe Room destrancada (`A05`). Nunca sobrescreve o save manual, nunca dispara em Save Points ou trocas normais de sala e não regrava em loop enquanto permanecer dentro (`A05b`). | **Implementada com teste (`R-41`)** |
| **SR-03 / TS-01** | `[AUTOR]` | P0 | **Medkits `S / M / L`** & economia civil inicial | Campanha começa com **`0` Medkits** e **zero drop aleatório de Medkit em combate** (`campaign_random_drops_enabled = false`); reposição apenas via exploração/pickups autorais. Escala de cura física em `S / M / L` sem reduzir Manna (`A06–A08`). *`[PROPOSTA]` percentuais experimentais `30% / 60% / 100%` em `combat_balance.json` sujeitos a playtest.* | **Implementada com teste (`R-41`)** |
| **SR-04 / A09 / A11** | `[AUTOR]` | P0 | Safe Room sem cura HP & **Estação de Purga por sala** | Fallback de `hp_regen_per_sec` corrigido para **`0.0`** (`A09`). Purga total (`MANNA → 0%`) exige **Cartucho de Purga + Estação de Descontaminação ativa** naquela sala (`A11`), nunca apenas `in_safe_room`. | **Implementada com teste (`R-41`)** |
| **SR-05 / TS-03** | `[AUTOR]` | P0 | **Central de Segurança `T08` (Bancada)** — Gate de domínio | Upgrades (`CR`) e Modificação (`Kit de Armeiro` / `Kit de Precisão`) ficam **bloqueados no domínio (`GameState`)** fora da Bancada `T08` ou antes dos 3 requisitos (`shotgun_acquired` + `first_boss_resolved` + `t08_access_event_completed`), restritos à Elisabeth (`A15–A17`). Modo debug/protótipo mantém `debug_workbench_override` (`D-A5`). | **Implementada com teste (`R-41`)** |
| **SR-07 / A16 / A27** | `[AUTOR]` | P0 | **Primeiro Chefe ≠ Mutante Alfa** | O **Mutante Alfa** (`cf_main_hall_alpha_01` / `main_hall_boss`, futuro Terraço per `G1`) **NUNCA** satisfaz `first_boss_resolved` nem libera `T08`. *`[PENDENTE]` identidade, arena e encontro do Primeiro Chefe aguardam criação autoral do Ed.* | **Implementada com teste (`R-41`)** |
| **SR-06 / TM-01** | `[AUTOR]` | P1 | Cadeia `E01 ↔ R01 ↔ R03` & destrave de `S03` | Portas trancadas suportam `unlock_flag` genérica via `WorldState.story_flags` (ex.: `s03_unlocked`), persistida no Save v4 (`A19–A20`). | **Implementada com teste (`R-41`)** |
| **SR-08 / TS-06** | `[AUTOR]` | P0 | **`active_character_id`** estável & isolamento Elisabeth vs. Felix | Migração explícita de `active_character_index` legado (`0=elisabeth, 1=agatha, 2=felix, 3=lucia, 4=emilly`, `A23`). Modo campanha rejeita saves com NPC ativo antes de `reset_run()` (`A24`), bloqueia o switcher de debug (`A25`) e isola HP/Manna/inventário/armas entre Elisabeth e Felix compartilhando `world_state` (`A26`). | **Implementada com teste (`R-41`)** |

---

## Próxima Etapa — Rodada 2 (P1 Pendentes / `[PENDENTE]` / `[PROPOSTA]`)
Aguardando especificações da **Tifa**, artes sequenciais da **Cora** e decisões autorais do **Ed**:
* **Narrativa & Mundo (`[PENDENTE]`):** identidade e arena do **Primeiro Chefe** (pré-requisito da `T08`), profissões definitivas de Daisy/Dylan, gatilhos do Trio 1/1/1, fechamento da porta sul (`C4-P12`), reescrita dos diálogos antigos do prólogo (`BC-004`) e itens `L1`, `L5–L10`.
* **Sistemas & Tuning (`[PROPOSTA]`):** validação em playtest dos percentuais `30% / 60% / 100%` dos Medkits `S/M/L`, loadout inicial específico do Felix em campanha, `M2`, `M6–M16`, `A3–A8`, `G3–G5`, `I1–I4`.
