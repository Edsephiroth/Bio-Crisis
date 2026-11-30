# BIO CRISIS: DARK METROPOLIS — Bíblia Oficial de Alinhamento (v3.0)

> [!IMPORTANT]
> **Documento Mestre de Alinhamento da Equipe:** Este documento consolida **todas** as decisões autorais, narrativas e de gameplay aprovadas pelo **Ed** para que **Cora (Arte)**, **Tifa (Auditoria & Specs)** e **Jill (Implementação Godot 4.3)** falem exatamente a mesma linguagem.

---

## 1. Identidade do Projeto & Regras Invioláveis

* **Título:** *Bio Crisis: Dark Metropolis*
* **Gênero:** Survival Horror de Ação Tática / RPG em 2D Pintado (Godot 4.3 + GDScript estritamente tipado, Desktop & Mobile Web/Android).
* **Protagonista:** **Elisabeth Shelley** (Professora de Inglês).
* **Regra de Ouro da Protagonista:** Elisabeth é uma **mulher comum do início ao fim** — **zero poderes sobrenaturais, zero mutações jogáveis, zero *Parasite Energy*, zero rastros mágicos no Dash**. Todas as suas capacidades táticas vêm de **armas humanas, munições especiais e protótipos portáteis de engenharia** (o cinto tático).
* **Movimentação Realista:** Andar (padrão) e correr (`Shift` / joystick >75%) em **8 direções**, com **esquiva física (`DASH`)** sem VFX sobrenaturais.
* **Proficiência Invisível & Coice Realista:** Sem barras ou números na UI — Elisabeth começa inexperiente com armas pesadas (especialmente a *Shotgun M870*), sofrendo empurrão físico de coice e cone mais aberto. Conforme atira com cada classe, o sistema oculto (`weapon_familiarity`) estabiliza organicamente o coice, a dispersão, o fechamento do Foco Crítico e a velocidade de recarga.

---

## 2. Motor Narrativo & Lore Oficial

### 2.1 A Estrutura Corporativa (O Horror da Alimentação)
O motor da história não é um vírus militar genérico, mas a **busca pelo monopólio global da alimentação**:
1. **W&P (*Wanley & Partners*):** Conglomerado global gigante do setor alimentício. Pesquisa em segredo um "superalimento" capaz de acabar com a fome no mundo — na prática, para deter o monopólio absoluto da comida no planeta.
2. **VitaTable *(Subsidiária Vegetal da W&P)*:** Responsável pela pesquisa oficial/controlada da bactéria em **vegetais**. Conseguiram estabilizar a bactéria em plantas com grande potencial nutritivo — porém os arquivos secretos da ONG revelarão **efeitos colaterais perturbadores nas crianças** que consomem esses alimentos (gancho sombrio para continuação, mostrando que até a "parte legal" da W&P esconde algo sinistro).
3. **Aurelia Services *(Subsidiária de Serviços & Catering da W&P)*:** Mantenedora direta da ONG *Children First*. O líder ambicioso da **Aurelia** ordenou **testes clandestinos proibidos em carnes (proteína animal)** visando tomar o topo da W&P e o controle do monopólio global.
4. **ONG *Children First* *(Fachada Humanitária)*:** Famosa por acolher órfãos e desassistidos, oferecendo moradia, estudo e carreira (muitas crianças crescem e se tornam funcionários e até executivos da ONG e da *Aurelia*). Na realidade, serve de fachada de relações públicas e campo de testes silenciosos da W&P.

### 2.2 Os 4 Estágios Evolutivos da Bactéria
A bactéria comestível criada pela W&P reproduz-se sob demanda controlada em **vegetais**, mas sofre **crescimento hipertrófico descontrolado em carnes (proteína animal)**, gerando deformações grotescas:

| Estágio | Nome da Cepa | Divisão Responsável | Papel na História & Gameplay |
| :--- | :--- | :--- | :--- |
| **1** | **`Eden-9`** | **W&P (Matriz)** | Primeira bactéria comestível descoberta; instável fora de laboratório. |
| **2** | **`Ceres`** | **VitaTable (Vegetais)** | Estabilizada em vegetais. Servida às crianças da *Children First*. Causa **efeitos colaterais sutis e secretos** nas crianças (gancho para continuação). |
| **3** | **`Ambrosia`** | **Aurelia (Carnes — Proibido)** | Adaptação clandestina para proteína animal; gera hipertrofia muscular e deformações agressivas. |
| **4** | **`Manna`** | **Cepa Final (Ápice)** | Mutação final que vazou no baile de gala. Seu ápice evolutivo é a **Entidade Celestial Alada com Olhos Dourados** (possível Chefe Final — a ironia sombria do "pão dos céus"). |

