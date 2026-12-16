class_name SaveService
extends RefCounted

## BC-011 Module #1: Pure save/load/validation service (no autoload, no EventBus/UI coupling).
## Callers assemble the state dictionary, pass a path_set, and react to the returned status.

const MIN_VERSION: int = 2
const CURRENT_VERSION: int = 4


static func make_path_set(base_path: String) -> Dictionary:
	return {
		"primary": base_path,
		"tmp": base_path + ".tmp",
		"bak": base_path + ".bak",
	}


static func has_any_save(paths: Dictionary) -> bool:
	var primary: String = str(paths.get("primary", ""))
	var bak: String = str(paths.get("bak", ""))
	return (primary != "" and FileAccess.file_exists(primary)) or (bak != "" and FileAccess.file_exists(bak))


static func _is_num(v: Variant) -> bool:
	return typeof(v) == TYPE_INT or typeof(v) == TYPE_FLOAT


static func _is_finite_num(v: Variant) -> bool:
	return _is_num(v) and not is_nan(float(v)) and not is_inf(float(v))


static func _write_text_verified(path: String, json_text: String) -> bool:
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(json_text)
	f.flush()
	var write_err: Error = f.get_error()
	f.close()
	if write_err != OK:
		return false
	var vf := FileAccess.open(path, FileAccess.READ)
	if vf == null:
		return false
	var check_text: String = vf.get_as_text()
	vf.close()
	var parser := JSON.new()
	if parser.parse(check_text) != OK or not (parser.data is Dictionary):
		return false
	return int((parser.data as Dictionary).get("version", 0)) == CURRENT_VERSION


static func _replace_file_safe(tmp_path: String, dst_path: String) -> bool:
	var abs_tmp: String = ProjectSettings.globalize_path(tmp_path)
	var abs_dst: String = ProjectSettings.globalize_path(dst_path)
	var err: Error = DirAccess.rename_absolute(abs_tmp, abs_dst)
	if err == OK:
		return true
	# Fallback for filesystems where rename over existing fails (e.g. Web/IndexedDB)
	var src := FileAccess.open(tmp_path, FileAccess.READ)
	if src == null:
		return false
	var content: String = src.get_as_text()
	src.close()
	var ok: bool = _write_text_verified(dst_path, content)
	if ok:
		DirAccess.remove_absolute(abs_tmp)
	return ok


static func migrate_v2_to_v3(d: Dictionary) -> Dictionary:
	var out: Dictionary = d.duplicate(true)
	if not out.has("max_battery") and out.has("max_pe"):
		out["max_battery"] = out["max_pe"]
	if not out.has("battery") and out.has("pe"):
		out["battery"] = out["pe"]
	if not out.has("battery_cells") and out.has("pe_lights"):
		out["battery_cells"] = out["pe_lights"]
	out["version"] = 3
	return out


const LEGACY_CHAR_INDEX_TO_ID: Array[String] = ["elisabeth", "agatha", "felix", "lucia", "emilly"]
const CAMPAIGN_PLAYABLE_IDS: Array[String] = ["elisabeth", "felix"]
const VALID_CREDENTIAL_IDS: Array[String] = [
	"legacy_evac_keycard",
	"operational_id",
	"supervisor_id",
	"executive_auth",
	"administrative_access_card",
	"service_access_card",
]
## Adendo §1: Equipment Manifest replaces Service Record.
const VALID_KEY_ITEM_IDS: Array[String] = [
	"meeting_room_key",
	"emergency_crank",
	"mechanical_adapter",
	"security_cabinet_key",
	"equipment_manifest",
]


static func _validate_bool_id_map(raw_map: Variant, allowed_ids: Array[String]) -> bool:
	if not (raw_map is Dictionary):
		return false
	var m: Dictionary = raw_map as Dictionary
	for k_v in m.keys():
		if typeof(k_v) != TYPE_STRING or not allowed_ids.has(str(k_v)):
			return false
		if typeof(m[k_v]) != TYPE_BOOL:
			return false
	return true


static func resolve_legacy_char_index(idx: int) -> String:
	if idx >= 0 and idx < LEGACY_CHAR_INDEX_TO_ID.size():
		return LEGACY_CHAR_INDEX_TO_ID[idx]
	return ""


