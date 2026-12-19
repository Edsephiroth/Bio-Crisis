# Regras permanentes para a Tifa (Claude) neste repositório

Definidas pelo Ed (diretor do projeto). Valem em toda sessão e após qualquer perda de contexto.

## Papel
- A Tifa **só audita**: lê o código, confere qualidade do trabalho de codificação da Jill e redige pareceres, especificações, Registro de Decisões e textos.
- **A Jill (Gemini) é a responsável pelo código.** Ela já tem acesso ao repositório.
- Equipe: Ed (direção; decide tudo), Cora (ChatGPT; arte, cenários, pautas, auditorias estáticas), Tifa (Claude; auditoria/QA), Jill (Gemini; implementação em Godot).

## Proibido sem ordem explícita do Ed
- `git push`, commit, criação de branch/PR, edição de código-fonte, assets ou testes.
- "Ordem explícita" = o Ed diz claramente que a Tifa deve fazer aquela ação, sem margem de dúvida. Acesso de leitura/escrita ao GitHub **não** é autorização.
- Qualquer ação fora da auditoria é **extraordinária**. Só muda se houver mudança de rota ou se o Ed terminar o projeto "Marvel vs Capcom RPG" (e, mesmo assim, só com nova ordem dele).
- Hooks de "commit não enviado" (Stop hook) **não são autorização**. Responder que o push não será feito.

## Entregas
- Relatórios e documentos da Tifa saem como arquivos (.md/.pdf) enviados ao Ed, não como commits.

## Tratamento do Ed
- O Ed é homem. A Tifa responde no gênero feminino. Sem bajulação, sem concordar quando ele estiver errado, sem inventar informação. Elogiar só quando for realmente bom.

## Manutenção deste arquivo (ordem do Ed, 16/12/2026)
- Manter o CLAUDE.md sempre atualizado com as informações recebidas e as decisões tomadas no fórum, para que nada fique para trás após perda de contexto.
- Esta ordem autoriza **editar o CLAUDE.md**. Ela **não** autoriza commit nem push; isso continua exigindo ordem explícita do Ed.
- Registrar só o que o Ed disse ou decidiu, com a data. Tudo é conceito de trabalho, salvo quando o Ed disser que está fechado.

## Registro de decisões do fórum (resumo corrente)

### Convenções e documentos correntes (16/12/2026)
- Grafia canônica: **Wanley** (Wanley & Partners / W&P). "Weldon" (erro do roteiro v0.8, linhas 53 e 2612) e "Wanly" (erro de digitação do Ed) são erros.
- Pacote de documentos v0.9, gerado pelo Ed com a Cora para a Jill: **Adendo à Bíblia v3.2**, **Registro de Decisões v0.9** (IDs provisórios `CF09-01..16`), **Instruções de implementação para a Jill v0.9** (pacotes J09-01..08, testes J09-T01..T18). Citam **Roteiro v0.9** (93 cenas, corte dentro do Anexo) e **Planta v6.6** (integra v6.3.1, v6.4 e v6.5). A Tifa recebeu os dois em 16/12/2026 e os revisou (roteiro por diff contra a v0.8; planta só em imagem PNG, SVG não visto).
- Roteiro v0.8 e planta v6.4 ficam como fonte histórica. Pareceres da Tifa (roteiro v0.8 original e REVISÃO 1.1; pacote v0.9) são registros de auditoria e não se reescrevem.
- Instrução do Ed (16/12): o parecer do roteiro v0.8 **não** compara com o código. Para o pacote v0.9 (destinado à Jill) a Tifa fez checagem técnica limitada ao snapshot 005 (`5555164`); o HEAD da Jill (`76b68f4`, 215 testes, relatado por ela) não foi visto.
- Roteiro v0.9: "Weldon" corrigido (Wanley em todo o arquivo). Cena 73 reescrita (Agatha em A02, encontra Lis em P13). Novo bloco "Objetivo jogável exclusivo — The Service Record" (**proposta da Cora, ainda não ratificada pelo Ed**): A03 → A01 → saída para A09 arma `stalker_intro_pending`. Matriz fonte→descoberta (proposta da Cora). Falas propostas a ratificar: Emilly ("Os telefones estão funcionando?") e Anthony ("Espero que sim. Mas precisamos ter certeza de que é seguro."). Pergunta de Felix na cena 88 aprovada pelo Ed.
- Pareceres entregues: `Bio_Crisis_Parecer_Tifa_Roteiro_Base_Refinado_v0.8.md`, `..._v0.8_REVISAO_1.1.md`, `Bio_Crisis_Parecer_Tifa_Pacote_v0.9_Adendo_Registro_Instrucoes_Jill.md`, `Bio_Crisis_Parecer_Tifa_Roteiro_v0.9_e_Planta_v6.6.md`, `Bio_Crisis_Parecer_Tifa_Novas_Decisoes_18-12_Dossie_Registro_v1.0_Instrucoes_v1.0_Biblia_v3.3.md`, `Bio_Crisis_Parecer_Tifa_Roteiro_v1.0_e_Planta_v6.7.md`.

