extends Node

## Global state manager for Elisabeth Shelley (Battery Thermodynamics, Manna Contamination, Inventory, Modificação, Status Timers, Save v3).

const SAVE_PATH: String = "user://bio_crisis_save_1.json"
const SAVE_TMP_PATH: String = "user://bio_crisis_save_1.json.tmp"
const SAVE_BAK_PATH: String = "user://bio_crisis_save_1.json.bak"
const AUTOSAVE_PATH: String = "user://bio_crisis_autosave.json"
const SAVE_MIN_VERSION: int = SaveService.MIN_VERSION
const SAVE_CURRENT_VERSION: int = SaveService.CURRENT_VERSION

## T-00: tests set these to isolated user:// paths so the player's real saves are never touched.
var save_path_override: String = ""
var autosave_path_override: String = ""

## REV 1.1: Explicit separation between prototype/debug mode (D-A5) and campaign contract.
var campaign_mode: bool = false
var debug_workbench_override: bool = true

var level: int = 1
var exp: int = 0
var exp_to_next: int = 3
var hp: int = 445
var max_hp: int = 445
var battery: float = 100.0
var max_battery: float = 100.0
var base_attack: int = 25
var bp: int = 0
var play_time_seconds: float = 0.0

## REV 1.1 (TS-01): Tiered Medkits S / M / L (30% / 60% / 100%); legacy `medkits` stays synced as total.
var medkits_s: int = 2
var medkits_m: int = 1
var medkits_l: int = 0
var medkits: int = 3
var battery_cells: int = 2
var veggie_extracts: int = 2
var purge_cartridges: int = 2
var tools: int = 2
var super_tools: int = 1
var cryo_pulse_level: int = 1

## Manna Bacterial Contamination System (0% = Clean -> 100% = Irreversible Deformation)
var infection: float = 0.0
var infection_pause_timer: float = 0.0
var veggie_slow_timer: float = 0.0
var _infection_drain_accum: float = 0.0
var _manna_stage_announced: int = 0
var _hud_sync_accum: float = 0.0
var _safe_heal_accum: float = 0.0
var last_end_reason: String = ""
var dialogue_close_grace_timer: float = 0.0
var last_damage_taken_sec: float = -999.0

var ammo_by_caliber: Dictionary = {
	"9mm": 120,
	"12G": 24,
	"5.56mm": 90,
}

## Special Ammo Reserve Pool by exact ammo_id
var ammo_by_type: Dictionary = {
	"9mm_pb": 120,
	"9mm_hydra": 36,
	"9mm_spartan": 24,
	"12g_buckshot": 24,
	"12g_firefly": 12,
	"12g_rslug": 10,
	"556_nato": 90,
	"556_ap": 32,
}

## Real-Time Combat Timers & Cryo Belt Thermodynamics
var weapon_cooldown: float = 0.0
var weapon_cooldown_max: float = 0.55
var weapon_cooldowns_by_id: Dictionary = {}
var attachment_cooldown: float = 0.0
var focus_charge: float = 100.0
var laser_crit_ready: bool = false

## Real-Time Reload Under Pressure (canceled if hit!)
var is_reloading: bool = false
var reload_timer: float = 0.0
var reload_duration: float = 1.35
var pending_reload_ammo_type: String = ""

## Cryo Belt Thermodynamics (HEAT & OVERHEAT)
var battery_heat: float = 0.0
var battery_overheat_timer: float = 0.0

var poison_timer: float = 0.0
var darkness_timer: float = 0.0
var stiff_timer: float = 0.0
var _poison_accum: float = 0.0

var selected_boss_part: String = "body" # "arms", "body", "core"

## Derived runtime service/location state (NEVER serialized as remote-unlock flags — TS-02, TS-03, TS-05)
var in_safe_room: bool = false
var active_safe_room_rect: Rect2 = Rect2()
var active_safe_room_id: String = ""
var _autosaved_safe_room_id: String = ""
var active_save_terminal_id: String = ""
var active_purge_station_id: String = ""
var active_workbench_station_id: String = ""
var is_menu_open: bool = false
var is_dialogue_open: bool = false
var is_game_over: bool = false
var is_victory: bool = false
var crt_enabled: bool = true

var current_room_id: String = "gala_hall"
var saved_player_pos: Vector2 = Vector2(-1, -1)
var pending_load_from_save: bool = false
var pending_load_slot: String = "manual" # "manual" or "autosave"
var has_keycard: bool = false
var gala_south_door_unlocked: bool = false
var collected_pickups: Dictionary = {}
var defeated_enemy_keys: Dictionary = {}
var triggered_hazards: Dictionary = {}
var seen_dialogues: Dictionary = {}
var world_state: WorldState = WorldState.new()

## J09-05 [A]/[B]: Transient Felix chase timer & volatile in-memory Prototype [B] session checkpoints.
## NEVER persisted to manual/autosave disk files; capture ALWAYS triggers standard Game Over [A].
var pursuer_delay_timer: float = 0.0
var chase_session_checkpoints_enabled: bool = true
var _chase_session_checkpoints: Array[Dictionary] = []
var _preserve_chase_checkpoints_on_reset: bool = false

## REV 1.1 (SR-07 / A16 / A27): Alpha Mutant at Children First is NEVER the First Boss that unlocks T08.
const FIRST_BOSS_EXCLUDED_IDS: Array[String] = ["cf_main_hall_alpha_01", "main_hall_boss", "alpha_mutant"]

var virtual_move_vector: Vector2 = Vector2.ZERO

var weapons: Array[WeaponData] = []
var equipped_weapon_index: int = 0
var armors: Array[ArmorData] = []
var equipped_armor_index: int = 0
var bestiary_kills: Dictionary = {}
## Hidden organic weapon familiarity (0.0 = inexperienced -> 1.0 = steady handling). Never shown as a bar/number.
var weapon_familiarity: Dictionary = {}

## REV 1.1 (TS-06 / L3): Historical index order preserved strictly for debug switcher & legacy migration.
## In campaign mode, ONLY "elisabeth" and "felix" are playable (each with isolated individual state).
const PLAYABLE_CHARACTERS: Array[Dictionary] = [
	{
		"id": "elisabeth",
		"name": "Elisabeth Shelley",
		"short_name": "ELISABETH",
		"role": "ENGLISH TEACHER",
		"atlas_id": "elisabeth",
		"fallback_walk": "res://assets/legacy/elisabeth/elisabeth_sheet.png",
		"fallback_scale": 0.813,
		"scale": 0.48,
	},
	{
		"id": "agatha",
		"name": "Agatha",
		"short_name": "AGATHA",
		"role": "SURVIVOR (DEBUG)",
		"atlas_id": "agatha",
		"scale": 0.48,
	},
	{
		"id": "felix",
		"name": "Felix",
		"short_name": "FELIX",
		"role": "COPROTAGONIST",
		"atlas_id": "felix",
		"scale": 0.49,
	},
	{
		"id": "lucia",
		"name": "Lucia",
		"short_name": "LUCIA",
		"role": "SURVIVOR (DEBUG)",
		"atlas_id": "lucia",
		"scale": 0.48,
	},
	{
		"id": "emilly",
		"name": "Emilly",
		"short_name": "EMILLY",
		"role": "SURVIVOR (DEBUG)",
		"atlas_id": "emilly",
		"scale": 0.48,
	},
]
var active_character_index: int = 0
var active_character_id: String = "elisabeth"
var character_profiles: Dictionary = {}
var active_credentials: Dictionary = {}
var active_key_items: Dictionary = {}

const EXP_CHART: Dictionary = {
	1: 3, 2: 8, 3: 19, 4: 28, 5: 45, 6: 70, 7: 105, 8: 150, 9: 210, 10: 290,
	11: 390, 12: 520, 13: 680, 14: 870, 15: 1100
}


const BALANCE_PATH: String = "res://src/data/combat_balance.json"
var balance_config: Dictionary = {}


func _ready() -> void:
	load_balance_config()
	reset_run()


func load_balance_config() -> void:
	if not FileAccess.file_exists(BALANCE_PATH):
		balance_config = {}
		return
	var f: FileAccess = FileAccess.open(BALANCE_PATH, FileAccess.READ)
	if f == null:
		balance_config = {}
		return
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	f.close()
	if typeof(parsed) == TYPE_DICTIONARY:
		balance_config = parsed as Dictionary
	else:
		balance_config = {}


func get_balance(section: String, key: String, fallback: float) -> float:
	if balance_config.has(section):
		var sec: Variant = balance_config[section]
		if typeof(sec) == TYPE_DICTIONARY and (sec as Dictionary).has(key):
			return float((sec as Dictionary)[key])
	return fallback


func get_balance_bool(section: String, key: String, fallback: bool) -> bool:
	if balance_config.has(section):
		var sec: Variant = balance_config[section]
		if typeof(sec) == TYPE_DICTIONARY and (sec as Dictionary).has(key):
			var v: Variant = (sec as Dictionary)[key]
			if typeof(v) == TYPE_BOOL:
				return bool(v)
			if typeof(v) == TYPE_INT or typeof(v) == TYPE_FLOAT:
				return float(v) != 0.0
	return fallback


func reset_run(start_in_campaign_mode: bool = false) -> void:
	campaign_mode = start_in_campaign_mode
	debug_workbench_override = not start_in_campaign_mode
	active_character_index = 0
	active_character_id = "elisabeth"
	character_profiles = {}

	weapons = BioDatabase.create_starter_weapons()
	armors = BioDatabase.create_starter_armors()
	equipped_weapon_index = 1 if weapons.size() > 1 else 0
	equipped_armor_index = 0

	level = 1
	exp = 0
	exp_to_next = get_exp_for_next_level(level)
	max_hp = get_hp_for_level(level) + get_equipped_armor().hp_bonus
	hp = max_hp
	max_battery = 100.0
	battery = max_battery
	base_attack = 25
	bp = 0
	play_time_seconds = 0.0
	if campaign_mode:
		medkits_s = 0
		medkits_m = 0
		medkits_l = 0
	else:
		medkits_s = 2
		medkits_m = 1
		medkits_l = 0
	_sync_legacy_medkit_total()
	battery_cells = 2
	veggie_extracts = 2
	purge_cartridges = 2
	tools = 2
	super_tools = 1
	cryo_pulse_level = 1
	infection = 0.0
	infection_pause_timer = 0.0
	veggie_slow_timer = 0.0
	_infection_drain_accum = 0.0
	_manna_stage_announced = 0
	_hud_sync_accum = 0.0
	dialogue_close_grace_timer = 0.0
	last_damage_taken_sec = -999.0
	ammo_by_type = {
		"9mm_pb": int(round(get_balance("prologue_ammo", "start_9mm_pb", 15.0))),
		"9mm_hydra": int(round(get_balance("prologue_ammo", "start_9mm_hydra", 6.0))),
		"9mm_spartan": int(round(get_balance("prologue_ammo", "start_9mm_spartan", 0.0))),
		"12g_buckshot": int(round(get_balance("prologue_ammo", "start_12g_buckshot", 6.0))),
		"12g_firefly": int(round(get_balance("prologue_ammo", "start_12g_firefly", 0.0))),
		"12g_rslug": int(round(get_balance("prologue_ammo", "start_12g_rslug", 0.0))),
		"556_nato": int(round(get_balance("prologue_ammo", "start_556_nato", 0.0))),
		"556_ap": int(round(get_balance("prologue_ammo", "start_556_ap", 0.0))),
	}
	_sync_caliber_totals_from_types()
	bestiary_kills = {}
	weapon_familiarity = {}

	weapon_cooldown = 0.0
	weapon_cooldown_max = 0.55
	weapon_cooldowns_by_id = {}
	attachment_cooldown = 0.0
	focus_charge = 100.0
	laser_crit_ready = false
	is_reloading = false
	reload_timer = 0.0
	reload_duration = 1.35
	pending_reload_ammo_type = ""
	battery_heat = 0.0
	battery_overheat_timer = 0.0

	poison_timer = 0.0
	darkness_timer = 0.0
	stiff_timer = 0.0
	_poison_accum = 0.0
	selected_boss_part = "body"
	in_safe_room = false
	active_safe_room_rect = Rect2()
	active_safe_room_id = ""
	_autosaved_safe_room_id = ""
	active_save_terminal_id = ""
	active_purge_station_id = ""
	active_workbench_station_id = ""
	is_menu_open = false
	is_dialogue_open = false
	is_game_over = false
	last_end_reason = ""
	_safe_heal_accum = 0.0
	is_victory = false
	pursuer_delay_timer = 0.0
	if not _preserve_chase_checkpoints_on_reset:
		_chase_session_checkpoints.clear()
	current_room_id = "gala_hall"
	saved_player_pos = Vector2(-1, -1)
	pending_load_slot = "manual"
	has_keycard = false
	active_credentials = {}
	active_key_items = {}
	gala_south_door_unlocked = false
	collected_pickups = {}
	defeated_enemy_keys = {}
	triggered_hazards = {}
	seen_dialogues = {}
	world_state.reset()
	virtual_move_vector = Vector2.ZERO
	EventBus.player_stats_changed.emit()


func mark_enemy_defeated(entity_id: String) -> bool:
	var cid: String = WorldState.resolve_canonical_id(entity_id)
	var first_grant: bool = world_state.mark_enemy_defeated(cid)
	if cid != "":
		defeated_enemy_keys[cid] = true
	if entity_id != "" and entity_id != cid:
		defeated_enemy_keys[entity_id] = true
	var leg: String = WorldState.get_legacy_alias_for(cid)
	if leg != "":
		defeated_enemy_keys[leg] = true
	if cid == "cf_b04_gen_boss_01":
		set_story_flag("generator_boss_defeated")
	elif cid == PURSUER_ENEMY_ID:
		set_story_flag("third_boss_defeated")
		clear_story_flag("felix_rescue_active")
		clear_story_flag("objective_save_felix_active")
	return first_grant


func is_enemy_defeated(entity_id: String) -> bool:
	if entity_id == "":
		return false
	var cid: String = WorldState.resolve_canonical_id(entity_id)
	if world_state.is_enemy_defeated(cid):
		return true
	if bool(defeated_enemy_keys.get(entity_id, false)) or bool(defeated_enemy_keys.get(cid, false)):
		return true
	var leg: String = WorldState.get_legacy_alias_for(cid)
	return leg != "" and bool(defeated_enemy_keys.get(leg, false))


func set_story_flag(flag_id: String) -> bool:
	return world_state.set_story_flag(flag_id)


func has_story_flag(flag_id: String) -> bool:
	return world_state.has_story_flag(flag_id)


func clear_story_flag(flag_id: String) -> void:
	world_state.clear_story_flag(flag_id)


func unlock_document(doc_id: String) -> bool:
	return world_state.unlock_document(doc_id)


func has_document(doc_id: String) -> bool:
	return world_state.has_document(doc_id)



func _sync_caliber_totals_from_types() -> void:
	ammo_by_caliber["9mm"] = int(ammo_by_type.get("9mm_pb", 0)) + int(ammo_by_type.get("9mm_hydra", 0)) + int(ammo_by_type.get("9mm_spartan", 0))
	ammo_by_caliber["12G"] = int(ammo_by_type.get("12g_buckshot", 0)) + int(ammo_by_type.get("12g_firefly", 0)) + int(ammo_by_type.get("12g_rslug", 0))
	ammo_by_caliber["5.56mm"] = int(ammo_by_type.get("556_nato", 0)) + int(ammo_by_type.get("556_ap", 0))


func is_world_paused() -> bool:
	return is_menu_open or is_dialogue_open or is_game_over or is_victory


func get_equipped_weapon() -> WeaponData:
	if weapons.is_empty():
		weapons = BioDatabase.create_starter_weapons()
	equipped_weapon_index = clampi(equipped_weapon_index, 0, weapons.size() - 1)
	var w: WeaponData = weapons[equipped_weapon_index]
	if not w.is_melee and (w.loaded_ammo_type == "" or not BioDatabase.AMMO_CATALOG.has(w.loaded_ammo_type)):
		var order: Array = BioDatabase.CALIBER_AMMO_ORDER.get(w.caliber, ["9mm_pb"]) as Array
		w.loaded_ammo_type = str(order[0])
	return w


func get_equipped_armor() -> ArmorData:
	if armors.is_empty():
		armors = BioDatabase.create_starter_armors()
	equipped_armor_index = clampi(equipped_armor_index, 0, armors.size() - 1)
	return armors[equipped_armor_index]


## J09-05 (§5 / J09-T09): Felix does NOT wear the Cryo Belt and does NOT use firearms in his segments.
## Never implies immunity; simply reflects individual profile loadout without leaking secrets.
func has_cryo_belt_equipped(char_id: String = "") -> bool:
	var cid: String = _resolve_actor_id(char_id)
	return cid != "felix"


func can_use_firearms(char_id: String = "") -> bool:
	var cid: String = _resolve_actor_id(char_id)
	return cid != "felix"


func equip_weapon(index: int) -> void:
	if index < 0 or index >= weapons.size():
		return
	if not can_use_firearms() and not weapons[index].is_melee:
		EventBus.toast_message.emit("Felix não porta armas de fogo neste segmento.", Color(0.82, 0.88, 0.96))
		return
	var prev_idx: int = equipped_weapon_index
	if prev_idx >= 0 and prev_idx < weapons.size() and weapon_cooldown > 0.0:
		var prev_w: WeaponData = weapons[prev_idx]
		weapon_cooldowns_by_id[prev_w.id] = maxf(float(weapon_cooldowns_by_id.get(prev_w.id, 0.0)), weapon_cooldown)
	if is_reloading:
		is_reloading = false
		reload_timer = 0.0
		pending_reload_ammo_type = ""
	equipped_weapon_index = index
	var w: WeaponData = get_equipped_weapon()
	if index != prev_idx:
		var cls_k: String = get_weapon_class_key(w)
		var swap_ready: float = get_balance("weapon_cooldowns", "swap_heavy_ready_sec", 0.38) if (cls_k == "shotgun" or cls_k == "rifle") else get_balance("weapon_cooldowns", "swap_light_ready_sec", 0.20)
		if w.is_melee:
			swap_ready = 0.12
		var stored_cd: float = float(weapon_cooldowns_by_id.get(w.id, 0.0))
		weapon_cooldown = maxf(stored_cd, swap_ready)
		weapon_cooldown_max = maxf(0.20, weapon_cooldown)
	var ammo_info: Dictionary = BioDatabase.get_ammo_info(w.loaded_ammo_type)
	var att_info: Dictionary = BioDatabase.get_attachment_info(w.attachment_id)
	if w.perks.has("quickdraw"):
		focus_charge = 100.0
	EventBus.toast_message.emit(
		"Arma: %s | Mun: %s | Slot: %s" % [w.display_name, str(ammo_info.get("name", w.caliber)), str(att_info.get("short_name", "N/A"))],
		Color(0.45, 0.9, 1.0)
	)
	EventBus.player_stats_changed.emit()


func equip_armor(index: int) -> void:
	if index < 0 or index >= armors.size():
		return
	var old_bonus: int = get_equipped_armor().hp_bonus
	equipped_armor_index = index
	var new_armor: ArmorData = get_equipped_armor()
	max_hp = maxi(100, max_hp - old_bonus + new_armor.hp_bonus)
	hp = mini(hp + maxi(0, new_armor.hp_bonus - old_bonus), max_hp)
	EventBus.toast_message.emit("Armadura equipada: %s (DEF +%d)" % [new_armor.display_name, new_armor.defense_bonus], Color(0.45, 1.0, 0.72))
	EventBus.player_stats_changed.emit()


func cycle_weapon() -> void:
	if weapons.is_empty():
		return
	if not can_use_firearms():
		EventBus.toast_message.emit("Felix não porta armas de fogo neste segmento.", Color(0.82, 0.88, 0.96))
		return
	equip_weapon((equipped_weapon_index + 1) % weapons.size())


