class_name WorldState
extends RefCounted

## Bloco 2: Scene-independent World Persistence & Hybrid Biological Evolution Controller.
## Tracks stable individual enemies (alive/dead, HP, grade, room, position, applied events),
## narrative milestones (story_flags), discovered documents, and a dedicated eligible world clock
## (frozen in menus, dialogues, cutscenes, and Safe Rooms per Ed's Decision #4).

const VALID_GRADES: Array[String] = ["D-00", "D-01", "D-02", "D-03", "ALFA"]

const LEGACY_ENEMY_ID_MAP: Dictionary = {
	"gala_hall_e_0": "cf_gala_exec_01",
	"gala_hall_e_1": "cf_gala_exec_02",
	"gala_hall_e_2": "cf_gala_exec_03",
	"corridor_e_0": "cf_corridor_exec_01",
	"corridor_e_1": "cf_corridor_exec_02",
	"corridor_e_2": "cf_corridor_exec_03",
	"main_hall_e_0": "cf_main_hall_exec_01",
	"main_hall_e_1": "cf_main_hall_exec_02",
	"main_hall_boss": "cf_main_hall_alpha_01",
}

## Hybrid evolution rules: narrative milestone required + optional complementary eligible time +
## individual eligibility. Applied strictly off-screen (never inside the player's active room).
## Visuals for D-02 are explicitly flagged as technical placeholder until Cora delivers D-02 art.
const EVOLUTION_RULES: Array[Dictionary] = [
	{
		"event_id": "proto_corridor_d01_to_d02",
		"target_ids": ["cf_corridor_exec_01"],
		"required_flag": "corridor_keycard_obtained",
		"min_eligible_sec": 60.0,
		"from_grade": "D-01",
		"to_grade": "D-02",
		"to_archetype": "executiva_d02_proto",
		"to_display_name": "Deformada Evoluída [D-02 PROTO]",
		"max_hp_mult": 1.45,
		"speed_mult": 1.12,
		"damage_mult": 1.20,
		"sensory_profile": "keen",
		"is_visual_placeholder": true,
	},
]

var world_eligible_sec: float = 0.0
var story_flags: Dictionary = {}
var unlocked_documents: Dictionary = {}
var enemies: Dictionary = {}


static func resolve_canonical_id(raw_id: String) -> String:
	if LEGACY_ENEMY_ID_MAP.has(raw_id):
		return str(LEGACY_ENEMY_ID_MAP[raw_id])
	return raw_id


static func get_legacy_alias_for(canonical_id: String) -> String:
	for leg_k in LEGACY_ENEMY_ID_MAP.keys():
		if str(LEGACY_ENEMY_ID_MAP[leg_k]) == canonical_id:
			return str(leg_k)
	return ""


func reset() -> void:
	world_eligible_sec = 0.0
	story_flags = {}
	unlocked_documents = {}
	enemies = {}
	seed_all_rooms()


func seed_all_rooms() -> void:
	for rid_v in RoomDatabase.ROOM_META.keys():
		var rid: String = str(rid_v)
		var rdata: Dictionary = RoomDatabase.get_room(rid)
		if not rdata.is_empty():
			seed_room_from_data(rid, rdata)