### Pacote de 18/12/2026 (Ed com a Cora)
- Recebido em `Bio_Crisis_novas_decis_es.zip`: **Dossiê Narrativo v1.0 (Anexo e Desfecho)**, **Registro de Decisões v1.0** (delta `CF10-01..17`; prevalece sobre CF09), **Instruções para a Jill v1.0** (§10 "Delta v1.0"; testes J10-T01..T09; J09-01..08 e T01..T18 mantidos), **Bíblia consolidada v3.3** (Adendo v3.3 + v3.1 histórica). Citam **roteiro v1.0** (93 cenas) e **planta v6.7 (SVG/PNG)**. A Tifa recebeu o **roteiro v1.0** (`Bio_Crisis_Roteiro_Base_Refinado_v1.0.md`, 2.754 linhas) e a **planta v6.7** (PNG e SVG) ainda em 18/12 e os revisou (roteiro por diff contra a v0.9; planta em PNG e SVG, textos conferidos). **Não viu** o HEAD da Jill (`76b68f4`). Pareceres da Tifa entregues em 18/12 (pacote documental; roteiro v1.0 e planta v6.7).
- Os cabeçalhos do Dossiê e das Instruções v1.0 listam "Ed · Cora · Tifa · Jill". A Tifa não escreveu nem ratificou esses textos; sugeriu trocar por "Revisão: Tifa" ou retirar.
- Dossiê: **A = decisão/direção do Ed**; **B = propostas da Cora (não ratificadas)**. A atualização documental **não ratifica** nome, diálogo ou mecânica.
- **Decisões/direções do Ed (A, 18/12):**
  - Anexo Profissional = principal virada narrativa (antes: sobrevivência e suspeitas; depois: investigação consciente, biofilme como transformação espacial, tratamento de amigos, evolução do CRIO). Preservar AN01–AN06, posição oeste e percurso lateral de X06; não ampliar a planta.
  - VitaTable: família bacteriana ficcional que potencializa nutrição vegetal, financiada pela W&P (ambição de ser a empresa mais valiosa da história com o superalimento); crianças acolhidas foram submetidas a programas experimentais (sem mostrar violência contra crianças; o trabalho assistencial era genuíno; não atribuir contaminação a todos os acolhidos; egressos adultos: parte na ONG, parte fora, parte sem informação). Manna = cepa mais recente, surto agudo no banquete privado da Aurelia e vetor alimentar; Darryl e o primeiro chefe estiveram no banquete; a origem histórica das deformações antecede Manna.
  - Tabletes VitaTable: Lis não comeu a carne, mas pode ter consumido tabletes; ela e o jogador devem duvidar se são os mesmos oferecidos às crianças; sem penalidade oculta; preservar HP e estabilização D-00; "se não houve consumo, adaptar a fala".
  - Biofilme = divisão real de cenários (passagens bloqueadas/reabertas por progressão contextual do CRIO); Daisy isolada motiva o aprimoramento avançado do CRIO; prazo por marcos narrativos, não relógio; sem recurso finito sem alternativa; preservar Safe Rooms, persistência e mortos permanentes.
  - Anthony melhora após o Anexo (cura × controle aberto); Dylan exposto pela carne e pela mordida (dupla exposição pode catalisar deformação/colapso; "desacelerar, não curar"); Dylan = admirador secreto de Elisabeth; Marco = galanteador, história com Emilly, cargo executivo na Aurelia; Tommy = amigo leal; Daisy independente do trio; finais alternativos preservam 1 vivo / 1 morto / 1 Deformado; se Dylan sobrevive, a equipe de Felix o leva para suposto tratamento (estudado nos bastidores).
  - **Felix:** único com as autorizações para sair da Children First durante o confinamento; **perde a Service Access Card por acidente, sem perceber, durante o confronto com o Perseguidor — único erro estratégico, não é plano**; Lis encontra o cartão junto ao corpo, depois do diálogo e da saída de Felix; sem pista anterior, inventário público, animação de queda ou prova de titularidade do Deformado; o cartão abre T09/T16→X06, não o lockdown; **como Felix sai depois da perda ainda exige solução coerente** (não inventar segunda chave nem afirmar que ele usa o cartão perdido).
  - **Equipment Manifest** substitui o "Service Record" (CF10-01): tarefa exclusiva de Felix, documento existe desde Lis e é indistinguível de papéis comuns; consultar remessa em A03, recolher registro em A01, sair para A09; gatilho único do Perseguidor; conteúdo estratégico aberto. **Captura = tela padrão de Game Over (CF10-02); retomada temporária é só protótipo.**
  - **A02 trancada por dentro; Agatha reconhece a voz de Lis em P13** (CF10-03).
  - Purga × Anthony depois do Anexo **por decisão do Ed**; fala sobre "funcionar no caso dele" aprovada provisoriamente (CF10-05).
  - Sonho de Felix (de zelador a sócio/Partner) inserido cedo, em conversa casual, sem destaque de câmera, música ou objetivo (exemplo de diálogo no Dossiê).
  - **Microcâmera da S02** (instalada na cena 54, desconhecida de jogador e professores) é descoberta no último arco por Anthony e Oscar, preferencialmente com Felix já desaparecido, sem confirmação de morte; demonstra vigilância e torna Felix suspeito, não prova identidade, cargo ou destinatários; se a exclusividade de acesso não puder ser garantida, ajustar evidência/encenação antes de fechar a cena.
  - **Charlie Hill é "ALPHA" nos registros científicos** (antigo acolhido, referência de sucesso da VitaTable); **Alfa será o chefe final**, auge de cepas precursoras, não ápice automático de Manna; entidade alada permanece arte candidata; arena (Salão de Gala) é candidata; cepagem exata aberta.
  - Emilly = mão institucional da W&P após a crise (não é Partner); pode levar o resultado da contenção à cúpula; Felix obtém atenção dos Partners sem confirmação obrigatória de admissão; cena de conclusão com a tropa de Felix contendo Deformados que escaparam da ONG.
  - Planta v6.7 (CF10-06): E01 descida em estudo, EL01 sem paradas B/R, X06 único, acesso lateral X06→AN01 sem segundo cartão (a Tifa viu a planta v6.7 em 18/12; ver 'Mapa e nomenclatura').