func has_weapon_perk(perk_id: String) -> bool:
	return get_equipped_weapon().perks.has(perk_id)


func has_armor_perk(perk_id: String) -> bool:
	return get_equipped_armor().perks.has(perk_id)


func get_weapon_class_key(weapon: WeaponData) -> String:
	if weapon == null:
		return "pistol"
	if weapon.is_melee or weapon.fire_pattern == "melee":
		return "melee"
	if weapon.caliber == "12G" or weapon.fire_pattern == "spread":
		return "shotgun"
	if weapon.caliber == "5.56mm" or weapon.fire_pattern == "precision":
		return "rifle"
	if weapon.fire_pattern == "auto" or weapon.fire_pattern == "burst":
		return "smg"
	return "pistol"


func get_weapon_familiarity(weapon: WeaponData) -> float:
	var key: String = get_weapon_class_key(weapon)
	return clampf(float(weapon_familiarity.get(key, 0.0)), 0.0, 1.0)


func record_weapon_fire(weapon: WeaponData) -> void:
	var key: String = get_weapon_class_key(weapon)
	var cur: float = float(weapon_familiarity.get(key, 0.0))
	# Heavy weapons take longer to master organically (~14 shots for shotgun, ~10 for rifle/smg/pistol)
	var step: float = 0.07 if key == "shotgun" else 0.10
	weapon_familiarity[key] = clampf(cur + step, 0.0, 1.0)


func get_character_index_for_id(cid: String) -> int:
	for i in range(PLAYABLE_CHARACTERS.size()):
		if str(PLAYABLE_CHARACTERS[i].get("id", "")) == cid:
			return i
	return -1


func get_active_character() -> Dictionary:
	var idx: int = get_character_index_for_id(active_character_id)
	if idx >= 0:
		active_character_index = idx
		return PLAYABLE_CHARACTERS[idx]
	var safe_idx: int = clampi(active_character_index, 0, PLAYABLE_CHARACTERS.size() - 1)
	active_character_index = safe_idx
	active_character_id = str(PLAYABLE_CHARACTERS[safe_idx].get("id", "elisabeth"))
	return PLAYABLE_CHARACTERS[safe_idx]


func cycle_playable_character() -> Dictionary:
	# REV 1.1 (A25): Debug character switcher is strictly disabled in campaign mode.
	if campaign_mode:
		EventBus.toast_message.emit("Troca livre de personagem indisponível no modo campanha.", Color(1.0, 0.55, 0.35))
		return get_active_character()
	active_character_index = (active_character_index + 1) % PLAYABLE_CHARACTERS.size()
	var ch: Dictionary = PLAYABLE_CHARACTERS[active_character_index]
	active_character_id = str(ch.get("id", "elisabeth"))
	EventBus.player_stats_changed.emit()
	return ch


func _serialize_weapons_list(w_list: Array[WeaponData]) -> Array:
	var out: Array = []
	for w in w_list:
		var perks_arr: Array = []
		for pk in w.perks:
			perks_arr.append(str(pk))
		out.append({
			"id": w.id,
			"display_name": w.display_name,
			"caliber": w.caliber,
			"attack_bonus": w.attack_bonus,
			"range_px": w.range_px,
			"rate_of_fire": w.rate_of_fire,
			"capacity": w.capacity,
			"mag_current": w.mag_current,
			"fire_pattern": w.fire_pattern,
			"shot_interval": w.shot_interval,
			"loaded_ammo_type": w.loaded_ammo_type,
			"attachment_id": w.attachment_id,
			"supports_attachment": w.supports_attachment,
			"is_melee": w.is_melee,
			"max_perks": w.max_perks,
			"perks": perks_arr,
			"icon_path": w.icon_path,
			"description": w.description,
		})
	return out


func _deserialize_weapons_list(raw_list: Array) -> Array[WeaponData]:
	var catalog_by_id: Dictionary = BioDatabase.get_weapon_catalog_by_id()
	var loaded_weapons: Array[WeaponData] = []
	for wd in raw_list:
		if wd is Dictionary:
			var d: Dictionary = wd as Dictionary
			var wid: String = str(d.get("id", "tactical_9mm"))
			var tmpl: WeaponData = catalog_by_id.get(wid, null) as WeaponData
			var w := WeaponData.new()
			w.id = wid
			w.display_name = str(d.get("display_name", tmpl.display_name if tmpl != null else "9mm Tática"))
			w.caliber = str(d.get("caliber", tmpl.caliber if tmpl != null else "9mm"))
			w.attack_bonus = int(d.get("attack_bonus", tmpl.attack_bonus if tmpl != null else 15))
			w.range_px = float(d.get("range_px", tmpl.range_px if tmpl != null else 230.0))
			w.rate_of_fire = int(d.get("rate_of_fire", tmpl.rate_of_fire if tmpl != null else 1))
			w.capacity = int(d.get("capacity", tmpl.capacity if tmpl != null else 15))
			w.mag_current = clampi(int(d.get("mag_current", w.capacity)), 0, w.capacity)
			w.fire_pattern = str(d.get("fire_pattern", tmpl.fire_pattern if tmpl != null else "semi"))
			w.shot_interval = float(d.get("shot_interval", tmpl.shot_interval if tmpl != null else 0.14))
			w.loaded_ammo_type = str(d.get("loaded_ammo_type", tmpl.loaded_ammo_type if tmpl != null else "9mm_pb"))
			w.attachment_id = str(d.get("attachment_id", tmpl.attachment_id if tmpl != null else "strobe_light"))
			w.supports_attachment = bool(d.get("supports_attachment", tmpl.supports_attachment if tmpl != null else true))
			w.is_melee = bool(d.get("is_melee", tmpl.is_melee if tmpl != null else false))
			w.max_perks = int(d.get("max_perks", tmpl.max_perks if tmpl != null else 4))
			if d.get("perks") is Array:
				var pks := PackedStringArray()
				for pv in (d["perks"] as Array):
					pks.append(str(pv))
				w.perks = pks
			elif tmpl != null:
				w.perks = tmpl.perks.duplicate()
			w.icon_path = str(d.get("icon_path", tmpl.icon_path if tmpl != null else "res://assets/icons/Pe1_icon_inv_pistol.png"))
			w.description = str(d.get("description", tmpl.description if tmpl != null else ""))
			loaded_weapons.append(w)
	return loaded_weapons


func _serialize_armors_list(a_list: Array[ArmorData]) -> Array:
	var out: Array = []
	for a in a_list:
		var aperks_arr: Array = []
		for apk in a.perks:
			aperks_arr.append(str(apk))
		out.append({
			"id": a.id,
			"display_name": a.display_name,
			"defense_bonus": a.defense_bonus,
			"thermal_defense": a.thermal_defense,
			"hp_bonus": a.hp_bonus,
			"max_perks": a.max_perks,
			"perks": aperks_arr,
			"icon_path": a.icon_path,
			"description": a.description,
		})
	return out


func _deserialize_armors_list(raw_list: Array) -> Array[ArmorData]:
	var armor_by_id: Dictionary = BioDatabase.get_armor_catalog_by_id()
	var loaded_armors: Array[ArmorData] = []
	for ad in raw_list:
		if ad is Dictionary:
			var d: Dictionary = ad as Dictionary
			var aid: String = str(d.get("id", "gala_jacket"))
			var tmpl_a: ArmorData = armor_by_id.get(aid, null) as ArmorData
			var a := ArmorData.new()
			a.id = aid
			a.display_name = str(d.get("display_name", tmpl_a.display_name if tmpl_a != null else "Jaqueta de Gala"))
			a.defense_bonus = int(d.get("defense_bonus", tmpl_a.defense_bonus if tmpl_a != null else 6))
			a.thermal_defense = int(d.get("thermal_defense", d.get("pe_defense_bonus", tmpl_a.thermal_defense if tmpl_a != null else 4)))
			a.hp_bonus = int(d.get("hp_bonus", tmpl_a.hp_bonus if tmpl_a != null else 0))
			a.max_perks = int(d.get("max_perks", tmpl_a.max_perks if tmpl_a != null else 4))
			if d.get("perks") is Array:
				var apks := PackedStringArray()
				for apv in (d["perks"] as Array):
					apks.append(str(apv))
				a.perks = apks
			elif tmpl_a != null:
				a.perks = tmpl_a.perks.duplicate()
			a.icon_path = str(d.get("icon_path", tmpl_a.icon_path if tmpl_a != null else "res://assets/icons/Pe1_icon_inv_jacket.png"))
			a.description = str(d.get("description", tmpl_a.description if tmpl_a != null else ""))
			loaded_armors.append(a)
	return loaded_armors


func snapshot_active_character_profile(world_pos: Vector2 = Vector2(-1, -1)) -> Dictionary:
	var prof: Dictionary = {
		"id": active_character_id,
		"level": level,
		"exp": exp,
		"exp_to_next": exp_to_next,
		"hp": hp,
		"max_hp": max_hp,
		"battery": battery,
		"max_battery": max_battery,
		"base_attack": base_attack,
		"bp": bp,
		"medkits_s": medkits_s,
		"medkits_m": medkits_m,
		"medkits_l": medkits_l,
		"battery_cells": battery_cells,
		"veggie_extracts": veggie_extracts,
		"purge_cartridges": purge_cartridges,
		"tools": tools,
		"super_tools": super_tools,
		"cryo_pulse_level": cryo_pulse_level,
		"infection": infection,
		"infection_pause_timer": infection_pause_timer,
		"veggie_slow_timer": veggie_slow_timer,
		"battery_heat": battery_heat,
		"battery_overheat_timer": battery_overheat_timer,
		"ammo_by_type": ammo_by_type.duplicate(true),
		"weapons": _serialize_weapons_list(weapons),
		"armors": _serialize_armors_list(armors),
		"equipped_weapon_index": equipped_weapon_index,
		"equipped_armor_index": equipped_armor_index,
		"weapon_familiarity": weapon_familiarity.duplicate(true),
		"credentials": active_credentials.duplicate(true),
		"key_items": active_key_items.duplicate(true),
		"room_id": current_room_id,
		"pos_x": world_pos.x,
		"pos_y": world_pos.y,
	}
	character_profiles[active_character_id] = prof
	return prof


func _create_default_character_profile(char_id: String) -> Dictionary:
	var starter_w: Array[WeaponData] = BioDatabase.create_starter_weapons()
	var starter_a: Array[ArmorData] = BioDatabase.create_starter_armors()
	var base_max_hp: int = get_hp_for_level(1) + (starter_a[0].hp_bonus if not starter_a.is_empty() else 0)
	if char_id == "felix":
		base_max_hp = 400 + (starter_a[0].hp_bonus if not starter_a.is_empty() else 0)
	return {
		"id": char_id,
		"level": 1,
		"exp": 0,
		"exp_to_next": get_exp_for_next_level(1),
		"hp": base_max_hp,
		"max_hp": base_max_hp,
		"battery": 100.0,
		"max_battery": 100.0,
		"base_attack": 22 if char_id == "felix" else 25,
		"bp": 0,
		"medkits_s": 0 if campaign_mode else 1,
		"medkits_m": 0,
		"medkits_l": 0,
		"battery_cells": 0 if char_id == "felix" else 2,
		"veggie_extracts": 0 if campaign_mode else 1,
		"purge_cartridges": 0,
		"tools": 0,
		"super_tools": 0,
		"cryo_pulse_level": 1,
		"infection": 0.0,
		"infection_pause_timer": 0.0,
		"veggie_slow_timer": 0.0,
		"battery_heat": 0.0,
		"battery_overheat_timer": 0.0,
		"ammo_by_type": {
			"9mm_pb": 12 if char_id == "felix" else 15,
			"9mm_hydra": 0,
			"9mm_spartan": 0,
			"12g_buckshot": 0,
			"12g_firefly": 0,
			"12g_rslug": 0,
			"556_nato": 0,
			"556_ap": 0,
		},
		"weapons": _serialize_weapons_list(starter_w),
		"armors": _serialize_armors_list(starter_a),
		"equipped_weapon_index": 0 if char_id == "felix" else (1 if starter_w.size() > 1 else 0),
		"equipped_armor_index": 0,
		"weapon_familiarity": {},
		"credentials": {},
		"key_items": {},
		"room_id": current_room_id,
		"pos_x": -1.0,
		"pos_y": -1.0,
	}


func _apply_character_profile(prof: Dictionary) -> void:
	level = maxi(1, int(prof.get("level", 1)))
	exp = maxi(0, int(prof.get("exp", 0)))
	exp_to_next = maxi(1, int(prof.get("exp_to_next", get_exp_for_next_level(level))))
	max_hp = maxi(1, int(prof.get("max_hp", 445)))
	hp = clampi(int(prof.get("hp", max_hp)), 1, max_hp)
	max_battery = maxf(1.0, float(prof.get("max_battery", 100.0)))
	battery = clampf(float(prof.get("battery", max_battery)), 0.0, max_battery)
	base_attack = maxi(1, int(prof.get("base_attack", 25)))
	bp = maxi(0, int(prof.get("bp", 0)))
	medkits_s = maxi(0, int(prof.get("medkits_s", 0)))
	medkits_m = maxi(0, int(prof.get("medkits_m", 0)))
	medkits_l = maxi(0, int(prof.get("medkits_l", 0)))
	_sync_legacy_medkit_total()
	battery_cells = maxi(0, int(prof.get("battery_cells", 0)))
	veggie_extracts = maxi(0, int(prof.get("veggie_extracts", 0)))
	purge_cartridges = maxi(0, int(prof.get("purge_cartridges", 0)))
	tools = maxi(0, int(prof.get("tools", 0)))
	super_tools = maxi(0, int(prof.get("super_tools", 0)))
	cryo_pulse_level = maxi(1, int(prof.get("cryo_pulse_level", 1)))
	infection = clampf(float(prof.get("infection", 0.0)), 0.0, 99.0)
	infection_pause_timer = maxf(0.0, float(prof.get("infection_pause_timer", 0.0)))
	veggie_slow_timer = maxf(0.0, float(prof.get("veggie_slow_timer", 0.0)))
	battery_heat = clampf(float(prof.get("battery_heat", 0.0)), 0.0, 100.0)
	battery_overheat_timer = maxf(0.0, float(prof.get("battery_overheat_timer", 0.0)))
	if prof.get("ammo_by_type") is Dictionary:
		ammo_by_type = (prof["ammo_by_type"] as Dictionary).duplicate(true)
	_sync_caliber_totals_from_types()
	if prof.get("weapons") is Array:
		var loaded_w: Array[WeaponData] = _deserialize_weapons_list(prof["weapons"] as Array)
		if not loaded_w.is_empty():
			weapons = loaded_w
	if prof.get("armors") is Array:
		var loaded_a: Array[ArmorData] = _deserialize_armors_list(prof["armors"] as Array)
		if not loaded_a.is_empty():
			armors = loaded_a
	equipped_weapon_index = clampi(int(prof.get("equipped_weapon_index", 0)), 0, maxi(0, weapons.size() - 1))
	equipped_armor_index = clampi(int(prof.get("equipped_armor_index", 0)), 0, maxi(0, armors.size() - 1))
	if prof.get("weapon_familiarity") is Dictionary:
		weapon_familiarity = (prof["weapon_familiarity"] as Dictionary).duplicate(true)
	else:
		weapon_familiarity = {}
	if prof.get("credentials") is Dictionary:
		active_credentials = (prof["credentials"] as Dictionary).duplicate(true)
	else:
		active_credentials = {}
	if prof.get("key_items") is Dictionary:
		active_key_items = (prof["key_items"] as Dictionary).duplicate(true)
	else:
		active_key_items = {}


## REV 1.1 (A26 / TS-06): Narrative switch between playable protagonists (Elisabeth / Felix).
## Preserves isolated individual HP/Manna/inventory/weapons while sharing world_state and doors.
func switch_protagonist(target_id: String, current_world_pos: Vector2 = Vector2(-1, -1)) -> bool:
	if not SaveService.CAMPAIGN_PLAYABLE_IDS.has(target_id):
		return false
	if target_id == active_character_id:
		return true
	snapshot_active_character_profile(current_world_pos)
	var next_prof: Dictionary = {}
	if character_profiles.has(target_id) and character_profiles[target_id] is Dictionary:
		next_prof = (character_profiles[target_id] as Dictionary).duplicate(true)
	else:
		next_prof = _create_default_character_profile(target_id)
		character_profiles[target_id] = next_prof.duplicate(true)
	active_character_id = target_id
	var idx: int = get_character_index_for_id(target_id)
	if idx >= 0:
		active_character_index = idx
	_apply_character_profile(next_prof)
	# Clear derived runtime service locations on protagonist switch
	active_save_terminal_id = ""
	active_purge_station_id = ""
	active_workbench_station_id = ""
	active_safe_room_id = ""
	_autosaved_safe_room_id = ""
	in_safe_room = false
	is_reloading = false
	reload_timer = 0.0
	EventBus.player_stats_changed.emit()
	return true


## REV 1.1 (SR-07 / A16 / A27): Marks the First Boss resolved; Alpha Mutant at Children First is strictly excluded.
func mark_first_boss_resolved(boss_id: String) -> bool:
	var cid: String = WorldState.resolve_canonical_id(boss_id)
	if cid == "" or FIRST_BOSS_EXCLUDED_IDS.has(boss_id) or FIRST_BOSS_EXCLUDED_IDS.has(cid):
		return false
	set_story_flag("first_boss_resolved")
	set_story_flag("boss_resolved_" + cid)
	return true


## REV 1.1 (TS-03 / A15-A17): T08 Security Central workbench requires Shotgun + First Boss + T08 access event.
func is_t08_unlocked() -> bool:
	return has_story_flag("shotgun_acquired") and has_story_flag("first_boss_resolved") and has_story_flag("t08_access_event_completed")


func is_workbench_available() -> bool:
	if not campaign_mode and debug_workbench_override:
		return true
	return is_t08_unlocked() and active_workbench_station_id != "" and active_character_id == "elisabeth"


func _workbench_locked_message() -> String:
	if active_character_id != "elisabeth":
		return "Bancada de Modificação T08 restrita ao equipamento tático da Elisabeth."
	if not is_t08_unlocked():
		return "Bancada T08 bloqueada: exige Espingarda, Primeiro Chefe derrotado e liberação da Central de Segurança."
	return "Modificação e upgrades exigem acesso presencial à Bancada da Central de Segurança (T08)."


# --- J09-01: INDIVIDUAL CREDENTIALS, KEY ITEMS, PORTALS, LOCAL SERVICES & V0.9 GATES ---

func _resolve_actor_id(char_id: String) -> String:
	return active_character_id if char_id == "" else char_id


func _get_credentials_dict_for(char_id: String) -> Dictionary:
	var cid: String = _resolve_actor_id(char_id)
	if cid == active_character_id:
		return active_credentials
	if character_profiles.has(cid) and character_profiles[cid] is Dictionary:
		var prof: Dictionary = character_profiles[cid] as Dictionary
		if prof.get("credentials") is Dictionary:
			return prof["credentials"] as Dictionary
	return {}


func _get_key_items_dict_for(char_id: String) -> Dictionary:
	var cid: String = _resolve_actor_id(char_id)
	if cid == active_character_id:
		return active_key_items
	if character_profiles.has(cid) and character_profiles[cid] is Dictionary:
		var prof: Dictionary = character_profiles[cid] as Dictionary
		if prof.get("key_items") is Dictionary:
			return prof["key_items"] as Dictionary
	return {}


