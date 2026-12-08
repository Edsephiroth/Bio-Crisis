# BIO CRISIS: DARK METROPOLIS — Bíblia Oficial de Alinhamento (v3.2)

> [!IMPORTANT]
> **Documento Mestre de Alinhamento da Equipe:** Este documento consolida **todas** as decisões autorais, narrativas e de gameplay aprovadas pelo **Ed** para que **Cora (Arte)**, **Tifa (Auditoria & Specs)** e **Jill (Implementação Godot 4.3)** falem exatamente a mesma linguagem. Revisão `v3.2` alinhada a `L3` revisada, Auditoria 004 (Blocos 1–3), Abertura Experimental `v0.2` e **REV 1.1** (Safe Rooms, Save Points, Medkits `S/M/L`, Bancada `T08` e Protagonistas Isolados).

---

## 1. Identidade do Projeto & Regras Invioláveis

* **Título:** *Bio Crisis: Dark Metropolis*
* **Gênero:** Survival Horror de Ação Tática / RPG em 2D Pintado (Godot 4.3 + GDScript estritamente tipado, Desktop & Mobile Web/Android).
* **Elenco Jogável (`L3` Revisada):** **Elisabeth Shelley** (protagonista principal, professora de inglês) e **Felix** (**único** outro personagem jogável, coprotagonista até a revelação final de suas intenções corporativas em `L2`). **Agatha**, **Lucia** e **Emilly** permanecem como **NPCs** no produto narrativo; o seletor de personagens no Salão de Gala é **ferramenta interna de teste**, não compromisso de elenco jogável final.
* **Regra de Ouro da Protagonista:** Elisabeth é uma **mulher comum do início ao fim** — **zero poderes sobrenaturais, zero mutações jogáveis, zero *Parasite Energy*, zero rastros mágicos no Dash**. Todas as suas capacidades táticas vêm de **armas humanas, munições especiais e protótipos portáteis de engenharia** (o cinto tático).
* **Diretriz Inviolável sobre Crianças (`AB-04/05`):** As crianças da ONG estão **fora da sede durante a crise** (o coral infantil *Seeds of Life* aparece apenas via transmissão pacífica). **Zero violência contra crianças** e zero combates envolvendo crianças no jogo.
* **Movimentação Realista:** Andar (padrão) e correr (`Shift` / joystick >75%) em **8 direções**, com **esquiva física (`DASH`)** sem VFX sobrenaturais.
* **Proficiência Invisível & Coice Realista:** Sem barras ou números na UI — Elisabeth começa inexperiente com armas pesadas (especialmente a *Shotgun M870*), sofrendo empurrão físico de coice e cone mais aberto. Conforme atira com cada classe, o sistema oculto (`weapon_familiarity`) estabiliza organicamente o coice, a dispersão, o fechamento do Foco Crítico e a velocidade de recarga.

---

## 2. Motor Narrativo & Lore Oficial

### 2.1 A Estrutura Corporativa (O Horror da Alimentação)
O motor da história não é um vírus militar genérico, mas a **busca pelo monopólio global da alimentação**:
1. **W&P (*Wanley & Partners*):** Conglomerado global gigante do setor alimentício. Pesquisa em segredo um "superalimento" capaz de acabar com a fome no mundo — na prática, para deter o monopólio absoluto da comida no planeta.
2. **VitaTable *(Subsidiária Vegetal da W&P)*:** Responsável pela pesquisa oficial/controlada da bactéria em **vegetais**. Conseguiram estabilizar a bactéria em plantas com grande potencial nutritivo — porém os arquivos secretos da ONG revelarão **efeitos colaterais perturbadores** ligados à exposição controlada (gancho sombrio para continuação, sem representar violência contra crianças).
3. **Aurelia Services *(Subsidiária de Serviços & Catering da W&P)*:** Mantenedora direta da ONG *Children First*. O líder ambicioso da **Aurelia** ordenou **testes clandestinos proibidos em carnes (proteína animal)** visando tomar o topo da W&P e o controle do monopólio global.
4. **ONG *Children First* *(Fachada Humanitária)*:** Famosa por acolher órfãos e desassistidos, oferecendo moradia, estudo e carreira (muitas crianças crescem e se tornam funcionários e até executivos da ONG e da *Aurelia*). Na realidade, serve de fachada de relações públicas e campo de testes silenciosos da W&P.

### 2.2 Os 4 Estágios Evolutivos da Bactéria
A bactéria comestível criada pela W&P reproduz-se sob demanda controlada em **vegetais**, mas sofre **crescimento hipertrófico descontrolado em carnes (proteína animal)**, gerando deformações grotescas:

| Estágio | Nome da Cepa | Divisão Responsável | Papel na História & Gameplay |
| :--- | :--- | :--- | :--- |
| **1** | **`Eden-9`** | **W&P (Matriz)** | Primeira bactéria comestível descoberta; instável fora de laboratório. |
| **2** | **`Ceres`** | **VitaTable (Vegetais)** | Estabilizada em vegetais. Servida na *Children First*. Causa **efeitos colaterais sutis e secretos** (gancho para continuação). |
| **3** | **`Ambrosia`** | **Aurelia (Carnes — Proibido)** | Adaptação clandestina para proteína animal; gera hipertrofia muscular e deformações agressivas. |
| **4** | **`Manna`** | **Cepa Final (Ápice)** | Mutação final que vazou no baile de gala. Seu ápice evolutivo é a **Entidade Celestial Alada com Olhos Dourados** (possível Chefe Final — a ironia sombria do "pão dos céus"). |

### 2.3 O Incidente do Baile de Gala & A Origem do Cinto na Claraboia
* **O Vazamento (`AB-01/02`):** Um evento privado anterior da **Aurelia** precede a celebração (descoberto durante a exploração). Funcionários expostos nos testes clandestinos com carnes trabalharam no catering da festa da *Children First*, contaminando os pratos de carne servidos a convidados e funcionários (Daisy, Dylan e Tommy ingerem as carnes naturalmente).
* **Por que Elisabeth e Emilly escaparam (`AB-03`):** Por motivos cotidianos — **Elisabeth** retirou dois sisos recentemente e está evitando certos alimentos; **Emilly** recusa por preferência alimentar — sem imunidade biológica especial.
* **A Queda pela Claraboia (`L4` — Introdução do Cinto):** Um funcionário denunciante da *Aurelia* — já contaminado, mas que sabia dos crimes e tentava denunciar a empresa — usava um **cinto tático experimental com dispositivo criogênico/termogênico** para conter a própria infecção. Ele foi emboscado no terraço pelo **Mutante Alfa**, transformou-se em **Deformado `D-00`** e **despencou pela claraboia estilhaçada sobre o palco do Salão de Gala**.
* **A Herança:** Na queda, o cinto desprendeu-se do corpo. Elisabeth recolhe a arma, a munição e o **Dispositivo Criogênico** integrado ao cinto para sobreviver.
* **Elenco da Abertura & Regras Narrativas (`AB-06..09`):** **Daisy e Dylan** são irmãos funcionários da *Children First* (ocupação esportiva descartada; novas profissões em definição). **Dylan, Tommy e Marco** obedecem à regra autoral **1/1/1** (exatamente 1 sobrevivente, 1 morto e 1 Deformado conforme as escolhas/ações do jogador; parâmetros do resolvedor em deliberação).

---

## 3. Sistema de Combate 3.0 (Tempo Real + Balística Física + DNA Bio Crisis)

1. **Combate Tático em Tempo Real (Sem ATB, Sem Pausa Tática — `M5`):**
   * **Inimigos 100% visíveis** nos cenários pintados (zero encontros aleatórios) + salas de ***Ma*** genuinamente vazias (`AB-13` / `C4-P10`) sem spawn automático.
   * **Disparo direto em Tempo Real** com **Mira *Lock-On*** (`Tab` troca alvo; cai automaticamente se a parede cortar a linha de visão — `D-A3`) e **Anel de Foco Crítico**.
   * **Balística Física & Fogo Amigo (`D-A9`):** O primeiro corpo (inimigo, NPC aliado ou perigo ambiental) na linha de tiro intercepta o projétil. Perfuração (`5.56mm AP` / `overpen`) atravessa múltiplos corpos/perigos com queda progressiva (`100% → 72% → 61,2% → ...`, piso `25%`). Se o alvo morre no meio de uma rajada, os disparos restantes mantêm a direção original (`shot_dir`). Erros sorteados acertam fisicamente parede ou chão (zero texto `"ERROU!"`).
   * **Física de Distância:** 5 faixas de atenuação + **Queima-Roupa (`<= 68px`, +25% dano e empurrão)** + **Ataque pelas Costas (`+35%` dano e *Stagger*)** + **Vulnerabilidade em *Shock/Stun* (`+25%` dano extra)** — calculados sobre o corpo realmente atingido.