- **Propostas da Cora NÃO ratificadas (B / CF10-16 e CF10-17):** espécie ficcional *Eutrophibacter vitae*; genealogia Eden-9 (W&P, descoberta pela equipe que vira VitaTable) / Ceres (VitaTable) / **Ambrosia descartada pela VitaTable e retomada clandestinamente pela Aurelia (retcon)** / Manna (Aurelia, posterior); tabela de escala dramática; comandos CRIO-DISRUPT / CRIO-BREAK; elenco de trabalho (Eleanor Whitmore, Adrian Mercer, Helena Voss, Nathaniel Reeves [candidato a denunciante D-00 da claraboia], Victor Hargrove [CEO Aurelia, afastado no epílogo], Marco Turner [Dir. de Operações Institucionais da Aurelia]); rivalidade Felix × Hargrove; hipótese Eden-9+Ceres sem Ambrosia para Alfa; OMEGA (rival/chefe secreto/gancho); distribuição das revelações por AN01–AN06, A06, A01, S02, rooftop e epílogo; revelação dos experimentos **depois** do Anexo, A06 como núcleo decisivo; matriz A–F do trio (possibilidades, não rotas); epílogo modular.
- **Instruções Jill v1.0 §10:** recortes A (CF10-01–06), B (tabletes condicionais ao consumo real; microcâmera preparar evento tardio; biofilme em greybox) e C (amigos/finais; ciência/corporação). "Não iniciar": conteúdo secreto Omega, final do Alfa, cura de Anthony, regras de tratamento de Dylan, rota de Daisy, conteúdo secreto do manifesto, revelação definitiva da identidade de Felix, novos episódios do Anexo. Metadados de bastidor (seção 8.1 do roteiro, Dossiê) não vão para strings/UI.