## Seeds stable individual records from room JSON without overwriting any already-tracked entity.
## Uses explicit "id" fields so reordering the JSON array never changes entity identity (C4-P03).
func seed_room_from_data(room_id: String, room_data: Dictionary) -> void:
	var enemies_arr: Array = room_data.get("inimigos", []) as Array
	for idx in range(enemies_arr.size()):
		var entry: Variant = enemies_arr[idx]
		var eid: String = ""
		var pos := Vector2.ZERO
		var archetype_id: String = "executiva_d01"
		var grade: String = "D-01"
		var disp_name: String = "Executiva Deformada #%d" % (idx + 1)
		var mhp: int = 95 + (idx % 2) * 20
		var spd: float = 74.0 + float(idx % 3) * 6.0
		var atk: int = 38
		var det: float = 360.0
		var exp_r: int = 4
		var bp_r: int = 18
		var sensory: String = "standard"
		var can_spit: bool = false
		var evo_elig: bool = false

		if entry is Dictionary:
			var ed: Dictionary = entry as Dictionary
			eid = str(ed.get("id", "")).strip_edges()
			if eid == "":
				eid = resolve_canonical_id("%s_e_%d" % [room_id, idx])
			var p_arr: Array = ed.get("pos", [0.0, 0.0]) as Array
			if p_arr.size() >= 2:
				pos = Vector2(float(p_arr[0]), float(p_arr[1]))
			archetype_id = str(ed.get("archetype_id", archetype_id))
			grade = str(ed.get("grade", grade))
			disp_name = str(ed.get("display_name", disp_name))
			mhp = int(ed.get("max_hp", mhp))
			spd = float(ed.get("move_speed", spd))
			atk = int(ed.get("attack_damage", atk))
			det = float(ed.get("detection_range", det))
			exp_r = int(ed.get("exp_reward", exp_r))
			bp_r = int(ed.get("bp_reward", bp_r))
			sensory = str(ed.get("sensory_profile", sensory))
			can_spit = bool(ed.get("can_spit", can_spit))
			evo_elig = bool(ed.get("evolution_eligible", evo_elig))
		elif entry is Array:
			var arr: Array = entry as Array
			eid = resolve_canonical_id("%s_e_%d" % [room_id, idx])
			if arr.size() >= 2:
				pos = Vector2(float(arr[0]), float(arr[1]))

		if eid == "" or enemies.has(eid):
			continue
		enemies[eid] = {
			"id": eid,
			"alive": true,
			"is_boss": false,
			"grade": grade,
			"archetype_id": archetype_id,
			"display_name": disp_name,
			"room_id": room_id,
			"home_room_id": room_id,
			"hp": mhp,
			"max_hp": mhp,
			"pos_x": pos.x,
			"pos_y": pos.y,
			"spawn_x": pos.x,
			"spawn_y": pos.y,
			"move_speed": spd,
			"attack_damage": atk,
			"detection_range": det,
			"exp_reward": exp_r,
			"bp_reward": bp_r,
			"sensory_profile": sensory,
			"can_spit": can_spit,
			"evolution_eligible": evo_elig,
			"eligible_elapsed_sec": 0.0,
			"applied_event_ids": [],
			"reward_granted": false,
			"is_visual_placeholder": false,
		}

	var boss_raw: Variant = room_data.get("chefe", null)
	if boss_raw is Dictionary:
		var bd: Dictionary = boss_raw as Dictionary
		var bid: String = str(bd.get("id", "")).strip_edges()
		if bid == "":
			bid = resolve_canonical_id("%s_boss" % room_id)
		if bid != "" and not enemies.has(bid):
			var bpos_arr: Array = bd.get("pos", [240.0, 172.0]) as Array
			var bpos := Vector2(float(bpos_arr[0]), float(bpos_arr[1])) if bpos_arr.size() >= 2 else Vector2(240.0, 172.0)
			var bmhp: int = int(bd.get("max_hp", 520))
			enemies[bid] = {
				"id": bid,
				"alive": true,
				"is_boss": true,
				"grade": str(bd.get("grade", "ALFA")),
				"archetype_id": str(bd.get("archetype_id", "alpha_mutant")),
				"display_name": str(bd.get("display_name", "MUTANTE ALFA (ORGANISMUS PRIMUS)")),
				"room_id": room_id,
				"home_room_id": room_id,
				"hp": bmhp,
				"max_hp": bmhp,
				"pos_x": bpos.x,
				"pos_y": bpos.y,
				"spawn_x": bpos.x,
				"spawn_y": bpos.y,
				"move_speed": float(bd.get("move_speed", 86.0)),
				"attack_damage": int(bd.get("attack_damage", 58)),
				"detection_range": float(bd.get("detection_range", 700.0)),
				"exp_reward": int(bd.get("exp_reward", 25)),
				"bp_reward": int(bd.get("bp_reward", 120)),
				"sensory_profile": str(bd.get("sensory_profile", "none")),
				"can_spit": true,
				"evolution_eligible": false,
				"eligible_elapsed_sec": 0.0,
				"applied_event_ids": [],
				"reward_granted": false,
				"is_visual_placeholder": false,
			}


func has_enemy(entity_id: String) -> bool:
	var cid: String = resolve_canonical_id(entity_id)
	return enemies.has(cid)


