# Dossiê de Pesquisa & Design de Combate: Parasite Eve 1 × Parasite Eve 2 → Bio Crisis

> [!NOTE]
> **Objetivo deste dossiê:** Levantar em profundidade todas as mecânicas dos sistemas de batalha de **Parasite Eve (1998)** e **Parasite Eve II (1999)**, cruzar com o que já está implementado no código do **Bio Crisis**, e estruturar uma proposta clara do que **aproveitar**, **adaptar**, **descartar** e **criar de forma original** — respeitando a regra autoral de que **Elisabeth Shelley é uma mulher comum** que usa **tecnologia portátil secreta da ONG *Children First*** (zero *Parasite Energy*).

---

## 1. Visão Geral: Dois Irmãos com Filosofias Opostas

Embora compartilhem a mesma protagonista e atmosfera de terror científico (*techno-thriller* biológico), **PE1** e **PE2** usam sistemas de combate radicalmente distintos:

* **Parasite Eve 1 (1998)** é um **RPG Tático Cinematográfico com ATB + Movimento Livre**: a tensão vem de desviar em tempo real enquanto a barra enche, parar o tempo para ler a distância no **Domo de Alcance**, escolher peças específicas de chefes e montar a "arma definitiva" transferindo bônus e perks.
* **Parasite Eve 2 (1999)** é um **Survival Horror de Ação Tática em Tempo Real**: remove o ATB e os encontros aleatórios, colocando a estratégia na **preparação pré-combate** (tipo de munição, acessório acoplado na arma, itens presos no cinto do colete) e na **leitura física do inimigo** (atordoar, derrubar, atacar pelas costas, usar luz/fogo/eletricidade e encontrar brecha para recarregar sem tomar dano).

---

## 2. Raio-X Completo: Parasite Eve 1 (1998)

### 2.1 Loop de Combate e Controle de Ritmo
* **Encontros aleatórios/invisíveis no mapa:** Ao entrar em uma zona de gatilho invisível, a sala "tranca" na própria tela (sem transição para arena separada, diferentemente de *Final Fantasy*, mas quebrando o ritmo da exploração com um travamento súbito).
* **ATB + Movimento Livre em Tempo Real:** Enquanto a barra **AT (Active Time)** enche, a protagonista corre livremente pelo cenário para desviar dos projéteis e investidas dos inimigos (que agem nos próprios temporizadores).
* **Pausa Tática & Domo de Alcance (*Range Dome*):** Quando o ATB chega a 100%, abrir o menu (`Attack`, `PE`, `Item`, `Weapon/Armor`, `Escape`) congela a ação. Ao selecionar `Attack`, surge uma **esfera wireframe 3D** ao redor da personagem representando o alcance (`RNG`) da arma:
  * Alvos **dentro da esfera** recebem **100% do dano** (e podem sofrer críticos).
  * Alvos **fora da esfera** ainda podem ser mirados, mas com forte queda de dano (*falloff*).
  * **Chefes com múltiplas partes:** O seletor permite travar a mira em partes independentes do corpo (cabeça, membros, cauda, núcleo), cada uma com HP, vulnerabilidade e ataques próprios.

### 2.2 Armas, Cadência e a "Armadilha" do *Rate of Fire*
* **7 classes de armas:** Cassetetes/Clubes (corpo a corpo de emergência + habilidade `Steal`), Pistolas (equilibradas/rápidas), Rifles (maior `ATK` e `RNG`, ciclo mais lento), SMGs (ciclo mais rápido e rajadas altas), Shotguns (dano em leque/`Burst`), Lança-Granadas e Lança-Foguetes.
* **Atributos de arma:** `ATK` (dano base), `RNG` (raio do domo), `BLT` (capacidade do pente), `Rate of Fire` (`×1` até `×10`) e `Slots` (espaços para perks especiais).
* **Mecânica oculta importante (Divisão de Dano & Cycle Speed):**
  * Em PE1, aumentar o `Rate of Fire` **divide o dano total entre os disparos** e prende a personagem por mais tempo na animação de tiro (deixando-a vulnerável). Por isso veteranos preferem `×2` ou `×3` em vez de `×7`/`×10`!
  * Cada classe tem um **Cycle Speed** oculto (SMGs disparam os tiros da rajada muito mais rápido que Rifles).
