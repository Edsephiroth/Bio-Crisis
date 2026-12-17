class_name RoomDatabase
extends RefCounted

## Data-driven room loader backed by res://assets/rooms/dados/<room_id>.json (logical pixels, 0.5x art).

const ROOM_META: Dictionary = {
	"gala_hall": {
		"title": "ONG Children First — Salão de Gala",
		"intro_dialogue": "intro_gala",
		"ambient_color": Color(0.90, 0.90, 0.95, 1.0),
	},
	"corridor": {
		"title": "Corredor Leste — Ala de Segurança",
		"intro_dialogue": "enter_corridor",
		"ambient_color": Color(0.88, 0.89, 0.94, 1.0),
	},
	"main_hall": {
		"title": "Hall Principal — Rota de Evacuação",
		"intro_dialogue": "boss_intro",
		"ambient_color": Color(0.90, 0.89, 0.94, 1.0),
	},
	# J09-02 [B]: Playable Greybox rooms (Basement B01-B06, T08, A04, T14, T09)
	"b01_corridor": {
		"title": "Basement [B01] — Corredor Técnico [GREYBOX]",
		"intro_dialogue": "",
		"ambient_color": Color(0.84, 0.88, 0.94, 1.0),
	},
	"b02_servers": {
		"title": "Basement [B02] — Sala de Servidores [GREYBOX]",
		"intro_dialogue": "",
		"ambient_color": Color(0.82, 0.89, 0.96, 1.0),
	},
	"b03_electrical": {
		"title": "Basement [B03] — Central Elétrica [GREYBOX]",
		"intro_dialogue": "",
		"ambient_color": Color(0.88, 0.88, 0.82, 1.0),
	},
	"b04_generators": {
		"title": "Basement [B04] — Central de Máquinas / Geradores [GREYBOX]",
		"intro_dialogue": "",
		"ambient_color": Color(0.86, 0.84, 0.82, 1.0),
	},
	"b05_laundry": {
		"title": "Basement [B05] — Lavanderia / Rouparia [GREYBOX]",
		"intro_dialogue": "",
		"ambient_color": Color(0.86, 0.90, 0.92, 1.0),
	},
	"b06_storage": {
		"title": "Basement [B06] — Depósito do Subsolo [GREYBOX]",
		"intro_dialogue": "",
		"ambient_color": Color(0.85, 0.85, 0.88, 1.0),
	},
	"t08_security": {
		"title": "1st Floor [T08] — Central de Segurança [GREYBOX]",
		"intro_dialogue": "",
		"ambient_color": Color(0.86, 0.91, 0.96, 1.0),
	},
	"a04_communications": {
		"title": "3rd Floor [A04] — Comunicações [GREYBOX]",
		"intro_dialogue": "",
		"ambient_color": Color(0.88, 0.91, 0.96, 1.0),
	},
	"t14_workshop": {
		"title": "1st Floor [T14] — Oficina de Manutenção [GREYBOX]",
		"intro_dialogue": "",
		"ambient_color": Color(0.88, 0.87, 0.84, 1.0),
	},
	"t09_receiving": {
		"title": "1st Floor [T07/T09] — Recebimento & Arsenal Opcional [GREYBOX]",
		"intro_dialogue": "",
		"ambient_color": Color(0.86, 0.88, 0.90, 1.0),
	},
	# J09-03 [B]: 3rd Floor Administrative Wing (A09, A02, P13, A01, A03) & Sensory Safe Rooms (S01, S02)
	"a09_admin_hall": {
		"title": "3rd Floor [A09] — Circulação Administrativa [GREYBOX]",
		"intro_dialogue": "",
		"ambient_color": Color(0.88, 0.90, 0.96, 1.0),
	},
	"a02_secretariat": {
		"title": "3rd Floor [A02] — Secretaria Executiva [GREYBOX]",
		"intro_dialogue": "",
		"ambient_color": Color(0.89, 0.90, 0.95, 1.0),
	},
	"p13_meeting": {
		"title": "3rd Floor [P13] — Sala de Reuniões [GREYBOX]",
		"intro_dialogue": "",
		"ambient_color": Color(0.90, 0.90, 0.94, 1.0),
	},
	"a01_executive": {
		"title": "3rd Floor [A01] — Diretoria Executiva [GREYBOX]",
		"intro_dialogue": "",
		"ambient_color": Color(0.88, 0.87, 0.94, 1.0),
	},
	"a03_finance": {
		"title": "3rd Floor [A03] — Financeiro [GREYBOX]",
		"intro_dialogue": "",
		"ambient_color": Color(0.87, 0.90, 0.93, 1.0),
	},
	"s01_sensory": {
		"title": "1st Floor [S01] — Sala Sensorial (Safe Room) [GREYBOX]",
		"intro_dialogue": "",
		"ambient_color": Color(0.86, 0.95, 0.92, 1.0),
	},
	"s02_sensory": {
		"title": "2nd Floor [S02] — Sala Sensorial (Safe Room) [GREYBOX]",
		"intro_dialogue": "",
		"ambient_color": Color(0.85, 0.94, 0.95, 1.0),
	},
	# J09-07 [B]: Service Exterior X06 (single logical sector via T09/T16) & West Professional Annex (AN01-AN06)
	"t16_service_access": {
		"title": "1st Floor [T16] — Circulação Técnica [GREYBOX]",
		"intro_dialogue": "",
		"ambient_color": Color(0.86, 0.88, 0.92, 1.0),
	},
	"x06_service_exterior": {
		"title": "Exterior [X06] — Pátio de Serviço (Setor Único) [GREYBOX]",
		"intro_dialogue": "",
		"ambient_color": Color(0.84, 0.90, 0.94, 1.0),
	},
	"an01_reception": {
		"title": "Professional Annex [AN01] — Recepção & Coordenação [GREYBOX]",
		"intro_dialogue": "",
		"ambient_color": Color(0.85, 0.90, 0.88, 1.0),
	},
	"an02_training": {
		"title": "Professional Annex [AN02] — Treinamento Teórico [GREYBOX]",
		"intro_dialogue": "",
		"ambient_color": Color(0.86, 0.89, 0.92, 1.0),
	},
	"an03_workshop": {
		"title": "Professional Annex [AN03] — Oficina Profissionalizante [GREYBOX]",
		"intro_dialogue": "",
		"ambient_color": Color(0.88, 0.87, 0.84, 1.0),
	},
	"an04_alumni_it": {
		"title": "Professional Annex [AN04] — Informática & Egressos [GREYBOX]",
		"intro_dialogue": "",
		"ambient_color": Color(0.85, 0.89, 0.93, 1.0),
	},
	"an05_assessments": {
		"title": "Professional Annex [AN05] — Avaliações & Monitoramento [GREYBOX]",
		"intro_dialogue": "",
		"ambient_color": Color(0.85, 0.90, 0.88, 1.0),
	},
	"an06_storage": {
		"title": "Professional Annex [AN06] — Depósito & Apoio (Corte Cena 93) [GREYBOX]",
		"intro_dialogue": "",
		"ambient_color": Color(0.84, 0.85, 0.92, 1.0),
	},
}