## Explicit v3 -> v4 migration: maps legacy positional enemy keys (gala_hall_e_0, main_hall_boss, etc.),
## legacy active_character_index (0..4), and legacy has_keycard (strictly limited to legacy_evac_keycard).
static func migrate_v3_to_v4(d: Dictionary) -> Dictionary:
	var out: Dictionary = d.duplicate(true)
	if not out.has("active_character_id") and _is_finite_num(out.get("active_character_index", null)):
		var resolved_cid: String = resolve_legacy_char_index(int(out["active_character_index"]))
		if resolved_cid != "":
			out["active_character_id"] = resolved_cid
	if not out.has("medkits_s") and not out.has("medkits_m") and not out.has("medkits_l") and _is_finite_num(out.get("medkits", null)):
		out["medkits_s"] = maxi(0, int(out["medkits"]))
		out["medkits_m"] = 0
		out["medkits_l"] = 0
	if not out.has("active_credentials") and bool(out.get("has_keycard", false)):
		out["active_credentials"] = {"legacy_evac_keycard": true}
	if not out.has("world_state") or not (out["world_state"] is Dictionary):
		var migrated_enemies: Dictionary = {}
		if out.get("defeated_enemy_keys") is Dictionary:
			var old_def: Dictionary = out["defeated_enemy_keys"] as Dictionary
			for old_k_v in old_def.keys():
				if not bool(old_def[old_k_v]):
					continue
				var old_k: String = str(old_k_v)
				if WorldState.LEGACY_ENEMY_ID_MAP.has(old_k):
					var cid: String = str(WorldState.LEGACY_ENEMY_ID_MAP[old_k])
					migrated_enemies[cid] = {
						"id": cid,
						"alive": false,
						"hp": 0,
						"reward_granted": true,
					}
		var flags: Dictionary = {}
		if bool(out.get("has_keycard", false)):
			flags["corridor_keycard_obtained"] = true
		var docs: Dictionary = {}
		if out.get("seen_dialogues") is Dictionary and bool((out["seen_dialogues"] as Dictionary).get("note_stranger", false)):
			docs["note_stranger"] = true
		out["world_state"] = {
			"world_eligible_sec": 0.0,
			"story_flags": flags,
			"unlocked_documents": docs,
			"enemies": migrated_enemies,
		}
	out["version"] = CURRENT_VERSION
	return out


