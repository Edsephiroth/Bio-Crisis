# BIO CRISIS: DARK METROPOLIS — Bíblia Oficial de Alinhamento (v3.4)

> [!IMPORTANT]
> **Documento Mestre de Alinhamento da Equipe:** Este documento consolida **todas** as decisões autorais, narrativas e de gameplay aprovadas pelo **Ed** para que **Cora (Arte)**, **Tifa (Auditoria & Specs)** e **Jill (Implementação Godot 4.3)** falem exatamente a mesma linguagem. Revisão `v3.4` alinhada a `L3` revisada, Auditoria 004 (Blocos 1–3), **REV 1.1** (Bloco 4), **v0.3.1** e ao **Parecer Final Consolidado v0.6 + Planta v6.3.1 (14/12/2026)** — sem manter decisões contraditórias simultaneamente vigentes.

> **Diretriz temática autoral (`[AUTOR]` — uso interno de direção narrativa; não necessariamente fala ou slogan exibido ao jogador):**  
> **A W&P não deseja destruir a humanidade. Deseja tornar-se indispensável a ela.**

---

## 1. Identidade do Projeto & Regras Invioláveis

* **Título:** *Bio Crisis: Dark Metropolis*
* **Gênero:** Survival Horror de Ação Tática / RPG em 2D Pintado (Godot 4.3 + GDScript estritamente tipado, Desktop & Mobile Web/Android).
* **Elenco Jogável (`L3` Revisada / `NC-20`):** **Elisabeth Shelley** (protagonista principal, professora de inglês) e **Felix** (**único** outro personagem jogável, coprotagonista até a revelação final de suas intenções corporativas em `L2`, mantendo a manipulação ativa complementada pela observação operacional do cinto e busca de ascensão entre os *Partners*). **Agatha**, **Lucia** e **Emilly** permanecem como **NPCs** no produto narrativo; o seletor de personagens no Salão de Gala é **ferramenta interna de teste**, não compromisso de elenco jogável final.
* **Regra de Ouro da Protagonista:** Elisabeth é uma **mulher comum do início ao fim** — **zero poderes sobrenaturais, zero mutações jogáveis, zero *Parasite Energy*, zero rastros mágicos no Dash**. Todas as suas capacidades táticas vêm de **armas humanas, munições especiais e protótipos portáteis de engenharia** (o cinto tático).
* **Diretriz Inviolável sobre Crianças (`AB-04/05` / `NC-03` / `NC-09`):** As crianças atuais da ONG estão **fora da sede durante toda a crise** (no *American Great Dome* — nome provisório; o coral infantil *Seeds of Life* aparece apenas via transmissão pacífica). **Zero violência contra crianças** e zero combates envolvendo crianças no jogo. A **mesma fotografia intacta** do coral *Seeds of Life* vista na recepção é reapresentada perto do encerramento, sem alterações macabras (`NC-09`).
* **Movimentação Realista:** Andar (padrão) e correr (`Shift` / joystick >75%) em **8 direções**, com **esquiva física (`DASH`)** sem VFX sobrenaturais.
* **Proficiência Invisível & Coice Realista:** Sem barras ou números na UI — Elisabeth começa inexperiente com armas pesadas (especialmente a *Shotgun M870*), sofrendo empurrão físico de coice e cone mais aberto. Conforme atira com cada classe, o sistema oculto (`weapon_familiarity`) estabiliza organicamente o coice, a dispersão, o fechamento do Foco Crítico e a velocidade de recarga.

---

## 2. Motor Narrativo & Lore Oficial