const ITEM_REWARDS: Dictionary = {
	"gala_supply_crate": {
		"medkits": 1,
		"ammo_caliber": "9mm",
		"ammo_amount": 40,
		"color": Color(0.35, 1.0, 0.6),
	},
	"corridor_tool_box": {
		"tools": 1,
		"ammo_caliber": "12G",
		"ammo_amount": 12,
		"color": Color(0.95, 0.72, 0.3),
	},
	"main_hall_med": {
		"medkits": 1,
		"battery_cells": 1,
		"color": Color(0.35, 1.0, 0.6),
	},
	"gala_save_terminal": {"color": Color(0.25, 0.85, 1.0)},
	"gala_note": {"color": Color(0.45, 0.9, 1.0)},
	"gala_char_switcher": {"color": Color(1.0, 0.85, 0.25)},
	"corridor_keycard": {"color": Color(1.0, 0.85, 0.22)},
}


const FLOOR_ALIASES: Dictionary = {
	"T": "1st Floor",
	"P": "2nd Floor",
	"A": "3rd Floor",
	"B": "Basement",
	"R": "Rooftop",
	"AN": "Professional Annex",
	"X": "Exterior",
}

## Adendo §5 (Planta v6.6): EL01 stops strictly at 1st, 2nd, and 3rd Floor (no Basement/Rooftop playable stops).
const EL01_ALLOWED_FLOORS: Array[String] = ["1st Floor", "2nd Floor", "3rd Floor"]