func grant_credential(cred_id: String, char_id: String = "") -> bool:
	if not SaveService.VALID_CREDENTIAL_IDS.has(cred_id):
		return false
	var cid: String = _resolve_actor_id(char_id)
	# Adendo §4: Felix's public inventory NEVER exposes or holds service_access_card
	if cred_id == "service_access_card" and cid == "felix":
		return false
	if cid == active_character_id:
		if bool(active_credentials.get(cred_id, false)):
			return false
		active_credentials[cred_id] = true
		if cred_id == "legacy_evac_keycard":
			has_keycard = true
		EventBus.player_stats_changed.emit()
		return true
	if not character_profiles.has(cid):
		character_profiles[cid] = _create_default_character_profile(cid)
	var prof: Dictionary = character_profiles[cid] as Dictionary
	var creds: Dictionary = (prof.get("credentials", {}) as Dictionary)
	if bool(creds.get(cred_id, false)):
		return false
	creds[cred_id] = true
	prof["credentials"] = creds
	return true


func has_credential(cred_id: String, char_id: String = "") -> bool:
	if not SaveService.VALID_CREDENTIAL_IDS.has(cred_id):
		return false
	var creds: Dictionary = _get_credentials_dict_for(char_id)
	return bool(creds.get(cred_id, false))


func get_credentials_for_character(char_id: String = "") -> Array[String]:
	var creds: Dictionary = _get_credentials_dict_for(char_id)
	var out: Array[String] = []
	for k_v in creds.keys():
		if bool(creds[k_v]):
			out.append(str(k_v))
	out.sort()
	return out


func grant_key_item(item_id: String, char_id: String = "") -> bool:
	if not SaveService.VALID_KEY_ITEM_IDS.has(item_id):
		return false
	var cid: String = _resolve_actor_id(char_id)
	# Adendo §1: Equipment Manifest is recognized and collected ONLY by Felix
	if item_id == "equipment_manifest" and cid != "felix":
		return false
	if cid == active_character_id:
		if bool(active_key_items.get(item_id, false)):
			return false
		active_key_items[item_id] = true
		EventBus.player_stats_changed.emit()
		return true
	if not character_profiles.has(cid):
		character_profiles[cid] = _create_default_character_profile(cid)
	var prof: Dictionary = character_profiles[cid] as Dictionary
	var items: Dictionary = (prof.get("key_items", {}) as Dictionary)
	if bool(items.get(item_id, false)):
		return false
	items[item_id] = true
	prof["key_items"] = items
	return true


func has_key_item(item_id: String, char_id: String = "") -> bool:
	if not SaveService.VALID_KEY_ITEM_IDS.has(item_id):
		return false
	var items: Dictionary = _get_key_items_dict_for(char_id)
	return bool(items.get(item_id, false))


## Adendo §1 & §4: Enforces strict item/clue visibility without leaking Felix's exclusive task or accidental card drop.
func is_item_visible_to_character(item_id: String, char_id: String = "") -> bool:
	var cid: String = _resolve_actor_id(char_id)
	if item_id == "equipment_manifest":
		# Physically exists in A01, but ONLY Felix recognizes it; zero highlight or locked-prompt for Elisabeth.
		return cid == "felix"
	if item_id == "service_access_card":
		return cid == "elisabeth" and is_service_access_card_available()
	return true


func is_power_extended() -> bool:
	return has_story_flag("power_extended")


## J09-01 / CF09-11: Completing generator reactivation after 2nd boss enables extended power (A04/T08/TVs)
## WITHOUT releasing EL01, T14, A06, or any of the 5 lockdown external exits.
func activate_power_extended() -> bool:
	if not has_story_flag("generator_boss_defeated"):
		return false
	return set_story_flag("power_extended")


func set_safe_room_service(safe_room_id: String, service_name: String, enabled: bool) -> bool:
	return world_state.set_safe_room_service(safe_room_id, service_name, enabled)


func has_safe_room_service(safe_room_id: String, service_name: String) -> bool:
	return world_state.has_safe_room_service(safe_room_id, service_name)


func evaluate_portal_access(portal_id: String, char_id: String = "") -> Dictionary:
	var creds: Dictionary = _get_credentials_dict_for(char_id)
	var items: Dictionary = _get_key_items_dict_for(char_id)
	return world_state.evaluate_portal_access(portal_id, creds, items, is_power_extended())


func can_pass_portal(portal_id: String, char_id: String = "") -> bool:
	return bool(evaluate_portal_access(portal_id, char_id).get("allowed", false))


func attempt_unlock_portal(portal_id: String, char_id: String = "") -> Dictionary:
	var creds: Dictionary = _get_credentials_dict_for(char_id)
	var items: Dictionary = _get_key_items_dict_for(char_id)
	return world_state.attempt_unlock_portal(portal_id, creds, items, is_power_extended())


## Adendo §3 / J09-T04: Agatha stays inside A02 (locked from inside) until Elisabeth unlocks & enters P13.
func can_agatha_exit_a02() -> bool:
	var p13_state: Dictionary = world_state.get_portal_state("p13_entry")
	var p13_open: bool = bool(p13_state.get("unlocked_physical", false))
	return p13_open and has_story_flag("elisabeth_entered_p13") and not has_story_flag("agatha_left_a02")


func resolve_agatha_arrival_in_p13() -> bool:
	if not can_agatha_exit_a02():
		return false
	world_state.set_portal_locked_from_inside("a02_a09", false)
	set_story_flag("agatha_left_a02")
	set_story_flag("agatha_met")
	return true


## CF09-10 / Adendo §6 / J09-T08: S02 Purge is enabled by administrative milestone in BOTH S01/S02 Agatha routes.
func is_s02_purge_available() -> bool:
	return has_safe_room_service("s02_sensory", "purge") or has_story_flag("s02_purge_milestone_reached")


## Adendo §4 / J09-T12: Service Access Card appears ONLY after Boss 3 death + dialogue + Felix's departure (unique pickup).
func is_service_access_card_available() -> bool:
	if has_story_flag("service_access_card_collected"):
		return false
	return has_story_flag("third_boss_defeated") and has_story_flag("boss3_post_dialogue_seen") and has_story_flag("felix_departed_after_boss3")


func collect_service_access_card(char_id: String = "elisabeth") -> bool:
	if char_id != "elisabeth" or not is_service_access_card_available():
		return false
	if not grant_credential("service_access_card", "elisabeth"):
		return false
	set_story_flag("service_access_card_collected")
	return true


## Instruções §4.3 / J09-T14: Optional T09 Arsenal requires 3 independent items in any order (distinct from Meeting Room Key).
func can_open_t09_arsenal(char_id: String = "") -> bool:
	return bool(evaluate_portal_access("t09_arsenal_cabinet", char_id).get("allowed", false))


func attempt_open_t09_arsenal(char_id: String = "") -> Dictionary:
	return attempt_unlock_portal("t09_arsenal_cabinet", char_id)


# --- J09-02: POWER EXTENDED, A04 KEY CABINET, T08 TERMINAL/CAMERAS, T14 PIERCING & T09 ARSENAL ---

func has_weapon_id(weapon_id: String) -> bool:
	for w in weapons:
		if w.id == weapon_id:
			return true
	return false


func grant_weapon_by_id(weapon_id: String) -> bool:
	if weapon_id == "" or has_weapon_id(weapon_id):
		return false
	var cat: Dictionary = BioDatabase.get_weapon_catalog_by_id()
	if not cat.has(weapon_id):
		return false
	var tmpl: WeaponData = cat[weapon_id] as WeaponData
	if tmpl == null:
		return false
	var w := WeaponData.new()
	w.id = tmpl.id
	w.display_name = tmpl.display_name
	w.caliber = tmpl.caliber
	w.attack_bonus = tmpl.attack_bonus
	w.range_px = tmpl.range_px
	w.rate_of_fire = tmpl.rate_of_fire
	w.capacity = tmpl.capacity
	w.mag_current = tmpl.capacity
	w.fire_pattern = tmpl.fire_pattern
	w.shot_interval = tmpl.shot_interval
	w.loaded_ammo_type = tmpl.loaded_ammo_type
	w.attachment_id = tmpl.attachment_id
	w.supports_attachment = tmpl.supports_attachment
	w.is_melee = tmpl.is_melee
	w.max_perks = tmpl.max_perks
	w.perks = tmpl.perks.duplicate()
	w.icon_path = tmpl.icon_path
	w.description = tmpl.description
	weapons.append(w)
	EventBus.player_stats_changed.emit()
	return true


## J09-02 / J09-T03: A04 Key Cabinet unlocks under power_extended (NO T08 visit required) and grants unique Meeting Room Key.
func claim_a04_meeting_room_key(char_id: String = "") -> Dictionary:
	var cid: String = _resolve_actor_id(char_id)
	if has_story_flag("meeting_key_acquired") or has_key_item("meeting_room_key", cid):
		return {"ok": false, "reason": "already_collected"}
	var pres: Dictionary = attempt_unlock_portal("a04_key_cabinet", cid)
	if not bool(pres.get("allowed", false)):
		return {"ok": false, "reason": str(pres.get("reason", "locked"))}
	grant_key_item("meeting_room_key", cid)
	set_story_flag("meeting_key_acquired")
	return {"ok": true, "reason": ""}


## J09-02 / J09-T03: T08 terminal command under extended power unlocks T14 Maintenance Workshop (never EL01 or external exits).
func issue_t08_t14_release_command(char_id: String = "") -> Dictionary:
	var cid: String = _resolve_actor_id(char_id)
	if not is_power_extended():
		return {"ok": false, "reason": "requires_power_extended"}
	var already_open: bool = bool(world_state.get_portal_state("t14_workshop").get("unlocked_physical", false))
	set_story_flag("t08_t14_release_command")
	var pres: Dictionary = attempt_unlock_portal("t14_workshop", cid)
	if not bool(pres.get("allowed", false)):
		return {"ok": false, "reason": str(pres.get("reason", "blocked"))}
	return {"ok": true, "already_open": already_open, "reason": ""}


## J09-02 / J09-06 / J09-T11: T08 security cameras require power_extended, reflect real WorldState deaths & flags in B01,
## and trigger the Save Felix rescue event on the very same visit even if this is the first T08 visit after generators.
func inspect_t08_b01_camera_feed() -> Dictionary:
	if not is_power_extended():
		return {"online": false, "reason": "requires_power_extended", "room_id": "b01_corridor"}
	var first_visit_post_power: bool = not has_story_flag("t08_cameras_inspected")
	set_story_flag("t08_cameras_inspected")
	var alive_ids: Array[String] = []
	var dead_ids: Array[String] = []
	for eid_v in world_state.enemies.keys():
		var rec: Dictionary = world_state.enemies[eid_v] as Dictionary
		if str(rec.get("room_id", "")) == "b01_corridor":
			if bool(rec.get("alive", true)):
				alive_ids.append(str(eid_v))
			else:
				dead_ids.append(str(eid_v))
	alive_ids.sort()
	dead_ids.sort()
	var felix_present_now: bool = has_story_flag("felix_trapped_b01") and not has_story_flag("felix_departed_after_boss3")
	var rescue_needed: bool = felix_present_now and not has_story_flag("third_boss_defeated")
	if rescue_needed:
		set_story_flag("felix_rescue_active")
		set_story_flag("objective_save_felix_active")
	return {
		"online": true,
		"reason": "",
		"room_id": "b01_corridor",
		"plan_code": "B01",
		"alive_enemy_ids": alive_ids,
		"dead_enemy_ids": dead_ids,
		"alive_count": alive_ids.size(),
		"felix_present": felix_present_now,
		"pursuer_active_in_b01": alive_ids.has(PURSUER_ENEMY_ID),
		"first_visit_post_power": first_visit_post_power,
		"rescue_event_triggered": rescue_needed,
		"objective": "Save Felix" if rescue_needed else "",
		"power_extended": true,
		"external_network_online": false,
	}


## J09-02 / J09-T14: Piercing availability after T14 is strictly independent of T09 optional arsenal and never duplicates.
func unlock_piercing_after_t14(char_id: String = "") -> Dictionary:
	var cid: String = _resolve_actor_id(char_id)
	if cid != "elisabeth":
		return {"ok": false, "reason": "elisabeth_only"}
	if not bool(world_state.get_portal_state("t14_workshop").get("unlocked_physical", false)):
		return {"ok": false, "reason": "t14_locked"}
	if has_story_flag("piercing_unlocked"):
		return {"ok": false, "reason": "already_unlocked"}
	set_story_flag("piercing_unlocked")
	set_story_flag("piercing_mod_available")
	add_ammo("9mm_spartan", 12)
	return {"ok": true, "reason": ""}


## J09-02 / J09-T14: Opens T09 optional arsenal compartment once when all 3 items are held (any order).
## Never consumes items prematurely and NEVER unlocks external exit T09->X06.
func claim_t09_arsenal_reward(char_id: String = "") -> Dictionary:
	var cid: String = _resolve_actor_id(char_id)
	if has_story_flag("t09_arsenal_claimed"):
		return {"ok": false, "reason": "already_claimed"}
	var pres: Dictionary = attempt_open_t09_arsenal(cid)
	if not bool(pres.get("allowed", false)):
		return {"ok": false, "reason": str(pres.get("reason", "missing_key_item"))}
	var granted_w: bool = grant_weapon_by_id("secondary_pistol_proto")
	set_story_flag("t09_arsenal_claimed")
	return {"ok": true, "weapon_id": "secondary_pistol_proto", "weapon_granted": granted_w, "reason": ""}


# --- J09-03: LAURA/EMILLY S01, AGATHA A02->P13, ADMINISTRATIVE CARD, A01/A03, EL01 & S01/S02 ---

## J09-03 / CF09-03 / J09-T07: Laura leaves voluntarily, Felix distracts Deformed near Emilly (unseen),
## Laura finds Emilly, and both arrive safely in S01 — NEVER requires prior visit by Elisabeth and NEVER duplicates NPCs.
func resolve_laura_emilly_arrival_s01() -> Dictionary:
	var already_arrived: bool = has_story_flag("laura_emilly_arrived_s01")
	if not world_state.npcs.has("npc_laura"):
		world_state.register_npc({
			"id": "npc_laura",
			"display_name": "Laura",
			"atlas_id": "lucia",
			"room_id": "s01_sensory",
			"mission_state": "safe",
			"bio_grade": "none",
			"hp": 140,
			"max_hp": 140,
			"escorted_to_safe": true,
			"pos": [185.0, 215.0],
		})
	else:
		world_state.move_npc_to_room("npc_laura", "s01_sensory", Vector2(185.0, 215.0), true)

	if not world_state.npcs.has("npc_emilly"):
		world_state.register_npc({
			"id": "npc_emilly",
			"display_name": "Emilly",
			"atlas_id": "emilly",
			"room_id": "s01_sensory",
			"mission_state": "safe",
			"bio_grade": "none",
			"hp": 140,
			"max_hp": 140,
			"escorted_to_safe": true,
			"pos": [245.0, 215.0],
		})
	else:
		world_state.move_npc_to_room("npc_emilly", "s01_sensory", Vector2(245.0, 215.0), true)

	set_story_flag("laura_rescued")
	set_story_flag("laura_s01")
	set_story_flag("emilly_escaped_unseen")
	set_story_flag("emilly_s01")
	set_story_flag("laura_emilly_arrived_s01")
	return {
		"ok": true,
		"already_arrived": already_arrived,
		"emilly_identified_felix": false,
		"room_id": "s01_sensory",
	}


## J09-03 / CF09-04 / Adendo §3 / J09-T04: Called when Elisabeth enters P13 after unlocking p13_entry.
## Agatha recognizes Elisabeth's voice from A02 (locked from inside), exits A02 via A09 into P13 once,
## and grants Administrative Access Card once. Does NOT require prior T08 visit; dialogue adapts conditionally.
func on_elisabeth_enter_p13() -> Dictionary:
	if active_character_id != "elisabeth":
		return {"triggered": false, "reason": "elisabeth_only"}
	var p13_state: Dictionary = world_state.get_portal_state("p13_entry")
	if not bool(p13_state.get("unlocked_physical", false)):
		return {"triggered": false, "reason": "p13_locked"}
	set_story_flag("elisabeth_entered_p13")
	if has_story_flag("agatha_met"):
		return {"triggered": false, "reason": "already_met"}
	if not resolve_agatha_arrival_in_p13():
		return {"triggered": false, "reason": "cannot_exit_a02"}

	# Relocate npc_agatha uniquely from A02 -> P13 (never duplicated!)
	if not world_state.npcs.has("npc_agatha"):
		world_state.register_npc({
			"id": "npc_agatha",
			"display_name": "Agatha",
			"atlas_id": "agatha",
			"room_id": "p13_meeting",
			"mission_state": "safe",
			"bio_grade": "none",
			"hp": 140,
			"max_hp": 140,
			"escorted_to_safe": false,
			"pos": [290.0, 210.0],
		})
	else:
		world_state.move_npc_to_room("npc_agatha", "p13_meeting", Vector2(290.0, 210.0), false)

	var card_granted: bool = grant_credential("administrative_access_card", "elisabeth")
	set_story_flag("administrative_card_acquired")
	var t08_visited: bool = has_story_flag("t08_cameras_inspected") or has_story_flag("t08_t14_release_command")
	var dlg_id: String = "agatha_p13_meeting_t08" if t08_visited else "agatha_p13_meeting_direct"
	return {
		"triggered": true,
		"reason": "",
		"card_granted": card_granted,
		"t08_visited": t08_visited,
		"dialogue_id": dlg_id,
	}


## J09-03 / J09-T06: Records Agatha's intended Safe Room choice (S01 or S02) separately from actual arrival (no teleport).
func set_agatha_intended_destination(safe_room_id: String) -> Dictionary:
	if not has_story_flag("agatha_met"):
		return {"ok": false, "reason": "agatha_not_met"}
	if has_story_flag("el01_inaugural_trip_completed"):
		return {"ok": false, "reason": "already_arrived"}
	if safe_room_id != "s01_sensory" and safe_room_id != "s02_sensory":
		return {"ok": false, "reason": "invalid_destination"}
	clear_story_flag("agatha_intended_s01")
	clear_story_flag("agatha_intended_s02")
	if safe_room_id == "s01_sensory":
		set_story_flag("agatha_intended_s01")
	else:
		set_story_flag("agatha_intended_s02")
	return {"ok": true, "intended": safe_room_id, "arrived": get_agatha_arrived_destination()}


func get_agatha_intended_destination() -> String:
	if has_story_flag("agatha_intended_s01"):
		return "s01_sensory"
	if has_story_flag("agatha_intended_s02"):
		return "s02_sensory"
	return ""


func get_agatha_arrived_destination() -> String:
	if has_story_flag("agatha_arrived_s01"):
		return "s01_sensory"
	if has_story_flag("agatha_arrived_s02"):
		return "s02_sensory"
	return ""


## J09-03 / CF09-07 / J09-T05: Physically opens A01 & A03 during Agatha's escort (independent of reading A03 docs).
## A06 Historical Archive stays strictly sealed.
func complete_agatha_a03_escort_unlock() -> Dictionary:
	if not has_credential("administrative_access_card", "elisabeth"):
		return {"ok": false, "reason": "missing_administrative_card"}
	var a01_res: Dictionary = attempt_unlock_portal("a01_entry", "elisabeth")
	var a03_res: Dictionary = attempt_unlock_portal("a03_entry", "elisabeth")
	set_story_flag("a03_physically_opened_escort")
	return {
		"ok": bool(a01_res.get("allowed", false)) and bool(a03_res.get("allowed", false)),
		"a01_open": bool(a01_res.get("allowed", false)),
		"a03_open": bool(a03_res.get("allowed", false)),
		"a06_open": can_pass_portal("a06_entry", "elisabeth"),
	}


