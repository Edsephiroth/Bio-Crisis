# Bio Crisis: Dark Metropolis

**Survival Horror de Ação Tática / RPG 2D Pintado** desenvolvido em **Godot 4.3 (GDScript estritamente tipado)**, com build automático para **Web (Desktop & Mobile)** e suporte a **Android APK**.

Jogue online: [edsephiroth.github.io/Bio-Crisis](https://edsephiroth.github.io/Bio-Crisis/)

---

## Pilares do Jogo
- **Protagonista Humana (Regra de Ouro):** Elisabeth Shelley é uma mulher comum — zero poderes sobrenaturais ou mutações jogáveis. Toda sua sobrevivência depende de armas humanas, munições especiais, proficiência invisível e o **Cinto Criogênico** experimental.
- **Combate Tático em Tempo Real:** Inimigos visíveis nos cenários pintados, Lock-On (`Tab` / toque no inimigo), Anel de Foco Crítico, atenuação por distância, Queima-Roupa, Ataque pelas Costas (`+35%`), recarga em tempo real cancelável se sofrer golpe, e 1 Slot Físico de Acessório (`F`).
- **Sobrevivência Bacteriana (`MANNA 0–100%`) & Termodinâmica:**
  - **Trauma Físico (`HP`)** tratado com **Medkit**.
  - **Contaminação (`MANNA %`)** prolifera em tempo real; desacelerada por **Extratos Vegetais VitaTable**, contida pelo **Pulso Criogênico** do cinto (`CRIO-AUTO` vs. `CRIO-SHOCK`) e erradicada para `0%` em **Estações de Purga** nas Safe Rooms (Save 100% gratuito).
  - **Bateria (`BAT`)** = recurso de médio/longo prazo; **Calor (`HEAT`)** = restrição operacional imediata (ações consecutivas).
- **Parâmetros Balanceáveis:** `src/data/combat_balance.json` (editável sem recompilação).

---

## Controles (Desktop & Mobile)
| Ação | Teclado / Mouse | Mobile / Touch |
| :--- | :--- | :--- |
| Mover / Correr | `WASD` / Setas + `Shift` | Joystick virtual |
| Atirar (Tempo Real) | `Espaço` ou Clique no inimigo | Botão **ATIRAR** ou toque no inimigo |
| Trocar Alvo (Lock-On) | `Tab` | Toque direto no inimigo |
| Acessório Físico (Slot) | `F` | Botão **SLOT (F)** |
| Esquiva Física (Dash) | `Ctrl` | Botão **DASH** |
| Recarregar | `C` | Botão **RECARREGAR** |
| Pulso Criogênico Interno (`CRIO-AUTO`) | `Q` | Painel **CINTO CRIO** |
| Pulso Criogênico Ofensivo (`CRIO-SHOCK`) | `E` | Painel **CINTO CRIO** |
| Extrato Vegetal VitaTable | `R` | Painel **CINTO CRIO** |
| Interagir / Portas / Itens | `F` / `Enter` | Botão **INTERAGIR** |
| Inventário / Bancada / Arquivos | `I` / `Esc` | Botão **MENU** |

---

## Documentação Oficial
- **Bíblia Oficial:** [docs/BIBLIA_OFICIAL_BIO_CRISIS.md](docs/BIBLIA_OFICIAL_BIO_CRISIS.md)
- **Registro de Decisões:** [docs/REGISTRO_DE_DECISOES.md](docs/REGISTRO_DE_DECISOES.md)
- **Parâmetros de Balanceamento:** [src/data/combat_balance.json](src/data/combat_balance.json)