## CF09-05 / J09-T02: A08 is editorial-reserved and MUST NOT be created as a room.
const RESERVED_UNASSIGNED_PLAN_CODES: Array[String] = ["A08"]

## Maps implemented Godot room_ids to canonical Planta v6.6 aliases (plan codes != .tscn scene names).
const ROOM_ID_TO_PLAN_CODE: Dictionary = {
	"gala_hall": "T02",
	"corridor": "T04",
	"main_hall": "T03",
	"b01_corridor": "B01",
	"b02_servers": "B02",
	"b03_electrical": "B03",
	"b04_generators": "B04",
	"b05_laundry": "B05",
	"b06_storage": "B06",
	"t08_security": "T08",
	"a04_communications": "A04",
	"t14_workshop": "T14",
	"t09_receiving": "T09",
	"t16_service_access": "T16",
	"a09_admin_hall": "A09",
	"a02_secretariat": "A02",
	"p13_meeting": "P13",
	"a01_executive": "A01",
	"a03_finance": "A03",
	"s01_sensory": "S01",
	"s02_sensory": "S02",
	"x06_service_exterior": "X06",
	"an01_reception": "AN01",
	"an02_training": "AN02",
	"an03_workshop": "AN03",
	"an04_alumni_it": "AN04",
	"an05_assessments": "AN05",
	"an06_storage": "AN06",
}