### 2.1 A Estrutura Corporativa (O Horror da Alimentação)
O motor da história não é um vírus militar genérico, mas a combinação controversa de **benefício humanitário real** com **propósito comercial prioritário de dominar os meios de alimentação**, instrumentalização sem consentimento e continuidade de pesquisas apesar de danos conhecidos (`NC-01`):
1. **W&P (*Wanley & Partners*):** Conglomerado global gigante do setor alimentício; origem da **`Eden-9`**. Investe em tecnologia capaz de alterar a segurança alimentar mundial, buscando tornar-se indispensável pelo domínio dos meios de alimentação (a escala global dessa ambição permanece implícita neste jogo, dedutível por patentes, discursos e investimentos).
2. **VitaTable *(Subsidiária Vegetal da W&P)*:** Responsável pela pesquisa oficial/controlada da bactéria em **vegetais** (`Ceres`) e produtos vegetais (*Extrato VitaTable*). Conseguiram estabilidade comercial em plantas, mas há efeitos colaterais secretos em acompanhamentos humanos e conflitos éticos reais entre pesquisadores (`NC-07`). **Não** atribuir `Ambrosia` à sua operação oficial.
3. **Aurelia Services *(Subsidiária de Serviços & Catering da W&P)*:** Mantenedora direta da ONG *Children First*. Sua liderança está associada aos **testes clandestinos proibidos em carnes (`Ambrosia`)** e ao evento privado anterior relacionado a **`Manna`**; também concentra logística, segurança e resposta a incidentes.
4. **ONG *Children First* *(Assistência Real + Laboratório Distribuído — `NC-02`)*:** Presta assistência genuína (moradia, estudo e carreira para órfãos e desassistidos — muitos crescem e se tornam funcionários ou veteranos da instituição) e constitui, **em seu conjunto**, ambiente de experimentação humana clandestina. **Não depende de um laboratório subterrâneo obrigatório** (`NC-14` `[ABERTO]` — subterrâneo suspenso como destino obrigatório).

### 2.2 Linhagem das Cepas & Duas Histórias de Exposição (`NC-04` / `NC-05` / `NC-06`)
Não confundir **cepa**, **carga**, **grau (`D-00` a `D-X`)**, **arquétipo** e **histórico de exposição**: `D-00` a `D-X` são categorias de manifestação, não identificação de cepa nem fila obrigatória de transformações.

| Ordem | Nome da Cepa | Divisão Histórica | Papel na História & Limite Narrativo |
| :--- | :--- | :--- | :--- |
| **1** | **`Eden-9`** | **W&P (Matriz)** | Primeira bactéria comestível descoberta; instável inicialmente fora de laboratório. |
| **2** | **`Ceres`** | **VitaTable (Vegetais)** | Estabilizada comercialmente em vegetais, servida na *Children First*; possui efeitos secretos em acompanhamentos humanos prolongados. |
| **3** | **`Ambrosia`** | **Aurelia (Carnes — Proibido)** | Transgressão clandestina das restrições sobre proteína animal; associada a hipertrofia muscular e deformações agressivas. |
| **4** | **`Manna`** | **Cepa Mais Recente** *(evento privado Aurelia)* | Cepa mais recente que vazou a partir do evento privado anterior da *Aurelia* para a festa da *Children First*. **Seus limites máximos são desconhecidos inclusive para a própria W&P (`NC-06`).** *Não fixar a Entidade Alada como seu ápice comprovado (`NC-12` `[ABERTO]`).* |

* **Duas histórias de exposição que coexistem (`NC-04`):**
  1. **Exposição histórica às precursoras (`[AUTOR]`):** Veteranos adultos (antigos acolhidos) atravessaram anos de exposição controlada/prolongada às cepas precursoras; existem veteranos saudáveis, com complicações crônicas sob acompanhamento institucional (`NC-07`), transferidos, falecidos e deformados. **O Mutante Alfa é um adulto ex-acolhido pertencente a esta primeira história**: representa o **auge conhecido das pesquisas anteriores (`NC-05`)**, **nunca** atribuído a *Manna* no confronto do terraço e **nunca** sendo o primeiro chefe (`NC-11`).
  2. **Contaminação recente por `Manna` (`[AUTOR]`):** Um banquete privado anterior da **Aurelia** precede a celebração da *Children First* (descoberto durante a exploração). Funcionários contaminados por *Manna* trabalharam no catering da festa, contaminando os pratos de carne servidos a convidados e funcionários (Daisy, Dylan e Tommy ingerem as carnes naturalmente).
