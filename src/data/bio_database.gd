class_name BioDatabase
extends RefCounted

## Static catalog for Bio Crisis Combat System (weapons, special ammo, physical attachments, armors, lore documents, bestiary).

const AMMO_CATALOG: Dictionary = {
	"9mm_pb": {
		"id": "9mm_pb",
		"caliber": "9mm",
		"name": "9mm P.B.",
		"short_name": "P.B.",
		"dmg_mult": 1.0,
		"crit_bonus": 0.0,
		"stagger_chance": 0.22,
		"color": Color(1.0, 0.92, 0.55, 1.0),
		"desc": "Munição 9mm Parabellum padrão equilibrada.",
	},
	"9mm_hydra": {
		"id": "9mm_hydra",
		"caliber": "9mm",
		"name": "9mm Hydra",
		"short_name": "HYDRA",
		"dmg_mult": 1.18,
		"crit_bonus": 0.08,
		"stagger_chance": 0.82,
		"color": Color(0.35, 0.92, 1.0, 1.0),
		"desc": "Ponta expansiva de alto poder de parada (alta chance de Stagger/interromper ataques).",
	},
	"9mm_spartan": {
		"id": "9mm_spartan",
		"caliber": "9mm",
		"name": "9mm Spartan",
		"short_name": "SPARTAN",
		"dmg_mult": 1.36,
		"crit_bonus": 0.25,
		"stagger_chance": 0.42,
		"armor_pierce": true,
		"color": Color(1.0, 0.45, 0.35, 1.0),
		"desc": "Jaquetada perfurante de alta velocidade (+36% Dano, +25% Crítico, perfura blindagem).",
	},
	"12g_buckshot": {
		"id": "12g_buckshot",
		"caliber": "12G",
		"name": "12G Buckshot",
		"short_name": "BUCK",
		"dmg_mult": 1.0,
		"pellets": 5,
		"stagger_chance": 0.60,
		"color": Color(1.0, 0.68, 0.25, 1.0),
		"desc": "Cartucho 12G com 5 balotes em cone. Derruba grupos e dá bônus a Queima-Roupa.",
	},
	"12g_firefly": {
		"id": "12g_firefly",
		"caliber": "12G",
		"name": "12G Firefly",
		"short_name": "FIREFLY",
		"dmg_mult": 1.15,
		"pellets": 5,
		"burn": true,
		"stagger_chance": 0.50,
		"color": Color(1.0, 0.32, 0.12, 1.0),
		"desc": "Cartucho incendiário térmico (PE2). Incendeia alvos e espalha fogo para inimigos próximos!",
	},
	"12g_rslug": {
		"id": "12g_rslug",
		"caliber": "12G",
		"name": "12G R.Slug",
		"short_name": "R.SLUG",
		"dmg_mult": 1.48,
		"pellets": 1,
		"range_mult": 1.42,
		"stagger_chance": 1.0,
		"armor_pierce": true,
		"color": Color(1.0, 0.92, 0.35, 1.0),
		"desc": "Balote único rifado de longo alcance (+48% Dano concentrado e Knockdown/Stagger garantido).",
	},
	"556_nato": {
		"id": "556_nato",
		"caliber": "5.56mm",
		"name": "5.56mm NATO",
		"short_name": "NATO",
		"dmg_mult": 1.0,
		"crit_bonus": 0.10,
		"stagger_chance": 0.32,
		"color": Color(1.0, 0.98, 0.82, 1.0),
		"desc": "Munição tática 5.56mm de longo alcance e alta precisão.",
	},
	"556_ap": {
		"id": "556_ap",
		"caliber": "5.56mm",
		"name": "5.56mm Tungsten AP",
		"short_name": "AP",
		"dmg_mult": 1.35,
		"crit_bonus": 0.22,
		"stagger_chance": 0.65,
		"armor_pierce": true,
		"pierce_line": true,
		"color": Color(0.55, 0.98, 1.0, 1.0),
		"desc": "Núcleo de tungstênio perfurante (+35% Dano, atravessa alvos em linha e destrói partes de chefes).",
	},
}

const CALIBER_AMMO_ORDER: Dictionary = {
	"9mm": ["9mm_pb", "9mm_hydra", "9mm_spartan"],
	"12G": ["12g_buckshot", "12g_firefly", "12g_rslug"],
	"5.56mm": ["556_nato", "556_ap"],
}