## Canonical Planta Integrada v6.6 + Adendo PDF alias catalog (data keys/aliases only; unbuilt rooms stay out of ROOM_META).
const PLAN_CODE_REGISTRY: Dictionary = {
	# 1st Floor (T)
	"T01": {"name": "Reception (East Entrance)", "floor": "1st Floor", "prefix": "T"},
	"T02": {"name": "Gala Hall", "floor": "1st Floor", "prefix": "T", "room_id": "gala_hall"},
	"T03": {"name": "Main Hall / Atrium", "floor": "1st Floor", "prefix": "T", "room_id": "main_hall"},
	"T04": {"name": "East Corridor (L-Shape)", "floor": "1st Floor", "prefix": "T", "room_id": "corridor"},
	"T05": {"name": "Kitchen", "floor": "1st Floor", "prefix": "T"},
	"T06": {"name": "Cafeteria", "floor": "1st Floor", "prefix": "T"},
	"T07": {"name": "Food Storage", "floor": "1st Floor", "prefix": "T"},
	"T08": {"name": "Security Central (Workbench & Controls)", "floor": "1st Floor", "prefix": "T", "room_id": "t08_security"},
	"T09": {"name": "Receiving Zone (integrated with T07)", "floor": "1st Floor", "prefix": "T", "integrated_with": "T07", "room_id": "t09_receiving"},
	"T10": {"name": "Vertical Vestibule", "floor": "1st Floor", "prefix": "T"},
	"T11": {"name": "Operational Office", "floor": "1st Floor", "prefix": "T"},
	"T13": {"name": "Restrooms", "floor": "1st Floor", "prefix": "T"},
	"T14": {"name": "Maintenance Workshop", "floor": "1st Floor", "prefix": "T", "room_id": "t14_workshop"},
	"T15": {"name": "Technical Storage", "floor": "1st Floor", "prefix": "T"},
	"T16": {"name": "Technical Circulation", "floor": "1st Floor", "prefix": "T", "room_id": "t16_service_access"},
	"S01": {"name": "Sensory Room S01 (Safe Room)", "floor": "1st Floor", "prefix": "T", "safe_room_id": "s01_sensory", "room_id": "s01_sensory"},
	# 2nd Floor (P)
	"P01": {"name": "Classroom 01 (Elisabeth)", "floor": "2nd Floor", "prefix": "P"},
	"P02": {"name": "Classroom 02", "floor": "2nd Floor", "prefix": "P"},
	"P03": {"name": "Library", "floor": "2nd Floor", "prefix": "P"},
	"P04": {"name": "Dormitory A", "floor": "2nd Floor", "prefix": "P"},
	"P05": {"name": "Central Corridor", "floor": "2nd Floor", "prefix": "P"},
	"P06": {"name": "Dormitory B", "floor": "2nd Floor", "prefix": "P"},
	"P07": {"name": "Pedagogical Directorate", "floor": "2nd Floor", "prefix": "P"},
	"P08": {"name": "School Archive", "floor": "2nd Floor", "prefix": "P"},
	"P09": {"name": "West Circulation", "floor": "2nd Floor", "prefix": "P"},
	"P10": {"name": "Teachers / Coordination", "floor": "2nd Floor", "prefix": "P"},
	"P11": {"name": "East Circulation", "floor": "2nd Floor", "prefix": "P"},
	"P12": {"name": "Medical Service", "floor": "2nd Floor", "prefix": "P"},
	"P14": {"name": "Restrooms / Lounge", "floor": "2nd Floor", "prefix": "P"},
	"P15": {"name": "Physics & Science Lab", "floor": "2nd Floor", "prefix": "P"},
	"P16": {"name": "Computer Lab", "floor": "2nd Floor", "prefix": "P"},
	"P17": {"name": "Tech Circulation", "floor": "2nd Floor", "prefix": "P"},
	"S02": {"name": "Sensory Room S02 (Safe Room)", "floor": "2nd Floor", "prefix": "P", "safe_room_id": "s02_sensory", "room_id": "s02_sensory"},
	# 3rd Floor (A) — P13 preserved as legacy code on 3rd Floor; A08 intentionally absent!
	"A01": {"name": "Executive Office", "floor": "3rd Floor", "prefix": "A", "room_id": "a01_executive"},
	"A02": {"name": "Executive Secretariat (Agatha Initial Refuge)", "floor": "3rd Floor", "prefix": "A", "room_id": "a02_secretariat"},
	"A03": {"name": "Finance", "floor": "3rd Floor", "prefix": "A", "room_id": "a03_finance"},
	"A04": {"name": "Communications (Key Cabinet)", "floor": "3rd Floor", "prefix": "A", "room_id": "a04_communications"},
	"A05": {"name": "Memorial / Gallery", "floor": "3rd Floor", "prefix": "A"},
	"A06": {"name": "Historical Archive", "floor": "3rd Floor", "prefix": "A", "closed_in_v09": true},
	"A07": {"name": "Pantry / Restrooms", "floor": "3rd Floor", "prefix": "A"},
	"A09": {"name": "Administrative Circulation", "floor": "3rd Floor", "prefix": "A", "room_id": "a09_admin_hall"},
	"P13": {"name": "Meeting Room", "floor": "3rd Floor", "prefix": "A", "legacy_code": true, "room_id": "p13_meeting"},
	# Basement (B)
	"B01": {"name": "Technical Corridor (Basement)", "floor": "Basement", "prefix": "B", "room_id": "b01_corridor"},
	"B02": {"name": "Server Room", "floor": "Basement", "prefix": "B", "room_id": "b02_servers"},
	"B03": {"name": "Electrical Central", "floor": "Basement", "prefix": "B", "room_id": "b03_electrical"},
	"B04": {"name": "Machine Room / Generators (2nd Boss Arena)", "floor": "Basement", "prefix": "B", "room_id": "b04_generators"},
	"B05": {"name": "Laundry / Linen Room", "floor": "Basement", "prefix": "B", "room_id": "b05_laundry"},
	"B06": {"name": "Basement Storage (Emergency Crank)", "floor": "Basement", "prefix": "B", "room_id": "b06_storage"},
	# Rooftop (R)
	"R01": {"name": "Main Rooftop", "floor": "Rooftop", "prefix": "R"},
	"R02": {"name": "Skylight Axis", "floor": "Rooftop", "prefix": "R"},
	"R03": {"name": "Machine House (SP05)", "floor": "Rooftop", "prefix": "R"},
	# Exterior (X) — Adendo §5: X06 + support is a single logical sector with 2 doors (T09 & T16)
	"X01": {"name": "Parking", "floor": "Exterior", "prefix": "X"},
	"X02": {"name": "East Entrance Exterior", "floor": "Exterior", "prefix": "X"},
	"X03": {"name": "Front Courtyard (Obstructed)", "floor": "Exterior", "prefix": "X"},
	"X04": {"name": "Alleyway", "floor": "Exterior", "prefix": "X"},
	"X05": {"name": "Side Garden", "floor": "Exterior", "prefix": "X"},
	"X06": {"name": "Service Yard & Support (Single Logical Sector)", "floor": "Exterior", "prefix": "X", "single_logical_sector": true, "entry_portals": ["t09_x06", "t16_x06"], "lateral_link": "x06_an01", "room_id": "x06_service_exterior"},
	"X07": {"name": "Guardhouse Exterior", "floor": "Exterior", "prefix": "X"},
	"S03": {"name": "Guardhouse Safe Room S03", "floor": "Exterior", "prefix": "X", "safe_room_id": "s03_guardhouse"},
	# Professional Annex (AN) — West side per Adendo §5 / CF09-12
	"AN01": {"name": "Annex Reception & Coordination", "floor": "Professional Annex", "prefix": "AN", "side": "west", "room_id": "an01_reception"},
	"AN02": {"name": "Theoretical Training", "floor": "Professional Annex", "prefix": "AN", "side": "west", "room_id": "an02_training"},
	"AN03": {"name": "Vocational Workshop", "floor": "Professional Annex", "prefix": "AN", "side": "west", "room_id": "an03_workshop"},
	"AN04": {"name": "Annex IT & Alumni Records", "floor": "Professional Annex", "prefix": "AN", "side": "west", "room_id": "an04_alumni_it"},
	"AN05": {"name": "Assessments (Nutritional & Clinical Records)", "floor": "Professional Annex", "prefix": "AN", "side": "west", "room_id": "an05_assessments"},
	"AN06": {"name": "Annex Storage & Support", "floor": "Professional Annex", "prefix": "AN", "side": "west", "room_id": "an06_storage"},
	# Vertical Axes
	"EL01": {"name": "Elevator EL01", "floor": "Vertical", "prefix": "EL", "allowed_floors": ["1st Floor", "2nd Floor", "3rd Floor"]},
	"E01": {"name": "Main Stairway E01", "floor": "Vertical", "prefix": "E", "links_basement_to_1st": true},
}