## J09-03 / Adendo §5 / J09-T06: Executes EL01 elevator travel strictly between 1st, 2nd, and 3rd Floor (NEVER B or R).
## On the inaugural descent with Agatha: opens A03 physically if not yet opened, registers Felix ascending E01
## (clean desencontro, zero Emilly-Felix contact), relocates Agatha to S01/S02 uniquely, and keeps admin card valid.
func execute_el01_trip(target_floor: String) -> Dictionary:
	if not RoomDatabase.can_el01_stop_at(target_floor):
		return {"ok": false, "reason": "floor_not_served_by_el01", "target_room": ""}
	var lift_res: Dictionary = attempt_unlock_portal("el01_lift", active_character_id)
	if not bool(lift_res.get("allowed", false)):
		return {"ok": false, "reason": str(lift_res.get("reason", "el01_locked")), "target_room": ""}
	set_story_flag("el01_enabled")

	var target_room: String = ""
	match target_floor:
		"1st Floor":
			target_room = "s01_sensory"
		"2nd Floor":
			target_room = "s02_sensory"
		"3rd Floor":
			target_room = "a09_admin_hall"

	var inaugural_now: bool = false
	var arrival_dialogue_id: String = ""
	if not has_story_flag("el01_inaugural_trip_completed"):
		if target_floor != "1st Floor" and target_floor != "2nd Floor":
			return {"ok": false, "reason": "inaugural_requires_s01_or_s02", "target_room": ""}
		# Ensure A03 is physically unlocked before Felix segment 2 even if Lis skipped reading A03
		if has_credential("administrative_access_card", "elisabeth"):
			complete_agatha_a03_escort_unlock()
		inaugural_now = true
		set_story_flag("el01_inaugural_trip_completed")
		# Narrative miss: Felix climbs up via E01 while Lis & Agatha descend in EL01 (zero Emilly-Felix encounter)
		set_story_flag("felix_ascended_e01_during_el01")
		if target_floor == "1st Floor":
			set_story_flag("agatha_arrived_s01")
			world_state.move_npc_to_room("npc_agatha", "s01_sensory", Vector2(315.0, 215.0), true)
			arrival_dialogue_id = "agatha_arrived_s01"
		else:
			set_story_flag("agatha_arrived_s02")
			world_state.move_npc_to_room("npc_agatha", "s02_sensory", Vector2(280.0, 215.0), true)
			arrival_dialogue_id = "agatha_arrived_s02"

	return {
		"ok": true,
		"reason": "",
		"target_floor": target_floor,
		"target_room": target_room,
		"inaugural": inaugural_now,
		"arrival_dialogue_id": arrival_dialogue_id,
		"administrative_card_valid": has_credential("administrative_access_card", "elisabeth"),
	}


# --- J09-04: THE CELESTIAL ORDER (A01), S02 PURGE + ANTHONY SCENE 82 & LIS MICRO-LINES ---

const CELESTIAL_ORDER_SOLUTION: Array[String] = ["mercury", "venus", "mars", "saturn"]
const CELESTIAL_ORDER_PLANETS: Array[String] = ["mercury", "venus", "mars", "saturn"]

## CF09-14 / J09-T18: Subtle Elisabeth micro-lines conditioned on real state, fired once,
## NEVER interrupting combat and NEVER fixing friend 1/1/1 outcomes.
const LIS_MICRO_LINES: Dictionary = {
	"power_restored": {
		"required_flag": "power_extended",
		"text": "Elisabeth: \"A energia voltou em parte do prédio... mas as saídas continuam seladas.\"",
	},
	"celestial_solved": {
		"required_flag": "celestial_order_solved",
		"text": "Elisabeth: \"O compartimento abriu... Os registros daqui ligam tudo diretamente à diretoria.\"",
	},
	"s02_purge_ready": {
		"required_flag": "s02_purge_milestone_reached",
		"text": "Elisabeth: \"A estação de purga em S02 está pronta. Precisamos ter certeza absoluta antes de arriscar com o Anthony.\"",
	},
	"friends_wonder": {
		"required_flag": "el01_inaugural_trip_completed",
		"text": "Elisabeth: \"Daisy, Dylan, Tommy, Marco... espero que ainda estejam em algum lugar seguro.\"",
	},
}


func is_celestial_order_solved() -> bool:
	return has_story_flag("celestial_order_solved")


## J09-04 / §4.1 / J09-T05: Solvable without reading clues, unlimited attempts, zero resource penalty on error.
## Persists open into Felix's segment without repeating; enables S02 Purge milestone (never unlocks A06 or lockdown).
func submit_celestial_order_sequence(sequence: Array) -> Dictionary:
	if is_celestial_order_solved():
		return {"ok": true, "already_solved": true, "reason": "already_solved", "compartment_open": true}
	var normalized: Array[String] = []
	for item_v in sequence:
		normalized.append(str(item_v).strip_edges().to_lower())
	if normalized != CELESTIAL_ORDER_SOLUTION:
		return {"ok": false, "already_solved": false, "reason": "wrong_sequence", "compartment_open": false}
	set_story_flag("celestial_order_solved")
	set_story_flag("a01_compartment_open")
	# Administrative milestone activates S02 Purge in BOTH S01 and S02 Agatha routes (CF09-10)
	set_story_flag("s02_purge_milestone_reached")
	set_safe_room_service("s02_sensory", "purge", true)
	return {
		"ok": true,
		"already_solved": false,
		"reason": "",
		"compartment_open": true,
		"s02_purge_available": is_s02_purge_available(),
	}


## J09-04 / CF09-10 / Adendo §6 / J09-T08: S02 Purge Station handles both contaminated purge (1 cartridge -> 0%, no free HP)
## AND zero-load tutorial/diagnostic cleanly without wasting a cartridge. Anthony stays untreated until after Annex.
func interact_s02_purge_station(world_pos: Vector2 = Vector2.ZERO) -> Dictionary:
	if not is_s02_purge_available():
		return {"ok": false, "mode": "locked", "reason": "purge_milestone_missing", "cartridge_consumed": false}
	set_story_flag("anthony_purge_postponed_post_annex")
	if infection <= 0.0:
		set_story_flag("s02_purge_tutorial_seen")
		EventBus.toast_message.emit(
			"Estação de Purga (S02) pronta: carga atual 0%. Use 1 Cartucho de Purga aqui quando contaminada (não cura HP).",
			Color(0.45, 0.95, 1.0)
		)
		return {
			"ok": true,
			"mode": "zero_load_tutorial",
			"reason": "",
			"cartridge_consumed": false,
			"infection": infection,
			"hp": hp,
		}
	var prev_in_safe: bool = in_safe_room
	var prev_sr_id: String = active_safe_room_id
	var prev_ps_id: String = active_purge_station_id
	in_safe_room = true
	active_safe_room_id = "s02_sensory"
	active_purge_station_id = "s02_purge"
	var purged: bool = use_purge_station(world_pos, "s02_purge")
	in_safe_room = prev_in_safe
	active_safe_room_id = prev_sr_id
	active_purge_station_id = prev_ps_id
	if not purged:
		return {"ok": false, "mode": "no_cartridge", "reason": "no_cartridge", "cartridge_consumed": false}
	return {
		"ok": true,
		"mode": "purged",
		"reason": "",
		"cartridge_consumed": true,
		"infection": infection,
		"hp": hp,
	}


## J09-04 / CF09-14 / J09-T18: Non-blocking, one-time Elisabeth micro-lines conditioned on real state.
## Strictly suppressed during active combat and never opens a modal dialogue or fixes friend fates.
func try_trigger_lis_micro_line(moment_id: String, in_combat: bool = false) -> Dictionary:
	if active_character_id != "elisabeth":
		return {"triggered": false, "reason": "elisabeth_only", "text": ""}
	if in_combat:
		return {"triggered": false, "reason": "in_combat", "text": ""}
	if not LIS_MICRO_LINES.has(moment_id):
		return {"triggered": false, "reason": "unknown_moment", "text": ""}
	var flag_key: String = "lis_micro_" + moment_id
	if has_story_flag(flag_key):
		return {"triggered": false, "reason": "already_shown", "text": ""}
	var entry: Dictionary = LIS_MICRO_LINES[moment_id] as Dictionary
	var req_flag: String = str(entry.get("required_flag", ""))
	if req_flag != "" and not has_story_flag(req_flag):
		return {"triggered": false, "reason": "condition_not_met", "text": ""}
	set_story_flag(flag_key)
	var line_txt: String = str(entry.get("text", ""))
	EventBus.toast_message.emit(line_txt, Color(0.78, 0.92, 1.0))
	return {"triggered": true, "reason": "", "text": line_txt, "blocking_dialogue": false}


# --- J09-05: FELIX SEGMENT 2, EQUIPMENT MANIFEST [B], PURSUER CHASE & GAME OVER [A] / ROLLBACK [B] ---

## Adendo §1 & §4.2: Data-driven Prototype [B] task config ("Equipment Manifest" replaces "Service Record").
## Swappable without rewriting Pursuer logic; zero leak of Felix's role, motives, CRIO, microcamera, or Service Access Card.
const FELIX_TASK_PROTOTYPE_CONFIG: Dictionary = {
	"prototype_tag": "B",
	"item_id": "equipment_manifest",
	"display_name": "Equipment Manifest",
	"ref_code": "EM-17",
	"ref_room_id": "a03_finance",
	"collect_room_id": "a01_executive",
	"trigger_exit_to_room": "a09_admin_hall",
}
const PURSUER_ENEMY_ID: String = "cf_pursuer_01"


func is_felix_segment2_active() -> bool:
	return has_story_flag("felix_segment2_started") and not has_story_flag("felix_trapped_b01")


func is_felix_pursuer_intro_pending() -> bool:
	return has_story_flag("felix_pursuer_intro_pending") and not has_story_flag("felix_pursuer_intro_triggered")


func is_felix_chase_active() -> bool:
	return has_story_flag("felix_chase_active") and not has_story_flag("felix_trapped_b01")


func is_felix_trapped_in_b01() -> bool:
	return has_story_flag("felix_trapped_b01")


## J09-05 / §3.7 / J09-T09: Deterministic start of Felix's 2nd playable segment after EL01 inaugural trip.
## Switches cleanly to Felix's isolated profile (no firearms, no Cryo Belt, shared world_state, no time rewind).
func start_felix_segment_2(start_room: String = "a09_admin_hall", player_world_pos: Vector2 = Vector2(380.0, 224.0)) -> Dictionary:
	if has_story_flag("felix_trapped_b01"):
		return {"ok": false, "reason": "already_completed", "room_id": current_room_id}
	if active_character_id != "felix":
		if not switch_protagonist("felix", player_world_pos):
			return {"ok": false, "reason": "switch_failed", "room_id": current_room_id}
	# Ensure Felix has melee index equipped and never starts with a firearm active
	if not weapons.is_empty() and not weapons[equipped_weapon_index].is_melee:
		for i in range(weapons.size()):
			if weapons[i].is_melee:
				equipped_weapon_index = i
				break
	current_room_id = start_room
	set_story_flag("felix_segment2_started")
	if chase_session_checkpoints_enabled and _chase_session_checkpoints.is_empty():
		capture_chase_session_checkpoint("pre_manifest", player_world_pos)
	EventBus.player_stats_changed.emit()
	return {
		"ok": true,
		"reason": "",
		"active_character_id": active_character_id,
		"room_id": current_room_id,
		"has_cryo_belt": has_cryo_belt_equipped(),
		"can_use_firearms": can_use_firearms(),
	}


## Adendo §1 / §4.2 / J09-T09: Felix identifies the shipment reference (EM-17) in Finance (A03).
## Invisible to Elisabeth; strictly neutral wording with zero secret leak.
func inspect_felix_a03_shipment_reference() -> Dictionary:
	if active_character_id != "felix":
		return {"ok": false, "reason": "felix_only", "already_found": false}
	var already: bool = has_story_flag("felix_a03_shipment_ref_found")
	set_story_flag("felix_a03_shipment_ref_found")
	var ref_code: String = str(FELIX_TASK_PROTOTYPE_CONFIG.get("ref_code", "EM-17"))
	return {
		"ok": true,
		"already_found": already,
		"ref_code": ref_code,
		"reason": "",
	}


## Adendo §1 / §4.2 / J09-T09: Felix collects Equipment Manifest in Executive Office (A01) ONCE after A03 ref check.
## Arms felix_pursuer_intro_pending; Pursuer ONLY spawns on exiting A01 -> A09 (never on collect, reload, or menu open).
func collect_felix_equipment_manifest() -> Dictionary:
	if active_character_id != "felix":
		return {"ok": false, "reason": "felix_only", "intro_pending": false}
	if has_story_flag("felix_manifest_collected"):
		return {"ok": false, "reason": "already_collected", "intro_pending": is_felix_pursuer_intro_pending()}
	if not has_story_flag("felix_a03_shipment_ref_found"):
		return {"ok": false, "reason": "missing_a03_ref", "intro_pending": false}
	var item_id: String = str(FELIX_TASK_PROTOTYPE_CONFIG.get("item_id", "equipment_manifest"))
	if not grant_key_item(item_id, "felix"):
		return {"ok": false, "reason": "grant_failed", "intro_pending": false}
	collected_pickups["pickup_equipment_manifest"] = true
	set_story_flag("felix_manifest_collected")
	set_story_flag("felix_pursuer_intro_pending")
	return {
		"ok": true,
		"reason": "",
		"item_id": item_id,
		"intro_pending": true,
	}


func _ensure_unique_pursuer_record(room_id: String, pos: Vector2) -> Dictionary:
	if world_state.enemies.has(PURSUER_ENEMY_ID):
		var existing: Dictionary = world_state.enemies[PURSUER_ENEMY_ID] as Dictionary
		existing["room_id"] = room_id
		existing["pos_x"] = pos.x
		existing["pos_y"] = pos.y
		existing["spawn_x"] = pos.x
		existing["spawn_y"] = pos.y
		world_state.enemies[PURSUER_ENEMY_ID] = existing
		return existing
	var rec: Dictionary = {
		"id": PURSUER_ENEMY_ID,
		"alive": true,
		"is_boss": true,
		"grade": "D-02",
		"archetype_id": "mutante_alfa",
		"display_name": "Deformado Perseguidor [PROTO B]",
		"room_id": room_id,
		"home_room_id": room_id,
		"hp": 9999,
		"max_hp": 9999,
		"pos_x": pos.x,
		"pos_y": pos.y,
		"spawn_x": pos.x,
		"spawn_y": pos.y,
		"move_speed": 96.0,
		"attack_damage": 999,
		"detection_range": 620.0,
		"exp_reward": 0,
		"bp_reward": 0,
		"sensory_profile": "acute",
		"can_spit": false,
		"evolution_eligible": false,
		"eligible_elapsed_sec": 0.0,
		"applied_event_ids": [],
		"reward_granted": false,
		"is_visual_placeholder": true,
	}
	world_state.enemies[PURSUER_ENEMY_ID] = rec
	return rec


## Adendo §1 / §4.2 / J09-T09 / J09-T10: Triggered ONCE when Felix exits A01 into A09 after collecting Equipment Manifest.
## Captures volatile Prototype [B] checkpoint BEFORE activating chase; never re-triggers or duplicates Pursuer.
func on_felix_exit_a01_to_a09(player_world_pos: Vector2 = Vector2(110.0, 224.0)) -> Dictionary:
	if active_character_id != "felix":
		return {"triggered": false, "reason": "felix_only"}
	if not is_felix_pursuer_intro_pending():
		return {"triggered": false, "reason": "not_pending"}
	clear_story_flag("felix_pursuer_intro_pending")
	set_story_flag("felix_pursuer_intro_triggered")
	set_story_flag("felix_chase_active")
	pursuer_delay_timer = 0.0
	_ensure_unique_pursuer_record("a09_admin_hall", Vector2(260.0, 224.0))
	if chase_session_checkpoints_enabled:
		capture_chase_session_checkpoint("chase_start", player_world_pos)
	return {
		"triggered": true,
		"reason": "",
		"pursuer_id": PURSUER_ENEMY_ID,
		"room_id": "a09_admin_hall",
	}


func advance_pursuer_to_room(room_id: String, pos: Vector2) -> Dictionary:
	if not is_felix_chase_active():
		return {}
	return _ensure_unique_pursuer_record(room_id, pos)


## J09-05 / §5 [A]: Environmental obstacles (cart, fire extinguisher, service door) DELAY the Pursuer — NEVER kill it.
func trigger_chase_obstacle(obstacle_id: String, delay_sec: float = 3.5) -> Dictionary:
	if active_character_id != "felix" or not is_felix_chase_active():
		return {"ok": false, "reason": "chase_not_active", "delay_sec": 0.0}
	if obstacle_id == "" or bool(triggered_hazards.get(obstacle_id, false)):
		return {"ok": false, "reason": "already_triggered", "delay_sec": 0.0}
	triggered_hazards[obstacle_id] = true
	var eff_delay: float = maxf(1.0, delay_sec)
	pursuer_delay_timer = maxf(pursuer_delay_timer, eff_delay)
	# Pursuer remains strictly alive (obstacles only delay, never kill)
	var rec: Dictionary = world_state.get_enemy(PURSUER_ENEMY_ID)
	return {
		"ok": true,
		"reason": "",
		"obstacle_id": obstacle_id,
		"delay_sec": eff_delay,
		"pursuer_alive": bool(rec.get("alive", true)),
	}


## J09-05 / Adendo §2 / CF09-08 / J09-T10 [A]: Capture of playable Felix ALWAYS triggers standard Game Over.
## Does NOT revoke D-P2 for NPCs and NEVER writes any persistent save/autosave file.
func trigger_felix_pursuer_capture(world_pos: Vector2 = Vector2.ZERO) -> Dictionary:
	if active_character_id != "felix" or not is_felix_chase_active():
		return {"triggered": false, "reason": "not_felix_chase"}
	if is_game_over or is_victory:
		return {"triggered": false, "reason": "already_ended"}
	hp = 0
	end_run("felix_captured", world_pos)
	return {
		"triggered": true,
		"reason": "",
		"is_game_over": is_game_over,
		"last_end_reason": last_end_reason,
		"checkpoint_available": chase_session_checkpoints_enabled and has_chase_session_checkpoint(),
	}


## J09-05 / §3.8: Ends Felix's chase cornered in B01, arms rescue objective for Lis (J09-06),
## registers npc_felix safely in B01 (zero invisible death timer), clears volatile checkpoints, and returns to Elisabeth.
func complete_felix_chase_trapped_in_b01(player_world_pos: Vector2 = Vector2(360.0, 220.0)) -> Dictionary:
	if active_character_id != "felix" or not is_felix_chase_active():
		return {"ok": false, "reason": "not_felix_chase"}
	clear_story_flag("felix_chase_active")
	set_story_flag("felix_trapped_b01")
	set_story_flag("felix_rescue_active")
	pursuer_delay_timer = 0.0
	_ensure_unique_pursuer_record("b01_corridor", Vector2(455.0, 240.0))
	if not world_state.npcs.has("npc_felix"):
		world_state.register_npc({
			"id": "npc_felix",
			"display_name": "Felix",
			"atlas_id": "felix",
			"room_id": "b01_corridor",
			"mission_state": "safe",
			"bio_grade": "none",
			"hp": 400,
			"max_hp": 400,
			"escorted_to_safe": true,
			"pos": [225.0, 240.0],
		})
	else:
		world_state.move_npc_to_room("npc_felix", "b01_corridor", Vector2(225.0, 240.0), true)
	clear_chase_session_checkpoints()
	switch_protagonist("elisabeth", player_world_pos)
	return {
		"ok": true,
		"reason": "",
		"active_character_id": active_character_id,
		"felix_trapped_b01": true,
		"felix_rescue_active": true,
	}