func get_enemy(entity_id: String) -> Dictionary:
	var cid: String = resolve_canonical_id(entity_id)
	if enemies.has(cid):
		return enemies[cid] as Dictionary
	return {}


func is_enemy_defeated(entity_id: String) -> bool:
	var cid: String = resolve_canonical_id(entity_id)
	if enemies.has(cid):
		return not bool((enemies[cid] as Dictionary).get("alive", true))
	return false


func get_alive_enemies_for_room(room_id: String) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var keys: Array = enemies.keys()
	keys.sort()
	for k_v in keys:
		var rec: Dictionary = enemies[k_v] as Dictionary
		if bool(rec.get("alive", true)) and str(rec.get("room_id", "")) == room_id:
			result.append(rec)
	return result


## Captures live enemy HP/position into WorldState before leaving a room or saving (C4-P01).
func snapshot_enemy_node(node: Node, room_id: String) -> void:
	if node == null or not is_instance_valid(node) or not (node is Node2D):
		return
	var ekey: String = str(node.get("enemy_key"))
	if ekey == "":
		return
	var cid: String = resolve_canonical_id(ekey)
	if not enemies.has(cid):
		return
	var rec: Dictionary = enemies[cid] as Dictionary
	if not bool(rec.get("alive", true)):
		return
	var cur_hp: int = int(node.get("hp"))
	var cur_state: int = int(node.get("state"))
	# AIState.DYING == 12; also guard hp <= 0
	if cur_state == 12 or cur_hp <= 0:
		rec["alive"] = false
		rec["hp"] = 0
		return
	var cur_max: int = maxi(1, int(node.get("max_hp")))
	var n2d: Node2D = node as Node2D
	rec["room_id"] = room_id
	rec["max_hp"] = cur_max
	rec["hp"] = clampi(cur_hp, 1, cur_max)
	rec["pos_x"] = n2d.global_position.x
	rec["pos_y"] = n2d.global_position.y
	rec["grade"] = str(node.get("bio_grade"))
	rec["sensory_profile"] = str(node.get("reload_sensory_profile"))
	rec["is_visual_placeholder"] = bool(node.get("is_visual_placeholder"))


func snapshot_live_enemies_in_tree(tree: SceneTree, room_id: String) -> void:
	if tree == null or room_id == "":
		return
	for node in tree.get_nodes_in_group("enemies"):
		snapshot_enemy_node(node, room_id)


## Marks an enemy permanently defeated. Returns true ONLY on the first death (single reward guarantee, C4-P02).
func mark_enemy_defeated(entity_id: String) -> bool:
	var cid: String = resolve_canonical_id(entity_id)
	if not enemies.has(cid):
		return true
	var rec: Dictionary = enemies[cid] as Dictionary
	var first_grant: bool = not bool(rec.get("reward_granted", false))
	rec["alive"] = false
	rec["hp"] = 0
	rec["reward_granted"] = true
	return first_grant


func set_story_flag(flag_id: String) -> bool:
	if flag_id == "":
		return false
	if story_flags.has(flag_id) and bool(story_flags[flag_id]):
		return false
	story_flags[flag_id] = true
	return true


func has_story_flag(flag_id: String) -> bool:
	return bool(story_flags.get(flag_id, false))


func unlock_document(doc_id: String) -> bool:
	if doc_id == "":
		return false
	if unlocked_documents.has(doc_id) and bool(unlocked_documents[doc_id]):
		return false
	unlocked_documents[doc_id] = true
	return true


func has_document(doc_id: String) -> bool:
	return bool(unlocked_documents.get(doc_id, false))


## Dedicated eligible world clock — ONLY ticked during active unpaused exploration OUTSIDE Safe Rooms.
## Never advances in menus, dialogues, cutscenes, Safe Rooms, or while the game is closed (C4-P07, Ed #4).
func tick_eligible_clock(delta: float, active_room_id: String) -> void:
	if delta <= 0.0:
		return
	world_eligible_sec += delta
	for eid_v in enemies.keys():
		var rec: Dictionary = enemies[eid_v] as Dictionary
		if not bool(rec.get("alive", true)):
			continue
		if not bool(rec.get("evolution_eligible", false)):
			continue
		# Only accumulate off-screen complementary time when Elisabeth is NOT inside that enemy's room
		if str(rec.get("room_id", "")) != active_room_id:
			rec["eligible_elapsed_sec"] = float(rec.get("eligible_elapsed_sec", 0.0)) + delta