static func has_room(room_id: String) -> bool:
	return ROOM_META.has(room_id)


static func get_floor_display_name(prefix: String) -> String:
	return str(FLOOR_ALIASES.get(prefix, ""))


static func get_plan_code_for_room(room_id: String) -> String:
	return str(ROOM_ID_TO_PLAN_CODE.get(room_id, ""))


static func is_reserved_plan_code(code: String) -> bool:
	return RESERVED_UNASSIGNED_PLAN_CODES.has(code)


static func is_valid_plan_room(code: String) -> bool:
	if is_reserved_plan_code(code):
		return false
	return PLAN_CODE_REGISTRY.has(code)


static func get_plan_code_info(code: String) -> Dictionary:
	if is_valid_plan_room(code):
		return (PLAN_CODE_REGISTRY[code] as Dictionary).duplicate(true)
	return {}


static func get_el01_allowed_floors() -> Array[String]:
	return EL01_ALLOWED_FLOORS.duplicate()


static func can_el01_stop_at(floor_name: String) -> bool:
	return EL01_ALLOWED_FLOORS.has(floor_name)


static func is_ma_no_spawn_room(room_data: Dictionary) -> bool:
	if room_data.is_empty():
		return false
	if room_data.has("allow_auto_spawn") and not bool(room_data["allow_auto_spawn"]):
		return true
	var ma_mode: String = str(room_data.get("ma_mode", "none"))
	return ma_mode != "" and ma_mode != "none" and not bool(room_data.get("allow_auto_spawn", false))