const ATTACHMENTS_CATALOG: Dictionary = {
	"strobe_light": {
		"id": "strobe_light",
		"name": "Lanterna Estroboscópica",
		"short_name": "FLASH",
		"cooldown": 3.2,
		"battery_cost": 0.0,
		"desc": "Slot Físico (PE2): Dispara flash estroboscópico em cone que cega e atordoa ameaças por 2.4s sem gastar munição.",
	},
	"tactical_bayonet": {
		"id": "tactical_bayonet",
		"name": "Baioneta / Coronhada M9",
		"short_name": "BAIONETA",
		"cooldown": 1.4,
		"battery_cost": 0.0,
		"desc": "Slot Físico (PE2): Golpe físico rápido que causa dano, derruba e empurra inimigos colados para abrir espaço.",
	},
	"laser_sight": {
		"id": "laser_sight",
		"name": "Mira Laser de Precisão",
		"short_name": "LASER",
		"cooldown": 3.8,
		"battery_cost": 0.0,
		"desc": "Slot Físico (PE2): Acelera o Anel de Foco Crítico em +45% e ativa Marcação Laser (próximo tiro 100% Crítico).",
	},
	"underbarrel_taser": {
		"id": "underbarrel_taser",
		"name": "Taser Sub-Cano (Hammer)",
		"short_name": "TASER",
		"cooldown": 3.5,
		"battery_cost": 14.0,
		"desc": "Slot Físico (PE2): Dispara descarga elétrica de alta tensão (14% BAT) que paralisa o alvo e ativa Choque Térmico.",
	},
	"ext_mag": {
		"id": "ext_mag",
		"name": "Carregador Rápido Tático",
		"short_name": "FAST-MAG",
		"cooldown": 4.5,
		"battery_cost": 0.0,
		"desc": "Slot Físico (PE2): Reduz o tempo de recarga em 25% e permite ejeção/recarga instantânea de emergência.",
	},
}


static func get_ammo_info(ammo_id: String) -> Dictionary:
	if AMMO_CATALOG.has(ammo_id):
		return AMMO_CATALOG[ammo_id] as Dictionary
	return AMMO_CATALOG["9mm_pb"] as Dictionary


static func get_attachment_info(att_id: String) -> Dictionary:
	if ATTACHMENTS_CATALOG.has(att_id):
		return ATTACHMENTS_CATALOG[att_id] as Dictionary
	return ATTACHMENTS_CATALOG["strobe_light"] as Dictionary


static func create_starter_weapons() -> Array[WeaponData]:
	var list: Array[WeaponData] = []

	list.append(_make_weapon(
		"kitchen_knife", "Faca de Cozinha (Aurelia)", "MELEE", 14, 62.0, 1, 0, "melee", 0.0,
		"", "", false, true, 2, PackedStringArray([]),
		"res://assets/icons/Pe1_icon_inv_club.png",
		"Utensílio de aço escovado encontrado no buffet da Aurelia. Sem munição e sem trilho; golpe rápido com bônus pelas costas (+35%) e em alvos em CRIO-SHOCK (+40%)."
	))
	list.append(_make_weapon(
		"tactical_9mm", "9mm Tática (Denunciante)", "9mm", 17, 230.0, 1, 15, "semi", 0.14,
		"9mm_pb", "strobe_light", true, false, 4, PackedStringArray(["quickdraw"]),
		"res://assets/icons/Pe1_icon_inv_pistol.png",
		"Pistola 9mm equilibrada do cinto do denunciante. Foco Crítico rápido e trilho tático (Lanterna Flash / Mira Laser)."
	))
	list.append(_make_weapon(
		"m870", "Escopeta Pump (M870)", "12G", 38, 165.0, 1, 7, "spread", 0.0,
		"12g_buckshot", "tactical_bayonet", true, false, 4, PackedStringArray(["heat"]),
		"res://assets/icons/Pe1_icon_inv_shotgun.png",
		"Escopeta 12G da segurança da ONG (Buckshot / Firefly / R.Slug). Trilho tático: Baioneta M9 | Forte impacto a queima-roupa."
	))
	list.append(_make_weapon(
		"mp5a5", "SMG Compacta 9mm (MP5)", "9mm", 19, 215.0, 4, 30, "auto", 0.06,
		"9mm_pb", "strobe_light", true, false, 4, PackedStringArray([]),
		"res://assets/icons/Pe1_icon_inv_smg.png",
		"Submetralhadora 9mm compacta (compartilha munição com a pistola). Alta mobilidade e trilho tático para Lanterna Flash."
	))
	return list


static func create_rifle_556() -> WeaponData:
	return _make_weapon(
		"m4a1", "Carabina Tática 5.56mm (M4A1)", "5.56mm", 44, 340.0, 1, 20, "precision", 0.0,
		"556_nato", "laser_sight", true, false, 4, PackedStringArray(["overpen"]),
		"res://assets/icons/Pe1_icon_inv_rifle.png",
		"Carabina de precisão 5.56mm. Possui perfuração natural (OVERPEN: atravessa múltiplos alvos em linha) e trilho tático para Mira Laser."
	)


