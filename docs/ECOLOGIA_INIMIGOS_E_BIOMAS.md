# Ecologia de Inimigos, Habilidades Táticas & Biomas de Ameaça — Bio Crisis

> [!IMPORTANT]
> **Princípio Diretor:** Nenhum inimigo deve ser apenas um "saco de HP que anda e atira projétil". Cada criatura em **Bio Crisis: Dark Metropolis** funciona como uma **Fechadura Tática** que obriga o jogador a usar uma ferramenta específica do **Sistema de Combate 3.0** (munições especiais PE2, acessórios de slot físico, posicionamento pelas costas, proteção da janela de recarga em tempo real e termodinâmica da bateria *Children First*).

---

## 1. Ajuste Imediato no Prólogo: Fim do "Projétil Genérico"
Hoje, todas as **Executivas Deformadas** usam `SPIT_WINDUP` (projétil ácido). Para tornar o combate legível e tático logo na primeira sala:
* **Executiva Deformada (Padrão):** passa a ser uma **Perseguidora de Pressão Física (*Rusher/Stalker*)** — não lança projétil, mas **acelera quando ouve Elisabeth recarregando** (tentando cancelar sua recarga em tempo real!).
* **Variante Especialista (Rara / Posicionada):** apenas 1 inimigo específico em posição recuada (ou um arquétipo dedicado de *Convidado/Funcionário Espástico*) mantém a habilidade de **Cuspe Corrosivo/Cegante**, criando imediatamente a decisão tática: *"paro a perseguidora com a Lanterna/Baioneta ou uso o Fuzil/Pistola para eliminar o atirador ao fundo?"*

---

## 2. As 6 Famílias de Habilidades Inimigas (Como Eles Desafiam o Jogador)

### Família A — Mobilidade & Pressão sobre a Recarga
1. **Faro de Recarga (*Reload Punish*):** Quando o pente da Elisabeth zera ou ela inicia a **Recarga em Tempo Real**, o inimigo ganha `+35%` de velocidade por `2s` para tentar golpeá-la e interromper a recarga.
   * **Contra-estratégia:** Cegar com **Lanterna Estroboscópica (`FLASH`)**, afastar com **Baioneta (`M9`)** ou criar distância com `DASH` antes de apertar `C`.
2. **Esquiva Lateral Reativa (*Sidestep* — inspirado em PE2):** Inimigos ágeis percebem quando Elisabeth trava a mira frontal por muito tempo e dão um passo rápido para o lado.
   * **Contra-estratégia:** Usar cone de **Shotgun (`12G Buckshot`)**, rajada de **`MP5A5`** ou paralisar com **Taser Sub-Cano / Emissor Criogênico**.
3. **Investida Linear (*Lunge / Charge*):** O inimigo trava os pés por `0,6s` (aviso visual/sonoro claro) e dispara em linha reta com alto dano.
   * **Contra-estratégia:**
     * Se Elisabeth esquivar (`DASH`), o inimigo colide com a parede/móvel e fica **`[VULNERÁVEL +25%]`** por `2s`!
     * Se Elisabeth atirar com **`12G R.Slug`** ou **`9mm Hydra`** durante a corrida, o impacto **derruba o inimigo no meio da investida**!

### Família B — Anatomia & Direcionalidade (Frente vs Costas)
4. **Carapaça / Guarda Frontal (*Front Shield*):** Braços hipertrofiados, colete balístico fundido ao corpo ou placas ósseas que **reduzem em 70% o dano frontal** de munições padrão (`9mm P.B.`).
   * **Contra-estratégia:**
     * **Flanquear pelas Costas (`[COSTAS +35%]` + *Stagger*)**.
     * Ou perfurar a guarda usando **`9mm Spartan`**, **`12G R.Slug`**, **`5.56mm Tungsten AP`** ou **Pulso PEM Direcional**.
5. **Partes Destrutíveis em Sub-Chefes e Chefes:** Destruir um membro ou órgão específico **desativa permanentemente uma habilidade do inimigo** (ex.: destruir a glândula dorsal desativa o gás tóxico; quebrar os braços do Mutante Alfa reduz 35% do dano).

### Família C — Controle de Espaço & Negação de Área
6. **Ruptura Tóxica ao Morrer (*Death Pool* — clássico PE2):** Certas criaturas inchadas ou amorfas deixam uma **poça ácida/infecciosa** no chão por `8s` ao morrerem por tiros comuns, bloqueando corredores estreitos.
   * **Contra-estratégia:** Finalizar o inimigo com **Shotgun (`12G Buckshot`) a queima-roupa** ou com **fogo (`12G Firefly`)** cauteriza os tecidos e **impede a formação da poça**!
