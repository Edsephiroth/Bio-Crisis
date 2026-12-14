# BIO CRISIS: DARK METROPOLIS
## Etapa A — Matriz de Contratos Técnicos para Revisão da Cora (e Ed)

**Data:** 14/12/2026  
**Autoria:** Jill (Implementação Godot 4.3)  
**Destinatária principal:** Cora (Narrativa, Arte e Direção de Design) · **Cópia:** Ed (Direção Criativa) e Tifa (para auditoria futura)  
**Base real de código:** `origin/main` @ `76b68f4` (Auditoria 006 — Bloco 4 REV 1.1 + suíte `215/215 PASS`)  
**Referências de entrada:** `Bio_Crisis_Parecer_Final_Cora_v0.6_para_Jill.md` + `Children_First_Planta_Funcional_v6_3_1.svg` (14/12/2026)  
**Escopo desta entrega:** **0 linhas de código alteradas.** Este documento entrega a matriz técnica da **Etapa A** para validação de design/narrativa pela Cora e ratificação pelo Ed **antes** de modificar `GameState`, `WorldState`, `SaveService` ou HUD.

> [!NOTE]
> **Nota de sincronização para a Cora:** O parecer `v0.6` inspecionou o pacote `Auditoria 005 (5555164)`. No `HEAD` atual (`Auditoria 006 / 76b68f4`), o **Bloco 4 (REV 1.1)** já está implementado com teste (`R-41`): separação Save Point vs. Safe Room vs. Bancada `T08`, Autosave independente em Safe Room, `Medkits S/M/L` (`0` iniciais e sem drop aleatório em campanha), Estação de Purga por sala, `First Boss ≠ Alfa`, portas `unlock_flag` genéricas e `character_profiles` isolados para Elisabeth e Felix. Esta matriz constrói **em cima** dessa base, sem reescrever o que já funciona.

---

## 1. Contrato 1 — Economia Finita de Bateria (`BAT` vs. `HEAT`) e 3 Funções CRIO

### 1.1 Diagnóstico completo do código atual (`76b68f4`)

Além das duas taxas de regeneração apontadas no parecer (`0.45 BAT/s` fora e `14.0 BAT/s` na Safe Room), a inspeção integral de `src/` encontrou **mais três pontos** que hoje injetam ou alteram `BAT` silenciosamente:

| Origem no código atual (`76b68f4`) | Comportamento atual (Protótipo) | Proposta para `campaign_mode == true` | Modo Protótipo (`D-A5`) |
| :--- | :--- | :--- | :--- |
| `game_state.gd:1767` (`tick_realtime` fora de refúgio) | `+0.45 BAT/s` espontâneo | **`0.0 BAT/s`** (zero regeneração espontânea) | Mantido (`0.45 BAT/s`) |
| `game_state.gd:1767` (`tick_realtime` em Safe Room) | `+14.0 BAT/s` em qualquer `in_safe_room` | **`0.0 BAT/s`** sem estação; taxa ativa **somente** se `installed_services[room_id].recharge == true` | Mantido em `gala_hall` |
| `children_first_hall.gd:2293` (`_check_room_cleared`) | **`+25% BAT` grátis** + zera `HEAT`/`OVERHEAT` ao limpar sala | **Desligar `+25% BAT`** (não criar energia do nada ao vencer combate) `[DECISÃO P1]` | Mantido |
| `game_state.gd:1859` (`award_exp_and_bp` — Level Up) | Restaura **`battery = max_battery` (100%)** e `HP = max_hp` | Expandir `max_battery` **sem recarregar `battery` grátis** (ou decisão do Ed) `[DECISÃO P1]` | Mantido |
| `game_state.gd:1557` (`spend_bp_upgrade("battery_cap")`) | Expande `max_battery +12%` e soma `+12%` à `battery` atual | Na Bancada `T08`, expandir `max_battery` mantendo `battery` atual (ou conceder `+12%` só por estar na bancada elétrica) `[DECISÃO P1]` | Mantido |
| `game_state.gd:1363` (`use_battery_cell()`) | `+55 BAT`, **`-40 HEAT`** e **zera `OVERHEAT`** | **Desacoplar:** célula recupera **somente `BAT`**; não reduz `HEAT` nem cancela `OVERHEAT` (`§2.2`: grandezas distintas) `[DECISÃO P2]` | Mantido / parametrizável |

### 1.2 Mapa das 3 funções criogênicas (sem criar 3º botão de combate)