2. **Munições Especiais por Calibre:**
   * **9mm:** `9mm P.B.` (padrão), `9mm Hydra` (alto poder de parada / *Stagger*), `9mm Spartan` (+36% dano, +25% crítico, perfura blindagem).
   * **12G (Shotguns):** `12G Buckshot` (leque de 5 balotes, knockdown a queima-roupa), `12G Firefly` (incendiária com *Burn* contagioso), `12G R.Slug` (balote único de longo alcance com *Stagger/Knockdown*).
   * **5.56mm (Rifles):** `5.56mm NATO` (precisão) e `5.56mm Tungsten AP` (+35% dano, perfuração em linha e dano em partes de chefes).
3. **Armas Híbridas — Modificação de Bancada + 1 Slot Físico de Acessório (`M1` / `D-A7`):**
   * **Modificação de Bancada:** Transfere stats (`+ATK`, `+RNG`, `+CAP`) e *Perks* usando **Kit de Armeiro** (consome doadora) ou **Kit de Precisão** (preserva a doadora).
   * **1 Slot Físico de Acessório Acoplado (Fogo Secundário — Botão `SLOT (F)`):**
     * **Lanterna Estroboscópica (`FLASH`):** cega e atordoa em cone frontal por `2,4s` sem gastar bala.
     * **Baioneta / Coronhada M9 (`BAIONETA`):** golpe físico com empurrão e *Stagger* contra inimigos colados.
     * **Mira Laser (`LASER`):** acelera o Foco Crítico em +45% e trava **100% de Crítico** no próximo tiro.
     * **Taser Sub-Cano (`TASER`):** descarga elétrica (consome Bateria) que paralisa e dispara **Choque Térmico (+50%)**.
     * **Carregador Rápido (`FAST-MAG`):** reduz tempo de recarga em 25% e permite recarga instantânea de emergência.
4. **Recarga em Tempo Real sob Pressão:**
   * Recarregar leva `~1,18s–1,65s` em tempo real (encurtando com a proficiência invisível) com barra visível acima da Elisabeth.
   * **Regra crítica:** Sofrer golpe durante a recarga **cancela a recarga imediatamente** (`D-A1`).
5. **Evolução Direta de Equipamentos e Armaduras (`D-A7`):**
   * **Armas e Armaduras** evoluem diretamente via **Bancada (`CR` — Créditos de Emergência)** (`+ATK`, `+RNG`, `+Pente`, `+DEF`, `+Dissipação Térmica`, `+HP`, `+Capacidade de Bateria`, `+Potência do Pulso Criogênico`, `OVERPEN` raro) e **Modificação de Bancada** (**Kit de Armeiro** / **Kit de Precisão**).

---

## 4. Diferencial de Sobrevivência: Contaminação Bacteriana, Vegetais & Termodinâmica

O **Bio Crisis** separa estritamente **Trauma Físico (`HP`)** de **Contaminação Bacteriana (`MANNA 0%–100%`)**:

```mermaid
flowchart LR
    HIT["Golpe de Deformado"] --> HP["Trauma Físico (-HP)<br>Tratado com Medkit"]
    HIT --> INF["Inoculação Bacteriana (+MANNA %)<br>Multiplica em Tempo Real!"]
    INF --> VEG["Extrato Vegetal VitaTable<br>Desacelera multiplicação (-65% por 90s)<br>Estabiliza NPCs D-00"]
    INF --> CRYO["CRIO-AUTO do Cinto (Uso Interno)<br>Pausa proliferação (22s) + Reduz até piso de 5%<br>Consome BAT + Gera HEAT"]
    INF --> PURGE["Estação de Descontaminação (Safe Room)<br>Usa 1 Cartucho de Purga -> Zera para 0%!"]
    CRYO -. "Mesmo Dispositivo / Mesma Bateria!" .-> SHOCK["CRIO-SHOCK (Uso Ofensivo)<br>Resfria Deformado -> SHOCK + Slow<br>Abre Combo Choque Térmico (+50%)"]
```

1. **Contaminação Progressiva (`MANNA 0%–100%`):**
   * Sempre que um Deformado fere Elisabeth, inocula a bactéria. Sem tratamento, a meta é atingir a crise (`70%`) em `4–6 minutos` ativos (`M4`):
     * `1%–39%`: Proliferação inicial (alerta no HUD).
     * `40%–69%`: Febre Manna (tremor nas mãos: precisão `-8%`, recarga `+15%` lenta).
     * `70%–99%`: Crise Manna (fadiga motora `-18%`, mira instável e drenagem gradual de HP).
     * `100%`: Colapso / Deformação irreversível (*Game Over*).