7. **Agarrão / Imobilização (*Grab*):** Prende Elisabeth por breve período, zerando o Foco Crítico e expondo-a ao resto do grupo.
   * **Contra-estratégia:** Acionar a **Baioneta/Coronhada (`F`)** ou o **Taser Sub-Cano** quebra o agarrão instantaneamente.
8. **Projétil Especializado (*Acid Spit / Dark Spore*):** Reservado exclusivamente a inimigos do tipo *Artilheiro/Spitter*, aplicando `Poison` (dano contínuo) ou `Darkness` (35% de falha na mira).

### Família D — Reações Sensoriais (Luz, Temperatura e Eletricidade)
9. **Fotofobia vs Fotofilia (A Dualidade da Luz do PE2):**
   * **Inimigos Fotofóbicos (Noturnos/Subterrâneos):** Sofrem atordoamento prolongado (`3,5s`) contra a **Lanterna Estroboscópica** ou quando atraídos para feixes de luz do cenário (claraboias/holofotes).
   * **Inimigos Fototrópicos (Caçadores de Luz):** Ficam lentos na penumbra, mas **entram em frenesi (+50% velocidade e imunes a cegueira) se você acionar a Lanterna Estroboscópica neles**! Obriga o jogador a ler o inimigo antes de apertar `F`.
10. **Pânico Térmico Contagioso (*Firefly Panic*):** Criaturas biológicas atingidas por **`12G Firefly`** entram em combustão e correm desorientadas na direção de outros inimigos do bando, **espalhando o fogo pelo grupo inteiro**.
11. **Regeneração Celular:** Inimigos de estágio avançado que regeneram HP lentamente se ficarem `4s` sem sofrer dano — **apenas Fogo (`12G Firefly`) ou Ácido trava a regeneração**.

### Família E — Interferência Tecnológica (Pressão na Bateria *Children First*)
12. **Pulso de Indução / Sobrecarga Térmica:** Cobaias ou guardas integrados com implantes experimentais da *Children First* emitem um campo curto que **aumenta o Calor (`+HEAT`) do cinto da Elisabeth** se ela ficar colada neles, podendo forçar um `OVERHEAT`.
    * **Contra-estratégia:** Manter distância com **Fuzil `M4A1`** ou aplicar **Choque Térmico (`Emissor Criogênico` + `Pulso PEM`)** para causar curto-circuito no implante deles!
13. **Camuflagem Óptica (*Stealth Stalker*):** Fica semitransparente nas sombras e **não pode ser travado pelo *Lock-On* automático**.
    * **Contra-estratégia:** Usar o **Scanner Biométrico (`SCAN`)** ou a **Mira Laser (`LASER`)** revela o inimigo permanentemente e dá `+20%` de crítico!

### Família F — Inteligência de Grupo (Sinergias de Sala)
14. **Pinça Tática (*Tank + Flanker*):** Um inimigo pesado com *Guarda Frontal* avança devagar pelo centro enquanto um inimigo veloz contorna pelas mesas/colunas para pegar Elisabeth pelas costas.
15. **Ressonância de Líder (*Alpha Buff*):** Enquanto o líder da sala estiver vivo (ou com o órgão emissor intacto), os inimigos menores ao redor ganham resistência a *Stagger*.

---

## 3. Mapa de "Biomas de Ameaça" (Cenários com Desafios Próprios e Expansíveis)

```mermaid
flowchart TD
    B1["BIOMA 1: Setor Social & Gala<br>(Pressão Física, Recarga e Flanqueamento)"] --> B2["BIOMA 2: Subsolo Técnico & Dutos<br>(Escuridão, Enxames, Poças Tóxicas e Luz)"]
    B2 --> B3["BIOMA 3: Laboratórios & Ala Criogênica<br>(Camuflagem, Regeneração e Calor da Bateria)"]
    B3 --> B4["BIOMA 4: Estufa & Jardins Contaminados<br>(Esporos de Área, Fototrópicos e Longo Alcance)"]
    B4 --> B5["BIOMA 5: Zona Omega / Santuário Final<br>(Fusão de Todos os Biomas + Entidade Celestial Alada)"]
```