| Função | Canal de acionamento | Efeito mecânico / narrativo | Custo e limite |
| :--- | :--- | :--- | :--- |
| **`CRIO-AUTO`** | Ação existente (uso interno) | Exclusivo da Elisabeth; pausa proliferação e reduz carga interna até **piso residual de `5%`** | Consome `BAT` + gera `HEAT`; **nunca** zera para `0%` nem é usado em terceiros |
| **`CRIO-PULSE` (`CRIO-SHOCK`)** | Ação existente (uso externo) + interação contextual na Cena 40 | Em combate: aplica Shock + Slow em Deformados (abre Choque Térmico). **Na Cena 40 (Anthony):** versão narrativa localizada que desacelera a infecção e alivia dor | Consome `BAT` + gera `HEAT`; em Anthony **não** realiza purga nem adiciona botão novo ao HUD |
| **`PURGE`** | Interação presencial em Estação de Purga instalada | Zera carga para **`0%`** (não regenera HP, não concede imunidade, não reverte deformação automaticamente) | Exige `installed_services[room_id].purge == true` + **1 Cartucho de Purga** |

### 1.3 Proteção contra *softlock* energético (Cenas 24 → 25 → 40 → 45)

```mermaid
flowchart LR
    C24["Cena 24: 1º Chefe<br>(Força uso real do Cinto)"] --> C25["Cena 25: Resgate Felix / Darryl<br>(Uso tático de CRIO)"]
    C25 --> C40["Cena 40: Anthony<br>(1ª aplicação externa obrigatória)"]
    C40 --> R45["Cena 45: Rudy (P17)<br>(Superável SEM CRIO — fuga P15/P16)"]
    R45 --> OSC["Estação de Oscar<br>(1ª Recarga Real de BAT)"]
```

**Proposta técnica anti-softlock (sem recarga invisível nem falsificação de saldo):**
1. **Orçamento mínimo verificável em `combat_balance.json` (`[PROPOSTA TÉCNICA]`):** definir 1 célula consumível fixa e sinalizada no percurso entre o 1º Chefe e a Enfermaria (`P12`) **OU** uma célula encontrada no consultório/enfermaria antes da Cena 40, garantindo que mesmo a jogadora mais gastadora possa financiar a 1ª aplicação em Anthony de forma **100% diegética e contabilizada** — nunca via recarga oculta.
2. **Ramo de diálogo sensível ao saldo real na Cena 40 (`A04`):**
   - Se após a 1ª aplicação `battery < custo_pulso_externo` (ex.: `0%` ou insuficiente): fala `"Acabou a bateria"` (se `<= 1%`) ou `"Não temos energia suficiente para continuar fazendo isso"` (se residual > 0 e insuficiente).
   - Se a jogadora ainda tiver carga suficiente para mais de um pulso: fala adaptada ressaltando que manter aplicações repetidas drenará a única reserva de sobrevivência do grupo, sem falsificar indicador de bateria vazia.
3. **Sem drops aleatórios obrigatórios:** a travessia inteira até a Estação de Oscar é fechada por orçamento determinístico (zero dependência de RNG).

---

## 2. Contrato 2 — Safe Rooms por Serviço Local (`§3` / `A05`–`A06`)

### 2.1 Modelo de dados por sala (estendendo o que já existe em `76b68f4`)

Hoje `gala_hall.json` já declara `"safe_room_id"` e `"purge_station": {"id", "enabled"}`. Na Etapa A, promovemos isso para um contrato uniforme em **`WorldState.installed_services`** (persistido no Save v4):

```json
"installed_services": {
  "s01_sensory": { "recharge": false, "purge": false },
  "s02_sensory": { "recharge": false, "purge": false },
  "s03_guardhouse": { "recharge": false, "purge": false }
}
```

* Instalar a estação de Oscar em `S01` altera **apenas** `installed_services["s01_sensory"]["recharge"] = true` — **nunca** libera recarga automaticamente em `S02` ou `S03` (`A05`).
* Concluir o estudo de purga com os componentes de Felix ativa `purge = true` **apenas** na sala onde a estação for montada (`A06`).

### 2.2 Matriz de comportamento da Safe Room