### 2.3 O Incidente do Baile de Gala & A Origem do Cinto na Claraboia
* **O Vazamento:** Funcionários da **Aurelia** contaminaram-se nos testes clandestinos com carnes e o incidente foi acobertado. Eles foram escalados para trabalhar no serviço de catering do baile de celebração da *Children First*, contaminando os pratos de carne servidos aos convidados, executivos e imprensa.
* **Por que Elisabeth e os demais sobreviventes escaparam:** Por razões médicas, dietéticas ou pessoais (restrição alimentar, dieta vegetariana, jejum ou atraso), **Elisabeth Shelley** (e os demais sobreviventes: *Agatha, Felix, Lucia, Emilly*) **não ingeriram os pratos contaminados** na festa.
* **A Queda pela Claraboia (Introdução do Cinto):** Um funcionário da *Aurelia* — já contaminado, mas que sabia dos crimes e tentava denunciar a empresa durante o baile — usava um **cinto tático experimental com dispositivo criogênico/termogênico** para conter a própria infecção. Ele foi emboscado no terraço por um **Deformado em estágio avançado** (o *Mutante Alfa*) e **despencou pela claraboia estilhaçada sobre o palco do Salão de Gala** (explicando diretamente a iluminação dramática da claraboia no cenário da Cora).
* **A Herança:** Na queda, o cinto desprendeu-se do corpo. Elisabeth viu a arma e munição presas nele, recolheu para sobreviver e logo descobre o **Dispositivo Crio-Termogênico** integrado ao cinto.

---

## 3. Sistema de Combate 3.0 (Ação Tática PE2 + Equipamentos PE1 + DNA Bio Crisis)

Desenhado para diferenciar **Bio Crisis** de clones de ATB puro (como *Parasite Mutant*) e dos controles tanque datados de 1999:

1. **Combate Tático em Tempo Real (Direção PE2 Modernizada):**
   * **Inimigos 100% visíveis** nos cenários pintados (zero encontros aleatórios) + *Lockdown* em salas de emboscada/chefe.
   * **Disparo direto em Tempo Real** (botão `ATIRAR` / `Espaço` / clique ou toque no inimigo) com **Mira *Lock-On*** (`Tab` troca alvo) e **Anel de Foco Crítico** (fecha mais rápido ao firmar postura e com a Proficiência Invisível; dourado >= 85% = alta chance de crítico).
   * **Física PE2:** 5 faixas de atenuação por distância + **Queima-Roupa (`<= 68px`, +25% dano e empurrão)** + **Ataque pelas Costas (`+35%` dano e *Stagger*)** + **Vulnerabilidade em *Shock/Stun* (`+25%` dano extra)**.
2. **Munições Especiais por Calibre (Estilo PE2):**
   * **9mm:** `9mm P.B.` (padrão), `9mm Hydra` (alto poder de parada / 82% *Stagger*), `9mm Spartan` (+36% dano, +25% crítico, perfura blindagem).
   * **12G (Shotguns):** `12G Buckshot` (leque de 5 balotes, knockdown a queima-roupa), `12G Firefly` (incendiária com *Burn* que **espalha fogo entre inimigos próximos**), `12G R.Slug` (balote único de longo alcance com +48% dano e *Stagger/Knockdown* garantido).
   * **5.56mm (Rifles):** `5.56mm NATO` (precisão) e `5.56mm Tungsten AP` (+35% dano, **atravessa inimigos em linha** e destrói partes de chefes).
3. **Armas Híbridas — *Tune* (PE1) + 1 Slot Físico de Acessório (PE2):**
   * **Tune (PE1):** Transfere stats (`+ATK`, `+RNG`, `+CAP`) e *Perks* usando **`Tool`** (consome doadora) ou **`SuperTool`** (preserva a doadora).
   * **1 Slot Físico de Acessório Acoplado (Fogo Secundário — Botão `SLOT (F)`):**
     * **Lanterna Estroboscópica (`FLASH`):** cega e atordoa em cone frontal por `2,4s` sem gastar bala.
     * **Baioneta / Coronhada M9 (`BAIONETA`):** golpe físico com empurrão e *Stagger* contra inimigos colados.
     * **Mira Laser (`LASER`):** acelera o Foco Crítico em +45% e trava **100% de Crítico** no próximo tiro.
     * **Taser Sub-Cano (`TASER`):** descarga elétrica (consome Bateria) que paralisa e dispara **Choque Térmico (+50%)**.
     * **Carregador Rápido (`FAST-MAG`):** reduz tempo de recarga em 25% e permite recarga instantânea de emergência.