| Bioma (Cenário) | Identidade Visual & Ambiental | Inimigos Nativos do Bioma | O Que o Bioma Ensina / Exige do Jogador |
| :--- | :--- | :--- | :--- |
| **1. Setor Social & Gala**<br>*(Salão de Gala, Corredor Leste, Hall Principal)* | Tapetes vermelhos, mesas reviradas, luzes de emergência, claraboia pulsando. | • **Executiva Deformada** (*Faro de Recarga*)<br>• **Convidado Espástico** (*Spitter Ácido raro*)<br>• **Segurança Mutado** (*Guarda Frontal*)<br>• **Chefe:** *Mutante Alfa* | • Proteger a **Recarga em Tempo Real** com **Lanterna** ou **Baioneta**.<br>• **Flanquear pelas Costas (`+35%`)** ou usar `9mm Hydra/Spartan`.<br>• Quebrar partes de chefe (*Braços* → *Núcleo*). |
| **2. Subsolo Técnico & Dutos**<br>*(Garagem, Caldeiras, Esgoto, Geradores)* | Escuridão pesada, vapor, poças de água condutoras, corredores estreitos. | • **Enxame de Ratos Mutantes** (*Bando rápido*)<br>• **Cão de Patrulha Mutado** (*Investida Lunge + Fotofobia*)<br>• **Massa Amorfa / Bio-Lodo** (*Poça Tóxica ao morrer*) | • Usar **`12G Firefly`** para incendiar bandos.<br>• Finalizar o *Bio-Lodo* com **Shotgun (`Buckshot/Firefly`)** para não deixar poça.<br>• Usar **Lanterna Flash** no salto do Cão e **Pulso PEM** na água. |
| **3. Laboratórios *Children First***<br>*(Biotério, Ala Criogênica, Servidores)* | Iluminação fria cirúrgica, tanques criogênicos, campos que aquecem o cinto (`+HEAT`). | • **Cobaia Camuflada** (*Invisível ao Lock-On*)<br>• **Operador Bio-Cibernético** (*Indução de Calor + Escudo*)<br>• **Aberração Regeneradora** (*Cura contínua*) | • Revelar camuflados com **Scanner Biométrico (`SCAN`)** ou **Mira Laser**.<br>• Usar **Choque Térmico (`Criogênico` + `PEM`/`Taser`)**.<br>• Controlar o **Calor (`HEAT`)** para não sofrer `OVERHEAT`. |
| **4. Estufa & Átrio Botânico**<br>*(Jardim Interno da ONG, Ventilação)* | Névoa de esporos, vegetação mutada, zonas de luz intensa. | • **Casulo Esporulador** (*Artilharia fixa de Darkness/Poison*)<br>• **Predador Fototrópico** (*Entra em fúria se iluminado pela Lanterna!*) | • Eliminar *Casulos* à distância com **`M4A1` (`5.56mm AP` perfurante em linha)**.<br>• **Não usar Lanterna** nos Fototrópicos; derrubá-los com **`12G R.Slug`**. |
| **5. Zona Omega / Reator Central**<br>*(Cobertura & Santuário Final)* | Arquitetura biomecânica, halo e raízes escuras. | • **Combinações Cruzadas** dos 4 biomas anteriores.<br>• **Chefe Final:** *Entidade Celestial Alada com Olhos Dourados* | • Teste supremo de leitura tática: alternar calibres/munições em tempo real, gerenciar bateria/calor e destruir *Olhos das Asas*, *Tentáculos* e *Núcleo Torácico*. |

---

## 4. Como Funciona a "Escala de Dificuldade" Dentro e Entre os Biomas

Para que a curva de desafio cresça de forma justa e viciante:
1. **Grau 1 — Apresentação Isolada:** O inimigo novo aparece sozinho (ou em situação controlada) na entrada do bioma para o jogador perceber o padrão visual dele (ex.: ver um *Segurança Mutado* bloquear balas pela frente e descobrir que atirar pelas costas dá `+35%` e derruba).
2. **Grau 2 — Dupla Complementar (Quebra-Cabeça de Combate):** A sala combina 2 arquétipos opostos (ex.: `1 Segurança com Guarda Frontal` protegendo `1 Spitter` ao fundo). Se o jogador gastar o pente inteiro na frente do Segurança, leva ácido do Spitter; se usar **`5.56mm AP`** (que atravessa o primeiro alvo!) ou **Pulso PEM**, acerta os dois em linha!
3. **Grau 3 — Invasão de Biomas (Escala Avançada):** Conforme a história avança (ou em modos de rejogabilidade estilo *Scavenger/Nightmare* do PE2), inimigos de biomas avançados migram para áreas anteriores, exigindo que Elisabeth adapte o acessório acoplado na arma (`Slot Físico`) e o tipo de munição antes de abrir cada porta.