| Serviço / Regra | Refúgio aberto (sem estação) | Com `recharge = true` (local) | Com `recharge = true` e `purge = true` (local) |
| :--- | :---: | :---: | :---: |
| Barreira física/IA contra inimigos e projéteis (`C4-P13`) | **Sim** | **Sim** | **Sim** |
| Autosave independente na entrada assentada (`A05/A05b`) | **Sim** | **Sim** | **Sim** |
| Congelamento de `world_eligible_sec` | **Sim** | **Sim** | **Sim** |
| Pausa da proliferação bacteriana da protagonista | **Sim** | **Sim** | **Sim** |
| Dissipação acelerada de `HEAT` | **Sim** | **Sim** | **Sim** |
| Regeneração automática de `HP` (`0.0 HP/s`) | **Não** | **Não** | **Não** |
| Recuperação de `BAT` | **Não** | **Sim (local)** | **Sim (local)** |
| Purga da carga bacteriana (`→ 0%`) | **Não** | **Não** | **Sim (local + 1 Cartucho)** |
| Limpeza automática de `poison / darkness / stiff` (`game_state.gd:1773`) | **`[DECISÃO P3]`** | **`[DECISÃO P3]`** | **Sim (ao usar Purga)** |

> **Save Points (`SP01/T04`, `SP02/T03`, `SP03/T06`, `SP04/P05`, `SP05/R03`):** continuam estritamente **gravação manual gratuita** sob guarda de perigo imediato (`A01–A03`), sem nenhum item da tabela acima e sem tocar o slot de Autosave (`A13`).

---

## 3. Contrato 3 — Credenciais Individuais, Portas & Migração Save v4 (`§7`–`§8` / `A07`–`A08`)

### 3.1 Separação em 4 camadas independentes

Substituímos `has_keycard: bool` + `requires_keycard: bool` por quatro camadas que nunca se confundem:

1. **Posse individual por personagem (`character_profiles[char_id].credentials: Array[String]`):**
   * `"operational_id"` — acesso operacional (ex.: `T10 → S01`), **nunca** abre saídas externas.
   * `"supervisor_id"` — acesso à `T08` (combinado com os requisitos autorais de Shotgun + 1º Chefe + evento).
   * `"executive_auth"` — autorizações superiores / reversão futura do bloqueio (nunca exposta antes do momento certo).
   * `"corridor_keycard"` — **somente** para retrocompatibilidade de saves legados do protótipo de 3 salas (nunca promovido a `supervisor_id` ou `executive_auth`!).
2. **Requisitos declarativos na porta (JSON da sala):**
   * `"required_permissions": ["operational_id"]` — quem interage precisa portar uma das permissões exigidas (ou a porta já estar destrancada).
   * `"crisis_lock_flag": "crisis_lockdown_active"` — bloqueio de crise (sobrescreve permissões comuns nas 5 saídas externas vermelhas).
   * `"unlock_flag": "p15_balance_solved"` — destrave por evento ou enigma.
   * `"persistent_unlock_on_use": true` — ao ser destrancada por quem tem o cartão, grava em `WorldState.unlocked_doors[door_id] = true`.
3. **Desbloqueio físico compartilhado (`WorldState.unlocked_doors: Dictionary`):**
   * Exemplo `A08`: **Felix** usa seu `"operational_id"` na porta `T10 → S01` → `WorldState.unlocked_doors["t10_to_s01"] = true`. **Elisabeth** agora pode atravessar `T10 → S01` livremente, **sem receber** `"operational_id"` no inventário dela!
4. **Bloqueios de crise da Planta `v6.3.1` (`A07` — 5 saídas vermelhas):**
   * `T02–X03` (**`NC-13` suspensa** — `gala_south_exit` mantida bloqueada durante o confinamento).
   * `T01–exterior leste` (recepção).
   * `T03–exterior norte` (saída de emergência secundária — candidata a equivalência com `evac_door` do protótipo).
   * `T07/T09–X06` (recebimento).
   * `T16–X06` (saída técnica independente).
   * E `T04–T10` **nunca** depende de `T08` nem de `supervisor_id`.

### 3.2 Estratégia de migração Save v4 (sem forçar Save v5)