## Evaluates hybrid evolution rules (narrative milestone + optional complementary eligible time + individual rule).
## Strictly off-screen: enemies currently in excluded_active_room_id never mutate in front of the player.
## Strictly idempotent via applied_event_ids; preserves HP ratio; never resurrects dead enemies.
func evaluate_evolutions(excluded_active_room_id: String, rules_override: Array = []) -> Array[String]:
	var rules: Array = EVOLUTION_RULES if rules_override.is_empty() else rules_override
	var evolved_ids: Array[String] = []
	for rule_v in rules:
		if not (rule_v is Dictionary):
			continue
		var rule: Dictionary = rule_v as Dictionary
		var event_id: String = str(rule.get("event_id", ""))
		if event_id == "":
			continue
		var req_flag: String = str(rule.get("required_flag", ""))
		if req_flag != "" and not has_story_flag(req_flag):
			continue
		var min_sec: float = float(rule.get("min_eligible_sec", 0.0))
		var from_grade: String = str(rule.get("from_grade", "D-01"))
		var to_grade: String = str(rule.get("to_grade", "D-02"))
		var target_ids: Array = rule.get("target_ids", []) as Array

		for tid_v in target_ids:
			var eid: String = resolve_canonical_id(str(tid_v))
			if not enemies.has(eid):
				continue
			var rec: Dictionary = enemies[eid] as Dictionary
			if not bool(rec.get("alive", true)):
				continue
			if not bool(rec.get("evolution_eligible", false)):
				continue
			if str(rec.get("room_id", "")) == excluded_active_room_id:
				continue
			if str(rec.get("grade", "")) != from_grade:
				continue
			var applied: Array = rec.get("applied_event_ids", []) as Array
			if applied.has(event_id):
				continue
			if float(rec.get("eligible_elapsed_sec", 0.0)) < min_sec:
				continue

			# Apply evolution once, preserving HP ratio cleanly
			var old_max: int = maxi(1, int(rec.get("max_hp", 95)))
			var old_hp: int = clampi(int(rec.get("hp", old_max)), 1, old_max)
			var hp_ratio: float = clampf(float(old_hp) / float(old_max), 0.01, 1.0)
			var new_max: int = maxi(1, int(round(float(old_max) * float(rule.get("max_hp_mult", 1.45)))))
			var new_hp: int = clampi(int(round(float(new_max) * hp_ratio)), 1, new_max)

			rec["grade"] = to_grade
			rec["archetype_id"] = str(rule.get("to_archetype", rec.get("archetype_id", "executiva_d02_proto")))
			rec["display_name"] = str(rule.get("to_display_name", rec.get("display_name", "Deformada Evoluída")))
			rec["max_hp"] = new_max
			rec["hp"] = new_hp
			rec["move_speed"] = float(rec.get("move_speed", 76.0)) * float(rule.get("speed_mult", 1.12))
			rec["attack_damage"] = maxi(1, int(round(float(rec.get("attack_damage", 38)) * float(rule.get("damage_mult", 1.20)))))
			if rule.has("sensory_profile"):
				rec["sensory_profile"] = str(rule["sensory_profile"])
			rec["is_visual_placeholder"] = bool(rule.get("is_visual_placeholder", true))
			applied.append(event_id)
			rec["applied_event_ids"] = applied
			evolved_ids.append(eid)
	return evolved_ids


## Migrates a single surviving individual to another room without ever duplicating it (C4-P08).
## Refuses if dead, invalid destination, already applied event_id, or source/target is the active room.
func migrate_enemy_to_room(entity_id: String, target_room_id: String, target_pos: Vector2, active_room_id: String, event_id: String = "") -> bool:
	var cid: String = resolve_canonical_id(entity_id)
	if not enemies.has(cid):
		return false
	if not RoomDatabase.has_room(target_room_id):
		return false
	var rec: Dictionary = enemies[cid] as Dictionary
	if not bool(rec.get("alive", true)):
		return false
	var src_room: String = str(rec.get("room_id", ""))
	if src_room == active_room_id or target_room_id == active_room_id:
		return false
	var applied: Array = rec.get("applied_event_ids", []) as Array
	if event_id != "" and applied.has(event_id):
		return false

	rec["room_id"] = target_room_id
	rec["pos_x"] = target_pos.x
	rec["pos_y"] = target_pos.y
	if event_id != "":
		applied.append(event_id)
		rec["applied_event_ids"] = applied
	return true