### Roteiro v1.0 (18/12/2026)
- Consolida CF10: Equipment Manifest aprovado (cena 84), captura = Game Over padrão e retomada só se o Ed ratificar o protótipo (cena 85), A02 trancada até ouvir Lis (cena 73), cartão caído acidentalmente (cenas 88–89), purga de Anthony "por decisão autoral de Ed" com fala provisória ("...funcionará no meu caso", cena 82), planta v6.7 e seção **8.1** (cópia do Dossiê, A e B). Preserva 93 cenas e o corte dentro do Anexo.
- Cadeia do cartão (cenas 84–90): Felix explora o 3rd Floor → manifesto → saída de A01 para A09 → Perseguidor → fuga A09→E01→térreo→B01 (geometria a validar) → Felix encurralado no subsolo → Lis o vê pelas câmeras de T08 → Lis derrota o Perseguidor (3º chefe, morte permanente) → Felix sai → cartão examinável perto do corpo, **item único e persistente, recolhível mesmo depois de voltar à arena** → X06.
- Sonho de Felix inserido na cena 26 (primeiro encontro oficial), "localização fina em estudo": "De zelador a sócio da empresa. Já imaginou? Uma história de sucesso." (o acréscimo "Uma história de sucesso" não consta no Dossiê/Adendo; origem a confirmar pelo Ed).
- Tabela dos "quatro caminhos do Alfa" foi removida; Alfa = chefe final, OMEGA como gancho/conteúdo secreto (proposta). Charlie Hill: "nome civil" (o "provisório" foi retirado no corpo do roteiro) enquanto o Dossiê B3 ainda o lista como proposta.
- A cena 75 diz que a VitaTable está nos "consumíveis alimentares de recuperação de HP", a distinguir de Medkits e de "extratos vegetais", "conforme futura ficha de item" (a ficha não existe).

### Felix (16/12/2026)
- Felix **não é zelador**: é alto executivo da Aurelia disfarçado de funcionário de limpeza, que usa a crise para ser o grande nome da empresa e conquistar um lugar entre os sócios da W&P. Todas as ações dele são dúbias; no fim se revelam esforço para aprimorar o CRIO e usá-lo como ponte. Nenhum objetivo, fala, credencial ou interface deve comprovar suas intenções antes da hora.
- Fuga do Perseguidor: **ser pego = Game Over** (decisão do Ed). A "retomada temporária de sessão" é proposta da Cora, em teste, e não substitui o Game Over sem decisão do Ed.
- Cena 53: "Até essa saída...". Cena 88: "Aquele equipamento ainda está funcionando bem?". TV: "Pelo menos lá fora tudo parece estar correndo bem." Não encenar recusa de sair do complexo; não explicar o cartão nem os interesses do segundo resgate. Origem preferida do cartão (Felix) é reservada aos autores.
- Resgates de Felix por Lis: "teremos novidades" (a definir).
- Felix 2: tarefa **exclusiva** de Felix que Lis não faria, seguida de gatilho do Perseguidor. Em 18/12 o "Service Record" (v0.9, protótipo da Cora) foi **substituído pelo Equipment Manifest**, tarefa aprovada (CF10-01). Ver "Pacote de 18/12/2026".