2. **Extratos Vegetais *VitaTable* (Desaceleradores & Estabilização):**
   * Na Elisabeth: **reduz em 65% a velocidade de avanço da contaminação por 90s** e alivia levemente o trauma físico (`+35 HP`).
   * Em sobreviventes `D-00` (`D-P2`): **estabiliza a progressão `D-00 → D-01`** como contenção (mantendo `bio_grade = "D-00"` transparente) + alívio leve de HP.
3. **Pulso Criogênico de Duplo Uso + Termodinâmica (`BAT` / `HEAT` / `OVERHEAT`):**
   * `BAT` e `HEAT` são exibidos de forma integrada no HUD (`M3`), mantendo funções mecânicas separadas. Atingir `100%` de calor causa **Superaquecimento (`OVERHEAT 6s`)**.
   * **Uso Interno (`CRIO-AUTO`):** Pausa a multiplicação por `22s` e reduz parte da carga até o **piso residual de `5%`** (`D-M1`) — **nunca zera Manna sozinho** (exclusivo para uso interno da Elisabeth).
   * **Uso Ofensivo (`CRIO-SHOCK`):** Aplica **Shock Criogênico** + lentidão (`Slow`) e prepara o combo de **Choque Térmico (`+50%` dano com Taser)**.
4. **Separação Estrita de Serviços — Relógio de Ponto, Safe Room & Bancada `T08` (`REV 1.1`):**
   * **Save Point — Relógio de Ponto (`[AUTOR]`):** Gravação manual **100% GRÁTIS** (**Save v4**) sem conceder benefícios de Safe Room (Manna e `world_eligible_sec` continuam ativos; bloqueado sob dano recente ou inimigo hostil próximo com linha de visão limpa).
   * **Safe Room (`[AUTOR]`):** **Não regenera HP automaticamente** (`hp_regen_per_sec = 0.0`, inclusive no fallback); pausa a proliferação de Manna, acelera recarga de `BAT` e resfriamento de `HEAT`, **congela o relógio complementar de mundo (`world_eligible_sec`)**, mantém barreira física/IA contra inimigos e projéteis (`C4-P13`) e dispara **Autosave em slot independente** exclusivamente na entrada assentada (sem sobrescrever o save manual).
   * **Estação de Descontaminação por sala (`[AUTOR]`):** A purga total (`MANNA → 0%`, sem curar HP) exige **1 Cartucho de Purga + Estação de Descontaminação ativa** naquela Safe Room — nem toda Safe Room possui estação.
   * **Medkits `S / M / L` (`[AUTOR]` + `[PROPOSTA]`):** Campanha inicia com **`0` Medkits** e **zero drop aleatório de Medkit em combate** (obtenção apenas por pickups autorais de exploração). Três tamanhos (`S / M / L`) curam apenas trauma físico (`HP`) sem reduzir Manna *(valores experimentais `30% / 60% / 100%` em `combat_balance.json`, sujeitos a playtest)*.
   * **Bancada de Modificação — Central de Segurança `T08` (`[AUTOR]`):** Upgrades (`CR`) e Modificação (`Kit de Armeiro` / `Kit de Precisão`) exigem acesso presencial à Bancada `T08` (restrita à Elisabeth) após `Espingarda adquirida` + `Primeiro Chefe derrotado` + `evento de acesso à T08`. O **Mutante Alfa** (Children First / Terraço) **nunca** conta como o Primeiro Chefe *(identidade/arena do Primeiro Chefe em `[PENDENTE]` com o Ed)*. O modo protótipo/debug preserva `debug_workbench_override` (`D-A5`).
   * **Protagonistas Isolados (`L3` / `REV 1.1` `[AUTOR]`):** **Elisabeth** e **Felix** mantêm perfis individuais isolados (HP, Manna, inventário, munição e armas sem referências compartilhadas), compartilhando o estado do mundo (`WorldState`, portas e eventos). Saves em modo campanha usam `active_character_id` estável e rejeitam NPCs (`Agatha`, `Lucia`, `Emilly`) como personagem ativo.

---

## 5. Persistência de Mundo, *Ma* e Ecologia de Inimigos