## J09-02 [B]: Optional T09 Arsenal secondary pistol placeholder (attributes & final sheet awaiting Ed's ratification).
static func create_secondary_pistol_proto() -> WeaponData:
	return _make_weapon(
		"secondary_pistol_proto", "Pistola Secundária 9mm [PROTO B]", "9mm", 20, 245.0, 1, 12, "semi", 0.16,
		"9mm_pb", "laser_sight", true, false, 4, PackedStringArray([]),
		"res://assets/icons/Pe1_icon_inv_pistol.png",
		"Protótipo reversível [B] de arma opcional do compartimento T09 (atributos finais em deliberação)."
	)


static func get_weapon_catalog_by_id() -> Dictionary:
	var by_id: Dictionary = {}
	for sw in create_starter_weapons():
		by_id[sw.id] = sw
	var rifle: WeaponData = create_rifle_556()
	by_id[rifle.id] = rifle
	var sec_pistol: WeaponData = create_secondary_pistol_proto()
	by_id[sec_pistol.id] = sec_pistol
	return by_id


static func create_starter_armors() -> Array[ArmorData]:
	var list: Array[ArmorData] = []
	list.append(_make_armor(
		"gala_jacket", "Jaqueta de Gala", 6, 4, 0, 3, PackedStringArray([]),
		"res://assets/icons/Pe1_icon_inv_jacket.png",
		"Roupa civil usada por Elisabeth na gala da ONG Children First. (3 Slots)"
	))
	list.append(_make_armor(
		"kv_vest", "Colete Kevlar Tático", 16, 10, 45, 4, PackedStringArray(["nopois", "autoheal"]),
		"res://assets/icons/Pe1_icon_inv_vest.png",
		"Colete balístico da segurança da ONG. Perks: Anti-Poison + Auto-Medkit (<25% HP). (4 Slots)"
	))
	list.append(_make_armor(
		"cm_protector", "Traje Protetor Children First", 24, 22, 85, 5, PackedStringArray(["nopois", "nostiff", "nodark"]),
		"res://assets/icons/Pe1_icon_inv_protector.png",
		"Traje experimental com dissipador térmico. Perks: Imune a Poison, Stiff e Darkness. (5 Slots)"
	))
	return list


static func get_armor_catalog_by_id() -> Dictionary:
	var by_id: Dictionary = {}
	for sa in create_starter_armors():
		by_id[sa.id] = sa
	return by_id


static func get_documents() -> Array[Dictionary]:
	return [
		{
			"id": "doc-1",
			"title": "Incidente na Gala — ONG Children First / Aurelia",
			"date": "24/10/2026 21:15",
			"content": "Registro de emergência da sede da ONG Children First (mantida pela Aurelia Services, subsidiária da gigante alimentícia W&P — Wanley & Partners). Durante o baile de gala, funcionários contaminados da Aurelia serviram pratos de carne infectados com a cepa Manna. Elisabeth Shelley e poucos sobreviventes escaparam da ingestão por razões médicas ou particulares.",
		},
		{
			"id": "doc-2",
			"title": "Dossiê do Denunciante da Clarabóia",
			"date": "24/10/2026 21:24",
			"content": "Encontrado junto ao cinto que caiu com o corpo pela clarabóia sobre o palco iluminado: \"Eles burlaram a proibição da W&P. A Aurelia testou a bactéria em proteína animal e perdeu o controle. Trouxe o protótipo do Cinto Criogênico, esta arma e munições para me proteger enquanto denunciava tudo, mas há um Deformado em estágio avançado no terraço... Se eu não conseguir, use o pulso criogênico para conter a cepa!\"",
		},
		{
			"id": "doc-3",
			"title": "Manual Técnico — Cinto Criogênico & Termodinâmica",
			"date": "24/10/2026 21:35",
			"content": "Protótipo de contenção térmica da divisão de pesquisa. O Pulso Criogênico reduz bruscamente a temperatura do alvo, podendo ser usado de duas formas:\n• USO PESSOAL (CRIO-AUTO): Congela a multiplicação da cepa Manna no organismo do hospedeiro e reduz a carga bacteriana.\n• USO OFENSIVO (CRIO-SHOCK): Aplica choque térmico imediato em Deformados, paralisando-os e reduzindo sua velocidade.\nATENÇÃO: Bateria (BAT) é seu recurso de médio/longo prazo; Calor (HEAT) limita disparos consecutivos. Evite 100% de calor (Superaquecimento).",
		},
		{
			"id": "doc-4",
			"title": "Relatório Confidencial W&P — Cepas Eden-9 a Manna",
			"date": "18/10/2026 14:10",
			"content": "Evolução da bactéria comestível sob demanda da Wanley & Partners:\n1. EDEN-9: Cultura primordial isolada.\n2. CERES (VitaTable): Estabilizada em vegetais comestíveis. Extratos vegetais da VitaTable desaceleram a cepa em humanos, pois a bactéria se acomoda em tecidos vegetais.\n3. AMBROSIA (Aurelia — PROIBIDO): Testes clandestinos em carnes; crescimento acelerado e deformação celular.\n4. MANNA (Cepa Final): Proliferação agressiva em carne humana. Só é erradicada em Estações de Purga Celular nas Safe Rooms usando Cartuchos de Purga (o registro/save no terminal é gratuito).",
		},
		{
			"id": "doc-5",
			"title": "Memorando Interno VitaTable — Acompanhamento Pediátrico",
			"date": "20/10/2026 09:40",
			"content": "[CLASSIFICADO — ENCAMINHAR À MATRIZ W&P]\nAs crianças acolhidas pela ONG Children First alimentadas com o lote piloto de vegetais enriquecidos com a cepa Ceres não apresentam deformações físicas. Contudo, os exames neurológicos e celulares revelam alterações silenciosas fora do padrão esperado. Ordem direta da diretoria central da W&P: manter os testes sob sigilo absoluto e não reportar à imprensa.",
		},
	]