* **Munição & Recarga:** Existem apenas **2 tipos de munição no jogo inteiro** (*Bullets* universais para quase todas as armas e *Rockets*). **Não há botão de recarga manual em batalha** — quando o pente zera, a protagonista faz uma recarga automática forçada que consome o turno e a expõe a ataques.

### 2.3 Customização Profunda (*Tune* com Tools e SuperTools)
O sistema mais amado de PE1:
* **Transferência de Bônus (`+ATK`, `+RNG`, `+BLT`)** e de **Habilidades Especiais** entre armas e entre armaduras.
* **`Tool` comum:** Transfere o atributo/perk escolhido e **destrói o equipamento doador**.
* **`SuperTool`:** Transfere o atributo/perk e **preserva o equipamento doador** (zerando apenas os `+` dele).
* **`Mod Permits` / Cartões:** Aumentam o número máximo de slots de uma arma ou armadura.
* **Habilidades Especiais de Arma (Perks):**
  * `First Strike / Quickdraw` (~80% de chance de começar o combate com a barra ATB cheia).
  * `Double Command` / `Triple Command` (executa 2 ou 3 comandos no mesmo turno de ATB).
  * `Burst` (espalha dano em múltiplos alvos) e `Autofire` (troca de alvo automática se o primeiro morrer durante a rajada).
  * `Counterattack` (disparo automático de revide ao sofrer dano).
  * Efeitos elementais/status: `Acid` (dano contínuo), `Cyanide`, `Tranquilizer`, `Heat`, `Frost`, `Steal` (rouba itens no golpe), `Random Fire`.

### 2.4 Armaduras e Habilidades Passivas
* Atributos: `DEF` (defesa física), `PE Energy` (velocidade/reserva de PE), `Critical` (defesa contra críticos) e `Slots`.
* Perks transferíveis mais fortes: **`Auto-Potion`** (usa item de cura automaticamente se o HP cair abaixo de um limiar crítico), imunidades (`Resist Poison`, `Darkness`, `Paralysis`, `Confusion`), `HP+`, `Inventory+` e `Attack Power+`.

### 2.5 Parasite Energy (PE1)
* Uma única barra de energia que **recarrega automaticamente durante o combate** (e carrega mais rápido quando a personagem fica parada — criando o dilema "parar para recarregar energia × correr para desviar").
* **15 habilidades** desbloqueadas automaticamente por **Nível**: `Heal 1/2/3`, `Detox`, `Medic`, `Full Recover`, `Scan`, `Slow`, `Haste`, `Confuse`, `Barrier` (absorve dano usando a barra de energia), `Energy Shot`, `Gene Heal`, `Preraise` (autorressurreição) e **`Liberate`** (transformação suprema).

### 2.6 Progressão RPG e Pós-Jogo
* `EXP` → Level Up (aumenta HP, ATK, DEF e desbloqueia habilidades).
* **Bonus Points (`BP`):** Ganhos ao subir de nível e ao encerrar capítulos; o jogador investe livremente para aumentar a **velocidade do ATB**, a **capacidade do inventário** ou os atributos `+ATK/+RNG/+BLT/+DEF` de qualquer arma/armadura.
* **EX Game (New Game+):** Leva sua 1 arma e 1 armadura finais para uma nova campanha e libera a megadungeon de 77 andares (*Chrysler Building*).

> [!WARNING]
> **Fragilidades de PE1 que NÃO devemos repetir:**
> 1. Encontros aleatórios invisíveis quebram o clima de terror e exploração.
> 2. Ausência de recarga manual durante o combate gera mortes frustrantes.
> 3. Divisão de dano por `Rate of Fire` nunca explicada ao jogador e excesso de `Tools` confusos sem explicação clara.
> 4. Apenas 1 munição universal ("Bullets") elimina o valor tático de escolher calibres.

---

## 3. Raio-X Completo: Parasite Eve 2 (1999)