4. **Recarga em Tempo Real sob Pressão (Estilo PE2):**
   * Recarregar leva `~1,18s–1,65s` em tempo real (encurtando com a proficiência invisível) com barra visível acima da Elisabeth.
   * **Regra crítica:** Se Elisabeth sofrer um golpe durante a recarga, **a recarga é cancelada imediatamente**.
5. **Evolução Direta de Equipamentos e Armaduras (Estilo PE1):**
   * Sem cinto restritivo de inventário. **Armas e Armaduras** evoluem diretamente via **Bancada `BP`** (`+ATK`, `+RNG`, `+Pente`, `+DEF`, `+Dissipação Térmica`, `+HP`, `+Capacidade de Bateria`, `+Potência do Pulso Criogênico`) e **Armor/Weapon Tune** (`Tools` / `SuperTools`), concedendo stats e *perks* passivos (`Auto-Medkit`, imunidades, etc.).

---

## 4. Diferencial de Sobrevivência: Contaminação Bacteriana, Vegetais & Termodinâmica

Em vez de "ervas/poções mágicas que curam tudo", o **Bio Crisis** separa **Trauma Físico (`HP`)** de **Contaminação Bacteriana (`MANNA 0%–100%`)**:

```mermaid
flowchart LR
    HIT["Golpe de Deformado"] --> HP["Trauma Físico (-HP)<br>Tratado com Medkit"]
    HIT --> INF["Inoculação Bacteriana (+MANNA %)<br>Multiplica em Tempo Real!"]
    INF --> VEG["Extrato Vegetal VitaTable<br>Desacelera multiplicação (-65% por 90s)"]
    INF --> CRYO["Pulso Criogênico do Cinto (Uso Interno)<br>Congela multiplicação (45s) + Reduz carga<br>Consome Bateria + Gera Calor (HEAT)"]
    INF --> PURGE["Estação de Descontaminação (Safe Room)<br>Usa 1 Cartucho de Purga -> Zera para 0%!"]
    CRYO -. "Mesmo Dispositivo / Mesma Bateria!" .-> SHOCK["Pulso Criogênico (Uso Ofensivo)<br>Resfria Deformado -> SHOCK + Slow<br>Abre Combo Choque Térmico (+50%)"]
```

1. **Contaminação Progressiva (`MANNA 0%–100%`):**
   * Sempre que um Deformado fere Elisabeth, inocula a bactéria. Como o corpo humano é proteína animal, a carga sobe continuamente em tempo real:
     * `1%–39%`: Febre / proliferação inicial (alerta no HUD).
     * `40%–69%`: Estresse orgânico (Foco Crítico fecha mais devagar e recarga fica ligeiramente mais tensa).
     * `70%–99%`: Crise hipertrofiada (lentidão física e drenagem gradual de HP até estabilizar).
     * `100%`: Colapso / Deformação irreversível (*Game Over*).
2. **Extratos Vegetais *VitaTable* (Desaceleradores):**
   * Compostos vegetais baseados na pesquisa da *VitaTable*. Como a bactéria é estável em tecido vegetal, o extrato atua como tampão biológico: **reduz em 65% a velocidade de avanço da contaminação por 90s** e alivia levemente o trauma físico.
3. **Pulso Criogênico de Duplo Uso + Termodinâmica (`HEAT` / `OVERHEAT`):**
   * A bactéria prolifera com calor metabólico. O dispositivo do cinto **reduz bruscamente a temperatura do alvo** — e, pela termodinâmica, o dissipador do cinto esquenta (`+HEAT`). Atingir `100%` de calor causa **Superaquecimento (`OVERHEAT 6s`)**, travando os protótipos até resfriar.
   * **Uso Interno (Auto-Contenção na Elisabeth):** Congela a multiplicação por `45s` e reduz parte da carga bacteriana (escala com o nível do Pulso evoluído via `BP`).
   * **Uso Ofensivo (No Deformado):** Aplica **Shock Criogênico** + lentidão (`Slow`) e prepara o combo de **Choque Térmico (`+50%` dano com Pulso PEM ou Taser)**.
   * **Dilema estratégico central:** A mesma bateria e margem de calor servem para **conter sua própria infecção** ou **paralisar inimigos**!