static func get_bestiary_entries() -> Array[Dictionary]:
	return [
		{
			"id": "deformed_common",
			"name": "EXECUTIVA DEFORMADA",
			"scientific": "Homo Aberrans — Grau D-01 (Cepa Manna)",
			"threat": "MÉDIO",
			"weakness": "Costas / Crio-Shock / 9mm Hydra / 12G Firefly",
			"description": "Convidada ou funcionária da gala contaminada pela ingestão da cepa Manna. Ataca em curta distância inoculando a bactéria e possui Faro de Recarga, acelerando para punir quem recarrega exposto.",
		},
		{
			"id": "alpha_mutant",
			"name": "MUTANTE ALFA (PREDADOR DO TERRAÇO)",
			"scientific": "Organismus Primus Alfa — Grau D-03 (Cepa Manna)",
			"threat": "OMEGA",
			"weakness": "Crio-Shock / 12G R.Slug / 5.56mm AP",
			"description": "O Deformado avançado que emboscou o denunciante no terraço acima da clarabóia. Destrua seus Braços para reduzir seu poder ofensivo e mire no Núcleo exposto.",
		},
		{
			"id": "winged_final_entity",
			"name": "ENTIDADE CELESTIAL ALADA (REGISTRO OMEGA)",
			"scientific": "Seraphim Aberrans Ultimus — Grau D-X",
			"threat": "APOCALÍPTICO",
			"weakness": "Núcleo Torácico / Olhos das Asas / Choque Térmico",
			"description": "Classificação máxima registrada nos arquivos secretos da matriz W&P. Entidade biomecânica colossal com asas cravejadas de olhos dourados luminosos, núcleo incandescente no tórax e tentáculos inferiores.",
		},
		{
			"id": "mutant_dog",
			"name": "CÃO DE PATRULHA MUTADO",
			"scientific": "Canis Aberrans — Grau D-02",
			"threat": "MÉDIO",
			"weakness": "Lanterna Estroboscópica / Pulso Criogênico",
			"description": "Cão de guarda da segurança da ONG Children First corrompido pela cepa Manna. O flash da Lanterna interrompe sua investida.",
		},
	]


static func _make_weapon(
	id: String, dname: String, cal: String, atk: int, rng: float, rof: int, cap: int,
	pattern: String, interval: float, ammo_type: String, att_id: String,
	supports_att: bool, melee_flag: bool, max_p: int,
	perks: PackedStringArray, icon: String, desc: String
) -> WeaponData:
	var w := WeaponData.new()
	w.id = id
	w.display_name = dname
	w.caliber = cal
	w.attack_bonus = atk
	w.range_px = rng
	w.rate_of_fire = rof
	w.capacity = cap
	w.mag_current = cap
	w.fire_pattern = pattern
	w.shot_interval = interval
	w.loaded_ammo_type = ammo_type
	w.attachment_id = att_id
	w.supports_attachment = supports_att
	w.is_melee = melee_flag
	w.max_perks = max_p
	w.perks = perks
	w.icon_path = icon
	w.description = desc
	return w


static func _make_armor(
	id: String, dname: String, def: int, thermal_def: int, hp_b: int, max_p: int,
	perks: PackedStringArray, icon: String, desc: String
) -> ArmorData:
	var a := ArmorData.new()
	a.id = id
	a.display_name = dname
	a.defense_bonus = def
	a.thermal_defense = thermal_def
	a.hp_bonus = hp_b
	a.max_perks = max_p
	a.perks = perks
	a.icon_path = icon
	a.description = desc
	return a