static func validate(raw: Dictionary, valid_rooms: Dictionary, known_weapons: Dictionary, known_armors: Dictionary, campaign_only: bool = false) -> Dictionary:
	if not _is_finite_num(raw.get("version", null)):
		return {}
	var ver: int = int(raw["version"])
	if ver < MIN_VERSION or ver > CURRENT_VERSION:
		return {}
	var d: Dictionary = raw.duplicate(true)
	if ver == 2:
		d = migrate_v2_to_v3(d)
		ver = 3
	if ver == 3:
		d = migrate_v3_to_v4(d)
	# Also backfill active_character_id on v4 saves that only wrote active_character_index (A23)
	if not d.has("active_character_id") and _is_finite_num(d.get("active_character_index", null)):
		var resolved_v4: String = resolve_legacy_char_index(int(d["active_character_index"]))
		if resolved_v4 == "":
			return {}
		d["active_character_id"] = resolved_v4
	if d.has("campaign_mode") and typeof(d["campaign_mode"]) != TYPE_BOOL:
		return {}
	if d.has("save_kind"):
		var sk: String = str(d["save_kind"])
		if sk != "manual" and sk != "autosave":
			return {}
	if d.has("active_character_id"):
		if typeof(d["active_character_id"]) != TYPE_STRING:
			return {}
		var acid: String = str(d["active_character_id"]).strip_edges()
		if acid == "" or not LEGACY_CHAR_INDEX_TO_ID.has(acid):
			return {}
		# A24: In campaign mode, reject saves whose active character is an NPC (Agatha/Lucia/Emilly)
		if (campaign_only or bool(d.get("campaign_mode", false))) and not CAMPAIGN_PLAYABLE_IDS.has(acid):
			return {}

	# Core non-negative numeric fields (including Manna/Cryo timers & Medkits S/M/L in v4)
	var req_non_neg: Array[String] = [
		"exp", "bp", "play_time_seconds", "medkits", "medkits_s", "medkits_m", "medkits_l",
		"battery_cells", "veggie_extracts", "purge_cartridges", "tools", "super_tools", "infection",
		"infection_pause_timer", "veggie_slow_timer", "battery_heat", "battery_overheat_timer",
		"saved_unix_time",
	]
	for k in req_non_neg:
		if d.has(k):
			if not _is_finite_num(d[k]) or float(d[k]) < 0.0:
				return {}
	if float(d.get("infection", 0.0)) > 100.0:
		return {}
	if float(d.get("battery_heat", 0.0)) > 100.0:
		return {}

	var req_pos: Array[String] = ["level", "exp_to_next", "max_hp", "hp", "max_battery", "base_attack", "cryo_pulse_level"]
	for kp in req_pos:
		if d.has(kp):
			if not _is_finite_num(d[kp]) or float(d[kp]) <= 0.0:
				return {}
	for kidx in ["active_character_index", "equipped_weapon_index", "equipped_armor_index"]:
		if d.has(kidx):
			if not _is_finite_num(d[kidx]) or int(d[kidx]) < 0:
				return {}
	if d.has("battery"):
		if not _is_finite_num(d["battery"]) or float(d["battery"]) < 0.0:
			return {}

	# R-21 (Ed's decision #5): reject hp > max_hp or battery > max_battery
	if d.has("hp") and d.has("max_hp") and float(d["hp"]) > float(d["max_hp"]):
		return {}
	if d.has("battery") and d.has("max_battery") and float(d["battery"]) > float(d["max_battery"]) + 0.001:
		return {}

	var rid: String = str(d.get("room_id", ""))
	if rid == "" or not valid_rooms.has(rid):
		return {}
	if d.has("player_x") and not _is_finite_num(d["player_x"]):
		return {}
	if d.has("player_y") and not _is_finite_num(d["player_y"]):
		return {}

	if d.has("ammo_by_type"):
		if not (d["ammo_by_type"] is Dictionary):
			return {}
		for ak in (d["ammo_by_type"] as Dictionary).keys():
			var av: Variant = (d["ammo_by_type"] as Dictionary)[ak]
			if not _is_finite_num(av) or int(av) < 0:
				return {}

	# R-20 & BC-016: validate all weapon entry fields before mutating run state
	if d.has("weapons"):
		if not (d["weapons"] is Array):
			return {}
		for wi in (d["weapons"] as Array):
			if not (wi is Dictionary):
				return {}
			var wd: Dictionary = wi as Dictionary
			var wid: String = str(wd.get("id", ""))
			if wid == "" or (not known_weapons.is_empty() and not known_weapons.has(wid)):
				return {}
			if wd.has("attack_bonus") and (not _is_finite_num(wd["attack_bonus"]) or int(wd["attack_bonus"]) < 0):
				return {}
			if wd.has("range_px") and (not _is_finite_num(wd["range_px"]) or float(wd["range_px"]) <= 0.0):
				return {}
			if wd.has("rate_of_fire") and (not _is_finite_num(wd["rate_of_fire"]) or int(wd["rate_of_fire"]) <= 0):
				return {}
			if wd.has("shot_interval") and (not _is_finite_num(wd["shot_interval"]) or float(wd["shot_interval"]) < 0.0):
				return {}
			if wd.has("max_perks") and (not _is_finite_num(wd["max_perks"]) or int(wd["max_perks"]) < 0):
				return {}
			if wd.has("capacity"):
				if not _is_finite_num(wd["capacity"]) or int(wd["capacity"]) < 0:
					return {}
			if wd.has("mag_current"):
				if not _is_finite_num(wd["mag_current"]) or int(wd["mag_current"]) < 0:
					return {}
				if wd.has("capacity") and int(wd["mag_current"]) > int(wd["capacity"]):
					return {}
			if wd.has("perks"):
				if not (wd["perks"] is Array):
					return {}
				for pv in (wd["perks"] as Array):
					if typeof(pv) != TYPE_STRING:
						return {}

	# R-20 & BC-016: validate all armor entry fields
	if d.has("armors"):
		if not (d["armors"] is Array):
			return {}
		for ai in (d["armors"] as Array):
			if not (ai is Dictionary):
				return {}
			var ad: Dictionary = ai as Dictionary
			var aid: String = str(ad.get("id", ""))
			if aid == "" or (not known_armors.is_empty() and not known_armors.has(aid)):
				return {}
			for ka in ["defense_bonus", "thermal_defense", "hp_bonus", "max_perks"]:
				if ad.has(ka) and (not _is_finite_num(ad[ka]) or int(ad[ka]) < 0):
					return {}
			if ad.has("perks"):
				if not (ad["perks"] is Array):
					return {}
				for apv in (ad["perks"] as Array):
					if typeof(apv) != TYPE_STRING:
						return {}

	if d.has("triggered_hazards") and not (d["triggered_hazards"] is Dictionary):
		return {}
	if d.has("world_state") and not WorldState.validate_serialized(d["world_state"], valid_rooms):
		return {}
	if d.has("active_credentials") and not _validate_bool_id_map(d["active_credentials"], VALID_CREDENTIAL_IDS):
		return {}
	if d.has("active_key_items") and not _validate_bool_id_map(d["active_key_items"], VALID_KEY_ITEM_IDS):
		return {}
	if d.has("character_profiles"):
		if not (d["character_profiles"] is Dictionary):
			return {}
		var cp_dict: Dictionary = d["character_profiles"] as Dictionary
		for cpk in cp_dict.keys():
			var cpid: String = str(cpk)
			if not LEGACY_CHAR_INDEX_TO_ID.has(cpid) or not (cp_dict[cpk] is Dictionary):
				return {}
			var prof: Dictionary = cp_dict[cpk] as Dictionary
			if prof.has("max_hp") and (not _is_finite_num(prof["max_hp"]) or int(prof["max_hp"]) <= 0):
				return {}
			if prof.has("hp"):
				if not _is_finite_num(prof["hp"]) or int(prof["hp"]) <= 0:
					return {}
				if prof.has("max_hp") and int(prof["hp"]) > int(prof["max_hp"]):
					return {}
			if prof.has("infection"):
				if not _is_finite_num(prof["infection"]) or float(prof["infection"]) < 0.0 or float(prof["infection"]) > 100.0:
					return {}
			for pmk in ["medkits_s", "medkits_m", "medkits_l", "veggie_extracts", "purge_cartridges", "battery_cells"]:
				if prof.has(pmk) and (not _is_finite_num(prof[pmk]) or int(prof[pmk]) < 0):
					return {}
			if prof.has("credentials"):
				if not _validate_bool_id_map(prof["credentials"], VALID_CREDENTIAL_IDS):
					return {}
				# Adendo §4: Felix's public inventory NEVER exposes service_access_card
				if cpid == "felix" and bool((prof["credentials"] as Dictionary).get("service_access_card", false)):
					return {}
			if prof.has("key_items"):
				if not _validate_bool_id_map(prof["key_items"], VALID_KEY_ITEM_IDS):
					return {}
				# Adendo §1: Equipment Manifest is recognized/collected ONLY by Felix
				if cpid == "elisabeth" and bool((prof["key_items"] as Dictionary).get("equipment_manifest", false)):
					return {}

	return d