* **Persistência Biológica Híbrida (`D-P1` / `WorldState`):**
  * Inimigos e NPCs sobreviventes possuem **IDs individuais estáveis** independentes da ordem do array no JSON.
  * Inimigos feridos preservam HP ao sair e voltar; mortos **nunca renascem** e concedem recompensa única; evoluções biológicas (`D-01 → D-02`) e conversões (`D-00 → D-01`) ocorrem **somente *off-screen*** combinando **marcos narrativos** + **tempo elegível fora de Safe Rooms**.
  * **Salas de *Ma* (`C4-P10`):** Salas marcadas com `allow_auto_spawn = false` permanecem estritamente vazias em revisitas e bloqueiam migrações automáticas.
* **Regra de Inimigos:** Nem todo Deformado lança projétil! Cada arquétipo tem papel tático distinto:
  * **Executiva Deformada (Padrão do Salão de Gala):** Sem projétil — possui **Faro de Recarga (*Reload Punish*)** (`standard` = `135 px`; variantes evoluídas podem usar `keen` = `270 px`), forçando o uso de **Lanterna Flash (`F`)**, **Baioneta** ou **Pulso Criogênico**.
  * **Projétil Contaminante:** Reservado a especialistas (*Garçom/Chef Espástico*, *Casulo Esporulador*, *Chefes*).

| Bioma / Setor | Origem na Lore | Inimigos Nativos & Mecânicas |
| :--- | :--- | :--- |
| **1. Salão de Gala, Cozinha & Terraço (*Children First*)** | Onde o banquete contaminado foi servido e o denunciante caiu pela claraboia. | **Executiva Deformada** (*Faro de Recarga*), **Garçom Espástico** (*Spitter raro*), **Chefe do Terraço: Mutante Alfa** (`G1`). |
| **2. Frigorífico & Câmaras Frias da *Aurelia*** | Onde ocorriam os testes proibidos com carnes (*Ambrosia*). | **Açougueiro/Carregador Hipertrofiado** (*Guarda Frontal*), **Carcaça Adaptada ao Frio** (*resistente ao Pulso Criogênico — exige `12G Firefly`*). |
| **3. Ala Médica & Setor Pedagógico *Children First*** | Fachada humanitária, salas de aula (*Ma*) e registros secretos da *Cepa Ceres* (sem crianças no local). | **Segurança Mutado** (*Investida Lunge*), **Cão de Patrulha** (*Fotofóbico — para na Lanterna Flash*), documentos da *Cepa Ceres*. |
| **4. Estufa Hidropônica da *VitaTable*** | Pesquisa vegetal invadida pela *Ambrosia*. | **Hospedeiro Simbiótico** (*Regeneração celular — só Fogo/Ácido trava*), **Casulo Esporulador** (*nuvem contaminante — exige `M4A1 5.56mm AP`*). |
| **5. Câmara de Cultura Mãe (W&P / Cobertura)** | Coração da Cepa **Manna**. | Combinações dos biomas anteriores + **Possível Chefe Final: Entidade Celestial Alada com Olhos Dourados** (*Partes destrutíveis*). |

---

## 6. Guia de Linguagem Comum para a Equipe

* **Para Cora (Arte & Cenários):**
  * **Visual de Elisabeth:** mulher comum, sem auras mágicas; equipamentos são sempre físicos (cinto tático metálico/industrial, lanterna acoplada na arma, frascos de extrato vegetal *VitaTable*, cartuchos de purga cilíndricos).
  * **Cenários:** seguir a ordem narrativa da abertura e a cadeia corporativa (**W&P / Aurelia / VitaTable / Children First**), respeitando orçamento de atlas e dois níveis de fidelidade (`A2`).
  * **Chefes:** *Mutante Alfa* (terraço) e *Entidade Celestial Alada* (`docs/concepts/chefe_final_entidade_alada.png`, ápice da Cepa *Manna*).
* **Para Tifa (Auditoria & Specs):**
  * Toda nomenclatura de `Parasite Energy / PE / ATB / BP / Tool / SuperTool` está substituída na UI por **Bateria (`BAT`)**, **Calor (`HEAT / OVERHEAT`)**, **Pulso Criogênico**, **Choque Térmico**, **Carga Bacteriana (`MANNA %`)**, **Extrato Vegetal *VitaTable***, **Cartucho de Purga**, **Créditos de Emergência (`CR`)**, **Kit de Armeiro**, **Kit de Precisão** e **Modificação**.
* **Para Jill (Implementação Godot 4.3):**
  * Manter GDScript estritamente tipado, validar sempre em Godot 4.3 headless (`tests/run_all.gd`) antes de subir para `main`, manter o **Save v4** retrocompatível com saves `v2` e `v3` (com validação estrita antes de `reset_run()`) e manter cache LRU de atlas dentro do orçamento de memória.
