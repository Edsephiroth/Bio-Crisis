class_name BioDatabase
extends RefCounted

## Static catalog for Bio Crisis Combat System 3.0 (weapons, PE2 special ammo, PE2 physical attachments, PE1 armors, lore documents, bestiary).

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
		"m93r", "M93R", "9mm", 18, 230.0, 3, 18, "burst", 0.12,
		"9mm_pb", "laser_sight", 4, PackedStringArray(["quickdraw"]),
		"res://assets/icons/Pe1_icon_inv_pistol.png",
		"Pistola italiana 9mm com rajada cadenciada de 3 tiros. Slot: Mira Laser | Perk: Quickdraw."
	))
	list.append(_make_weapon(
		"glock19", "Glock 19", "9mm", 15, 220.0, 2, 16, "semi", 0.20,
		"9mm_hydra", "strobe_light", 4, PackedStringArray(["frost", "critup"]),
		"res://assets/icons/Pe1_icon_inv_pistol.png",
		"Pistola semiautomática de alta precisão crítica. Slot: Lanterna Flash | Perks: Frost + Crit Up."
	))
	list.append(_make_weapon(
		"m870", "M870 Shotgun", "12G", 38, 165.0, 1, 7, "spread", 0.0,
		"12g_buckshot", "tactical_bayonet", 4, PackedStringArray(["heat"]),
		"res://assets/icons/Pe1_icon_inv_shotgun.png",
		"Escopeta 12G tática (Buckshot / Firefly / R.Slug). Slot: Baioneta M9 | Perk: Heat."
	))
	list.append(_make_weapon(
		"mp5a5", "MP5A5 SMG", "9mm", 22, 225.0, 5, 30, "auto", 0.055,
		"9mm_pb", "strobe_light", 4, PackedStringArray(["acid"]),
		"res://assets/icons/Pe1_icon_inv_smg.png",
		"Submetralhadora SWAT (rajada de 5 tiros + Lanterna Estroboscópica acoplada). Perk: Acid."
	))
	list.append(_make_weapon(
		"m4a1", "M4A1 Rifle", "5.56mm", 29, 300.0, 2, 24, "precision", 0.11,
		"556_nato", "underbarrel_taser", 5, PackedStringArray(["2comm"]),
		"res://assets/icons/Pe1_icon_inv_rifle.png",
		"Carabina modular 5.56mm de longo alcance. Slot: Taser Sub-Cano (Hammer) | Perk: 2x Command."
	))
	return list