### 3.1 Loop de Combate em Tempo Real + *Battle Menu*
* **Inimigos 100% visíveis na sala:** Sem encontros aleatórios e sem barra ATB. Você entra na sala, enxerga a patrulha ou emboscada, analisa o terreno (barris explosivos, corredores estreitos) e decide como engajar.
* **Mira com *Lock-On* e Troca de Alvo:** A protagonista trava a mira no alvo e alterna entre inimigos/partes rapidamente; cada arma possui um **Fogo Primário** e um **Fogo Secundário** (do acessório acoplado).
* **Pausa pelo *Battle Menu*:** Você pode pausar para trocar de arma, trocar tipo de munição no pente ou usar itens **presos no cinto**.
* **Regra de Ouro da Tensão (Interrupção Real):** Tanto **recarregar** quanto **ativar habilidades** acontecem **em tempo real** — **se você tomar um golpe durante a animação, a recarga/habilidade é cancelada**! Isso obriga o jogador a criar distância, atordoar ou derrubar ameaças antes de recarregar.

### 3.2 Posicionamento, Atenuação, Críticos e Comportamento de Inimigos
PE2 brilha na profundidade física de cada tiroteio:
* **5 faixas de Atenuação + Queima-Roupa (*Point-Blank*):** Quanto mais perto, maior o dano (especialmente em Shotguns). O bônus *Point-Blank* exige proximidade de combate corpo a corpo e depende do porte do inimigo.
* **Ataques pelas Costas & *Knockdown*:** Acertar inimigos pelas costas aumenta o dano e provoca **Knockdown** (derruba o inimigo no chão). **Inimigos caídos ou atordoados (*Stun*) recebem multiplicador de dano extra!**
* **Armas de Crítico:** Pistolas de precisão (`P08`, `P229`, revólver `Mongoose`) trocam cadência alta por altíssima taxa de acerto crítico e baixa queda de dano à distância.
* **Ecologia Tática dos Inimigos (quebra-cabeças vivos):**
  * Inimigos ágeis desviam lateralmente de balas comuns se você atirar de frente.
  * Inimigos que agarram (*Grab*) exigem reação rápida para se soltar.
  * Certas criaturas deixam **poças tóxicas** ao morrer — mas **finalizá-las com Shotgun (`Buckshot`) evita a poça**.
  * **Reação à luz:** Usar a **Lanterna / Combat Light** cega e atordoa atacantes em investida e elimina enxames/mariposas, mas **atrai escorpiões**!
  * Inimigos com escudo absorvem dano "0" visualmente, mas o escudo tem durabilidade oculta e explode se você insistir ou usar munição pesada (`R.Slug`).
  * **Chefes Multi-Parte com consequência real:** No chefe *Brahman*, o **Núcleo** só se abre após destruir 2 outras partes; destruir **todas** as partes antes do Núcleo dá bônus máximo de `EXP`/`BP` e ainda **reduz o HP da forma final**!

### 3.3 Munições Especiais por Calibre (Pilar Estratégico de PE2)
Em vez de uma única bala genérica, cada calibre tem papéis táticos completamente diferentes:

| Calibre | Munição | Papel Tático em Combate |
| :--- | :--- | :--- |
| **9mm** (Pistolas / SMGs) | `9mm P.B.` | Munição padrão econômica para inimigos comuns. |
| **9mm** | `9mm Hydra` | Alto poder de parada (*stopping power*) / choque cinético contra alvos rápidos. |
| **9mm** | `9mm Spartan` | Alta penetração / dano pesado contra alvos blindados. |
| **12G** (Shotguns) | `Buckshot` | Dispersão ampla em cone; derruba grupos e impede poças tóxicas ao matar. |
| **12G** | `Firefly` | Incendiária; aplica **Queimadura (*Burn*)** contínua que **se espalha entre inimigos agrupados**! |
| **12G** | `R.Slug` | Balote único de altíssimo impacto; perfura armaduras e **cancela investidas** de inimigos pesados. |
| **5.56mm** (Rifles) | `5.56 Rifle` | Longo alcance (+40% acima de pistolas), alta precisão e dano sustentado. |
| **40mm** (Granadas) | `Grenade` | Explosão concentrada de altíssimo dano. |
| **40mm** | `Airburst` | Detonação aérea de estilhaços em grande área contra enxames. |
| **40mm** | `Riot` | Não-letal de altíssimo **Knockdown/Stun** em área (controle de multidão). |
| **Especiais** | `.44 Magnum` / `.44 Maeda SP` | Altíssimo crítico; `Maeda SP` aplica **Veneno** até em chefes! |
| **Energia / Fluido** | `Battery` / `Fuel` | Alimentam acessórios pesados (Taser/Hammer, Laser/Javelin, Lança-chamas/Pyke). |