static func get_room(room_id: String) -> Dictionary:
	if not ROOM_META.has(room_id):
		push_error("RoomDatabase: unknown room_id '%s'" % room_id)
		return {}
	var safe_id: String = room_id
	var json_path: String = "res://assets/rooms/dados/%s.json" % safe_id
	var data: Dictionary = {}
	if FileAccess.file_exists(json_path):
		var f := FileAccess.open(json_path, FileAccess.READ)
		if f != null:
			var parsed: Variant = JSON.parse_string(f.get_as_text())
			f.close()
			if parsed is Dictionary:
				data = (parsed as Dictionary).duplicate(true)

	var meta: Dictionary = ROOM_META[safe_id] as Dictionary
	data["id"] = safe_id
	data["title"] = str(meta["title"])
	data["intro_dialogue"] = str(meta["intro_dialogue"])
	data["ambient_color"] = meta["ambient_color"]

	# Normalize asset paths to res://assets/rooms/... (greybox rooms synthesize mask & blueprint procedurally)
	if bool(data.get("greybox", false)):
		data["bg_path"] = ""
		data["collision_path"] = ""
	else:
		var bg_rel: String = str(data.get("fundo", "fundos/%s_bg.png" % safe_id))
		var col_rel: String = str(data.get("colisao_mascara", "colisao/%s_colisao.png" % safe_id))
		data["bg_path"] = "res://assets/rooms/%s" % bg_rel
		data["collision_path"] = "res://assets/rooms/%s" % col_rel

	# Enrich items with reward quantities & highlight colors
	var items_arr: Array = data.get("itens", []) as Array
	for item_v in items_arr:
		if item_v is Dictionary:
			var it: Dictionary = item_v as Dictionary
			var iid: String = str(it.get("id", ""))
			if ITEM_REWARDS.has(iid):
				var rew: Dictionary = ITEM_REWARDS[iid] as Dictionary
				for rk in rew.keys():
					if not it.has(rk):
						it[rk] = rew[rk]

	return data