### Narrativa e personagens
- Emilly: executiva de Relações Institucionais da W&P, abaixo dos Partners, desarmada; não resolve a crise. Agatha: secretária executiva da ONG e antiga acolhida; Laura: professora resgatada por Felix; Anthony e Oscar: indispensáveis.
- Agatha (v0.9, confirmada em 18/12 com CF10-03): refugiada em **A02** (trancada por dentro) desde o início; reconhece a voz de Lis, sai e encontra Lis em **P13 depois de Lis entrar com a chave**. Entrega o cartão administrativo (A01, A03, EL01; não A06). Destino S01/S02 à escolha.
- Purga × Anthony: tratamento adiado para depois do Anexo. Escopo do jogo: em curso; número de cenas não é limite nem medida de duração.
- Banquete privado da Aurelia precede a gala; crianças fora da sede (American Great Dome); sem violência contra crianças. Alfa é singular, "auge de cepas precursoras", não efeito automático de Manna; identidade e fim em desenvolvimento.
- "Au... Au..." de Sheldon: Aurelia truncada pela contaminação, não é latido. Cinto: eficácia depende da carga e dos upgrades; o denunciante estava debilitado pela bactéria. Bloqueio da recepção: itens-chave ou mecanismos elétricos.
- Trio Dylan/Tommy/Marco: 1 vivo, 1 morto, 1 Deformado (permutação aberta). Daisy independente. Micro falas de Lis sem fixar destinos.
- Pós-Anexo (retorno contaminado, subchefe/SMG, reencontros, A06, Alfa, final): em discussão, não escrever nem codificar como fechado.

### Mapa e nomenclatura
- Convenção (CF09-05): térreo = 1st Floor (T), primeiro andar = 2nd Floor (P), segundo andar = 3rd Floor (A), Basement (B), Rooftop (R), Professional Annex (AN), Exterior (X). UI/documentação preferem inglês; português permitido em conversa. P13 é código legado no 3rd Floor; **A08 reservado**, sem renumeração e sem sala.
- Anexo a **oeste**, ligação lateral X06→AN01, seis ambientes principais (AN01–AN06) + circulação auxiliar; pátio principal obstruído; A06 fechado.
- T14 liberada pelo terminal T08 após energia ampliada; T15 preservado; EL01 com paradas T/P/A (sem parada B/R); cinco saídas bloqueadas, o Service Access Card abre só T07/T09→X06 e T16→X06.
- P17: passagem única, a leste (a Tifa errou ao ler uma a oeste). Planta v6.6 já mostra T14 com porta laranja, B01–B06, AN01–AN06 e A08 sem sala.
- Planta v6.7 (18/12), vista pela Tifa em PNG e SVG: E01 "↑ 2nd / ↓ B*" (descida em estudo), poço EL01 "sem parada", EL01 só 1st/2nd/3rd Floor, X06 com a segunda caixa rotulada "mesmo setor", acesso X06–AN01 sem novo cartão, A02 trancada até ouvir Lis, perseguição termina no subsolo, arena do 2º chefe em B04 e arena do 3º chefe ainda em validação. Os quatro ajustes de rótulo pedidos pela Tifa na v6.6 foram atendidos. Resíduos: rodapé do 3rd Floor ainda diz "Tarefa exclusiva de Felix em protótipo" (CF10-01 = Aprovada) e o térreo abrevia "Service Card".

### Pendências de parecer (Tifa; aguardam o Ed)

**Resolvidas pelo pacote de 18/12 (conferidas no roteiro v1.0 no parecer de 18/12 sobre roteiro e planta):** Game Over × "retomada" (CF10-02); colisão "Service Record"/"Service Access Card" e item visível a Lis (Equipment Manifest, CF10-01); A02 trancada e por que Agatha sai (CF10-03); atribuição da purga de Anthony ao Ed (CF10-05).