### 3.4 Acessórios Modulares de Arma (Fogo Secundário)
PE2 removeu o *Tune* infinito de PE1 e colocou **acessórios físicos acoplados**:
* **Fuzil `M4A1` (plataforma modular):** aceita `M9 Bayonet` (golpe corpo a corpo sem gastar bala), `M203` (lança-granadas 40mm), `Hammer` (escopeta elétrica de atordoamento rápido), `Pyke` (lança-chamas), `Javelin` (feixe laser de alto dano) e `Rifle Clip Holder` (+30 balas no pente).
* **SMG `MP5A5` e Pistola `P229`:** possuem **Lanterna Tática acoplada** como disparo secundário (50 flashes que cegam/atordoam inimigos); `MP5A5` aceita até 2 `SMG Clip Holders` (30 → 90 balas!).
* **Pistola `P08`:** aceita `Snail Magazine` (pente caracol de 7 → 32 balas).
* **`Gunblade` (arma especial):** exige **timing ativo** no botão secundário durante o corte para disparar uma vibração crítica — recompensa habilidade manual!

### 3.5 Armaduras, Peso e o Cinto de Acesso Rápido (*Attachments*)
* **Sistema de *Attachments* (Cinto/Bolsos do Colete):** Cada armadura oferece `DEF`, bônus de `HP`/`MP`, passivas (ex.: *Quick Fire* gira **50% mais rápido** entre alvos; *Resistências* a status) e um número limitado de **slots de acoplamento** (expansível com *Belt Pouch*).
  * **Regra genial de Survival Horror:** Durante o combate, você **só pode usar rapidamente os itens, munições reserva e armas extras que prendeu no cinto**. O resto fica guardado na mochila/baú! Isso força você a montar um *loadout* inteligente antes de abrir cada porta perigosa.
* **Peso (*Weight*):** Armas mais pesadas deixam a movimentação e o giro mais lentos; armas leves dão agilidade máxima para esquivar.

### 3.6 Itens Táticos & Status Negativos
* **Gadgets de bolso:** `Combat Light` (granada de luz/flashbang que atordoa a sala), `Pepper Spray` (desorienta de perto), `Flare`, `GPS` (revela inimigos e barris explosivos), `Penicillin` / `Stim` / `Ringer's Solution`.
* **Status Negativos (duração de 20s):** `Poison` (dano contínuo), `Darkness` (reduz mira/visão), `Paralysis` (trava movimentos), `Confusion` (inverte controles), `Berserker` (+50% de dano causado, mas com risco tático) e `Silence` (bloqueia habilidades).

### 3.7 Economia, Progressão e Rejogabilidade
* **MP regenera ao encerrar a sala:** Limpar uma sala dá `EXP`, `BP` e restaura parte do `MP` (forçando gestão de cada encontro sem "ficar parado farmando mana").
* **`EXP` como moeda de evolução de habilidades:** Em vez de subir de nível passivamente, você gasta `EXP` para comprar e evoluir 12 habilidades (4 árvores × 3 poderes, cada uma do Nv. 1 ao Nv. 3).
* **`BP` (*Bounty Points*) como dinheiro:** Moeda usada em terminais/lojas para comprar armas, acessórios, munições especiais, armaduras e suprimentos.
* **Modos de Dificuldade:** `Normal`, `Replay`, `Bounty` (`×3 BP`), **`Scavenger`** (`×5 BP`, recursos raríssimos que obrigam a usar lanterna, baioneta e cada munição especial) e `Nightmare` (`×10 BP`).

> [!WARNING]
> **Fragilidades de PE2 que NÃO devemos repetir:**
> 1. Controles "tanque" rígidos (ruins especialmente em celular/touch).
> 2. Perda da sensação criativa de melhorar e personalizar sua arma favorita (o *Tune* de PE1 faz falta).
> 3. Excesso de pausas no *Battle Menu* para ações triviais como recarregar um tipo diferente de munição.

---

