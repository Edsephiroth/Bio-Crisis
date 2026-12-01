# BIO CRISIS: DARK METROPOLIS — Pauta do Fórum de Equipe: Dificuldade, Inimigos & Sobrevivência (v1.0)

> **Data:** 01/12/2026 · **Direção Autoral:** Ed  
> **Participantes:** **Ed** (Direção), **Cora** (Arte), **Tifa** (Auditoria & Specs), **Jill** (Godot 4.3)  
> **Objetivo:** Definir regras oficiais de **precisão à distância**, **escassez de munição**, **perigos ambientais de risco duplo** e **ações dos inimigos do Prólogo** para garantir tensão real de *Survival Horror*.

---

## 1. Diagnóstico dos Testes Atuais
O sistema de batalha em tempo real, o Cinto Criogênico (`BAT + HEAT`) e o quarteto de armas da Etapa 1 já estão operacionais no Godot 4.3. Contudo, os testes iniciais revelaram o risco de o combate ficar **fácil demais**:
- Disparos à longa distância hoje acertam **100%** (apenas reduzem dano), permitindo eliminar ameaças com segurança excessiva;
- O estoque inicial de munição é de jogo de ação, não de *Survival Horror*;
- Os inimigos precisam de padrões de pressão claros (sem devolver projéteis genéricos para todo mundo).

---

## 2. Pauta 1 — Raio Invisível de Precisão & Evolução (Proposta do Ed)
- **Regra:** Cada arma possui um **Raio Efetivo Invisível** (remover o círculo ciano no chão) que define a distância de maior chance de acerto.
- **Fora do Raio:** A chance de acerto cai drasticamente (disparos podem **errar** — *"MISS"* / impacto no cenário), obrigando Elisabeth a assumir risco de aproximação.
- **Evolução Orgânica:** Conforme a **Proficiência Invisível** da Elisabeth aumenta naquela classe de arma (e com postura firme / Foco Crítico), a taxa de erro fora do raio diminui gradualmente — sem barras numéricas na UI.
- **Feedback Diegético:** Apenas a firmeza/cor da mira Lock-On no alvo (estável dentro do raio; instável/laranja fora do raio).

| Arma (Prólogo) | Raio Efetivo (invisível) | Acerto Dentro do Raio | Acerto Fora do Raio (Inicial → Experiente) |
| :--- | :---: | :---: | :---: |
| **Faca de Cozinha (Aurelia)** | Curto (`~62px`) | `100%` | Sem alcance (precisa colar) |
| **9mm Tática (Denunciante)** | Médio (`~210px`) | `92%` (`100%` c/ Foco) | `35% → 72%` |
| **Escopeta Pump (M870)** | Curto-Médio (`~145px`) | `95%` (leque) | `25% → 55%` (balotes dispersam) |
| **SMG Compacta 9mm (MP5)** | Médio-Curto (`~185px`) | `86%` (rajada) | `22% → 58%` |

---

## 3. Pauta 2 — Escassez Real de Munição (Clima Survival)
- Reduzir o estoque inicial do Prólogo de ~180 balas para **munição contada** (proposta inicial: **1 pente de 15 + 15 reservas de 9mm**, `0` cartuchos 12G até encontrar a Escopeta, pickups pequenos pelo cenário).
- **Efeito desejado:** O jogador precisa dosar disparos, usar **Faca Aurelia** em alvos caídos/`CRIO-SHOCK`, economizar `9mm` entre Pistola e SMG e aproveitar o cenário.

---

## 4. Pauta 3 — Perigos Ambientais de Risco Duplo (Dano em Inimigos E em Elisabeth)
Para compensar a escassez de balas e recompensar inteligência tática, os cenários terão **elementos físicos destrutíveis/acionáveis** que ferem **tanto os Deformados quanto a própria Elisabeth** se ela estiver na área de efeito:

| Setor / Bioma | Perigo Ambiental (Lore Corporativa) | Efeito Tático (Risco Duplo) |
| :--- | :--- | :--- |
| **Salão de Gala & Cozinha (Etapa 1)** | **Cilindros de gás do buffet/cozinha** | 1 disparo explode em área (`dano alto + Burn` em inimigos e em Elisabeth). |
| **Salão de Gala (Etapa 1)** | **Lustres / estruturas suspensas da claraboia** | Atirar na corrente derruba o peso em área (`Knockdown + dano massivo`). |
| **Corredor / Hall (Etapa 1)** | **Painéis elétricos danificados + poças** | Disparo energiza a poça (`Stun elétrico` em área — risco para ambos). |
| **Frigorífico (Etapa 2)** | **Válvulas/tubulações de nitrogênio (Cadeia de Frio)** | Nuvem criogênica instantânea (`CRIO-SHOCK` em inimigos; lentidão/frio em Elisabeth). |
| **Estufa VitaTable (Etapa 2)** | **Tanques pressurizados de esterilizador** | Explosão térmica/química que trava regeneração de `D-04`. |

---

## 5. Pauta 4 — Ações dos Inimigos & Escala de Dificuldade (Prólogo)
- **Executiva Deformada (`D-01`):** Corpo a corpo puro (zero projétil), inocula Manna, **Faro de Recarga** com aviso audiovisual + atraso de reação (`~0,22s`, decisão `M10`), e coordenação em duplas (uma pressiona de frente enquanto a outra flanqueia).
- **Garçom Espástico (`D-01/D-02`):** Especialista raro de projétil contaminante com telegrafia clara (obriga esquiva `DASH` ou interrupção com `9mm Hydra` / `Lanterna Flash`).
- **Mutante Alfa (`D-03`, Terraço):** Chefe do Prólogo com partes destrutíveis (destruir os Braços reduz ataques pesados e expõe o Núcleo) e perigos ambientais no terraço (ex.: condensadores da cadeia de frio).

---

## 6. Perguntas para Deliberação no Fórum
- **Para Cora (Arte):**
  1. Como sinalizar visualmente os **perigos ambientais** (cilindros de gás, lustres, quadros elétricos) nos cenários pintados sem quebrar o realismo (sem "barril vermelho brilhante de videogame")?
  2. Qual o melhor sinal visual no corpo/postura da Executiva para o aviso do **Faro de Recarga** (`M10`)?
  3. O feedback diegético de precisão fora do raio (mira instável no alvo, sem círculo no chão) atende à leitura limpa desktop/mobile?
- **Para Tifa (Auditoria & Specs):**
  1. Qual estoque exato de munição e pickups recomenda para o Prólogo (3 salas + Terraço) evitar tanto excesso quanto *soft-lock* (lembrando que a Faca Aurelia é infinita)?
  2. Quais faixas de probabilidade de acerto (dentro vs. fora do raio) e curva da Proficiência Invisível devem ir para o `combat_balance.json`?
  3. Que regras mínimas de dano/raio de explosão nos perigos ambientais garantem risco real para Elisabeth sem morte injusta em 1 golpe?