static func create_starter_armors() -> Array[ArmorData]:
	var list: Array[ArmorData] = []
	list.append(_make_armor(
		"gala_jacket", "Jaqueta de Gala", 6, 4, 0, 3, PackedStringArray([]),
		"res://assets/icons/Pe1_icon_inv_jacket.png",
		"Roupa civil usada por Elisabeth na gala da ONG Children First. (3 Slots PE1)"
	))
	list.append(_make_armor(
		"kv_vest", "Colete Kevlar Tático", 16, 10, 45, 4, PackedStringArray(["nopois", "autoheal"]),
		"res://assets/icons/Pe1_icon_inv_vest.png",
		"Colete balístico da segurança da ONG. Perks: Anti-Poison + Auto-Medkit (<25% HP). (4 Slots PE1)"
	))
	list.append(_make_armor(
		"cm_protector", "Traje Protetor Children First", 24, 22, 85, 5, PackedStringArray(["nopois", "nostiff", "nodark"]),
		"res://assets/icons/Pe1_icon_inv_protector.png",
		"Traje experimental com dissipador térmico. Perks: Imune a Poison, Stiff e Darkness. (5 Slots PE1)"
	))
	return list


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
			"content": "Encontrado junto ao cinto que caiu com o corpo pela clarabóia sobre o palco iluminado: \"Eles burlaram a proibição da W&P. A Aurelia testou a bactéria em proteína animal e perdeu o controle. Trouxe o protótipo do Cinto Termogênico, esta arma e munições para me proteger enquanto denunciava tudo, mas há um Deformado em estágio avançado no terraço... Se eu não conseguir, use o pulso criogênico para conter a cepa!\"",
		},
		{
			"id": "doc-3",
			"title": "Manual Técnico — Cinto Termogênico & Pulso Criogênico",
			"date": "24/10/2026 21:35",
			"content": "Protótipo de contenção térmica da divisão de pesquisa. O Pulso Criogênico reduz bruscamente a temperatura do alvo, podendo ser usado de duas formas:\n• USO PESSOAL (CRIO-AUTO): Congela a multiplicação da cepa Manna no organismo do hospedeiro e reduz a carga bacteriana.\n• USO OFENSIVO (CRIO-SHOCK): Aplica choque térmico imediato em Deformados, paralisando-os e reduzindo sua velocidade.\nATENÇÃO: Cada disparo eleva o CALOR (HEAT) do cinto. Evite 100% de calor (Superaquecimento). Expanda Bateria e Potência do Pulso na bancada com BP.",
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
			"scientific": "Homo Aberrans (Cepa Manna — Estágio I)",
			"threat": "MÉDIO",
			"weakness": "Costas / Crio-Shock / 9mm Hydra / 12G Firefly",
			"description": "Convidada ou funcionária da gala contaminada pela ingestão da cepa Manna. Ataca apenas em curta distância inoculando a bactéria, mas sente o som da recarga (Faro de Recarga) e acelera para punir quem recarrega exposto.",
		},
		{
			"id": "alpha_mutant",
			"name": "MUTANTE ALFA (PREDADOR DO TERRAÇO)",
			"scientific": "Organismus Primus Alfa (Cepa Manna — Estágio Avançado)",
			"threat": "OMEGA",
			"weakness": "Crio-Shock / Pulso PEM / 12G R.Slug / 5.56mm AP",
			"description": "O Deformado em estágio avançado que emboscou o denunciante no terraço acima da clarabóia. Destrua seus Braços para reduzir seu poder ofensivo e mire no Núcleo exposto.",
		},
		{
			"id": "winged_final_entity",
			"name": "ENTIDADE CELESTIAL ALADA (REGISTRO OMEGA)",
			"scientific": "Seraphim Aberrans Ultimus",
			"threat": "APOCALÍPTICO",
			"weakness": "Núcleo Torácico / Olhos das Asas / Choque Térmico",
			"description": "Classificação máxima registrada nos arquivos secretos da matriz W&P. Entidade biomecânica colossal com asas cravejadas de olhos dourados luminosos, núcleo incandescente no tórax e tentáculos inferiores.",
		},
		{
			"id": "mutant_rat",
			"name": "RATO MUTANTE",
			"scientific": "Rattus Aberrans",
			"threat": "BAIXO",
			"weakness": "12G Buckshot / Firefly",
			"description": "Roedor urbano contaminado por restos de carne da cozinha da Aurelia. Ataca em enxame e inocula baixas cargas de Manna.",
		},
		{
			"id": "mutant_dog",
			"name": "CÃO DE PATRULHA MUTADO",
			"scientific": "Canis Aberrans",
			"threat": "MÉDIO",
			"weakness": "Lanterna Estroboscópica / Pulso Criogênico",
			"description": "Cão de guarda da segurança da ONG Children First corrompido pela cepa Manna. O flash da Lanterna interrompe sua investida.",
		},
	]


static func _make_weapon(
	id: String, dname: String, cal: String, atk: int, rng: float, rof: int, cap: int,
	pattern: String, interval: float, ammo_type: String, att_id: String, max_p: int,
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
	w.max_perks = max_p
	w.perks = perks
	w.icon_path = icon
	w.description = desc
	return w


static func _make_armor(
	id: String, dname: String, def: int, pe_def: int, hp_b: int, max_p: int,
	perks: PackedStringArray, icon: String, desc: String
) -> ArmorData:
	var a := ArmorData.new()
	a.id = id
	a.display_name = dname
	a.defense_bonus = def
	a.pe_defense_bonus = pe_def
	a.hp_bonus = hp_b
	a.max_perks = max_p
	a.perks = perks
	a.icon_path = icon
	a.description = desc
	return a