static func get_dialogue(dialogue_id: String) -> Array[Dictionary]:
	match dialogue_id:
		"intro_gala":
			return [
				{
					"speaker": "Elisabeth Shelley",
					"text": "O que aconteceu aqui...? Num segundo estávamos brindando pela ONG Children First, no outro... as pessoas começaram a se deformar.",
					"show_bust": true,
				},
				{
					"speaker": "Elisabeth Shelley",
					"text": "Aquele estranho me tirou da emboscada e deixou esta pistola... Preciso atravessar o Salão de Gala para chegar aos corredores de saída.",
					"show_bust": true,
				},
			]
		"note_stranger":
			return [
				{
					"speaker": "Bilhete do Desconhecido",
					"text": "\"Elisabeth, as portas do Hall Principal foram seladas — encontre o Keycard de Evacuação no Corredor Leste.\"",
					"show_bust": false,
				},
				{
					"speaker": "Elisabeth Shelley",
					"text": "Seja quem for, ele sabe o que está causando isso. Vou pegar o Keycard no Corredor Leste!",
					"show_bust": true,
				},
			]
		"enter_corridor":
			return [
				{
					"speaker": "Elisabeth Shelley",
					"text": "O Corredor Leste está quase sem energia... A porta do Hall Principal fica ao norte, mas o leitor exige um Keycard.",
					"show_bust": true,
				},
			]
		"keycard_found":
			return [
				{
					"speaker": "Elisabeth Shelley",
					"text": "Consegui o Keycard de Evacuação! Agora posso destrancar a porta norte para o Hall Principal.",
					"show_bust": true,
				},
			]
		"boss_intro":
			return [
				{
					"speaker": "Elisabeth Shelley",
					"text": "A saída está logo ali... mas aquela coisa gigante está bloqueando o Hall Principal!",
					"show_bust": true,
				},
				{
					"speaker": "Alerta de Segurança",
					"text": "ANOMALIA CLASSE OMEGA DETECTADA: MUTANTE ALFA (ORGANISMUS PRIMUS). Prepare sua esfera tática ATB!",
					"show_bust": false,
				},
			]
		"prologue_victory":
			return [
				{
					"speaker": "Elisabeth Shelley",
					"text": "Acabou... o Organismo Alfa caiu. Mas esse surto não pode ter começado só aqui na ONG Children First...",
					"show_bust": true,
				},
				{
					"speaker": "Elisabeth Shelley",
					"text": "Preciso sair deste prédio agora e descobrir quem era aquele desconhecido.",
					"show_bust": true,
				},
			]
		"doc_b02_intranet":
			return [
				{
					"speaker": "Terminal de Servidores (B02)",
					"text": "Rede institucional interna ativa em modo isolado. Link externo indisponível — a ampliação energética não restabelece conexão com a cidade.",
					"show_bust": false,
				},
			]
		"doc_b03_panels":
			return [
				{
					"speaker": "Central Elétrica (B03)",
					"text": "Painéis de distribuição integrados. Para ampliar a energia para T08, A04 e televisores internos, reative os geradores principais em B04. Saídas externas e EL01 permanecem sob protocolos independentes.",
					"show_bust": false,
				},
			]
		"doc_b05_laundry":
			return [
				{
					"speaker": "Registros da Lavanderia (B05)",
					"text": "Etiquetas de uniformes e lotes internos da ONG Children First e prestadores da Aurelia Services. Antecedentes arquivados para revisão documental.",
					"show_bust": false,
				},
			]
		"a04_tv_broadcast":
			return [
				{
					"speaker": "Transmissão Local (TV — A04)",
					"text": "Sinal aberto recebido por antena interna (independe da rede externa). Noticiário noturno segue sem alertas de evacuação na cidade.",
					"show_bust": false,
				},
			]
		"agatha_p13_meeting_direct":
			return [
				{
					"speaker": "Agatha",
					"text": "Elisabeth?! Eu ouvi sua voz do outro lado da secretaria (A02) e criei coragem para destrancar por dentro!",
					"show_bust": false,
				},
				{
					"speaker": "Agatha",
					"text": "Fique com meu Cartão de Acesso Administrativo — ele libera A01, A03 e o elevador EL01 agora que a energia voltou. O Arquivo Histórico (A06) continua bloqueado.",
					"show_bust": false,
				},
			]
		"agatha_p13_meeting_t08":
			return [
				{
					"speaker": "Agatha",
					"text": "Elisabeth! Reconheci sua voz em P13 e saí da secretaria (A02). Você já passou pela Central de Segurança (T08)?",
					"show_bust": false,
				},
				{
					"speaker": "Agatha",
					"text": "Tome meu Cartão de Acesso Administrativo — ele autoriza A01, A03 e o elevador EL01 sob energia ampliada. O Arquivo Histórico (A06) não responde ao meu cartão.",
					"show_bust": false,
				},
			]
		"agatha_arrived_s01":
			return [
				{
					"speaker": "Agatha",
					"text": "Chegamos à Sala Sensorial do 1st Floor (S01). Laura e Emilly já estão abrigadas aqui — vou permanecer segura com elas.",
					"show_bust": false,
				},
			]
		"agatha_arrived_s02":
			return [
				{
					"speaker": "Agatha",
					"text": "Chegamos à Sala Sensorial do 2nd Floor (S02). Vou ficar abrigada perto do setor médico enquanto você continua.",
					"show_bust": false,
				},
			]
		"doc_a03_finance":
			return [
				{
					"speaker": "Registros Financeiros (A03)",
					"text": "Planilhas de financiamento da Children First mantidas pela Aurelia Services e repasses ligados à Wanley & Partners (leitura opcional para Elisabeth).",
					"show_bust": false,
				},
			]
		"doc_p13_sheldon":
			return [
				{
					"speaker": "Pauta de Reunião (P13)",
					"text": "Anotações administrativas de Sheldon sobre cronogramas internos e revisões institucionais.",
					"show_bust": false,
				},
			]
		"doc_a01_orbital_clues":
			return [
				{
					"speaker": "Anotações Astronômicas (A01)",
					"text": "Registro de períodos orbitais: do mais curto ao mais longo — Mercúrio (88 dias), Vênus (225 dias), Marte (687 dias), Saturno (29,5 anos).",
					"show_bust": false,
				},
			]
		"s02_anthony_scene82":
			return [
				{
					"speaker": "Elisabeth Shelley",
					"text": "A estação de purga em S02 está pronta. Quando voltarmos do anexo com mais dados, vamos descobrir se ela serve para você também.",
					"show_bust": true,
				},
				{
					"speaker": "Anthony",
					"text": "— Espero que sim. Mas precisamos ter certeza de que funcionará no meu caso.",
					"show_bust": false,
				},
			]
		"felix_a03_shipment_ref":
			return [
				{
					"speaker": "Felix",
					"text": "Referência EM-17 registrada no financeiro... A guia correspondente deve estar na sala da diretoria (A01).",
					"show_bust": false,
				},
			]
		"felix_a01_manifest_collected":
			return [
				{
					"speaker": "Felix",
					"text": "Equipment Manifest (ref. EM-17) conferido. Preciso sair daqui antes que o corredor feche.",
					"show_bust": false,
				},
			]
		"felix_pursuer_intro":
			return [
				{
					"speaker": "Felix",
					"text": "Droga — algo bloqueou o corredor! Não tenho como enfrentar isso, preciso descer pela escada de serviço!",
					"show_bust": false,
				},
			]
		"felix_trapped_b01":
			return [
				{
					"speaker": "Felix",
					"text": "Sem saída no subsolo... Se alguém olhar as câmeras da Central de Segurança (T08), vai ver que fiquei preso aqui.",
					"show_bust": false,
				},
			]
		"boss3_felix_rescue_dialogue":
			return [
				{
					"speaker": "Felix",
					"text": "Você chegou bem na hora... Se demorasse mais um minuto, eu não teria saída aqui embaixo.",
					"show_bust": false,
				},
				{
					"speaker": "Felix",
					"text": "Aquele equipamento ainda está funcionando bem?",
					"show_bust": false,
				},
				{
					"speaker": "Elisabeth Shelley",
					"text": "Ainda está aguentando. Precisamos encontrar uma forma de sair deste bloco e ajudar os outros.",
					"show_bust": true,
				},
				{
					"speaker": "Felix",
					"text": "Vou verificar a passagem acima e ver se o acesso ao corredor principal já está limpo. Nos falamos lá em cima.",
					"show_bust": false,
				},
			]
		"doc_service_access_card_pickup":
			return [
				{
					"speaker": "Cartão de Acesso de Serviço",
					"text": "Um cartão magnético de serviço encontrado no chão próximo ao corpo abatido. Autoriza somente as passagens externas de serviço (T09–X06 e T16–X06); o confinamento principal continua ativo.",
					"show_bust": false,
				},
			]
		"doc_an04_alumni_records":
			return [
				{
					"speaker": "Registros de Egressos (AN04)",
					"text": "Planilhas de acompanhamento longitudinal da Wanley & Partners cruzando antigos acolhidos adultos com protocolos nutricionais contínuos.",
					"show_bust": false,
				},
			]
		"doc_an05_nutritional_records":
			return [
				{
					"speaker": "Fichas de Monitoramento Nutricional (AN05)",
					"text": "Séries fisiológicas e relatórios dietéticos periódicos arquivados no Anexo Profissional. A coleta de amostras precedeu a noite da festa.",
					"show_bust": false,
				},
			]
		"an06_scene93_cutoff_dialogue":
			return [
				{
					"speaker": "Elisabeth Shelley",
					"text": "Esses registros mudam tudo o que sabíamos sobre a Children First... [Fim do recorte de implementação v0.9 — Cena 93].",
					"show_bust": true,
				},
			]
		_:
			return []
