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
- Pareceres entregues: `Bio_Crisis_Parecer_Tifa_Roteiro_Base_Refinado_v0.8.md`, `..._v0.8_REVISAO_1.1.md`, `Bio_Crisis_Parecer_Tifa_Pacote_v0.9_Adendo_Registro_Instrucoes_Jill.md`, `Bio_Crisis_Parecer_Tifa_Roteiro_v0.9_e_Planta_v6.6.md`.

### Felix (16/12/2026)
- Felix **não é zelador**: é alto executivo da Aurelia disfarçado de funcionário de limpeza, que usa a crise para ser o grande nome da empresa e conquistar um lugar entre os sócios da W&P. Todas as ações dele são dúbias; no fim se revelam esforço para aprimorar o CRIO e usá-lo como ponte. Nenhum objetivo, fala, credencial ou interface deve comprovar suas intenções antes da hora.
- Fuga do Perseguidor: **ser pego = Game Over** (decisão do Ed). A "retomada temporária de sessão" é proposta da Cora, em teste, e não substitui o Game Over sem decisão do Ed.
- Cena 53: "Até essa saída...". Cena 88: "Aquele equipamento ainda está funcionando bem?". TV: "Pelo menos lá fora tudo parece estar correndo bem." Não encenar recusa de sair do complexo; não explicar o cartão nem os interesses do segundo resgate. Origem preferida do cartão (Felix) é reservada aos autores.
- Resgates de Felix por Lis: "teremos novidades" (a definir).
- Felix 2 (v0.9): tarefa **exclusiva** de Felix que Lis não faria, seguida de gatilho do Perseguidor. "Service Record" (comparar remessa em A03, recolher registro em A01, sair para A09) é **protótipo da Cora**, ainda não ratificado pelo Ed.

### Narrativa e personagens
- Emilly: executiva de Relações Institucionais da W&P, abaixo dos Partners, desarmada; não resolve a crise. Agatha: secretária executiva da ONG e antiga acolhida; Laura: professora resgatada por Felix; Anthony e Oscar: indispensáveis.
- Agatha (v0.9): refugiada em **A02** desde o início; sai e encontra Lis em **P13 depois de Lis entrar com a chave**. Entrega o cartão administrativo (A01, A03, EL01; não A06). Destino S01/S02 à escolha.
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

### Pendências de parecer (Tifa, 16/12/2026; aguardam o Ed)
- Roteiro v0.9 / planta v6.6 (parecer 16/12): Game Over e "retomada temporária" continuam juntos na cena 85; Service Record (Lis não deve ver um item que só Felix pode pegar; nomes "Service Record" e "Service Access Card" colidem); A02 fechada por dentro até Agatha sair e por que ela sai agora; cena 82 e CF09-10 omitem que a decisão sobre Anthony é do Ed; dossiê da Diretoria sem menção a acesso excepcional de serviço (opcional).
- Planta v6.6 (ajustes com a Cora): rótulo "E01*/EL01 — Acesso vertical" no subsolo; escada E01 do térreo só mostra "↑"; legenda verde "Conexão externa após credencial" no trecho X06→Anexo; X06 aparece duas vezes (mesmo setor, duas portas).
- L2 (Registro) × CF09-02 × Adendo §1: reconciliar (provas/"besteiras propositais" × CRIO/"nem todo perigo é plano").
- Bíblia v3.0 ainda define Manna como "Cepa Final (Ápice)" e a Entidade Alada como ápice de Manna; falta supersessão explícita no Adendo. HUD "MANNA %" × "não confundir cepa, carga, grau D, arquétipo".
- CF09-10 (e a cena 82 do roteiro) citam o parecer da Tifa sem dizer que a decisão é do Ed; CF09-08 já está correto ("decisão de Ed registrada no parecer Tifa").
- A02 antes do encontro com Agatha; Agatha essencial na escolta; Game Over simples × com retomada.
- Dependências técnicas para a Jill (no snapshot 005): modelo de credenciais múltiplas e de estado de porta (hoje `requires_keycard`/`has_keycard` e um único flag); NPCs não atravessam salas; rollback de sessão é grande; validar chaves novas no save; priorizar J09-01 antes dos demais pacotes.
- Com a Cora: seis fontes documentais que repetem o mesmo fato (matriz fonte→fato é proposta dela).

### Fora do escopo desta conversa
- Mensagens sobre o projeto MvC-RPG (relatório de Survival) foram enviadas por engano; o Ed pediu para desprezar. O repositório MvC-RPG está anexado à sessão só para leitura, sem alterações.