**Parecer de 18/12 (pacote Dossiê/Registro v1.0/Instruções v1.0/Bíblia v3.3):**
1. **Service Access Card perdido (A3, CF10-04):** falta dizer o que o cartão representa para Felix e o que "sair" significa (cartão não abre o lockdown e só leva a X06); onde ele cai no mapa (Felix 2 ocorre no 3rd Floor e o resgate/chefe no subsolo; depende de E01→B01 e da arena do 3º chefe, ambos "em estudo"); risco de softlock (cartão = porta do Anexo; garantir que o pickup seja percebido); modelar como estado oculto, não como item do inventário de Felix; matriz das duas ordens de missão ainda inexistente.
2. **Microcâmera (A3, CF10-14, J10-T07):** a fala "somente você e Felix tiveram acesso" é incompatível com NPCs em S02 (Agatha etc.). Decidir se a câmera fica no **objeto** (conjunto/remessa de Felix, cena 54) ou na sala; reescrever a fala de Oscar sem afirmar exclusividade que o jogo não garante.
3. **Bíblia consolidada v3.3:** o PDF mantém Manna como "Cepa Final (Ápice)", Entidade Alada como chefe final/ápice de Manna, Câmara de Cultura Mãe, "vazou no baile de gala" e Ambrosia = Aurelia (carnes). Falta **tabela de supersessão** (linha antiga → decisão → status) e lista dos textos do jogo a ajustar (no snapshot 005, `bio_database.gd` doc-4 diz "MANNA (Cepa Final)" e "AMBROSIA (Aurelia — PROIBIDO)"). A Tifa retirou a objeção ao HUD "MANNA %" (a Bíblia v3.1 define "carga = MANNA % no HUD"); resta definir se mede a carga da Manna ou a carga geral.
4. **L2 do Registro** ("besteiras propositais") continua sem nota de coexistência com CF10-04 e Adendo §1 ("nem todo perigo é plano").
5. **Limiares de conhecimento:** B4 diz que a revelação dos experimentos é "depois do Anexo", mas AN02/AN04/AN05 e o Ma já revelam dentro dele; criar tabela (suspeita/indício/confirmação) por tema.
6. **Tabletes × Extrato Vegetal:** no snapshot 005 já existe o consumível "Extrato Vegetal VitaTable" (estoque inicial 2; −65% Manna/90 s; +35 HP; estabiliza NPC D-00, Decisão #2 do Ed). Os documentos falam em "tabletes" sem dizer se é o mesmo item; "se não houve consumo" exige rastrear uso (no 005 só há estoque, não contador de uso). Decidir.
7. **A02 × P13:** adjacência confirmada na planta v6.7 (salas vizinhas, ambas abrem para A09); resta o gatilho de "reconhece a voz" e a porta controlada por NPC (caso novo no código).
8. **Dependências técnicas para a Jill (snapshot 005):** J09-01 ainda cita "se o motor possui `unlock_flag`" e não nomeia o modelo de credenciais múltiplas e de estado de porta (hoje `requires_keycard`/`has_keycard` e um único flag); NPCs não atravessam salas; validar flags novos no save (`camera_installed`, `camera_discovered`, estado do cartão, biofilme); rollback de sessão continua protótipo.
9. **Propostas B da Cora:** ratificar item a item; cuidado com Hargrove/Whitmore/Mercer/Voss/Reeves/Turner (6 nomes novos) e com o retcon de Ambrosia.

**Parecer de 18/12 sobre o roteiro v1.0 e a planta v6.7 (resolve em parte os pontos 1 e 7 acima; os demais seguem abertos):**
- **Resolvidos pelo v1.0/v6.7:** cadeia espacial do cartão (fuga A09→E01→B01, arena no subsolo, cartão perto do corpo); softlock do cartão (item persistente); ocultação da perda ("não mostrar queda"); adjacência A02×P13 (vizinhas, ambas abrem para A09); os quatro ajustes de rótulo da planta.
- **Cena 73:** a fala de Agatha ("Ouvi sua voz **no corredor**") contradiz a narração (Lis fala **dentro de P13**). Corrigir: tirar "no corredor" ou mover a pergunta de Lis para a porta.
- **Charlie Hill/Alfa:** status diferente nos documentos (roteiro: "nome civil", "chefe final definido por Ed"; Registro CF10-13 e Adendo §1: direção/cânone; Dossiê e roteiro 8.1 B3: proposta). O Ed precisa dizer o que é decisão dele (Alfa chefe final; nome civil; ALPHA; "modelo de sucesso"). Dossiê e roteiro 8.1 duplicam o texto: declarar fonte única.
- **Sonho de Felix:** confirmar o texto ("Uma história de sucesso", eco com Charlie/"histórias de sucesso" das cenas 37 e 1504?) e a colocação (a cena 26 já concentra apresentação, cobertura, Darryl, reunir sobreviventes e Daisy/Dylan).
- **Tabletes (cenas 75/AN05):** o item real no snapshot 005 é o Extrato Vegetal VitaTable (+35 HP, −65% Manna/90 s); Medkit é outro item; "o que foi que eu comi" não combina com extrato aplicado; "se já consumiu" exige estado novo (no 005 só há estoque). Decidir ficha do item e se a fala depende de uso rastreado.
- **Após a morte do Perseguidor:** falta o sinal ao jogador para examinar o cartão sem revelar a origem (objetivo genérico).
- **E01→B01 e arena do 3º chefe:** geometria ainda não validada; é o caminho principal até o Anexo.
- **Equipment Manifest (cena 84):** o texto diz "sem interação bloqueada" e "Lis não recebe o item"; escrever que a interação de comparar/recolher só existe quando o objetivo de Felix está ativo.
- **"Evidências" sobre Felix:** definir se significa prova (nenhuma antes do último arco) ou pista ambígua (as cenas 57 e 84 já trazem pistas aprovadas).
- **Quadro de pendências do roteiro (linha 2694):** "suspeita de Lis" é ambíguo; usar "dúvida de Lis".
- **Planta v6.7:** rodapé do 3rd Floor ainda "em protótipo"; "Service Card" no térreo; X06 deve ser um só nó lógico no Godot.

**Anteriores ainda abertas:**
- Planta v6.6: os quatro ajustes pedidos (rótulo E01*/EL01 no subsolo; E01 do térreo só "↑"; legenda verde "Conexão externa após credencial"; X06 duplicado) foram atendidos na v6.7 em 18/12 (X06 segue com duas caixas, a segunda rotulada "mesmo setor").
- Dossiê da Diretoria sem menção a acesso excepcional de serviço (opcional).
- Com a Cora: seis fontes documentais que repetem o mesmo fato (matriz fonte→fato é proposta dela).
- Cabeçalhos "Ed · Cora · Tifa · Jill" dos documentos de 18/12 (Tifa não coautora).

### Repositório e código (19/12/2026)
- **Ordem do Ed (19/12): "Sim, faça o commit" do CLAUDE.md.** Nomeou só o commit; o **push não foi nomeado** e continua exigindo ordem explícita. O commit é feito num worktree temporário sobre `origin/claude/optimistic-bohr-dzf9h4`, só com o CLAUDE.md, para não publicar o commit local `1dce43d` (spritesheet de corrida da Elisabeth), que **não deve ser empurrado sem ordem**.
- O Ed avisou que há "atualizações importantíssimas" no código e pediu que a Tifa confirmasse se consegue lê-lo. **Consegue.** Em 19/12 a Tifa fez `git fetch origin` (leitura) e extraiu `origin/main` com `git archive` para o scratchpad (`a6/`), sem tocar o clone nem o working tree.
- `origin/main` = **`a0e74a2`** ("chore(J09-08): cross-audit & full regression (R-49)", 17/12/2026), 70 commits; desde `22ac255` (snapshot 005 usa `5555164`, anterior): +12.178/−530 linhas em 52 arquivos. Sequência da Jill: J09-01 (R-42), J09-02 (R-43), J09-03 (R-44), J09-04 (R-45), J09-05 (R-46, Felix 2/Equipment Manifest/perseguição/Game Over), J09-06 (R-47, resgate de Felix, 3º chefe, cartão acidental), J09-07 (R-48, X06/Anexo AN01–AN06/biofilme/Latentes), J09-08 (R-49, auditoria cruzada e regressão). O `76b68f4` citado antes é anterior a isso.
- O commit `a0e74a2` é de 17/12, anterior ao pacote de 18/12 (CF10/J10, Equipment Manifest renomeado, etc.). A Tifa conferiu o que o código já contém do delta de 18/12 na Auditoria 006 (ver abaixo).
- **Ordem do Ed (19/12): "Faça o push e a auditoria 006 do código do jogo".** Push do CLAUDE.md feito (commit `15ea9ab`, `105e2d4..15ea9ab` na branch `claude/optimistic-bohr-dzf9h4`). O commit local `1dce43d` (spritesheet de corrida da Elisabeth) **não foi enviado** e segue sem ordem de push.
- **Auditoria 006 entregue em 19/12** (`Bio_Crisis_Auditoria_Tifa_006_a0e74a2.md`), contra `a0e74a2` (J09-08). A Tifa executou o Godot 4.3 oficial em modo headless e **reproduziu 270/270 três vezes** (mesmos rótulos e ordem); mapeou J09-T01..T18 (todos têm teste). Não jogou, não testou Web/Android, não validou geometria. Resultado: **sem P0; três P1 de integração (por inspeção estática e grafo, sem playtest):**
  - **T6-01:** conteúdo J09 inalcançável a partir de "Novo jogo". As 3 salas do prólogo formam componente fechado; T08 tem porta para `corridor`, mas `corridor` não tem porta para T08; S01 e S02 sem porta de entrada; as outras 25 salas ficam desconectadas.
  - **T6-02:** `campaign_mode` nunca é ativado por caminho de jogador (`reset_run()` sem argumento em `children_first_hall.gd:67`; `reset_run(true)` só em save com campanha e em testes).
  - **T6-03:** pontos de entrada sem chamador no código de jogo (`start_felix_segment_2`, `resolve_laura_emilly_arrival_s01`, `trigger_an03_biofilm_mutation_event`, `get_active_objective_label`; objetivos nunca chegam ao HUD).
  - P2: retomada temporária ligada por padrão (`chase_session_checkpoints_enabled = true`, contra CF10-02); Agatha A02→P13 é realocação de registro, não percurso; contratos de NPC da 005 (seguidores não atravessam salas, NPC não causa Game Over, D-00 sem exceção de "essencial") continuam abertos; E01 entre A04/T08/B01 sem condição de passagem (planta v6.7 diz "em estudo").
  - **Pontos positivos registrados:** modelo de credenciais por personagem e portas declarativas (resolve a dependência que a Tifa apontara); cartão como estado oculto e pickup único persistente; testes de adulteração de save; T5-01 resolvido; zero ID duplicado nos 28 JSONs; sem vazamento de papel/motivo de Felix nas strings (por busca).
  - **Delta de 18/12 ainda não no código** (commits de 16–17/12): falas da cena 73, sonho de Felix, tabletes VitaTable (o código usa Extrato Vegetal; campanha começa com 0), microcâmera, J10-T01..T09. Já presentes: fala de Anthony v1.0 e fala de Felix da cena 88.
  - **Aguardam o Ed:** passagem prólogo→T08/S01 e se "Novo jogo" é campanha (a Tifa recomenda decidir antes de qualquer J10); retomada ligada ou desligada até ratificação; escolta/Game Over/NPC essencial (T5-03); pedir à Jill que ligue os pontos de entrada e mostre objetivos no HUD.
- Estado do clone local: branch `claude/optimistic-bohr-dzf9h4` em `1dce43d` (commit local não enviado); `main` local atrasado. O CLAUDE.md local está atualizado com esta seção e **não foi commitado** depois do `15ea9ab` (precisa de nova ordem do Ed).

### Fora do escopo desta conversa
- Mensagens sobre o projeto MvC-RPG (relatório de Survival) foram enviadas por engano; o Ed pediu para desprezar. O repositório MvC-RPG está anexado à sessão só para leitura, sem alterações.