## 4. Comparativo Direto: PE1 × PE2 × Bio Crisis (Estado Atual)

| Pilar de Combate | Parasite Eve 1 (1998) | Parasite Eve 2 (1999) | Bio Crisis Hoje (Código Atual) |
| :--- | :--- | :--- | :--- |
| **Encontros** | Aleatórios invisíveis | Visíveis na sala | **Visíveis na sala + Lockdown em chefes** ([children_first_hall.gd](file:///home/antigravity/Edsephiroth/Bio-Crisis/src/levels/children_first_hall.gd#L718-L721)) |
| **Ritmo / Controle** | Movimento livre + Pausa ATB | Tempo Real (tanque) + Battle Menu | **Movimento livre 8-dir + Dash humano + Pausa ATB** ([game_state.gd](file:///home/antigravity/Edsephiroth/Bio-Crisis/src/autoload/game_state.gd#L590-L598)) |
| **Alcance / Falloff** | Esfera wireframe 3D + falloff | 5 faixas de atenuação + Point-Blank | **Esfera elíptica em perspectiva (1.0 × 0.8) + falloff** ([children_first_hall.gd](file:///home/antigravity/Edsephiroth/Bio-Crisis/src/levels/children_first_hall.gd#L835-L838)) |
| **Armas & Comportamento** | 7 classes, dano dividido em RoF | Classes distintas + Fogo Secundário | **5 armas com padrões reais** (`burst`, `semi`, `spread`, `auto`, `precision`) ([bio_database.gd](file:///home/antigravity/Edsephiroth/Bio-Crisis/src/data/bio_database.gd#L6-L34)) |
| **Munição** | 2 tipos globais | **Especial por calibre** (`Hydra`, `Firefly`, `R.Slug`, etc.) | **3 calibres padrão** (`9mm`, `12G`, `5.56mm`) + pente separado ([game_state.gd](file:///home/antigravity/Edsephiroth/Bio-Crisis/src/autoload/game_state.gd#L24-L28)) |
| **Recarga** | Só automática ao zerar | Manual em tempo real (cancelável ao levar hit!) | **Manual (`C`) ou automática ao tentar atirar zerado** ([game_state.gd](file:///home/antigravity/Edsephiroth/Bio-Crisis/src/autoload/game_state.gd#L269-L286)) |
| **Customização de Armas** | *Tune* (`Tools` / `SuperTools` / Perks) | Acessórios acoplados (Lanterna, Baioneta, Hammer) | ***Tune* estilo PE1** com `Tools` + transferência de perks ([game_state.gd](file:///home/antigravity/Edsephiroth/Bio-Crisis/src/autoload/game_state.gd#L296-L330)) |
| **Armaduras & Cinto** | `DEF`, `PE`, Perks (`Auto-Potion`, imunidades) | `DEF`, passivas + **Slots de Cinto (*Attachments*)** | `DEF`, `HP+`, `Auto-Heal`, imunidades (`nopois/nostiff/nodark`) ([bio_database.gd](file:///home/antigravity/Edsephiroth/Bio-Crisis/src/data/bio_database.gd#L37-L54)) |
| **Habilidades Especiais** | Parasite Energy (15 magias por nível) | Parasite Energy (4 elementos × 3 níveis via EXP) | Documentado como **Tech *Children First*** em [GAME_DESIGN.md](file:///home/antigravity/Edsephiroth/Bio-Crisis/docs/GAME_DESIGN.md#L16-L30), mas o código ainda usa nomes `pe`, `pe_lights`, `LIBERATE` ([children_first_hall.gd](file:///home/antigravity/Edsephiroth/Bio-Crisis/src/levels/children_first_hall.gd#L1038-L1115)) |
| **Chefes Multi-Parte** | Partes miráveis no domo | Partes destrutíveis que expõem núcleo e alteram fase | **Braços / Corpo / Núcleo** no Mutante Alfa ([game_state.gd](file:///home/antigravity/Edsephiroth/Bio-Crisis/src/autoload/game_state.gd#L39)) |
| **Física / Evolução Humana** | Não existe | Peso da arma afeta agilidade | **Proficiência Invisível & Coice Orgânico** ([game_state.gd](file:///home/antigravity/Edsephiroth/Bio-Crisis/src/autoload/game_state.gd#L240-L250)) — *100% original do Bio Crisis!* |
| **Economia (`BP` / `EXP`)** | `BP` = upgrade direto de atributos | `BP` = dinheiro de loja; `EXP` = evoluir habilidades | `EXP` = Level Up automático; `BP` = upgrade direto (`hp/pe/atk/atb`) ([game_state.gd](file:///home/antigravity/Edsephiroth/Bio-Crisis/src/autoload/game_state.gd#L388-L422)) |

---

## 5. Proposta para o Bio Crisis: Identidade Própria (O Melhor de PE1 + PE2 + DNA Original)

### 5.1 Adeus "Parasite Energy" → Olá **Arquitetura Tecnológica *Children First***
Para reforçar que **Elisabeth é uma professora comum usando protótipos experimentais encontrados na ONG**, propomos substituir definitivamente qualquer resquício de `PE / MP / Bio-Ressonância` por um sistema de **Célula de Bateria Tática + Módulos Portáteis**:

1. **Recurso Único — Carga da Célula (`CAP` / `BATERIA` 0–100%):**
   * Recarga passiva lenta em campo (dínamo/célula térmica portátil), recarga rápida em **Terminais / Safe Rooms** e **Bônus de Recuperação ao limpar uma sala** (ideia de PE2 que premia terminar lutas com eficiência).
   * Itens consumíveis de recarga viram **Células de Emergência** (substituindo `PE Light`).
2. **Módulos Plugáveis com Evolução por *Chips de Calibração* (Nv. 1 → Nv. 3, inspirado em PE2):**
   * Em vez de "aprender magia ao subir de nível", Elisabeth **encontra protótipos físicos** nos laboratórios/cadáveres de agentes da *Children First* e os **calibra** usando `EXP` / **Dados de Campo** (ou em bancadas de Safe Room):

| Módulo Portátil *Children First* | Papel Tático | Evolução Nv. 1 → Nv. 3 (Sem Magia!) |
| :--- | :--- | :--- |
| **Injetor Nanomédico** | Cura (`Heal`) | Nv.1: Cura moderada · Nv.2: Cura alta + estanca sangramento · Nv.3: Cura alta + 4s de regeneração leve. |
| **Micro-Injetor Adrenal** | Velocidade (`Haste`) | Nv.1: +ATB e corrida · Nv.2: reduz tempo de recarga da arma · Nv.3: estende janela de esquiva. |
| **Pulso PEM / Taser Direcional** | Perfurante (`Energy Shot`) | Nv.1: Feixe linear perfurante · Nv.2: Aplica micro-choque (*Stagger*) · Nv.3: Arco elétrico salta para inimigo próximo. |
| **Emissor Criogênico** | Controle (`Slow`) | Nv.1: Cone frontal de nitrogênio · Nv.2: Área maior + fragiliza carapaça · Nv.3: Congela inimigos fracos brevemente. |
| **Gerador de Campo Defletor** | Defesa (`Barrier`) | Nv.1: -30% dano físico · Nv.2: -40% + bloqueia empurrão · Nv.3: absorve 1 golpe letal com sobrecarga da bateria. |
| **Scanner Biométrico (Visor/Drone)** | Análise (`Scan` + `GPS`) | Nv.1: Revela HP/ATK/Fraqueza · Nv.2: Marca ponto crítico (+15% crit no alvo escaneado) · Nv.3: Mostra rotas e barris/armadilhas. |
| **Purificador Químico** | Antídoto (`Detox`) | Nv.1: Remove `Poison`/`Darkness`/`Stiff` · Nv.2: Dá 15s de imunidade temporária · Nv.3: Cura leve junto. |
| **Descarga de Capacitância Total** | Emergência (subst. `Liberate`) | Descarrega 80–100% da bateria num pulso eletromagnético de área com **knockdown garantido** (entra em *Cooldown de Resfriamento* por alguns segundos). |

3. **Combos de Engenharia (substituindo "Bio-Ressonância" mística):**
   * **Choque Térmico (`Criogênico` → `Pulso PEM` ou `R.Slug`):** Alvo resfriado fica quebradiço e sofre **+50% de dano** e *Stagger* garantido!
   * **Cegueira Tática (`Lanterna Estroboscópica` → `Shotgun` ou `Pistola Crítica`):** Alvo ofuscado perde a guarda e toma **acerto crítico garantido** no próximo ataque!
   * **Ignição Química (`Ácido/Corrosivo` → `Munição Incendiária Firefly`):** Reação exotérmica causa explosão localizada em inimigos agrupados!

---

### 5.2 O Que Aproveitar de PE1, o Que Trazer de PE2 e o Que Criar de Original

| Categoria | Mecânica | Origem | Por que encaixa perfeitamente no Bio Crisis? |
| :--- | :--- | :--- | :--- |
| **Manter** | **Híbrido Movimento Livre 8-Dir + Pausa Tática ATB + Esfera de Alcance** | **PE1** | Dá identidade inconfundível, permite leitura estratégica clara e funciona **excelentemente no celular (touch)** sem exigir reflexos impossíveis. |
| **Manter** | **Customização *Tune* (Peças/Perks transferíveis)** | **PE1** | Dá recompensa de RPG ao achar armas repetidas ou peças de bancada (podemos renomear `Tools` para **Kit de Armeiro** e ter o raro **Kit de Precisão** equivalente ao `SuperTool`). |
| **Manter** | **Chefes com Partes Destrutíveis** | **PE1 + PE2** | Essencial para chefes marcantes (como o Mutante Alfa e o futuro Chefe Final Alado), adicionando a regra de PE2 onde **destruir partes desativa golpes e enfraquece a fase final**. |
| **Incorporar** | **Munições Especiais por Calibre (2 a 3 tipos por arma)** | **PE2** | Transforma cada calibre em decisão tática: `9mm Padrão / Perfurante / Choque`, `12G Chumbo / Incendiária / Balote Pesado`, `5.56mm Padrão / Sub-sônica ou Perfurante`. |
| **Incorporar** | **Acessório de Arma (Fogo Secundário Tático)** | **PE2** | Acoplar **Lanterna Estroboscópica** (cega/atordoa sem gastar bala!), **Baioneta/Coronhada** (afasta inimigo colado sem munição), **Mira Laser** (+crítico fora de alcance) ou **Pente Estendido**. |
| **Incorporar** | **Knockdown, Stagger e Bônus pelas Costas / Queima-Roupa** | **PE2** | Recompensa se movimentar bem no cenário 2D pintado: flanquear pelas costas ou usar Shotgun de perto derruba/atordoa a *Executiva Deformada* (que já tem animação de `shock/stagger` no atlas!). |
| **Incorporar** | **Recarga em Tempo Real sob Pressão (cancelável ao levar hit)** | **PE2** | Em vez de recarga instantânea sem risco, recarregar leva ~1,2s–1,8s (varia com a proficiência invisível!) e **cancela se Elisabeth for golpeada** — cria pura adrenalina de Survival Horror. |
| **Incorporar** | **Cinto Tático Modular (Slots rápidos definidos pela Armadura)** | **PE2** | Cada colete/jaqueta dá **3 a 6 bolsos rápidos** acessíveis sem abrir inventário completo (1 toque no HUD/tecla rápida para usar Medkit, Flash, Antídoto ou trocar munição). |
| **Descartar** | Encontros aleatórios invisíveis, controles tanque, divisão obscura de dano por RoF e qualquer magia/mutação na Elisabeth | PE1 / PE2 | Quebram a imersão, atrapalham o controle moderno/mobile ou violam a identidade autoral da protagonista. |
| **Original Bio Crisis** | **1. Proficiência Invisível & Física de Coice** | **Bio Crisis** | Já implementado! Podemos evoluir para que a proficiência também encurte suavemente o tempo de recarga e estabilize a mira crítica, sempre sem barras na UI. |
| **Original Bio Crisis** | **2. Termodinâmica da Bateria (*Sobrecarga / Calor*)** | **Bio Crisis** | Protótipos experimentais da ONG esquentam se usados em sequência rápida: você pode forçar um 2º módulo seguido em emergência, mas o cinto entra em *Superaquecimento* (trava módulos por 6s). Risco × recompensa 100% realista! |
| **Original Bio Crisis** | **3. Interações de Cenário & Luz Dinâmica** | **Bio Crisis** | Usar as luzes de emergência, claraboia, cilindros/painéis elétricos ou poças d'água das salas pintadas da Cora para amplificar o **Pulso PEM** ou ofuscar inimigos fotossensíveis! |
| **Original Bio Crisis** | **4. Economia Dupla Limpa (`BP` em Terminais + `Dados de Campo`)** | **Bio Crisis** | `BP` (Créditos de Emergência da ONG) gastos em **Terminais de Suprimentos** para comprar munição especial, acessórios e kits de armeiro; `EXP` / **Experiência de Sobrevivência** desbloqueia resiliência e calibração de módulos. |

---

### 5.3 Fluxo do Loop de Combate Aprovado (Bio Crisis 3.0 — Ação Tática PE2 + Tune/Equipamentos PE1)

```mermaid
flowchart LR
    A["Exploração em Sala Pintada (Inimigos Visíveis)"] --> B["Combate em Tempo Real (8-Dir + Dash Humano + Lock-On)"]
    B --> C{"Ação em Tempo Real"}
    C -- "Fogo Primário" --> D["Disparo com Cadência Real + Munição Especial PE2 + Foco Crítico"]
    C -- "Fogo Secundário (1 Slot)" --> E["Acessório Acoplado (Lanterna Flash / Baioneta / Laser / Taser)"]
    C -- "Módulo Children First" --> F["Consome Bateria + Gera Calor (Risco de Overheat / Cancelável se levar hit)"]
    C -- "Recarga em Tempo Real" --> G["Barra ~1.2s-1.8s (Mais rápida com Proficiência / Cancelada se levar hit!)"]
    D --> H["Física PE2: Atenuação / Queima-Roupa / Costas / Stagger / Knockdown"]
    E --> H
    F --> H
    H --> I{"Sala Limpa?"}
    G --> B
    I -- "Não" --> B
    I -- "Sim" --> J["Aftermath: Drops + EXP/BP + Evolução Direta de Equipamentos (Tune PE1)"]
```

---

## 6. Decisões Oficiais Aprovadas pelo Ed (Sistema de Combate 3.0)

| # | Eixo do Sistema | Decisão Oficial Aprovada |
| :--- | :--- | :--- |
| **1** | **Ritmo Base do Combate** | **Mais próximo de PE2 (Ação Tática em Tempo Real com Diferencial Próprio):** afastar do clone de ATB/domo (*Parasite Mutant*) e focar em combate em tempo real com movimentação fluida 8-dir, mira *Lock-On*, **Foco Crítico** ao firmar postura, atenuação por distância/queima-roupa, ataques pelas costas, *Stagger/Knockdown* e *Battle Menu* rápido. |
| **2** | **Munições Especiais** | **Sistema Completo PE2:** variantes táticas por calibre (`9mm P.B. / Hydra / Spartan`, `12G Buckshot / Firefly / R.Slug`, `5.56mm NATO / Perfurante`). |
| **3** | **Customização de Armas** | **Híbrido PE1 + PE2:** manter o **Tune (PE1)** (transferência e evolução de stats/perks via `Tools`/`SuperTools`) **+** **1 Slot Físico de Acessório Acoplado (PE2)** para fogo secundário (*Lanterna Estroboscópica*, *Baioneta*, *Mira Laser*, *Pente Estendido*, *Sub-Cano*). |
| **4** | **Recarga sob Pressão** | **Em Tempo Real (PE2):** recarregar leva ~1,2s–1,8s (encurta com a proficiência invisível da Elisabeth) e **é interrompida/cancelada se ela sofrer um golpe durante a animação**. |
| **5 e 6** | **Armaduras, Equipamentos e Evolução (`BP` / `Tools`)** | **Filosofia PE1:** evolução direta das capacidades dos equipamentos (armas e armaduras ganham stats, slots e concedem habilidades/perks passivos transferíveis), sem travar o inventário no cinto restritivo de PE2. |
| **7** | **Termodinâmica da Bateria (*Children First*)** | **Aprovado (Original Bio Crisis):** acionar módulos tecnológicos gera **Calor (`HEAT`)**; forçar módulos em sequência causa **Superaquecimento (*Overheat*)**, travando os protótipos até resfriarem. |