## J09-05 / Adendo §2 / §5 [B]: Reversible in-memory session checkpoint prototype (NEVER writes disk saves).
func capture_chase_session_checkpoint(label: String, player_world_pos: Vector2 = Vector2(-1, -1)) -> bool:
	if not chase_session_checkpoints_enabled:
		return false
	var snap: Dictionary = _build_save_payload(player_world_pos, "manual")
	_chase_session_checkpoints.append({
		"label": label,
		"snapshot": snap.duplicate(true),
	})
	return true


func has_chase_session_checkpoint() -> bool:
	return not _chase_session_checkpoints.is_empty()


func get_latest_chase_checkpoint_label() -> String:
	if _chase_session_checkpoints.is_empty():
		return ""
	var top: Dictionary = _chase_session_checkpoints[_chase_session_checkpoints.size() - 1]
	return str(top.get("label", ""))


func clear_chase_session_checkpoints() -> void:
	_chase_session_checkpoints.clear()


## J09-05 / Adendo §2 / J09-T10 [B]: Restores full consistent state from volatile RAM checkpoint
## without creating/modifying persistent saves, without retaining failed-run items, and without duplicating entities.
func restore_latest_chase_session_checkpoint() -> Dictionary:
	if not chase_session_checkpoints_enabled:
		return {"ok": false, "reason": "disabled"}
	if _chase_session_checkpoints.is_empty():
		return {"ok": false, "reason": "no_checkpoint"}
	var top: Dictionary = _chase_session_checkpoints[_chase_session_checkpoints.size() - 1]
	var snap: Dictionary = (top.get("snapshot", {}) as Dictionary).duplicate(true)
	var lbl: String = str(top.get("label", ""))
	if snap.is_empty():
		return {"ok": false, "reason": "empty_snapshot"}
	_preserve_chase_checkpoints_on_reset = true
	_apply_loaded_save_data(snap)
	_preserve_chase_checkpoints_on_reset = false
	is_game_over = false
	last_end_reason = ""
	pursuer_delay_timer = 0.0
	EventBus.player_stats_changed.emit()
	return {
		"ok": true,
		"reason": "",
		"label": lbl,
		"room_id": current_room_id,
		"active_character_id": active_character_id,
		"hp": hp,
	}


# --- J09-06: T08 RESCUE, 3RD BOSS [B], VERBATIM DIALOGUE, FELIX DEPARTURE & ACCIDENTAL SERVICE ACCESS CARD ---

const THIRD_BOSS_PROTO_B_HP: int = 340


func get_active_objective_label() -> String:
	if has_story_flag("objective_save_felix_active") and not has_story_flag("third_boss_defeated"):
		return "Save Felix"
	return ""


## J09-06 / J09-T12: Prepares cf_pursuer_01 as a winnable Prototype [B] 3rd Boss encounter in B01 for Elisabeth.
## Winnable with mandatory equipment (does NOT require T14, Piercing, S02 Purge, or optional T09 pistol).
func prepare_third_boss_b01_encounter() -> Dictionary:
	if active_character_id != "elisabeth":
		return {"ok": false, "reason": "elisabeth_only"}
	if not has_story_flag("felix_trapped_b01") or has_story_flag("third_boss_defeated") or is_enemy_defeated(PURSUER_ENEMY_ID):
		return {"ok": false, "reason": "encounter_not_active"}
	var rec: Dictionary = _ensure_unique_pursuer_record("b01_corridor", Vector2(455.0, 240.0))
	if not bool(rec.get("alive", true)):
		return {"ok": false, "reason": "already_defeated"}
	# Transition from Felix's unkillable chase placeholder HP (9999) to Prototype [B] winnable Boss 3 stats
	if int(rec.get("max_hp", 9999)) > 1000:
		rec["max_hp"] = THIRD_BOSS_PROTO_B_HP
		rec["hp"] = THIRD_BOSS_PROTO_B_HP
	rec["display_name"] = "Deformado Perseguidor (Chefe 3 — PROTO B)"
	rec["attack_damage"] = 42
	rec["move_speed"] = 82.0
	rec["exp_reward"] = 35
	rec["bp_reward"] = 120
	world_state.enemies[PURSUER_ENEMY_ID] = rec
	if not world_state.npcs.has("npc_felix") and not has_story_flag("felix_departed_after_boss3"):
		world_state.register_npc({
			"id": "npc_felix",
			"display_name": "Felix",
			"atlas_id": "felix",
			"room_id": "b01_corridor",
			"mission_state": "safe",
			"bio_grade": "none",
			"hp": 400,
			"max_hp": 400,
			"escorted_to_safe": true,
			"pos": [225.0, 240.0],
		})
	return {
		"ok": true,
		"reason": "",
		"boss_id": PURSUER_ENEMY_ID,
		"max_hp": int(rec["max_hp"]),
		"hp": int(rec["hp"]),
	}


## J09-06 / Adendo §4 / J09-T12: Step 2 of strict post-Boss-3 order (AFTER permanent death, BEFORE Felix departure).
## Service Access Card MUST STILL be unavailable here!
func complete_boss3_post_dialogue() -> Dictionary:
	if not has_story_flag("third_boss_defeated"):
		return {"ok": false, "reason": "boss3_not_defeated", "card_available": false}
	set_story_flag("boss3_post_dialogue_seen")
	return {
		"ok": true,
		"reason": "",
		"card_available": is_service_access_card_available(),
	}


## J09-06 / Adendo §4 / J09-T12: Step 3 of strict post-Boss-3 order (AFTER death + dialogue).
## Removes Felix from B01 WITHOUT any falling-card animation/hint; ONLY NOW does Service Access Card appear near the corpse.
func complete_felix_departure_after_boss3() -> Dictionary:
	if not has_story_flag("third_boss_defeated"):
		return {"ok": false, "reason": "boss3_not_defeated", "card_available": false}
	if not has_story_flag("boss3_post_dialogue_seen"):
		return {"ok": false, "reason": "dialogue_not_seen", "card_available": false}
	world_state.npcs.erase("npc_felix")
	set_story_flag("felix_departed_after_boss3")
	return {
		"ok": true,
		"reason": "",
		"card_available": is_service_access_card_available(),
	}


# --- J09-07: CONFIGURABLE BIOFILM LAYERS, LATENTS, ANOMALOUS MUTATION [B] & SCENE 93 CUTOFF ---

const BIOFILM_EARLY_TRACE_ROOMS: Array[String] = ["a09_admin_hall", "a04_communications", "b01_corridor"]
const BIOFILM_ANNEX_ROOMS: Array[String] = [
	"an01_reception",
	"an02_training",
	"an03_workshop",
	"an04_alumni_it",
	"an05_assessments",
	"an06_storage",
]
const AN03_MUTATION_CANDIDATES: Array[String] = ["cf_an03_subject_01", "cf_an03_subject_02"]


## J09-07 / §6 / J09-T15: Configurable biofilm coverage by room and narrative milestone.
## Safe Rooms ALWAYS stay 0.0; NEVER causes automatic contact damage, airborne infection, or immunity.
func get_room_biofilm_intensity(room_id: String) -> float:
	if WorldState.DEFAULT_SAFE_ROOM_IDS.has(room_id):
		return 0.0
	if BIOFILM_ANNEX_ROOMS.has(room_id):
		if room_id == "an03_workshop" or room_id == "an05_assessments" or room_id == "an06_storage":
			return 0.90
		return 0.75
	if room_id == "x06_service_exterior":
		return 0.45
	# Early pale traces appear during/after Felix's 2nd segment (never permanently altering post-Annex rooms)
	if BIOFILM_EARLY_TRACE_ROOMS.has(room_id):
		if has_story_flag("felix_segment2_started") or has_story_flag("felix_chase_active") or has_story_flag("felix_trapped_b01"):
			return 0.25
	return 0.0


## J09-07 / §6 / CF09-13 / J09-T15 [B]: Triggers anomalous biofilm mutation on ONE selected LIVING Deformed in AN03.
## If the primary individual was killed before mutation, falls back to another living individual (NEVER resurrects dead).
func trigger_an03_biofilm_mutation_event() -> Dictionary:
	if has_story_flag("an03_anomalous_mutation_seen"):
		return {"triggered": false, "reason": "already_triggered", "entity_id": ""}
	for cand_id in AN03_MUTATION_CANDIDATES:
		var rec: Dictionary = world_state.get_enemy(cand_id)
		if rec.is_empty():
			continue
		if not bool(rec.get("alive", true)) or int(rec.get("hp", 0)) <= 0:
			continue
		var mres: Dictionary = world_state.apply_anomalous_biofilm_mutation(cand_id, "an03_biofilm_mutation_proto_b")
		if bool(mres.get("ok", false)):
			set_story_flag("an03_anomalous_mutation_seen")
			return {
				"triggered": true,
				"reason": "",
				"entity_id": cand_id,
				"used_fallback": cand_id != AN03_MUTATION_CANDIDATES[0],
				"grade": str(mres.get("grade", "")),
				"archetype_id": str(mres.get("archetype_id", "")),
				"anomaly_state": str(mres.get("anomaly_state", "")),
			}
	return {"triggered": false, "reason": "no_living_candidate", "entity_id": ""}


func awaken_latent_enemy(entity_id: String) -> Dictionary:
	return world_state.awaken_latent_enemy(entity_id)


## J09-07 / CF09-16 / J09-T16: Strict v0.9 scope cutoff at Scene 93 inside the Professional Annex (AN06).
## NEVER grants A06 key, SMG, post-Annex sub-boss, Trio 1/1/1, Alfa, or ending.
func trigger_v09_scene93_cutoff() -> Dictionary:
	set_story_flag("v09_cutoff_scene93_reached")
	return {
		"ok": true,
		"cutoff_scene": 93,
		"a06_open": can_pass_portal("a06_entry", "elisabeth"),
		"a06_key_granted": false,
		"smg_granted": false,
		"post_annex_triggered": false,
	}


func get_ammo_for_type(ammo_type: String) -> int:
	return int(ammo_by_type.get(ammo_type, 0))


func get_current_ammo() -> int:
	var w: WeaponData = get_equipped_weapon()
	return get_ammo_for_type(w.loaded_ammo_type)


func add_ammo(caliber_or_type: String, amount: int) -> String:
	var target_type: String = caliber_or_type
	if not BioDatabase.AMMO_CATALOG.has(target_type):
		match caliber_or_type:
			"12G": target_type = "12g_buckshot"
			"5.56mm": target_type = "556_nato"
			_: target_type = "9mm_pb"
	ammo_by_type[target_type] = int(ammo_by_type.get(target_type, 0)) + amount
	_sync_caliber_totals_from_types()
	EventBus.player_stats_changed.emit()
	var info: Dictionary = BioDatabase.get_ammo_info(target_type)
	return str(info.get("name", target_type))


func cycle_equipped_ammo_type() -> void:
	var w: WeaponData = get_equipped_weapon()
	if w.is_melee:
		EventBus.toast_message.emit("Arma corpo a corpo não utiliza munição.", Color(0.75, 0.88, 1.0))
		return
	var order: Array = BioDatabase.CALIBER_AMMO_ORDER.get(w.caliber, ["9mm_pb"]) as Array
	if order.size() <= 1:
		return
	var cur_idx: int = order.find(w.loaded_ammo_type)
	for offset in range(1, order.size() + 1):
		var cand: String = str(order[(cur_idx + offset) % order.size()])
		if get_ammo_for_type(cand) > 0 or cand == w.loaded_ammo_type:
			if cand == w.loaded_ammo_type:
				EventBus.toast_message.emit("Sem outra variante de munição %s na reserva." % w.caliber, Color(1.0, 0.72, 0.3))
				return
			# Return current mag bullets back to their reserve type before loading the new ammo type
			if w.mag_current > 0:
				ammo_by_type[w.loaded_ammo_type] = int(ammo_by_type.get(w.loaded_ammo_type, 0)) + w.mag_current
				w.mag_current = 0
			w.loaded_ammo_type = cand
			_sync_caliber_totals_from_types()
			var info: Dictionary = BioDatabase.get_ammo_info(cand)
			EventBus.toast_message.emit("Trocando para %s..." % str(info.get("name", cand)), info.get("color", Color(0.45, 0.95, 1.0)) as Color)
			reload_equipped_weapon(false)
			return


func get_weapon_reload_duration(w: WeaponData) -> float:
	var base_t: float = 1.25
	match get_weapon_class_key(w):
		"shotgun": base_t = 1.65
		"rifle": base_t = 1.40
		"smg": base_t = 1.32
		_: base_t = 1.18
	var fam: float = get_weapon_familiarity(w)
	var mult: float = lerpf(1.0, 0.72, fam)
	if w.attachment_id == "ext_mag":
		mult *= 0.75
	if infection >= 70.0:
		mult *= 1.30
	elif infection >= 40.0:
		mult *= 1.15
	return maxf(0.45, base_t * mult)


func reload_equipped_weapon(instant: bool = false) -> bool:
	var w: WeaponData = get_equipped_weapon()
	if w.is_melee:
		return false
	if is_reloading and not instant:
		return false
	var needed: int = w.capacity - w.mag_current
	if needed <= 0:
		EventBus.toast_message.emit("Pente de %s já está cheio!" % w.display_name, Color(0.6, 0.85, 1.0))
		return false
	var reserve: int = get_ammo_for_type(w.loaded_ammo_type)
	if reserve <= 0:
		# Fallback: auto-switch to another available ammo variant of the same caliber if present!
		var order: Array = BioDatabase.CALIBER_AMMO_ORDER.get(w.caliber, []) as Array
		var fallback_type: String = ""
		for cand_v in order:
			var cand: String = str(cand_v)
			if get_ammo_for_type(cand) > 0:
				fallback_type = cand
				break
		if fallback_type != "":
			if w.mag_current > 0:
				ammo_by_type[w.loaded_ammo_type] = int(ammo_by_type.get(w.loaded_ammo_type, 0)) + w.mag_current
				w.mag_current = 0
			w.loaded_ammo_type = fallback_type
			reserve = get_ammo_for_type(fallback_type)
			needed = w.capacity
		else:
			var ainfo: Dictionary = BioDatabase.get_ammo_info(w.loaded_ammo_type)
			EventBus.toast_message.emit("Sem munição reserva de %s!" % str(ainfo.get("name", w.caliber)), Color(1.0, 0.35, 0.35))
			return false

	if instant or in_safe_room or is_menu_open:
		_complete_reload_now()
		return true

	is_reloading = true
	reload_duration = get_weapon_reload_duration(w)
	reload_timer = reload_duration
	pending_reload_ammo_type = w.loaded_ammo_type
	AudioManager.play_sfx("tactical_open", -4.0, 0.08)
	var ammo_info: Dictionary = BioDatabase.get_ammo_info(w.loaded_ammo_type)
	EventBus.toast_message.emit("Recarregando %s [%s] (%.1fs)..." % [w.display_name, str(ammo_info.get("short_name", "")), reload_duration], Color(0.55, 0.92, 1.0))
	EventBus.player_stats_changed.emit()
	return true


func _complete_reload_now() -> void:
	var w: WeaponData = get_equipped_weapon()
	var needed: int = w.capacity - w.mag_current
	var reserve: int = get_ammo_for_type(w.loaded_ammo_type)
	if needed > 0 and reserve > 0:
		var loaded: int = mini(needed, reserve)
		w.mag_current += loaded
		ammo_by_type[w.loaded_ammo_type] = reserve - loaded
		_sync_caliber_totals_from_types()
		AudioManager.play_sfx("reload", -2.0, 0.04)
		var ammo_info: Dictionary = BioDatabase.get_ammo_info(w.loaded_ammo_type)
		EventBus.toast_message.emit("Pronto: %s [%s] (%d/%d)" % [w.display_name, str(ammo_info.get("short_name", "")), w.mag_current, w.capacity], Color(0.45, 0.95, 1.0))
	is_reloading = false
	reload_timer = 0.0
	pending_reload_ammo_type = ""
	EventBus.player_stats_changed.emit()


func cancel_reload_on_hit(world_pos: Vector2) -> void:
	if not is_reloading:
		return
	is_reloading = false
	reload_timer = 0.0
	pending_reload_ammo_type = ""
	EventBus.floating_text_requested.emit("RECARGA INTERROMPIDA!", world_pos + Vector2(0, -62), Color(1.0, 0.32, 0.25))
	EventBus.toast_message.emit("Golpe recebido! Recarga cancelada!", Color(1.0, 0.35, 0.3))
	EventBus.player_stats_changed.emit()


func consume_mag_ammo(count: int) -> int:
	var w: WeaponData = get_equipped_weapon()
	var used: int = mini(count, w.mag_current)
	w.mag_current -= used
	EventBus.player_stats_changed.emit()
	return used


func start_weapon_cooldown(w: WeaponData, extra_burst_sec: float = 0.0) -> void:
	if w == null:
		return
	var cls_key: String = get_weapon_class_key(w)
	var nov_cd: float = 0.78
	var exp_cd: float = 0.56
	match cls_key:
		"melee":
			nov_cd = get_balance("weapon_cooldowns", "melee_novice_sec", 0.28)
			exp_cd = get_balance("weapon_cooldowns", "melee_expert_sec", 0.16)
		"shotgun":
			nov_cd = get_balance("weapon_cooldowns", "shotgun_novice_sec", 1.72)
			exp_cd = get_balance("weapon_cooldowns", "shotgun_expert_sec", 1.28)
		"rifle":
			nov_cd = get_balance("weapon_cooldowns", "rifle_novice_sec", 1.42)
			exp_cd = get_balance("weapon_cooldowns", "rifle_expert_sec", 1.05)
		"smg":
			nov_cd = get_balance("weapon_cooldowns", "smg_novice_sec", 0.96)
			exp_cd = get_balance("weapon_cooldowns", "smg_expert_sec", 0.70)
		_:
			nov_cd = get_balance("weapon_cooldowns", "pistol_novice_sec", 0.78)
			exp_cd = get_balance("weapon_cooldowns", "pistol_expert_sec", 0.56)

	var fam: float = get_weapon_familiarity(w)
	var base_cd: float = lerpf(nov_cd, exp_cd, fam)

	# High-pressure / heavy-slug ammunition recoil modifier
	if not w.is_melee:
		match w.loaded_ammo_type:
			"12g_rslug":
				base_cd *= 1.10
			"556_ap", "9mm_spartan":
				base_cd *= 1.08
			"9mm_hydra", "12g_firefly":
				base_cd *= 1.04

	if w.perks.has("2comm"):
		base_cd *= 0.78
	if infection >= 70.0:
		base_cd *= 1.12

	var min_cd: float = 0.14 if w.is_melee else 0.38
	weapon_cooldown_max = maxf(min_cd, base_cd + maxf(0.0, extra_burst_sec))
	weapon_cooldown = weapon_cooldown_max
	weapon_cooldowns_by_id[w.id] = weapon_cooldown
	EventBus.player_stats_changed.emit()


func can_fire_realtime() -> bool:
	return not is_reloading and weapon_cooldown <= 0.01 and not is_world_paused()


func can_use_tech_module(cost: float) -> bool:
	if not has_cryo_belt_equipped():
		return false
	if battery_overheat_timer > 0.0:
		EventBus.toast_message.emit("SUPERAQUECIMENTO! Aguarde %.1fs para resfriar o cinto." % battery_overheat_timer, Color(1.0, 0.38, 0.22))
		return false
	if battery < cost:
		EventBus.toast_message.emit("Bateria insuficiente (%d%% necessário)." % int(cost), Color(1.0, 0.45, 0.45))
		return false
	return true