static func load_validated_file(path: String, valid_rooms: Dictionary, known_weapons: Dictionary, known_armors: Dictionary, campaign_only: bool = false) -> Dictionary:
	if path == "" or not FileAccess.file_exists(path):
		return {}
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return {}
	var text: String = f.get_as_text()
	f.close()
	if text.strip_edges() == "":
		return {}
	var parser := JSON.new()
	if parser.parse(text) != OK or not (parser.data is Dictionary):
		return {}
	return validate(parser.data as Dictionary, valid_rooms, known_weapons, known_armors, campaign_only)


static func load_best(paths: Dictionary, valid_rooms: Dictionary, known_weapons: Dictionary, known_armors: Dictionary, campaign_only: bool = false) -> Dictionary:
	var primary: Dictionary = load_validated_file(str(paths.get("primary", "")), valid_rooms, known_weapons, known_armors, campaign_only)
	if not primary.is_empty():
		return primary
	return load_validated_file(str(paths.get("bak", "")), valid_rooms, known_weapons, known_armors, campaign_only)


static func write_atomic(payload: Dictionary, paths: Dictionary, valid_rooms: Dictionary, known_weapons: Dictionary, known_armors: Dictionary) -> Dictionary:
	var primary_path: String = str(paths.get("primary", ""))
	var tmp_path: String = str(paths.get("tmp", ""))
	var bak_path: String = str(paths.get("bak", ""))
	if primary_path == "" or tmp_path == "":
		return {"ok": false, "error": "invalid_paths"}

	var json_text: String = JSON.stringify(payload, "\t")
	if not _write_text_verified(tmp_path, json_text):
		return {"ok": false, "error": "write_tmp_failed"}

	# Preserve previous valid save as backup before replacing primary
	if bak_path != "" and FileAccess.file_exists(primary_path):
		var old_d: Dictionary = load_validated_file(primary_path, valid_rooms, known_weapons, known_armors)
		if not old_d.is_empty():
			var old_f := FileAccess.open(primary_path, FileAccess.READ)
			if old_f != null:
				var old_txt: String = old_f.get_as_text()
				old_f.close()
				var bak := FileAccess.open(bak_path, FileAccess.WRITE)
				if bak != null:
					bak.store_string(old_txt)
					bak.flush()
					bak.close()

	if not _replace_file_safe(tmp_path, primary_path):
		return {"ok": false, "error": "replace_failed"}

	return {"ok": true, "error": ""}