4. **Safe Rooms (Save Grátis + Cartuchos de Purga):**
   * **Salvar o jogo é 100% GRÁTIS** no terminal de segurança.
   * **Cartuchos de Purga Celular** funcionam como as *Ink Ribbons* de *Resident Evil*, mas voltados para a **Estação de Descontaminação** da Safe Room: gastar 1 cartucho **mata 100% a contaminação (`MANNA → 0%`)** e limpa todos os status.

---

## 5. Ecologia de Inimigos & Os 5 Biomas de Ameaça

* **Regra de Inimigos:** Nem todo Deformado lança projétil! Cada arquétipo tem papel tático distinto:
  * **Executiva Deformada (Padrão do Salão de Gala):** Sem projétil — possui **Faro de Recarga (*Reload Punish*)**: acelera `+35%` quando Elisabeth inicia a recarga em tempo real, forçando o uso da **Lanterna Flash (`F`)**, **Baioneta** ou **Pulso Criogênico**.
  * **Projétil Contaminante:** Reservado a especialistas (*Garçom/Chef Espástico*, *Casulo Esporulador*, *Chefes*).

| Bioma / Setor | Origem na Lore | Inimigos Nativos & Mecânicas |
| :--- | :--- | :--- |
| **1. Salão de Gala & Cozinha da *Aurelia*** | Onde o banquete contaminado foi servido. | **Executiva Deformada** (*Faro de Recarga*), **Garçom Espástico** (*Spitter raro*), **Chefe: Mutante Alfa** (o deformado do terraço que derrubou o denunciante pela claraboia). |
| **2. Frigorífico & Câmaras Frias da *Aurelia*** | Onde ocorriam os testes proibidos com carnes (*Ambrosia*). | **Açougueiro/Carregador Hipertrofiado** (*Guarda Frontal* — exige flanquear pelas costas ou munição perfurante), **Carcaça Adaptada ao Frio** (*resistente ao Pulso Criogênico — exige `12G Firefly`*). |
| **3. Ala Médica & Orfanato *Children First*** | Fachada humanitária e clínica secreta (*Cepa Ceres* nas crianças). | **Segurança Mutado** (*Investida Lunge*), **Cão de Patrulha** (*Fotofóbico — para na Lanterna Flash*), registros secretos das crianças. |
| **4. Estufa Hidropônica da *VitaTable*** | Pesquisa vegetal invadida pela *Ambrosia*. | **Hospedeiro Simbiótico** (*Regeneração celular — só Fogo/Ácido trava*), **Casulo Esporulador** (*nuvem contaminante — exige `M4A1 5.56mm AP`*). Rico em Vegetais desaceleradores. |
| **5. Câmara de Cultura Mãe (W&P / Cobertura)** | Coração da Cepa **Manna**. | Combinações dos biomas anteriores + **Possível Chefe Final: Entidade Celestial Alada com Olhos Dourados** (*Partes destrutíveis: Olhos das Asas, Tentáculos, Núcleo Torácico*). |

---

## 6. Guia de Linguagem Comum para a Equipe

* **Para Cora (Arte & Cenários):**
  * **Visual de Elisabeth:** mulher comum, sem auras mágicas; equipamentos são sempre físicos (cinto tático metálico/industrial da *Aurelia/Children First*, lanterna acoplada na arma, frascos de extrato vegetal *VitaTable*, cartuchos de purga cilíndricos).
  * **Cenários:** seguir a cadeia corporativa (**W&P / Aurelia / VitaTable / Children First**) — contrastando luxo corporativo/filantrópico com frigoríficos, estufas e clínicas clandestinas.
  * **Chefes:** *Mutante Alfa* (estágio avançado do terraço) e *Entidade Celestial Alada* (`docs/concepts/chefe_final_entidade_alada.png`, ápice da Cepa *Manna*).
* **Para Tifa (Auditoria & Specs):**
  * Toda nomenclatura de `Parasite Energy / PE / Bio-Ressonância` deve ser substituída nos documentos e specs por **Bateria (`BAT`)**, **Calor (`HEAT / OVERHEAT`)**, **Pulso Criogênico**, **Choque Térmico**, **Carga Bacteriana (`MANNA %`)**, **Extrato Vegetal *VitaTable*** e **Cartucho de Purga**.
* **Para Jill (Implementação Godot 4.3):**
  * Manter GDScript estritamente tipado, validar sempre em Godot 4.3 headless antes de subir para `main`, e manter o Save v2 retrocompatível com todos os novos campos de Combate 3.0 e Sobrevivência Bacteriana.