func consume_battery_and_add_heat(cost: float, heat_gain: float, world_pos: Vector2) -> void:
	battery = maxf(0.0, battery - cost)
	if is_reloading:
		cancel_reload_on_hit(world_pos)
	# Armor Thermal Defense slightly mitigates heat buildup
	var dissipation_factor: float = clampf(1.0 - float(get_equipped_armor().thermal_defense) * 0.012, 0.65, 1.0)
	battery_heat = clampf(battery_heat + heat_gain * dissipation_factor, 0.0, 100.0)
	if battery_heat >= 99.5:
		battery_heat = 100.0
		battery_overheat_timer = get_balance("cryo_belt", "overheat_duration_sec", 6.0)
		AudioManager.play_sfx("player_hurt", -3.0, 0.18)
		EventBus.floating_text_requested.emit("SUPERAQUECIMENTO! (%ds)" % int(round(battery_overheat_timer)), world_pos + Vector2(0, -70), Color(1.0, 0.38, 0.18))
		EventBus.toast_message.emit("ALERTA TÉRMICO: Cinto Criogênico em resfriamento forçado (%ds)!" % int(round(battery_overheat_timer)), Color(1.0, 0.42, 0.2))
	EventBus.player_stats_changed.emit()


func cycle_weapon_attachment(weapon_idx: int) -> String:
	if weapon_idx < 0 or weapon_idx >= weapons.size():
		return "Arma inválida."
	var w: WeaponData = weapons[weapon_idx]
	var order: Array[String] = ["strobe_light", "tactical_bayonet", "laser_sight", "underbarrel_taser", "ext_mag"]
	var idx: int = order.find(w.attachment_id)
	w.attachment_id = order[(idx + 1) % order.size()]
	var info: Dictionary = BioDatabase.get_attachment_info(w.attachment_id)
	AudioManager.play_sfx("reload", -3.0, 0.06)
	EventBus.player_stats_changed.emit()
	return "Slot Físico de %s: %s acoplado!" % [w.display_name, str(info.get("name", w.attachment_id))]


func tune_weapon(target_idx: int, donor_idx: int, use_super_tool: bool = false) -> String:
	if not is_workbench_available():
		return _workbench_locked_message()
	if use_super_tool and super_tools <= 0:
		return "Você precisa de 1 Kit de Precisão para Modificação sem destruir a arma doadora."
	if not use_super_tool and tools <= 0:
		return "Você precisa de 1 Kit de Armeiro para fazer Modificação."
	if target_idx == donor_idx:
		return "Escolha uma arma doadora diferente da arma alvo."
	if target_idx < 0 or target_idx >= weapons.size() or donor_idx < 0 or donor_idx >= weapons.size():
		return "Seleção de arma inválida."

	var target: WeaponData = weapons[target_idx]
	var donor: WeaponData = weapons[donor_idx]
	var atk_gain: int = maxi(3, int(floor(float(donor.attack_bonus) * 0.42)))
	var rng_gain: float = 14.0 if donor.range_px >= target.range_px else 6.0
	var cap_gain: int = 2 if donor.capacity >= target.capacity else 1

	target.attack_bonus += atk_gain
	target.range_px = minf(390.0, target.range_px + rng_gain)
	target.capacity += cap_gain
	var transferred_perks: PackedStringArray = PackedStringArray()
	for p in donor.perks:
		if not target.perks.has(p) and target.perks.size() < target.max_perks:
			target.perks.append(p)
			transferred_perks.append(p.to_upper())

	if not target.display_name.ends_with("+"):
		target.display_name += "+"

	if use_super_tool:
		super_tools -= 1
		donor.attack_bonus = maxi(6, int(floor(float(donor.attack_bonus) * 0.55)))
		donor.perks = PackedStringArray()
	else:
		tools -= 1
		weapons.remove_at(donor_idx)
		if equipped_weapon_index == donor_idx:
			equipped_weapon_index = target_idx if target_idx < donor_idx else maxi(0, target_idx - 1)
		elif equipped_weapon_index > donor_idx:
			equipped_weapon_index -= 1

	AudioManager.play_sfx("level_up", -3.0, 0.05)
	EventBus.player_stats_changed.emit()
	var perk_str: String = (" | Perks: " + ", ".join(transferred_perks)) if not transferred_perks.is_empty() else ""
	var tool_tag: String = "MOD. PREC." if use_super_tool else "MODIFICAÇÃO"
	return "%s! %s +%d ATK, +%dpx, +%d Cap%s" % [tool_tag, target.display_name, atk_gain, int(rng_gain), cap_gain, perk_str]


func tune_armor(target_idx: int, donor_idx: int, use_super_tool: bool = false) -> String:
	if not is_workbench_available():
		return _workbench_locked_message()
	if use_super_tool and super_tools <= 0:
		return "Você precisa de 1 Kit de Precisão para Modificação sem destruir a armadura doadora."
	if not use_super_tool and tools <= 0:
		return "Você precisa de 1 Kit de Armeiro para fazer Modificação de Armadura."
	if target_idx == donor_idx:
		return "Escolha uma armadura doadora diferente da armadura alvo."
	if target_idx < 0 or target_idx >= armors.size() or donor_idx < 0 or donor_idx >= armors.size():
		return "Seleção de armadura inválida."

	var target: ArmorData = armors[target_idx]
	var donor: ArmorData = armors[donor_idx]
	var def_gain: int = maxi(2, int(floor(float(donor.defense_bonus) * 0.4)))
	var tech_gain: int = maxi(2, int(floor(float(donor.thermal_defense) * 0.4)))
	var hp_gain: int = maxi(10, int(floor(float(donor.hp_bonus) * 0.4)))

	target.defense_bonus += def_gain
	target.thermal_defense += tech_gain
	target.hp_bonus += hp_gain
	if target_idx == equipped_armor_index:
		max_hp += hp_gain
		hp += hp_gain

	var transferred_perks: PackedStringArray = PackedStringArray()
	for p in donor.perks:
		if not target.perks.has(p) and target.perks.size() < target.max_perks:
			target.perks.append(p)
			transferred_perks.append(p.to_upper())

	if not target.display_name.ends_with("+"):
		target.display_name += "+"

	if use_super_tool:
		super_tools -= 1
		donor.defense_bonus = maxi(4, int(floor(float(donor.defense_bonus) * 0.55)))
		donor.perks = PackedStringArray()
	else:
		tools -= 1
		armors.remove_at(donor_idx)
		if equipped_armor_index == donor_idx:
			equipped_armor_index = target_idx if target_idx < donor_idx else maxi(0, target_idx - 1)
		elif equipped_armor_index > donor_idx:
			equipped_armor_index -= 1

	AudioManager.play_sfx("level_up", -3.0, 0.05)
	EventBus.player_stats_changed.emit()
	var perk_str: String = (" | Perks: " + ", ".join(transferred_perks)) if not transferred_perks.is_empty() else ""
	return "ARMADURA AJUSTADA! %s +%d DEF, +%d TECH, +%d HP%s" % [target.display_name, def_gain, tech_gain, hp_gain, perk_str]


func apply_status(status_id: String, duration: float, world_pos: Vector2) -> void:
	match status_id:
		"poison":
			if has_armor_perk("nopois"):
				EventBus.floating_text_requested.emit("IMUNE A POISON!", world_pos + Vector2(0, -52), Color(0.4, 1.0, 0.7))
				return
			poison_timer = maxf(poison_timer, duration)
			EventBus.floating_text_requested.emit("POISON!", world_pos + Vector2(0, -52), Color(0.4, 0.95, 0.35))
		"darkness":
			if has_armor_perk("nodark"):
				EventBus.floating_text_requested.emit("IMUNE A DARKNESS!", world_pos + Vector2(0, -52), Color(0.4, 1.0, 0.7))
				return
			darkness_timer = maxf(darkness_timer, duration)
			EventBus.floating_text_requested.emit("DARKNESS!", world_pos + Vector2(0, -52), Color(0.6, 0.5, 0.85))
		"stiff":
			if has_armor_perk("nostiff"):
				EventBus.floating_text_requested.emit("IMUNE A STIFF!", world_pos + Vector2(0, -52), Color(0.4, 1.0, 0.7))
				return
			stiff_timer = maxf(stiff_timer, duration)
			EventBus.floating_text_requested.emit("STIFF (LENTO)!", world_pos + Vector2(0, -52), Color(0.5, 0.75, 1.0))
	EventBus.player_stats_changed.emit()


func purify_statuses(world_pos: Vector2) -> void:
	poison_timer = 0.0
	darkness_timer = 0.0
	stiff_timer = 0.0
	_poison_accum = 0.0
	EventBus.floating_text_requested.emit("STATUS PURIFICADO!", world_pos + Vector2(0, -54), Color(0.35, 1.0, 0.8))
	EventBus.player_stats_changed.emit()


func _sync_legacy_medkit_total() -> void:
	medkits = maxi(0, medkits_s) + maxi(0, medkits_m) + maxi(0, medkits_l)


func _reconcile_legacy_medkits() -> void:
	var tiered_total: int = maxi(0, medkits_s) + maxi(0, medkits_m) + maxi(0, medkits_l)
	if tiered_total == 0 and medkits > 0:
		medkits_s = medkits
	_sync_legacy_medkit_total()


func add_medkit_tier(tier: String, amount: int = 1) -> void:
	var amt: int = maxi(0, amount)
	if amt <= 0:
		return
	match tier.to_lower():
		"m", "medium":
			medkits_m += amt
		"l", "large":
			medkits_l += amt
		_:
			medkits_s += amt
	_sync_legacy_medkit_total()
	EventBus.player_stats_changed.emit()


func get_medkit_tier_count(tier: String) -> int:
	_reconcile_legacy_medkits()
	match tier.to_lower():
		"m", "medium":
			return medkits_m
		"l", "large":
			return medkits_l
		_:
			return medkits_s


func get_medkit_heal_amount(tier: String, target_max_hp: int) -> int:
	var pct: float = get_balance("medkits", "s_heal_pct", 0.30)
	match tier.to_lower():
		"m", "medium":
			pct = get_balance("medkits", "m_heal_pct", 0.60)
		"l", "large":
			pct = get_balance("medkits", "l_heal_pct", 1.00)
	return maxi(1, int(round(float(maxi(1, target_max_hp)) * clampf(pct, 0.05, 1.0))))


func _consume_medkit_tier_raw(tier: String) -> bool:
	_reconcile_legacy_medkits()
	match tier.to_lower():
		"m", "medium":
			if medkits_m <= 0:
				return false
			medkits_m -= 1
		"l", "large":
			if medkits_l <= 0:
				return false
			medkits_l -= 1
		_:
			if medkits_s <= 0:
				return false
			medkits_s -= 1
	_sync_legacy_medkit_total()
	return true


func _pick_smallest_available_medkit_tier() -> String:
	_reconcile_legacy_medkits()
	if medkits_s > 0:
		return "s"
	if medkits_m > 0:
		return "m"
	if medkits_l > 0:
		return "l"
	return ""


## REV 1.1 (TS-01 / A06-A08): Tiered Medkit S/M/L healing (30%/60%/100% of max HP, zero Manna reduction).
func use_medkit_tier(tier: String) -> bool:
	if is_game_over or is_victory or hp >= max_hp:
		return false
	var t_norm: String = tier.to_lower()
	if get_medkit_tier_count(t_norm) <= 0:
		return false
	if not _consume_medkit_tier_raw(t_norm):
		return false
	var heal_cap: int = get_medkit_heal_amount(t_norm, max_hp)
	var healed: int = mini(max_hp - hp, heal_cap)
	hp += healed
	var label_t: String = "M" if (t_norm == "m" or t_norm == "medium") else ("L" if (t_norm == "l" or t_norm == "large") else "S")
	AudioManager.play_sfx("heal", -2.5, 0.03)
	EventBus.toast_message.emit("Medkit %s usado! +%d HP" % [label_t, healed], Color(0.3, 1.0, 0.55))
	EventBus.player_stats_changed.emit()
	return true


func use_medkit() -> bool:
	var chosen: String = _pick_smallest_available_medkit_tier()
	if chosen == "":
		return false
	return use_medkit_tier(chosen)


func use_medkit_on_npc(npc_id: String, world_pos: Vector2 = Vector2.ZERO, tier: String = "") -> bool:
	var chosen: String = tier.to_lower() if tier != "" else _pick_smallest_available_medkit_tier()
	if chosen == "" or get_medkit_tier_count(chosen) <= 0:
		EventBus.toast_message.emit("Sem Medkits disponíveis!", Color(1.0, 0.45, 0.45))
		return false
	var rec_pre: Dictionary = world_state.get_npc(npc_id)
	var npc_max_hp: int = maxi(1, int(rec_pre.get("max_hp", 140)))
	var heal_amt: int = get_medkit_heal_amount(chosen, npc_max_hp)
	var res: Dictionary = world_state.treat_npc_with_medkit(npc_id, heal_amt)
	if not bool(res.get("ok", false)):
		return false
	_consume_medkit_tier_raw(chosen)
	AudioManager.play_sfx("heal", -2.5, 0.03)
	var rec: Dictionary = world_state.get_npc(npc_id)
	var nname: String = str(rec.get("display_name", "Sobrevivente"))
	var label_t: String = "M" if (chosen == "m" or chosen == "medium") else ("L" if (chosen == "l" or chosen == "large") else "S")
	if world_pos != Vector2.ZERO:
		EventBus.floating_text_requested.emit("+%d HP (MEDKIT %s)" % [int(res.get("healed", 0)), label_t], world_pos + Vector2(0, -56), Color(0.35, 1.0, 0.62))
	EventBus.toast_message.emit("Medkit %s aplicado em %s (+%d HP)." % [label_t, nname, int(res.get("healed", 0))], Color(0.35, 1.0, 0.62))
	EventBus.player_stats_changed.emit()
	return true


func use_veggie_extract_on_npc(npc_id: String, world_pos: Vector2 = Vector2.ZERO) -> bool:
	if veggie_extracts <= 0:
		EventBus.toast_message.emit("Sem Extrato Vegetal VitaTable disponível!", Color(1.0, 0.45, 0.45))
		return false
	var relief: int = int(round(get_balance("manna", "veggie_hp_relief", 35.0)))
	var res: Dictionary = world_state.treat_npc_with_veggie_extract(npc_id, relief)
	if not bool(res.get("ok", false)):
		return false
	veggie_extracts -= 1
	AudioManager.play_sfx("heal", -3.0, 0.05)
	var rec: Dictionary = world_state.get_npc(npc_id)
	var nname: String = str(rec.get("display_name", "Sobrevivente"))
	if world_pos != Vector2.ZERO:
		EventBus.floating_text_requested.emit("D-00 ESTABILIZADO!", world_pos + Vector2(0, -58), Color(0.45, 1.0, 0.65))
	EventBus.toast_message.emit("Extrato Vegetal aplicado em %s: contaminação D-00 estabilizada!" % nname, Color(0.45, 1.0, 0.65))
	EventBus.player_stats_changed.emit()
	return true


func use_battery_cell() -> bool:
	if battery_cells <= 0 or (battery >= max_battery and battery_heat <= 0.0 and battery_overheat_timer <= 0.0):
		return false
	battery_cells -= 1
	battery = minf(max_battery, battery + 55.0)
	battery_heat = maxf(0.0, battery_heat - 40.0)
	battery_overheat_timer = 0.0
	AudioManager.play_sfx("haste", -3.5, 0.04)
	EventBus.toast_message.emit("Célula de Bateria usada! +55% BAT e Resfriamento Térmico", Color(0.35, 0.92, 1.0))
	EventBus.player_stats_changed.emit()
	return true


func _get_player_world_pos() -> Vector2:
	if not is_inside_tree():
		return Vector2.ZERO
	var nodes: Array[Node] = get_tree().get_nodes_in_group("player")
	if not nodes.is_empty() and nodes[0] is Node2D:
		return (nodes[0] as Node2D).global_position
	return Vector2.ZERO


func _check_manna_stage_transitions(world_pos: Vector2 = Vector2.ZERO) -> void:
	var crisis_pct: float = get_balance("manna", "crisis_threshold_pct", 70.0)
	var ppos: Vector2 = world_pos if world_pos != Vector2.ZERO else _get_player_world_pos()
	var new_stage: int = 2 if infection >= crisis_pct else (1 if infection >= 40.0 else 0)
	if new_stage > _manna_stage_announced:
		if new_stage == 1:
			AudioManager.play_sfx("player_hurt", -6.0, 0.12)
			if ppos != Vector2.ZERO:
				EventBus.floating_text_requested.emit("FEBRE MANNA (40%)!", ppos + Vector2(0, -76), Color(1.0, 0.68, 0.28))
			EventBus.toast_message.emit("ALERTA MANNA (40% — FEBRE): Tremor nas mãos! Precisão -8% e recarga +15% lenta.", Color(1.0, 0.68, 0.28))
		elif new_stage == 2:
			AudioManager.play_sfx("player_hurt", -3.0, 0.08)
			if ppos != Vector2.ZERO:
				EventBus.floating_text_requested.emit("CRISE MANNA (70%)!", ppos + Vector2(0, -78), Color(1.0, 0.25, 0.35))
			EventBus.toast_message.emit("CRISE MANNA (70% — NECROSE): Dreno de HP ativo, fadiga motora (-18%) e mira instável!", Color(1.0, 0.25, 0.35))
	_manna_stage_announced = new_stage


func add_infection(amount: float, world_pos: Vector2) -> void:
	if is_game_over or is_victory or amount <= 0.0:
		return
	var mult: float = 0.55 if veggie_slow_timer > 0.0 else 1.0
	if infection_pause_timer > 0.0:
		mult *= get_balance("cryo_belt", "cryo_self_pause_inoculation_mult", 0.5)
	var gained: float = amount * mult
	infection = clampf(infection + gained, 0.0, 100.0)
	EventBus.floating_text_requested.emit("+%d%% MANNA!" % int(round(gained)), world_pos + Vector2(0, -68), Color(1.0, 0.35, 0.55))
	_check_manna_stage_transitions(world_pos)
	if infection >= 100.0:
		end_run("manna", world_pos)
		return
	EventBus.player_stats_changed.emit()


## BC-006: single, idempotent end-of-run path (HP 0 or MANNA 100%).
## Flags first, then stats sync (Elisabeth plays death), then the overlay signal — exactly once.
func end_run(reason: String, _world_pos: Vector2 = Vector2.ZERO) -> void:
	if is_game_over or is_victory:
		return
	is_game_over = true
	last_end_reason = reason
	is_reloading = false
	reload_timer = 0.0
	if reason == "manna":
		EventBus.toast_message.emit("CONTAMINAÇÃO MANNA 100%: Deformação irreversível!", Color(1.0, 0.2, 0.25))
	EventBus.player_stats_changed.emit()
	EventBus.game_over_triggered.emit()


func use_veggie_extract(world_pos: Vector2 = Vector2.ZERO) -> bool:
	if veggie_extracts <= 0:
		return false
	if infection <= 0.0 and hp >= max_hp and veggie_slow_timer > 30.0:
		return false
	veggie_extracts -= 1
	var dur: float = get_balance("manna", "veggie_duration_sec", 90.0)
	var relief: int = int(round(get_balance("manna", "veggie_hp_relief", 35.0)))
	veggie_slow_timer = maxf(veggie_slow_timer, dur)
	var mild_heal: int = mini(max_hp - hp, relief)
	hp += mild_heal
	AudioManager.play_sfx("heal", -3.0, 0.05)
	if world_pos != Vector2.ZERO:
		EventBus.floating_text_requested.emit("EXTRATO VEGETAL (-65% AVANÇO)", world_pos + Vector2(0, -56), Color(0.45, 1.0, 0.55))
	EventBus.toast_message.emit("Extrato Vegetal VitaTable: avanço da bactéria desacelerado (-65%% por %ds)!" % int(round(dur)), Color(0.45, 1.0, 0.55))
	EventBus.player_stats_changed.emit()
	return true