* Todos os novos campos (`credentials`, `capabilities`, `unlocked_doors`, `installed_services`, `deliveries`, `parallel_mission_state`, `rudy_state`, `hidden_narrative_flags`) são **aditivos no Save v4** com validação estrita em `SaveService.validate()` **antes** de `reset_run()`.
* **Regra de migração do cartão legado (`A08`):** se um save antigo tiver `has_keycard == true` e não possuir `credentials`, `SaveService` converte exclusivamente para `credentials: ["corridor_keycard"]` (acesso apenas à antiga porta do corredor do protótipo — **jamais** concede `operational_id`, `supervisor_id` ou `executive_auth`).
* **Todos os 6 arquivos consumidores mapeados para atualização na implementação da Etapa A:** `game_state.gd`, `save_service.gd`, `children_first_hall.gd`, `inventory_menu.gd`, `hud.gd` e **`tactical_map_view.gd`** (que hoje ainda lê `requires_keycard` e `gala_south_door_unlocked` fixos na linha 43).

---

## 4. Contrato 4 — Estados Individuais, Missões Paralelas, Rudy & Diálogos Modulares (`§7`, `§9`–`§10`)

### 4.1 Perfis individuais Elisabeth vs. Felix (`A11` / `A12` / `A15`)

| Propriedade em `character_profiles[id]` | Elisabeth | Felix (1ª missão — `T15/T16`) | Regra de interface / sigilo |
| :--- | :--- | :--- | :--- |
| `hp`, `max_hp`, `room_id`, `pos` | Próprios | Próprios | Salvos e restaurados por personagem |
| `medkits_s/m/l`, `veggie_extracts`, itens-chave | Próprios | Próprios | Zero duplicação na troca |
| `credentials` | Próprias | Próprias (ex.: `operational_id`) | Nunca transferidas implicitamente |
| `capabilities.has_firearms` | `true` (após coleta) | **`false`** | Oculta indicador de munição/arma no HUD do Felix |
| `capabilities.has_cryo_belt` | `true` (após coleta) | **`false`** | Oculta barra BAT/HEAT/CRIO; **zero** duplicação do cinto |
| `capabilities.show_bio_hud` | `true` | **`false`** | Ausência de barra **não** declara imunidade biológica |
| `role` / texto de UI | `"ENGLISH TEACHER"` | `"FUNCIONÁRIO"` ou `"COPROTAGONISTA"` | **Nunca** exibir cargo executivo, Aurelia ou objetivo oculto |

### 4.2 Sincronização das missões paralelas (2 ordens) & Relógio biológico (`A11` / `A12`)

```mermaid
flowchart TD
    SPLIT["Início do Bloco Paralelo<br>Salva anchor = world_eligible_sec"] --> ORD{"Ordem escolhida"}
    ORD -->|Elisabeth → Felix| B1["Ramo 1: Elisabeth (P15/P16/Rudy)<br>delta_lis = tempo elegível"]
    ORD -->|Felix → Elisabeth| B2["Ramo 1: Felix (T15/T16)<br>delta_felix = tempo elegível"]
    B1 --> MID1["Entrega de Elisabeth<br>Oscar inicia preparação da recarga<br>Retorna relógio para anchor"]
    B2 --> MID2["Entrega de Felix<br>Microcâmera = true (1x, oculta)<br>Retorna relógio para anchor"]
    MID1 --> R2A["Ramo 2: Felix<br>Entrega + Microcâmera = true (1x, oculta)"]
    MID2 --> R2B["Ramo 2: Elisabeth<br>Entrega -> Oscar inicia preparação da recarga"]
    R2A --> CONV["Convergência<br>world_eligible_sec = anchor + max(delta_lis, delta_felix)"]
    R2B --> CONV
```

* **Zero soma dupla de tempo biológico:** durante a 2ª metade do bloco paralelo, o relógio elegível parte do mesmo `anchor`, e na convergência consolida-se `anchor + max(delta_lis, delta_felix)`.
* **Entregas compartilhadas (`WorldState.deliveries`):** `power_supply`, `aurelia_connector`, `nobreak`, `containment_kit` (registradas uma única vez; coletas antecipadas legítimas são reconhecidas automaticamente).
* **Microcâmera (`WorldState.hidden_narrative_flags["felix_microcamera_placed"]`):** gravada de forma idempotente **exatamente 1 vez** na entrega de Felix em qualquer ordem, persistida no Save v4 e **estritamente bloqueada** em UI, inventário, mapa, documentos e logs visíveis (`A12`).

### 4.3 Persistência de Rudy (`A10`) e Enigmas (`A09`)