func serialize() -> Dictionary:
	var enemies_out: Dictionary = {}
	for eid_v in enemies.keys():
		var eid: String = str(eid_v)
		var rec: Dictionary = enemies[eid] as Dictionary
		var ev_copy: Array = []
		for ev in (rec.get("applied_event_ids", []) as Array):
			ev_copy.append(str(ev))
		enemies_out[eid] = {
			"id": eid,
			"alive": bool(rec.get("alive", true)),
			"is_boss": bool(rec.get("is_boss", false)),
			"grade": str(rec.get("grade", "D-01")),
			"archetype_id": str(rec.get("archetype_id", "executiva_d01")),
			"display_name": str(rec.get("display_name", "Executiva Deformada")),
			"room_id": str(rec.get("room_id", "gala_hall")),
			"home_room_id": str(rec.get("home_room_id", rec.get("room_id", "gala_hall"))),
			"hp": int(rec.get("hp", 0)),
			"max_hp": int(rec.get("max_hp", 95)),
			"pos_x": float(rec.get("pos_x", 0.0)),
			"pos_y": float(rec.get("pos_y", 0.0)),
			"spawn_x": float(rec.get("spawn_x", rec.get("pos_x", 0.0))),
			"spawn_y": float(rec.get("spawn_y", rec.get("pos_y", 0.0))),
			"move_speed": float(rec.get("move_speed", 76.0)),
			"attack_damage": int(rec.get("attack_damage", 38)),
			"detection_range": float(rec.get("detection_range", 360.0)),
			"exp_reward": int(rec.get("exp_reward", 4)),
			"bp_reward": int(rec.get("bp_reward", 18)),
			"sensory_profile": str(rec.get("sensory_profile", "standard")),
			"can_spit": bool(rec.get("can_spit", false)),
			"evolution_eligible": bool(rec.get("evolution_eligible", false)),
			"eligible_elapsed_sec": float(rec.get("eligible_elapsed_sec", 0.0)),
			"applied_event_ids": ev_copy,
			"reward_granted": bool(rec.get("reward_granted", false)),
			"is_visual_placeholder": bool(rec.get("is_visual_placeholder", false)),
		}
	return {
		"world_eligible_sec": world_eligible_sec,
		"story_flags": story_flags.duplicate(),
		"unlocked_documents": unlocked_documents.duplicate(),
		"enemies": enemies_out,
	}


func deserialize(data: Dictionary, valid_rooms: Dictionary) -> void:
	reset()
	world_eligible_sec = maxf(0.0, float(data.get("world_eligible_sec", 0.0)))
	if data.get("story_flags") is Dictionary:
		story_flags = (data["story_flags"] as Dictionary).duplicate()
	if data.get("unlocked_documents") is Dictionary:
		unlocked_documents = (data["unlocked_documents"] as Dictionary).duplicate()
	if data.get("enemies") is Dictionary:
		var raw_enemies: Dictionary = data["enemies"] as Dictionary
		for raw_k in raw_enemies.keys():
			var eid: String = resolve_canonical_id(str(raw_k))
			var rec_v: Variant = raw_enemies[raw_k]
			if not (rec_v is Dictionary):
				continue
			var rec_in: Dictionary = rec_v as Dictionary
			var target_room: String = str(rec_in.get("room_id", ""))
			if target_room != "" and not valid_rooms.has(target_room):
				continue
			if enemies.has(eid):
				var base_rec: Dictionary = enemies[eid] as Dictionary
				for k in rec_in.keys():
					if k == "id":
						continue
					if k == "applied_event_ids" and rec_in[k] is Array:
						var evs: Array = []
						for ev in (rec_in[k] as Array):
							evs.append(str(ev))
						base_rec["applied_event_ids"] = evs
					else:
						base_rec[k] = rec_in[k]
				base_rec["id"] = eid
				base_rec["max_hp"] = maxi(1, int(base_rec.get("max_hp", 95)))
				if bool(base_rec.get("alive", true)):
					base_rec["hp"] = clampi(int(base_rec.get("hp", base_rec["max_hp"])), 1, int(base_rec["max_hp"]))
				else:
					base_rec["hp"] = 0
			elif target_room != "":
				var full_rec: Dictionary = rec_in.duplicate(true)
				full_rec["id"] = eid
				enemies[eid] = full_rec


