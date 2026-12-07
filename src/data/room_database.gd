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


static func has_room(room_id: String) -> bool:
	return ROOM_META.has(room_id)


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

	# Normalize asset paths to res://assets/rooms/...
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
		_:
			return []
