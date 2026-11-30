# Bio Crisis: Dark Metropolis — Documento Vivo de Game Design

Este documento registra as decisões autorais oficiais do **Bio Crisis**, consolidando sua identidade própria (descolada de *Parasite Eve*).

---

## 1. Identidade da Protagonista (Elisabeth Shelley)
* **Mulher comum do início ao fim**: Elisabeth é uma professora de inglês comum, **sem poderes sobrenaturais, mutações ou habilidades mitocondriais**.
* **Movimentação realista**:
  * **Andar (padrão)** em **8 direções** (cardinais + diagonais).
  * **Correr** segurando `Shift` (PC) ou empurrando o joystick virtual além de 75% (celular).
  * **Esquiva / Arranque (`Ctrl` / botão `DASH`)**: movimento puramente físico/humano, **sem rastros mágicos ou efeitos sobrenaturais** (usará animação dedicada de esquiva; provisoriamente usa frames acelerados de corrida).

---

## 2. Tecnologia Secreta da ONG *Children First* (Substituindo "Parasite Energy")
Em vez de poderes biológicos da protagonista, o sistema de habilidades táticas vem de **protótipos portáteis desenvolvidos secretamente pela ONG *Children First***, alimentados por uma **Bateria / Carga Tática** (recarregável em campo, com bônus ao limpar salas e recarga rápida em terminais/Safe Rooms).

### Termodinâmica da Bateria — Sobrecarga & Superaquecimento *(Original Bio Crisis)*
* Como são **protótipos experimentais de engenharia** (e não magia), acionar módulos gera **Calor (`HEAT`)** no cinto tático.
* O jogador pode usar um módulo com segurança e deixar o calor dissipar, **ou forçar módulos em sequência numa emergência**, correndo o risco de entrar em **Superaquecimento (*Overheat*)**, o que trava o uso dos módulos portáteis por alguns segundos até o resfriamento completo.
* **Interrupção em Tempo Real (estilo PE2)**: acionar um módulo exige uma breve animação em tempo real — se Elisabeth sofrer um golpe durante o acionamento, a ação é cancelada.

### Módulos Portáteis Planejados (Evolução do Sistema)
| Papel Tático | Módulo Tecnológico *Children First* | Função em Combate |
| :--- | :--- | :--- |
| **Cura** | **Injetor Nanomédico** | Aplicação rápida de nanossoro regenerativo para restaurar HP. |
| **Aceleração** | **Estimulante Adrenal** | Microdose controlada de adrenalina sintética que acelera movimento, giro de mira e velocidade de recarga. |
| **Ataque Perfurante** | **Pulso PEM / Taser de Alta Tensão** | Descarga eletromagnética direcional que atravessa inimigos em linha reta (combo de **Choque Térmico** com alvos criogenizados). |
| **Defesa** | **Escudo Balístico / Campo Defletor** | Emissor portátil que gera barreira de campo reduzindo o dano físico recebido e evitando empurrão. |
| **Análise** | **Drone / Scanner Biométrico** | Escaneia pontos fracos, HP exato, marca alvo para bônus de crítico e revela ameaças na sala. |
| **Desaceleração** | **Granada / Emissor Criogênico** | Reduz drasticamente a mobilidade dos inimigos na área e fragiliza carapaças. |
| **Purificação** | **Antídoto / Purificador Químico** | Neutraliza toxinas (`Poison`), cegueira (`Darkness`) e paralisia (`Stiff`). |
| **Sobrecarga** | **Descarga de Capacitância Total** | Libera toda a carga da bateria em um pulso eletromagnético de área com *Knockdown* em emergências (força resfriamento imediato). |

---

## 3. Sistema de Combate 3.0 (Direção Aprovada: Base PE2 + Tune/Equipamentos PE1 + DNA Bio Crisis)
Para diferenciar o **Bio Crisis** tanto dos clones de ATB puro (como *Parasite Mutant*) quanto dos controles tanque datados de 1999, o combate une a **ação tática em tempo real de PE2** com a **evolução profunda de equipamentos de PE1**:

* **1. Combate Tático em Tempo Real (Direção PE2 Modernizada)**:
  * **Sem encontros aleatórios**: inimigos visíveis no cenário pintado 2D + *Lockdown Tático* em salas de emboscada/chefe.
  * **Movimentação fluida 8 direções + Mira *Lock-On* em Tempo Real**: disparo direto respeitando a cadência física de cada arma, atenuação de dano por distância (5 faixas + bônus a **Queima-Roupa / Point-Blank** em shotguns), **bônus de ataque pelas costas**, **Stagger / Knockdown** (inimigos atordoados ou caídos recebem dano extra) e **Foco Crítico** ao estabilizar a postura antes do disparo.
  * **Battle Menu / Roda Tática Rápida**: pausa rápida apenas para trocar arma principal, alternar tipo de munição no pente, mirar parte específica de chefe (*Braços*, *Corpo*, *Núcleo*, *Asas*) ou usar suprimento.