* **Horror estatístico & Ressignificação ambiental (`NC-08` / `NC-16`):** O cruzamento de fotografias públicas, fichas de acompanhamento clínico e registros administrativos distribuídos pela ONG revela o custo humano acumulado do programa — fazendo o jogador reler o que sempre esteve diante de seus olhos.

### 2.3 Abertura, Origem do Cinto, Seguranças da Aurelia, Felix & Continuidade Espacial
* **Por que Elisabeth e Emilly escaparam (`AB-03`):** Por motivos cotidianos — **Elisabeth** retirou dois sisos recentemente e evita certos alimentos; **Emilly** recusa por preferência alimentar — sem imunidade biológica especial.
* **Origem do Cinto & A Queda pela Claraboia (`L4` / `NC-10` / `NC-18`):** O **cinto tático com dispositivo criogênico** foi concebido **antes de `Manna`** para contenção de experimentos secretos com cepas originais e contingências (`NC-10`). Um funcionário denunciante portava um desses cintos; emboscado no terraço pelo **Mutante Alfa** (já deformado), debilitado pela bactéria e sem conseguir conter eficazmente o quadro (`NC-18`), transformou-se em **Deformado `D-00`** e **despencou pela claraboia sobre o palco do Salão de Gala**. Na queda, Elisabeth recolhe a arma, a munição e o cinto — cuja eficácia depende da carga no momento do uso e evolui pelos aprimoramentos de gameplay (`NC-18`; profissão/circunstâncias exatas do denunciante permanecem em `[ABERTO]`).
* **Primeiro Chefe, Darryl & Expansão da Crise (`14/12/2026` `[AUTOR]`):** O primeiro chefe (distinto de Darryl e distinto do Alfa) força Elisabeth a empregar o cinto em combate real, justificando a escassez energética posterior. **Ambos os seguranças (primeiro chefe e Darryl) têm origem na *Aurelia***, porém essa origem **só é revelada ao jogador por Felix** (zero spoiler anterior em HUD, nome de boss, crachá ou documento), permitindo conectar os casos e perceber que a crise já ultrapassou a *Children First*.
* **Felix (`L2` / `NC-15` / `NC-20`):** Mantém sua manipulação deliberada (`L2`); ao observar que o cinto tem utilidade operacional em Elisabeth contra a crise de *Manna*, conduz uma operação de contenção com a *Aurelia* visando ascensão ao círculo dos *Partners*. A crise alcança parte da cidade *(encenação do final no exterior em `[ABERTO]`)*.
* **Continuidade espacial (`Planta v6.3.1` — `14/12/2026` `[AUTOR]`):** **`NC-13` suspensa** — a entrada social sul do Salão de Gala (`T02–X03`) **permanece existente e bloqueada durante o confinamento** (não remover `gala_south_exit` nem `gala_south_door_unlocked`). Todas as cinco saídas externas (`T02–X03`, `T01–exterior leste`, `T03–exterior norte`, `T07/T09–X06`, `T16–X06`) iniciam bloqueadas na crise. `T04` é um único cenário em L (`T02/T03/T08/T10/T06/T16` + `SP01`), e o acesso `T04–T10` independe de `T08`. O desbloqueio da saída principal será preferencialmente realizado pelo jogador via item-chave ou mecanismo elétrico (`NC-19` `[AUTOR]`, solução exata em `[ABERTO]`). O **Salão de Gala** é candidato prioritário à arena final (`NC-14` `[ABERTO]`).
* **Elenco da Abertura & Regras Narrativas (`AB-06..09`):** **Daisy e Dylan** são irmãos funcionários da *Children First* (ocupação esportiva descartada; novas profissões em `[ABERTO]`). **Dylan, Tommy e Marco** obedecem à regra autoral **1/1/1** (exatamente 1 sobrevivente, 1 morto e 1 Deformado conforme as escolhas/ações do jogador; parâmetros do resolvedor em `[ABERTO]`). **Anthony e Oscar** são indispensáveis (sem rotas de morte ou perda tecnológica).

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
3. **Economia Finita de Bateria (`BAT`) & Pulso Criogênico em 3 Funções (`14/12/2026` `[AUTOR]`):**
   * **BAT é recurso finito:** sem regeneração espontânea de `BAT` fora de estação nem dentro de refúgio que ainda não possua estação de recarga instalada e ativa. Recuperação apenas por **células consumíveis** e **estações de recarga funcionais** (a estação construída por Oscar é uma conquista mecânica real).
   * `BAT` e `HEAT` são **grandezas distintas** (exibidas de forma integrada no HUD — `M3`). Falta de energia não gera superaquecimento; resfriar não cria carga. Atingir `100%` de calor causa **Superaquecimento (`OVERHEAT 6s`)**.
   * **3 funções distintas do sistema criogênico:**
     * **Uso Interno (`CRIO-AUTO`):** Exclusivo da Elisabeth; pausa a multiplicação por `22s` e reduz parte da carga até o **piso residual de `5%`** (`D-M1`) — **nunca zera a carga sozinho**.
     * **Uso Externo (`CRIO-SHOCK` / `CRIO-PULSE`):** Aplica **Shock Criogênico** + lentidão (`Slow`) em Deformados (abrindo **Choque Térmico `+50%`** com Taser) e possui **aplicação narrativa localizada em Anthony** (cena 40, desacelerando a infecção e aliviando sintomas sem purgar — sem criar 3º botão de combate).
     * **Purga Total (`PURGE`):** Exclusiva de **Estação de Descontaminação ativa + 1 Cartucho de Purga** (`→ 0%`, sem curar HP nem reverter deformação automaticamente).
