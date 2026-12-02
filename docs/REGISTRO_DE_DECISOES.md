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
| **L3** | P0 | Personagens jogáveis (Agatha, Felix, Lucia, Emilly) | **Elisabeth** é a protagonista principal; **Agatha** e **Felix** também serão **jogáveis** (Felix em momentos pontuais para revelar história e plantar pistas confusas sobre suas intenções). Lucia e Emilly ficam como NPCs/secundárias até definição de ficha mínima. | 30/11/2026 | **Aprovada** |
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

## Próxima Etapa — Rodada 2 (P1 Pendentes)
Aguardando especificações da **Tifa** e aprovação do **Ed**: `L1`, `L5–L10`, `M2`, `M6–M16`, `A3–A8`, `G3–G5`, `I1–I4`.