* **2. Munições Especiais por Calibre (Estilo PE2)**:
  * **9mm (Pistolas / SMGs)**: `9mm P.B.` (padrão), `9mm Hydra` (alto poder de parada / *Stagger*), `9mm Spartan` (perfurante de alto dano).
  * **12G (Shotguns)**: `12G Buckshot` (leque amplo em grupo, derruba e impede poças tóxicas), `12G Firefly` (incendiária com *Burn* que se espalha entre inimigos próximos), `12G R.Slug` (balote único perfurante que cancela investidas pesadas).
  * **5.56mm (Rifles)**: `5.56mm NATO` (longo alcance e precisão), variante perfurante/alta velocidade.
* **3. Customização Híbrida de Armas — *Tune* (PE1) + 1 Slot Físico de Acessório (PE2)**:
  * **Tune (PE1)**: evolução e transferência de atributos (`+ATK`, `+RNG`, `+CAP`) e *Perks* entre equipamentos usando `Tools` / `SuperTools`.
  * **1 Slot Físico de Acessório Acoplado (Fogo Secundário estilo PE2)**: cada arma pode acoplar 1 acessório tático acionado pelo botão secundário — ex.: **Lanterna Estroboscópica** (cega/atordoa atacantes sem gastar bala), **Baioneta / Coronhada Tática** (afasta inimigo colado), **Mira Laser** (fecha o foco crítico mais rápido e reduz atenuação), **Pente Estendido** ou **Módulo Sub-Cano (Taser / Lança-Granadas)**.
* **4. Recarga em Tempo Real sob Pressão (Estilo PE2)**:
  * Recarregar o pente (`C` / botão `RELOAD` ou ao esvaziar) acontece **em tempo real** (~1,2s–1,8s dependendo da arma e da proficiência da Elisabeth).
  * **Interrupção por dano**: se Elisabeth sofrer um golpe durante a animação de recarga, **a recarga é cancelada**, exigindo posicionamento, esquiva ou atordoar o inimigo antes de recarregar.
* **5. Evolução de Armaduras e Equipamentos (Estilo PE1)**:
  * As armaduras/coletes seguem a filosofia de **PE1**: evolução direta das capacidades do equipamento (`+DEF`, `+DEF Tech`, `+HP`, `+Slots`, capacidade de carga) e transferência de *Perks* passivos (`Auto-Medkit`, imunidades a `Poison`/`Darkness`/`Stiff`, estabilização e recarga rápida) via `Tools` e `BP`.

---

## 4. Proficiência Invisível & Coice Realista
* **Sem barras nem números na UI**: Elisabeth começa inexperiente com armas pesadas (especialmente a **Shotgun M870**), sofrendo empurrão físico de coice para trás, breve pausa de recuperação de postura e cone mais aberto.
* **Evolução orgânica sentida na gameplay**: conforme ela usa cada classe de arma (`shotgun`, `rifle`, `smg`, `pistol`), um índice oculto (`weapon_familiarity`, persistido no Save) reduz gradualmente o coice, estabiliza a postura, fecha a dispersão, acelera o fechamento do **Foco Crítico** e encurta suavemente o tempo da **Recarga em Tempo Real**.
* **Pistolas cadenciadas**: tiros mais pausados (`Glock 19` e `M93R`) contrastando com a rajada rápida da `MP5A5` e o coice pesado da `M870`.

---

## 5. Registro de Inimigos & Chefes — Possível Chefe Final *(Nome a Definir)*
* **Arte conceitual salva em**: `docs/concepts/chefe_final_entidade_alada.png`
* **Papel previsto**: Possível **Último Chefe** de *Bio Crisis: Dark Metropolis* (ainda sem nome oficial).
* **Descrição visual**: Entidade colossal de estética biomecânica/serafínica sombria — corpo superior escuro com galhos/espinhos orgânicos, **núcleo dourado brilhante no peito**, **halo geométrico dourado com estrelas** atrás da cabeça, **grandes asas negras cravejadas de olhos dourados luminosos** e parte inferior dissolvida em **tentáculos sombrios com veios magenta, carmesim e dourado incandescente**.
* **Potencial de batalha (alinhado ao Sistema de Combate 2.0)**:
  * **Partes destrutíveis**: *Asas / Olhos Dourados* (disparos de feixes ou área), *Núcleo Torácico* (ponto crítico principal), *Tentáculos Inferiores* (ataques de varredura no chão).
  * **Contraste temático**: reforça o drama central do jogo — **Elisabeth Shelley**, uma mulher comum armada apenas com equipamentos humanos e protótipos portáteis da *Children First*, frente a uma aberração final de escala apocalíptica.