4. **Separação Estrita de Serviços — Relógio de Ponto, Safe Room Progressiva, Credenciais & Bancada `T08` (`REV 1.1` + `14/12/2026`):**
   * **Save Point — Relógio de Ponto (`[AUTOR]`):** `SP01/T04`, `SP02/T03`, `SP03/T06`, `SP04/P05`, `SP05/R03` — gravação manual **100% GRÁTIS** (**Save v4**) sem conceder benefícios de Safe Room (bloqueado sob dano recente ou inimigo hostil próximo com LOS limpa).
   * **Safe Room por Serviço Local (`[AUTOR]` — `D-M1` atualizado em `14/12/2026`):** O conceito de Safe Room permanece intacto, mas seus serviços tecnológicos materializam-se **naquela sala específica** conforme instalados na narrativa:
     * *Refúgio aberto sem estação:* Barreira contra inimigos/projéteis (`C4-P13`), Autosave independente (`bio_crisis_autosave.json`), congelamento de `world_eligible_sec`, pausa da proliferação bacteriana e dissipação acelerada de `HEAT`; **não** regenera HP (`0.0 HP/s`), **não** recupera `BAT` e **não** executa purga.
     * *Com estação de recarga instalada (local):* habilita recuperação de `BAT` **apenas naquela sala** (nunca propaga automaticamente a outras Safe Rooms).
     * *Com estação de purga instalada (local):* habilita purga total (`0%`) mediante **1 Cartucho de Purga** **apenas naquela sala**.
   * **Medkits `S / M / L` (`[AUTOR]` + `[PROPOSTA]`):** Campanha inicia com **`0` Medkits** e **zero drop aleatório de Medkit em combate** (obtenção por pickups autorais; `S01` Medkit S, `S02` Medkit M, `S03` Medkit L — únicos, sem reposição). Curam apenas trauma físico (`HP`) sem reduzir contaminação *(valores `30% / 60% / 100%` experimentais em `combat_balance.json`)*.
   * **Credenciais Individuais (`14/12/2026` `[AUTOR]`):** Substituir a credencial booleana universal por 3 categorias individuais por personagem (`Operational ID`, `Supervisor ID`, `Executive Authorization` — nomes de trabalho), separando posse do cartão, permissões da porta, desbloqueio físico persistente no mundo e bloqueios de crise (ex.: Felix abrir `S01` não transfere seu cartão à Elisabeth).
   * **Bancada de Modificação — Central de Segurança `T08` (`[AUTOR]`):** Upgrades (`CR`) e Modificação (`Kit de Armeiro` / `Kit de Precisão`) exigem acesso presencial à Bancada `T08` (restrita à Elisabeth) após `Espingarda adquirida` + `Primeiro Chefe derrotado` + `evento de acesso à T08` (sem bloquear a circulação `T04–T10`). O **Mutante Alfa** **nunca** conta como o Primeiro Chefe. O modo protótipo/debug preserva `debug_workbench_override` (`D-A5`).
   * **Protagonistas Isolados (`L3` / `REV 1.1` / `14/12/2026` `[AUTOR]`):** **Elisabeth** e **Felix** mantêm perfis individuais isolados (HP, posição, inventário, credenciais, armas e capacidades — na 1ª missão de Felix, sem arma de fogo e sem cinto/BAT/HEAT/CRIO), compartilhando o estado do mundo (`WorldState`, portas destrancadas, serviços instalados, entregas e eventos). Saves em modo campanha usam `active_character_id` estável e rejeitam NPCs (`Agatha`, `Lucia`, `Emilly`) como personagem ativo.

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
| **5. Clímax / Confronto Derradeiro (`[ABERTO]`)** | *Salão de Gala (`T02`) é candidato prioritário (`NC-14`); subterrâneo suspenso como obrigatório.* | Combinações dos biomas anteriores + **Chefão derradeiro em `[ABERTO]`** (*arte da Entidade Celestial Alada continua candidata sem cepa, grau ou identidade fixados — `NC-12`*). |