## Strict schema validation used by SaveService BEFORE reset_run() (C4-P09).
static func validate_serialized(ws_var: Variant, valid_rooms: Dictionary) -> bool:
	if not (ws_var is Dictionary):
		return false
	var ws: Dictionary = ws_var as Dictionary
	if ws.has("world_eligible_sec"):
		var t: Variant = ws["world_eligible_sec"]
		if not (typeof(t) == TYPE_INT or typeof(t) == TYPE_FLOAT):
			return false
		if is_nan(float(t)) or is_inf(float(t)) or float(t) < 0.0:
			return false
	if ws.has("story_flags"):
		if not (ws["story_flags"] is Dictionary):
			return false
		for fk in (ws["story_flags"] as Dictionary).keys():
			if typeof(fk) != TYPE_STRING or typeof((ws["story_flags"] as Dictionary)[fk]) != TYPE_BOOL:
				return false
	if ws.has("unlocked_documents"):
		if not (ws["unlocked_documents"] is Dictionary):
			return false
		for dk in (ws["unlocked_documents"] as Dictionary).keys():
			if typeof(dk) != TYPE_STRING or typeof((ws["unlocked_documents"] as Dictionary)[dk]) != TYPE_BOOL:
				return false
	if ws.has("enemies"):
		if not (ws["enemies"] is Dictionary):
			return false
		var seen_ids: Dictionary = {}
		var en_dict: Dictionary = ws["enemies"] as Dictionary
		for ek in en_dict.keys():
			var eid: String = str(ek).strip_edges()
			if eid == "" or seen_ids.has(eid):
				return false
			seen_ids[eid] = true
			if not (en_dict[ek] is Dictionary):
				return false
			var rec: Dictionary = en_dict[ek] as Dictionary
			if rec.has("id") and str(rec["id"]) != eid:
				return false
			if rec.has("alive") and typeof(rec["alive"]) != TYPE_BOOL:
				return false
			var alive: bool = bool(rec.get("alive", true))
			if rec.has("room_id"):
				var rid: String = str(rec["room_id"])
				if rid == "" or not valid_rooms.has(rid):
					return false
			if rec.has("grade"):
				var gr: String = str(rec["grade"])
				if not VALID_GRADES.has(gr):
					return false
			if rec.has("max_hp"):
				var mh: Variant = rec["max_hp"]
				if not (typeof(mh) == TYPE_INT or typeof(mh) == TYPE_FLOAT) or is_nan(float(mh)) or is_inf(float(mh)) or int(mh) <= 0:
					return false
			if rec.has("hp"):
				var hv: Variant = rec["hp"]
				if not (typeof(hv) == TYPE_INT or typeof(hv) == TYPE_FLOAT) or is_nan(float(hv)) or is_inf(float(hv)) or int(hv) < 0:
					return false
				if rec.has("max_hp") and int(hv) > int(rec["max_hp"]):
					return false
				if alive and int(hv) <= 0:
					return false
				if not alive and int(hv) != 0:
					return false
			for fk_num in ["pos_x", "pos_y", "eligible_elapsed_sec", "move_speed"]:
				if rec.has(fk_num):
					var nv: Variant = rec[fk_num]
					if not (typeof(nv) == TYPE_INT or typeof(nv) == TYPE_FLOAT) or is_nan(float(nv)) or is_inf(float(nv)):
						return false
					if fk_num == "eligible_elapsed_sec" and float(nv) < 0.0:
						return false
					if fk_num == "move_speed" and float(nv) <= 0.0:
						return false
			if rec.has("applied_event_ids"):
				if not (rec["applied_event_ids"] is Array):
					return false
				for ev in (rec["applied_event_ids"] as Array):
					if typeof(ev) != TYPE_STRING:
						return false
	return true