## REV 1.1 (A11) + J09-01 (V6-02 / CF09-10): Full Manna purge requires BOTH an active enabled local Purge Station AND a Purge Cartridge.
func use_purge_station(world_pos: Vector2 = Vector2.ZERO, station_id: String = "") -> bool:
	var effective_station: String = station_id if station_id != "" else active_purge_station_id
	if not in_safe_room or effective_station == "":
		EventBus.toast_message.emit("Cartucho de Purga exige uma Estação de Descontaminação ativa!", Color(1.0, 0.65, 0.28))
		return false
	if active_safe_room_id != "" and world_state.installed_services.has(active_safe_room_id):
		var local_ok: bool = has_safe_room_service(active_safe_room_id, "purge")
		if active_safe_room_id == "s02_sensory" and is_s02_purge_available():
			local_ok = true
		if not local_ok:
			EventBus.toast_message.emit("Esta Safe Room ainda não possui Estação de Purga instalada!", Color(1.0, 0.65, 0.28))
			return false
	if purge_cartridges <= 0:
		EventBus.toast_message.emit("Sem Cartuchos de Purga disponíveis!", Color(1.0, 0.35, 0.35))
		return false
	if infection <= 0.0 and poison_timer <= 0.0 and darkness_timer <= 0.0 and stiff_timer <= 0.0:
		EventBus.toast_message.emit("Organismo já está limpo (0% contaminação)!", Color(0.45, 0.95, 1.0))
		return false
	purge_cartridges -= 1
	infection = 0.0
	infection_pause_timer = 0.0
	_infection_drain_accum = 0.0
	poison_timer = 0.0
	darkness_timer = 0.0
	stiff_timer = 0.0
	AudioManager.play_sfx("level_up", -2.0, 0.04)
	if world_pos != Vector2.ZERO:
		EventBus.floating_text_requested.emit("PURGA COMPLETA: 0% MANNA!", world_pos + Vector2(0, -64), Color(0.35, 1.0, 0.85))
	EventBus.toast_message.emit("Estação de Descontaminação: Cepa Manna erradicada (0%%)! Restam %d cartucho(s)." % purge_cartridges, Color(0.35, 1.0, 0.82))
	EventBus.player_stats_changed.emit()
	return true


func get_cryo_self_reduction() -> float:
	var base_red: float = get_balance("cryo_belt", "cryo_self_base_reduction", 12.0)
	var per_lvl: float = get_balance("cryo_belt", "cryo_self_level_bonus", 4.0)
	return base_red + float(cryo_pulse_level - 1) * per_lvl


func get_cryo_shock_duration() -> float:
	var base_dur: float = get_balance("cryo_belt", "cryo_shock_base_duration_sec", 2.4)
	var per_lvl: float = get_balance("cryo_belt", "cryo_shock_level_bonus_sec", 0.45)
	return base_dur + float(cryo_pulse_level - 1) * per_lvl


func spend_bp_upgrade(stat_type: String) -> String:
	if not is_workbench_available():
		return _workbench_locked_message()
	var w: WeaponData = get_equipped_weapon()
	var a: ArmorData = get_equipped_armor()
	var cost: int = 12
	var msg: String = ""
	match stat_type:
		"gun_atk", "atk":
			cost = 12
			if bp < cost:
				return "Créditos insuficientes (precisa de %d CR)." % cost
			bp -= cost
			w.attack_bonus += 3
			msg = "Modificação: %s +3 ATK!" % w.display_name
		"gun_rng":
			cost = 10
			if bp < cost:
				return "Créditos insuficientes (precisa de %d CR)." % cost
			bp -= cost
			w.range_px = minf(400.0, w.range_px + 15.0)
			msg = "Modificação: %s +15px Alcance!" % w.display_name
		"gun_cap":
			cost = 12
			if bp < cost:
				return "Créditos insuficientes (precisa de %d CR)." % cost
			bp -= cost
			w.capacity += 2
			w.mag_current += 2
			msg = "Modificação: %s +2 Capacidade de Pente!" % w.display_name
		"gun_overpen":
			cost = 45
			if w.is_melee:
				return "Perfuração (OVERPEN) só pode ser instalada em armas de fogo."
			if w.perks.has("overpen"):
				return "%s já possui Perfuração (OVERPEN)." % w.display_name
			if w.perks.size() >= w.max_perks:
				return "%s não tem slots livres de modificação (%d/%d)." % [w.display_name, w.perks.size(), w.max_perks]
			if bp < cost or super_tools < 1:
				return "Modificação raríssima: exige %d Créditos e 1 Kit de Precisão!" % cost
			bp -= cost
			super_tools -= 1
			var new_pks: PackedStringArray = w.perks.duplicate()
			new_pks.append("overpen")
			w.perks = new_pks
			msg = "MOD RARA INSTALADA: %s agora possui OVERPEN (perfura múltiplos alvos)!" % w.display_name
		"armor_def":
			cost = 12
			if bp < cost:
				return "Créditos insuficientes (precisa de %d)." % cost
			bp -= cost
			a.defense_bonus += 3
			a.thermal_defense += 2
			msg = "Modificação: %s +3 DEF / +2 Dissipação!" % a.display_name
		"armor_hp", "hp":
			cost = 10
			if bp < cost:
				return "Créditos insuficientes (precisa de %d)." % cost
			bp -= cost
			a.hp_bonus += 20
			max_hp += 20
			hp += 20
			msg = "Modificação: %s +20 HP Máximo!" % a.display_name
		"battery_cap":
			cost = 10
			if bp < cost:
				return "Créditos insuficientes (precisa de %d)." % cost
			bp -= cost
			max_battery += 12.0
			battery = minf(max_battery, battery + 12.0)
			battery_heat = maxf(0.0, battery_heat - 20.0)
			msg = "Cinto Criogênico: +12% Capacidade de Bateria & Resfriamento!"
		"cryo_power":
			cost = 14
			if bp < cost:
				return "Créditos insuficientes (precisa de %d)." % cost
			bp -= cost
			cryo_pulse_level += 1
			msg = "Pulso Criogênico Nv.%d! Maior contenção de Manna e Shock mais longo!" % cryo_pulse_level
		_:
			return ""
	AudioManager.play_sfx("level_up", -3.0, 0.05)
	EventBus.player_stats_changed.emit()
	return msg


func get_current_range_px() -> float:
	var w: WeaponData = get_equipped_weapon()
	var base_range: float = w.range_px
	if not w.is_melee:
		var ammo_info: Dictionary = BioDatabase.get_ammo_info(w.loaded_ammo_type)
		base_range *= float(ammo_info.get("range_mult", 1.0))
	if w.supports_attachment and w.attachment_id == "laser_sight":
		base_range *= 1.12
	return base_range


func compute_hit_chance(w: WeaponData, dist_px: float) -> float:
	if w == null:
		return 0.9
	var eff_r: float = maxf(1.0, get_current_range_px())
	if w.is_melee:
		return 1.0 if dist_px <= eff_r + 14.0 else 0.0
	var cls: String = get_weapon_class_key(w)
	var base_in: float = get_balance("accuracy", "in_range_" + cls, 0.92)
	var min_nov: float = get_balance("accuracy", "out_novice_" + cls, 0.35)
	var min_exp: float = get_balance("accuracy", "out_expert_" + cls, 0.72)
	var max_mult: float = maxf(1.2, get_balance("accuracy", "falloff_max_mult", 2.0))
	var focus_bonus: float = get_balance("accuracy", "focus_crit_bonus", 0.12) if (focus_charge >= 85.0 or laser_crit_ready) else 0.0
	var fam: float = get_weapon_familiarity(w)
	# Manna biological fever tremor reduces steadiness (-8% at >=40%, -15% at >=70%)
	var manna_mult: float = 0.85 if infection >= 70.0 else (0.92 if infection >= 40.0 else 1.0)
	var in_chance: float = clampf((base_in + focus_bonus) * manna_mult, 0.0, 1.0)
	if dist_px <= eff_r:
		return in_chance
	# Smooth progressive accuracy drop from 1x to 2x effective radius (Cora's curve, no abrupt cliff)
	var t: float = clampf((dist_px - eff_r) / maxf(1.0, eff_r * (max_mult - 1.0)), 0.0, 1.0)
	var smooth_t: float = t * t * (3.0 - 2.0 * t)
	var out_floor: float = clampf((lerpf(min_nov, min_exp, fam) + focus_bonus * 0.5) * manna_mult, 0.1, 0.96)
	return clampf(lerpf(in_chance, out_floor, smooth_t), 0.1, 1.0)


func get_total_attack() -> int:
	return base_attack + get_equipped_weapon().attack_bonus


func get_total_defense() -> int:
	return 4 + level * 2 + get_equipped_armor().defense_bonus


func get_exp_for_next_level(lvl: int) -> int:
	if EXP_CHART.has(lvl):
		return int(EXP_CHART[lvl])
	return 1100 + (lvl - 15) * 450


func get_hp_for_level(lvl: int) -> int:
	if lvl <= 1:
		return 445
	return int(floor(445.0 + (9999.0 - 445.0) * pow(float(lvl - 1) / 98.0, 1.1)))


func get_formatted_play_time() -> String:
	var total: int = int(play_time_seconds)
	var hrs: int = total / 3600
	var mins: int = (total % 3600) / 60
	var secs: int = total % 60
	return "%02d:%02d:%02d" % [hrs, mins, secs]


func tick_realtime(delta: float, is_player_moving_fast: bool = false) -> void:
	if dialogue_close_grace_timer > 0.0:
		dialogue_close_grace_timer = maxf(0.0, dialogue_close_grace_timer - delta)

	if not is_game_over and not is_victory:
		play_time_seconds += delta

	if is_world_paused():
		return

	# Complementary world clock (Ed #4 & C4-P07): freezes in menus, dialogues, cutscenes, and Safe Rooms
	if not in_safe_room:
		world_state.tick_eligible_clock(delta, current_room_id)
	if pursuer_delay_timer > 0.0:
		pursuer_delay_timer = maxf(0.0, pursuer_delay_timer - delta)

	var changed: bool = false
	var immediate_sync: bool = false

	# Real-time weapon cycle cooldown (including stored per-weapon pump/recoil timers)
	if weapon_cooldown > 0.0:
		weapon_cooldown = maxf(0.0, weapon_cooldown - delta)
		if weapon_cooldown <= 0.0:
			immediate_sync = true
		changed = true
	if not weapon_cooldowns_by_id.is_empty():
		var expired_ids: Array[String] = []
		for wid_v in weapon_cooldowns_by_id.keys():
			var wid: String = str(wid_v)
			var rem: float = maxf(0.0, float(weapon_cooldowns_by_id[wid]) - delta)
			if rem <= 0.0:
				expired_ids.append(wid)
			else:
				weapon_cooldowns_by_id[wid] = rem
		for ex_id in expired_ids:
			weapon_cooldowns_by_id.erase(ex_id)

	# Real-time physical attachment secondary fire cooldown
	if attachment_cooldown > 0.0:
		attachment_cooldown = maxf(0.0, attachment_cooldown - delta)
		changed = true

	# Real-time reload under pressure
	if is_reloading:
		reload_timer = maxf(0.0, reload_timer - delta)
		changed = true
		if reload_timer <= 0.0:
			_complete_reload_now()

	# Critical Focus Ring buildup (builds faster when standing still / with weapon familiarity / with Laser Sight)
	var w: WeaponData = get_equipped_weapon()
	var fam: float = get_weapon_familiarity(w)
	var focus_rate: float = (18.0 if is_player_moving_fast else 56.0) * lerpf(1.0, 1.38, fam)
	if w.attachment_id == "laser_sight":
		focus_rate *= 1.45
	if infection >= 70.0:
		focus_rate *= 0.55
	elif infection >= 40.0:
		focus_rate *= 0.72
	if laser_crit_ready:
		focus_charge = 100.0
	elif focus_charge < 100.0 and not is_reloading:
		focus_charge = minf(100.0, focus_charge + focus_rate * delta)
		changed = true

	# Manna Bacterial Contamination Proliferation (slowed by VitaTable veggies, frozen by Cryo-Self Pulse)
	if veggie_slow_timer > 0.0:
		veggie_slow_timer = maxf(0.0, veggie_slow_timer - delta)
		changed = true
	if infection_pause_timer > 0.0:
		infection_pause_timer = maxf(0.0, infection_pause_timer - delta)
		changed = true
	elif infection > 0.0 and not (in_safe_room and get_balance_bool("manna", "pause_in_safe_room", true)):
		var mult_rate: float = get_balance("manna", "growth_per_sec", 0.34)
		if veggie_slow_timer > 0.0:
			mult_rate *= get_balance("manna", "veggie_slow_mult", 0.35)
		infection = clampf(infection + mult_rate * delta, 0.0, 100.0)
		_check_manna_stage_transitions()
		changed = true
		var crisis_pct: float = get_balance("manna", "crisis_threshold_pct", 70.0)
		if infection >= crisis_pct:
			var drain_int: float = get_balance("manna", "crisis_hp_drain_interval_sec", 2.0)
			var drain_amt: int = int(round(get_balance("manna", "crisis_hp_drain_amount", 5.0)))
			_infection_drain_accum += delta
			if _infection_drain_accum >= drain_int:
				_infection_drain_accum -= drain_int
				hp = maxi(1, hp - drain_amt)
				immediate_sync = true
				var ppos: Vector2 = _get_player_world_pos()
				if ppos != Vector2.ZERO:
					EventBus.floating_text_requested.emit("-%d HP (MANNA)" % drain_amt, ppos + Vector2(0, -52), Color(0.96, 0.26, 0.42))
		if infection >= 100.0:
			end_run("manna", _get_player_world_pos())
			return
	else:
		_check_manna_stage_transitions()

	# Portable Tech Battery Thermodynamics (Heat dissipation & Overheat timer)
	var overheat_dur: float = maxf(0.5, get_balance("cryo_belt", "overheat_duration_sec", 6.0))
	if battery_overheat_timer > 0.0:
		battery_overheat_timer = maxf(0.0, battery_overheat_timer - delta)
		battery_heat = (battery_overheat_timer / overheat_dur) * 100.0
		if battery_overheat_timer <= 0.0:
			battery_heat = 0.0
			immediate_sync = true
			EventBus.toast_message.emit("Módulos do cinto resfriados e operacionais!", Color(0.35, 0.95, 1.0))
		changed = true
	elif battery_heat > 0.0:
		var cool_safe: float = get_balance("cryo_belt", "heat_cool_safe_room_per_sec", 30.0)
		var cool_base: float = get_balance("cryo_belt", "heat_cool_per_sec", 8.0)
		var cool_rate: float = cool_safe if in_safe_room else (cool_base + float(get_equipped_armor().thermal_defense) * 0.18)
		battery_heat = maxf(0.0, battery_heat - cool_rate * delta)
		changed = true

	if poison_timer > 0.0:
		poison_timer = maxf(0.0, poison_timer - delta)
		_poison_accum += delta
		if _poison_accum >= 1.0:
			_poison_accum -= 1.0
			hp = maxi(1, hp - 10)
			immediate_sync = true
		changed = true

	if darkness_timer > 0.0:
		darkness_timer = maxf(0.0, darkness_timer - delta)
		changed = true

	if stiff_timer > 0.0:
		stiff_timer = maxf(0.0, stiff_timer - delta)
		changed = true

	var bat_regen: float = get_balance("cryo_belt", "battery_regen_safe_room_per_sec", 14.0) if in_safe_room else get_balance("cryo_belt", "battery_regen_per_sec", 0.45)
	if battery < max_battery and battery_overheat_timer <= 0.0:
		battery = minf(max_battery, battery + bat_regen * delta)
		changed = true

	if in_safe_room:
		if poison_timer > 0.0 or darkness_timer > 0.0 or stiff_timer > 0.0:
			poison_timer = 0.0
			darkness_timer = 0.0
			stiff_timer = 0.0
			changed = true
		# BC-001 & REV 1.1 (A09): FPS-independent regen (Safe Room default is strictly 0.0 HP/s!)
		if hp < max_hp:
			_safe_heal_accum += get_balance("safe_room", "hp_regen_per_sec", 0.0) * delta
			var gain: int = int(floor(_safe_heal_accum))
			if gain > 0:
				_safe_heal_accum -= float(gain)
				hp = mini(max_hp, hp + gain)
				changed = true
		if hp >= max_hp:
			_safe_heal_accum = 0.0
	else:
		_safe_heal_accum = 0.0

	if changed:
		_hud_sync_accum += delta
		if immediate_sync or _hud_sync_accum >= 0.08:
			_hud_sync_accum = 0.0
			EventBus.player_stats_changed.emit()


func is_atb_ready() -> bool:
	return weapon_cooldown <= 0.01 and not is_reloading


func consume_atb() -> void:
	start_weapon_cooldown(get_equipped_weapon())


func apply_damage(amount: int, world_pos: Vector2) -> void:
	if is_game_over or is_victory:
		return
	var mitigated: int = maxi(8, amount - int(floor(float(get_total_defense()) * 0.55)))
	if level >= 4:
		mitigated = int(round(float(mitigated) * 0.75))

	hp = maxi(0, hp - mitigated)
	last_damage_taken_sec = play_time_seconds
	AudioManager.play_sfx("player_hurt", -2.0, 0.05)
	EventBus.floating_text_requested.emit("-%d" % mitigated, world_pos + Vector2(0, -40), Color(1.0, 0.28, 0.32))
	EventBus.screen_shake_requested.emit(7.0, 0.22)

	# Taking damage interrupts real-time reload and resets Critical Focus!
	if is_reloading:
		cancel_reload_on_hit(world_pos)
	focus_charge = maxf(0.0, focus_charge - 35.0)

	# Auto-Heal armor perk: auto-triggers Medkit below 25% HP
	if hp > 0 and hp < int(max_hp * 0.25) and has_armor_perk("autoheal") and medkits > 0:
		use_medkit()
		EventBus.floating_text_requested.emit("AUTO-MEDKIT!", world_pos + Vector2(0, -64), Color(0.3, 1.0, 0.6))

	if hp <= 0:
		if active_character_id == "felix" and is_felix_chase_active():
			end_run("felix_captured", world_pos)
		else:
			end_run("hp", world_pos)
		return
	EventBus.player_stats_changed.emit()
	EventBus.player_hit_flinch.emit()


func heal_player(amount: int, world_pos: Vector2) -> void:
	var healed: int = mini(max_hp - hp, amount)
	hp += healed
	EventBus.floating_text_requested.emit("+%d HP" % healed, world_pos + Vector2(0, -44), Color(0.25, 1.0, 0.55))
	EventBus.player_stats_changed.emit()


func register_bestiary_kill(bestiary_id: String) -> void:
	bestiary_kills[bestiary_id] = int(bestiary_kills.get(bestiary_id, 0)) + 1


func award_exp_and_bp(exp_gain: int, bp_gain: int, world_pos: Vector2) -> void:
	exp += exp_gain
	bp += bp_gain
	while exp >= exp_to_next:
		exp -= exp_to_next
		level += 1
		exp_to_next = get_exp_for_next_level(level)
		var new_max: int = get_hp_for_level(level) + get_equipped_armor().hp_bonus
		var hp_diff: int = maxi(20, new_max - max_hp)
		max_hp += hp_diff
		hp = max_hp
		max_battery += 15.0
		battery = max_battery
		battery_heat = 0.0
		battery_overheat_timer = 0.0
		base_attack += 4
		AudioManager.play_sfx("level_up", -1.5, 0.0)
		EventBus.floating_text_requested.emit("LEVEL UP! LV.%d" % level, world_pos + Vector2(0, -64), Color(1.0, 0.88, 0.3))
		EventBus.toast_message.emit("Nível %d alcançado! HP e Bateria do Cinto restaurados." % level, Color(1.0, 0.85, 0.3))
	EventBus.player_stats_changed.emit()