---

## 6. Guia de Linguagem Comum para a Equipe

* **Para Cora (Arte & Cenários):**
  * **Visual de Elisabeth:** mulher comum, sem auras mágicas; equipamentos são sempre físicos (cinto tático metálico/industrial, lanterna acoplada na arma, frascos de extrato vegetal *VitaTable*, cartuchos de purga cilíndricos).
  * **Cenários:** seguir a planta funcional **`v6.3.1`** e a produção sequencial por fatias, respeitando orçamento de atlas e dois níveis de fidelidade (`A2`). A entrada social sul de `T02` (`T02–X03`) **permanece bloqueada na crise** (`NC-13` suspensa em `14/12/2026`); `T04` é cenário único em L e `T10` recebe estudo localizado de largura.
  * **Chefes:** *Primeiro Chefe* e *Darryl* (ambos seguranças da Aurelia — **zero spoiler** visual/textual antes da revelação de Felix), *Mutante Alfa* (terraço em fase madura — auge conhecido das precursoras, `NC-05`/`NC-11`, nunca o primeiro chefe) e *Entidade Celestial Alada* (`docs/concepts/chefe_final_entidade_alada.png` — arte candidata em `[ABERTO]`, sem vinculação definitiva como ápice de *Manna*, `NC-12`).
* **Para Tifa (Auditoria & Specs):**
  * Toda nomenclatura de `Parasite Energy / PE / ATB / BP / Tool / SuperTool` está substituída na UI por **Bateria (`BAT`)**, **Calor (`HEAT / OVERHEAT`)**, **Pulso Criogênico**, **Choque Térmico**, **Carga Bacteriana (`MANNA %` — proposta `NC-21` de rótulo genérico em deliberação)**, **Extrato Vegetal *VitaTable***, **Cartucho de Purga**, **Créditos de Emergência (`CR`)**, **Kit de Armeiro**, **Kit de Precisão** e **Modificação**.
* **Para Jill (Implementação Godot 4.3):**
  * Manter GDScript estritamente tipado, validar sempre em Godot 4.3 headless (`tests/run_all.gd`) antes de subir para `main`, manter o **Save v4** retrocompatível com saves `v2` e `v3` (com validação estrita antes de `reset_run()`), manter cache LRU de atlas dentro do orçamento de memória e seguir a matriz de contratos da Etapa A ([ETAPA_A_MATRIZ_CONTRATOS_TECNICOS.md](ETAPA_A_MATRIZ_CONTRATOS_TECNICOS.md)).