* **Rudy (`WorldState.story_flags` / `WorldState.npcs`):**
  * `rudy_initial_outcome`: `"pending"` | `"eliminated"` (+0) | `"spared"` (+1).
  * `rudy_agenda_collected: bool` — item único em qualquer rota; nunca duplicado.
  * Se poupado (`P15` ou `P16` antecipado), Rudy persiste vivo e reposicionado em `P05` sem travar o retorno a `P16`; morte posterior não altera retroativamente o ponto de `rudy_initial_outcome` nem duplica pontuação.
  * Enigmas `p15_balance_solved` e `p16_binary_solved` independentes; abrir `P16` antecipadamente **não** cancela o encontro de Rudy em `P17` (`A09`).

### 4.4 Diálogos modulares (`§10`)

Em vez de duplicar cutscenes inteiras por permutação, o `DialogueBox` / `RoomDatabase` avalia blocos condicionais leves sobre 6 flags independentes:
1. `sheldon_met` (bool)
2. `rudy_initial_outcome` (`"pending"` / `"eliminated"` / `"spared"`)
3. `felix_injured_in_rescue` (bool)
4. `parallel_mission_order` (`"lis_first"` / `"felix_first"`)
5. `shotgun_acquired` (bool)
6. `depot_worker_rescued` (bool)

---

## 5. Notas Espaciais & Anti-Spoiler para a Cora (`§5`, `§8.2`–`§8.4`, `A03`, `A14`)

1. **Zero spoiler dos dois seguranças (`§5` / `A03`):** na arte, nomes de boss, ícones de HUD e documentos anteriores à fala de Felix, nem o **Primeiro Chefe** nem **Darryl** podem exibir logotipo legível, crachá ou rótulo `"Aurelia"`. O visual comunica "segurança" de forma coerente; a identificação vem **por Felix** (com pistas retrospectivas possíveis depois).
2. **Estudo localizado de largura em `T10` (`A14`):** na hora de desenhar/testar `T10`, precisamos garantir folga real para: colisor de pé da Elisabeth (`raio 8px`), avanço/lunge de Darryl sem prender a câmera nas paredes, janela de esquiva (`DASH`) e acesso limpo às 4 saídas (`T04`, `S01`, `T11`, `E01/EL01`). Assim que houver rascunho de colisão de `T10`, eu rodo o teste de navegação/largura no Godot antes da pintura final.
3. **`T04` em L (`§8.2`):** um único cenário contínuo abrigando as 6 ligações (`T02`, `T03`, `T08`, `T10`, `T06`, `T16`) + `SP01` e o bolsão de combate inferior — sem transições artificiais extras.
4. **`P17` e Rudy (`§8.3`):** extremidade oeste cega; entrada leste vindo de `P05`, acesso ao sul/lados para `P15` (Física) e `P16` (Informática) servindo como abrigos reais na rota de preservação.

---

## 6. Checklist curto para Cora & Ed liberarem a implementação da Etapa A (`R-42`)

Para eu sair desta matriz e codar a **Etapa A** em `src/` + suíte `R-42` (mantendo o protótipo `D-A5` 100% operacional), só precisamos fechar **3 confirmações pontuais**:

| # | Ponto técnico pendente | Recomendação da Jill | Decisão Cora / Ed |
| :---: | :--- | :--- | :---: |
| **P1** | **Recargas ocultas de BAT no protótipo** (`_check_room_cleared +25%`, `Level Up 100%`, `battery_cap +12%`) | Em `campaign_mode == true`, desligar **`+25%` de sala limpa** e **recarga 100% do Level Up** (cresce só `max_battery`). Em `battery_cap` na `T08`, manter `battery` atual (ou permitir `+12%` apenas na bancada energizada). | `[A confirmar]` |
| **P2** | **Acoplamento em `use_battery_cell()`** (hoje `+55 BAT`, `-40 HEAT`, zera `OVERHEAT`) | Desacoplar em `campaign_mode`: célula de bateria restaura **apenas `BAT`** (sem mexer em `HEAT`/`OVERHEAT`), alinhando 100% com §2.2. | `[A confirmar]` |
| **P3** | **Limpeza automática de `poison / darkness / stiff` ao entrar na Safe Room** (`game_state.gd:1773`) | Em `campaign_mode`, **desligar** limpeza automática gratuita ao pisar na Safe Room (status passam por tempo natural ou Estação de Purga), preservando a distinção de serviços de §3. | `[A confirmar]` |

*(Opcional para já irmos amarrando o orçamento da Cena 40: confirmar se a garantia anti-softlock antes de Anthony será uma célula fixa colocada no consultório/enfermaria `P12` ou na rota pós-Darryl — sem fixar os números exatos ainda.)*