func set_menu_open(open: bool) -> void:
	is_menu_open = open
	EventBus.player_stats_changed.emit()


func set_dialogue_open(open: bool) -> void:
	is_dialogue_open = open
	if not open:
		dialogue_close_grace_timer = 0.22
	EventBus.player_stats_changed.emit()


# --- SAVE / LOAD / AUTOSAVE SYSTEM (delegates to SaveService; persists on desktop & Web IndexedDB) ---

func get_save_paths() -> Dictionary:
	var base: String = save_path_override if save_path_override != "" else SAVE_PATH
	return SaveService.make_path_set(base)


func get_autosave_paths() -> Dictionary:
	var base: String = autosave_path_override if autosave_path_override != "" else AUTOSAVE_PATH
	return SaveService.make_path_set(base)


func has_save_file() -> bool:
	return SaveService.has_any_save(get_save_paths())


func has_autosave_file() -> bool:
	return SaveService.has_any_save(get_autosave_paths())


func has_any_continue_save() -> bool:
	return has_save_file() or has_autosave_file()


func get_perspective_distance(a: Vector2, b: Vector2, y_scale: float = 0.8) -> float:
	var ys: float = maxf(0.1, y_scale)
	return Vector2(a.x - b.x, (a.y - b.y) / ys).length()


## REV 1.1 (A01-A03): Manual Save Point (Relógio de Ponto) danger & proximity check.
## Outside Safe Rooms, blocks during recent damage or immediate hostile enemy with clear LOS;
## allows saving when enemies are distant, unaware (IDLE), or behind solid walls.
func can_manual_save_now(tree: SceneTree = null, player_pos: Vector2 = Vector2.ZERO, collision_img: Image = null) -> Dictionary:
	if is_game_over or is_victory or hp <= 0:
		return {"allowed": false, "reason": "dead"}
	if is_felix_chase_active():
		return {"allowed": false, "reason": "chase_active"}
	if not in_safe_room and active_save_terminal_id == "":
		return {"allowed": false, "reason": "no_terminal"}
	if in_safe_room:
		return {"allowed": true, "reason": ""}

	var dmg_block_sec: float = get_balance("save_point", "recent_damage_block_sec", 3.0)
	if (play_time_seconds - last_damage_taken_sec) < dmg_block_sec:
		return {"allowed": false, "reason": "recent_damage"}

	var threat_r: float = get_balance("save_point", "threat_radius_px", 220.0)
	var eff_tree: SceneTree = tree if tree != null else (get_tree() if is_inside_tree() else null)
	if eff_tree != null:
		for node in eff_tree.get_nodes_in_group("enemies"):
			if not (node is Node2D) or not is_instance_valid(node):
				continue
			var en_hp: int = int(node.get("hp"))
			if en_hp <= 0:
				continue
			# EnemyBase.AIState: 0 = IDLE, 12 = DYING; 1..11 = hostile/alert states
			var en_state: int = int(node.get("state"))
			if en_state == 0 or en_state == 12:
				continue
			var en_pos: Vector2 = (node as Node2D).global_position
			if player_pos.distance_to(en_pos) <= threat_r:
				if collision_img == null or CombatResolver.has_line_of_sight(collision_img, player_pos, en_pos):
					return {"allowed": false, "reason": "immediate_danger"}
	return {"allowed": true, "reason": ""}


func _build_save_payload(player_world_pos: Vector2, save_kind: String) -> Dictionary:
	_reconcile_legacy_medkits()
	if is_inside_tree():
		world_state.snapshot_live_enemies_in_tree(get_tree(), current_room_id)
		world_state.snapshot_live_npcs_in_tree(get_tree(), current_room_id)
	snapshot_active_character_profile(player_world_pos)

	var room_data: Dictionary = RoomDatabase.get_room(current_room_id)
	return {
		"version": SAVE_CURRENT_VERSION,
		"save_kind": save_kind,
		"campaign_mode": campaign_mode,
		"timestamp": Time.get_datetime_string_from_system(false, true),
		"saved_unix_time": int(Time.get_unix_time_from_system()),
		"room_id": current_room_id,
		"room_title": str(room_data.get("title", current_room_id)),
		"player_x": player_world_pos.x,
		"player_y": player_world_pos.y,
		"active_character_id": active_character_id,
		"active_character_index": active_character_index,
		"character_profiles": character_profiles.duplicate(true),
		"level": level,
		"exp": exp,
		"exp_to_next": exp_to_next,
		"hp": hp,
		"max_hp": max_hp,
		"battery": battery,
		"max_battery": max_battery,
		"base_attack": base_attack,
		"bp": bp,
		"play_time_seconds": play_time_seconds,
		"medkits": medkits,
		"medkits_s": medkits_s,
		"medkits_m": medkits_m,
		"medkits_l": medkits_l,
		"battery_cells": battery_cells,
		"veggie_extracts": veggie_extracts,
		"purge_cartridges": purge_cartridges,
		"tools": tools,
		"super_tools": super_tools,
		"cryo_pulse_level": cryo_pulse_level,
		"infection": infection,
		"infection_pause_timer": infection_pause_timer,
		"veggie_slow_timer": veggie_slow_timer,
		"battery_heat": battery_heat,
		"battery_overheat_timer": battery_overheat_timer,
		"ammo_by_caliber": ammo_by_caliber,
		"ammo_by_type": ammo_by_type,
		"weapons": _serialize_weapons_list(weapons),
		"armors": _serialize_armors_list(armors),
		"equipped_weapon_index": equipped_weapon_index,
		"equipped_armor_index": equipped_armor_index,
		"has_keycard": has_keycard,
		"active_credentials": active_credentials.duplicate(true),
		"active_key_items": active_key_items.duplicate(true),
		"gala_south_door_unlocked": gala_south_door_unlocked,
		"collected_pickups": collected_pickups,
		"defeated_enemy_keys": defeated_enemy_keys,
		"triggered_hazards": triggered_hazards,
		"seen_dialogues": seen_dialogues,
		"bestiary_kills": bestiary_kills,
		"weapon_familiarity": weapon_familiarity,
		"world_state": world_state.serialize(),
	}


func _write_save_slot(paths: Dictionary, player_world_pos: Vector2, save_kind: String) -> Dictionary:
	var payload: Dictionary = _build_save_payload(player_world_pos, save_kind)
	return SaveService.write_atomic(
		payload,
		paths,
		RoomDatabase.ROOM_META,
		BioDatabase.get_weapon_catalog_by_id(),
		BioDatabase.get_armor_catalog_by_id()
	)


func save_game(player_world_pos: Vector2 = Vector2(-1, -1)) -> bool:
	var res: Dictionary = _write_save_slot(get_save_paths(), player_world_pos, "manual")
	if not bool(res.get("ok", false)):
		EventBus.toast_message.emit("Erro ao gravar progresso! Save anterior preservado.", Color(1.0, 0.3, 0.3))
		return false

	AudioManager.play_sfx("heal", -3.0, 0.0)
	EventBus.toast_message.emit("Registro efetuado no Relógio de Ponto!", Color(0.35, 1.0, 0.7))
	return true


## REV 1.1 (A01-A04): Strict manual save at a Relógio de Ponto / Safe Room terminal.
## Enforces proximity + immediate-danger check and ONLY reports success after atomic write succeeds.
func save_game_at_terminal(terminal_id: String, player_world_pos: Vector2 = Vector2(-1, -1), tree: SceneTree = null, collision_img: Image = null) -> Dictionary:
	var prev_term: String = active_save_terminal_id
	if terminal_id != "":
		active_save_terminal_id = terminal_id
	var check: Dictionary = can_manual_save_now(tree, player_world_pos, collision_img)
	if not bool(check.get("allowed", false)):
		active_save_terminal_id = prev_term
		var reason: String = str(check.get("reason", "blocked"))
		if reason == "immediate_danger" or reason == "recent_damage":
			EventBus.toast_message.emit("Perigo imediato! Afaste ameaças antes de registrar no Relógio de Ponto.", Color(1.0, 0.45, 0.32))
		elif reason == "no_terminal":
			EventBus.toast_message.emit("Aproxime-se de um Relógio de Ponto ou Safe Room para registrar.", Color(1.0, 0.65, 0.3))
		return {"ok": false, "reason": reason}

	var res: Dictionary = _write_save_slot(get_save_paths(), player_world_pos, "manual")
	if not bool(res.get("ok", false)):
		EventBus.toast_message.emit("Erro ao gravar progresso! Save anterior preservado.", Color(1.0, 0.3, 0.3))
		return {"ok": false, "reason": str(res.get("error", "write_failed"))}

	AudioManager.play_sfx("heal", -3.0, 0.0)
	EventBus.toast_message.emit("Registro efetuado no Relógio de Ponto!", Color(0.35, 1.0, 0.7))
	return {"ok": true, "reason": ""}


## REV 1.1 (A05 / A05b): Independent Autosave slot, strictly triggered ONLY on settled entry
## into an unlocked Safe Room. Never overwrites manual save and never fires twice in the same stay.
func autosave_safe_room(safe_room_id: String, player_world_pos: Vector2) -> bool:
	if safe_room_id == "" or not in_safe_room or is_game_over or is_victory or hp <= 0 or is_felix_chase_active():
		return false
	if _autosaved_safe_room_id == safe_room_id:
		return false
	var res: Dictionary = _write_save_slot(get_autosave_paths(), player_world_pos, "autosave")
	if not bool(res.get("ok", false)):
		return false
	_autosaved_safe_room_id = safe_room_id
	return true


func reset_safe_room_autosave_latch() -> void:
	_autosaved_safe_room_id = ""


func get_save_summary(campaign_only: bool = false) -> Dictionary:
	return SaveService.load_best(
		get_save_paths(),
		RoomDatabase.ROOM_META,
		BioDatabase.get_weapon_catalog_by_id(),
		BioDatabase.get_armor_catalog_by_id(),
		campaign_only
	)


func get_autosave_summary(campaign_only: bool = false) -> Dictionary:
	return SaveService.load_best(
		get_autosave_paths(),
		RoomDatabase.ROOM_META,
		BioDatabase.get_weapon_catalog_by_id(),
		BioDatabase.get_armor_catalog_by_id(),
		campaign_only
	)


func get_latest_save_slot(campaign_only: bool = false) -> String:
	var man: Dictionary = get_save_summary(campaign_only)
	var auto: Dictionary = get_autosave_summary(campaign_only)
	if man.is_empty() and auto.is_empty():
		return ""
	if man.is_empty():
		return "autosave"
	if auto.is_empty():
		return "manual"
	var t_man: int = int(man.get("saved_unix_time", 0))
	var t_auto: int = int(auto.get("saved_unix_time", 0))
	return "autosave" if t_auto > t_man else "manual"


func _apply_loaded_save_data(data: Dictionary) -> void:
	var saved_campaign: bool = bool(data.get("campaign_mode", false))
	reset_run(saved_campaign)

	var loaded_cid: String = str(data.get("active_character_id", ""))
	var cid_idx: int = get_character_index_for_id(loaded_cid)
	if cid_idx >= 0:
		active_character_id = loaded_cid
		active_character_index = cid_idx
	else:
		active_character_index = clampi(int(data.get("active_character_index", 0)), 0, PLAYABLE_CHARACTERS.size() - 1)
		active_character_id = str(PLAYABLE_CHARACTERS[active_character_index].get("id", "elisabeth"))

	if data.get("character_profiles") is Dictionary:
		character_profiles = (data["character_profiles"] as Dictionary).duplicate(true)

	level = int(data.get("level", 1))
	exp = int(data.get("exp", 0))
	exp_to_next = int(data.get("exp_to_next", get_exp_for_next_level(level)))
	max_hp = int(data.get("max_hp", 445))
	hp = clampi(int(data.get("hp", max_hp)), 1, max_hp)
	max_battery = float(data.get("max_battery", data.get("max_pe", 100.0)))
	battery = clampf(float(data.get("battery", data.get("pe", max_battery))), 0.0, max_battery)
	base_attack = int(data.get("base_attack", 25))
	bp = int(data.get("bp", 0))
	play_time_seconds = float(data.get("play_time_seconds", 0.0))
	if data.has("medkits_s") or data.has("medkits_m") or data.has("medkits_l"):
		medkits_s = maxi(0, int(data.get("medkits_s", 0)))
		medkits_m = maxi(0, int(data.get("medkits_m", 0)))
		medkits_l = maxi(0, int(data.get("medkits_l", 0)))
	else:
		medkits_s = maxi(0, int(data.get("medkits", 0 if saved_campaign else 3)))
		medkits_m = 0
		medkits_l = 0
	_sync_legacy_medkit_total()
	battery_cells = int(data.get("battery_cells", data.get("pe_lights", 2)))
	veggie_extracts = int(data.get("veggie_extracts", 2))
	purge_cartridges = int(data.get("purge_cartridges", 2))
	tools = int(data.get("tools", 2))
	super_tools = int(data.get("super_tools", 1))
	cryo_pulse_level = maxi(1, int(data.get("cryo_pulse_level", 1)))
	infection = clampf(float(data.get("infection", 0.0)), 0.0, 99.0)
	infection_pause_timer = maxf(0.0, float(data.get("infection_pause_timer", 0.0)))
	veggie_slow_timer = maxf(0.0, float(data.get("veggie_slow_timer", 0.0)))
	battery_heat = clampf(float(data.get("battery_heat", 0.0)), 0.0, 100.0)
	battery_overheat_timer = maxf(0.0, float(data.get("battery_overheat_timer", 0.0)))

	if data.get("ammo_by_type") is Dictionary:
		var saved_types: Dictionary = data["ammo_by_type"] as Dictionary
		for k in saved_types.keys():
			ammo_by_type[str(k)] = int(saved_types[k])
		_sync_caliber_totals_from_types()
	elif data.get("ammo_by_caliber") is Dictionary:
		var saved_cal: Dictionary = data["ammo_by_caliber"] as Dictionary
		ammo_by_type["9mm_pb"] = int(saved_cal.get("9mm", 120))
		ammo_by_type["12g_buckshot"] = int(saved_cal.get("12G", 24))
		ammo_by_type["556_nato"] = int(saved_cal.get("5.56mm", 90))
		_sync_caliber_totals_from_types()

	if data.get("weapons") is Array:
		var loaded_weapons: Array[WeaponData] = _deserialize_weapons_list(data["weapons"] as Array)
		if not loaded_weapons.is_empty():
			weapons = loaded_weapons

	if data.get("armors") is Array:
		var loaded_armors: Array[ArmorData] = _deserialize_armors_list(data["armors"] as Array)
		if not loaded_armors.is_empty():
			armors = loaded_armors

	equipped_weapon_index = clampi(int(data.get("equipped_weapon_index", 0)), 0, maxi(0, weapons.size() - 1))
	equipped_armor_index = clampi(int(data.get("equipped_armor_index", 0)), 0, maxi(0, armors.size() - 1))
	current_room_id = str(data.get("room_id", "gala_hall"))
	saved_player_pos = Vector2(float(data.get("player_x", -1.0)), float(data.get("player_y", -1.0)))
	has_keycard = bool(data.get("has_keycard", false))
	if data.get("active_credentials") is Dictionary:
		active_credentials = (data["active_credentials"] as Dictionary).duplicate(true)
	elif has_keycard:
		# Legacy migration strictly limited to legacy_evac_keycard (never escalates to v0.9 doors)
		active_credentials = {"legacy_evac_keycard": true}
	else:
		active_credentials = {}
	if data.get("active_key_items") is Dictionary:
		active_key_items = (data["active_key_items"] as Dictionary).duplicate(true)
	else:
		active_key_items = {}
	gala_south_door_unlocked = bool(data.get("gala_south_door_unlocked", false))

	if data.get("collected_pickups") is Dictionary:
		collected_pickups = (data["collected_pickups"] as Dictionary).duplicate()
	if data.get("defeated_enemy_keys") is Dictionary:
		defeated_enemy_keys = (data["defeated_enemy_keys"] as Dictionary).duplicate()
	if data.get("triggered_hazards") is Dictionary:
		triggered_hazards = (data["triggered_hazards"] as Dictionary).duplicate()
	if data.get("seen_dialogues") is Dictionary:
		seen_dialogues = (data["seen_dialogues"] as Dictionary).duplicate()
	if data.get("bestiary_kills") is Dictionary:
		bestiary_kills = (data["bestiary_kills"] as Dictionary).duplicate()
	if data.get("weapon_familiarity") is Dictionary:
		weapon_familiarity = (data["weapon_familiarity"] as Dictionary).duplicate()
	if data.get("world_state") is Dictionary:
		world_state.deserialize(data["world_state"] as Dictionary, RoomDatabase.ROOM_META)
		for eid_v in world_state.enemies.keys():
			var rec: Dictionary = world_state.enemies[eid_v] as Dictionary
			if not bool(rec.get("alive", true)):
				var cid: String = str(eid_v)
				defeated_enemy_keys[cid] = true
				var leg: String = WorldState.get_legacy_alias_for(cid)
				if leg != "":
					defeated_enemy_keys[leg] = true
	else:
		# Fallback if a legacy payload bypassed migration
		for dk_v in defeated_enemy_keys.keys():
			if bool(defeated_enemy_keys[dk_v]):
				world_state.mark_enemy_defeated(str(dk_v))

	EventBus.player_stats_changed.emit()


func load_game(campaign_only: bool = false) -> bool:
	var data: Dictionary = get_save_summary(campaign_only)
	if data.is_empty():
		return false
	# Validation succeeded completely BEFORE mutating/resetting current run state (A24)
	_apply_loaded_save_data(data)
	return true


func load_autosave(campaign_only: bool = false) -> bool:
	var data: Dictionary = get_autosave_summary(campaign_only)
	if data.is_empty():
		return false
	_apply_loaded_save_data(data)
	return true


func load_slot(slot_name: String, campaign_only: bool = false) -> bool:
	if slot_name == "autosave":
		return load_autosave(campaign_only)
	return load_game(campaign_only)



func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey:
		var key_ev: InputEventKey = event as InputEventKey
		if key_ev.pressed and not key_ev.echo and key_ev.keycode == KEY_F11:
			toggle_fullscreen()


func is_fullscreen() -> bool:
	if OS.has_feature("web"):
		return bool(JavaScriptBridge.eval("Boolean(document.fullscreenElement || document.webkitFullscreenElement)", true))
	var mode: int = DisplayServer.window_get_mode()
	return mode == DisplayServer.WINDOW_MODE_FULLSCREEN or mode == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN


func toggle_fullscreen() -> bool:
	var currently_fs: bool = is_fullscreen()
	if OS.has_feature("web"):
		if currently_fs:
			JavaScriptBridge.eval("""
				(function(){
					try {
						if (document.exitFullscreen) { document.exitFullscreen(); }
						else if (document.webkitExitFullscreen) { document.webkitExitFullscreen(); }
					} catch(e) {}
				})();
			""", true)
			return false
		else:
			JavaScriptBridge.eval("""
				(function(){
					try {
						var el = document.documentElement;
						var fn = el.requestFullscreen || el.webkitRequestFullscreen || el.msRequestFullscreen;
						if (fn) {
							var p = fn.call(el, { navigationUI: 'hide' });
							if (p && p.catch) { p.catch(function(){ try { fn.call(el); } catch(e2) {} }); }
						}
						if (screen && screen.orientation && screen.orientation.lock) {
							screen.orientation.lock('landscape').catch(function(){});
						}
					} catch(e) {}
				})();
			""", true)
			return true
	if currently_fs:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		return false
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	return true

