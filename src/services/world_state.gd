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

const VALID_NPC_STATES: Array[String] = ["safe", "injured", "contaminated", "dead", "turned_d01"]
const VALID_NPC_BIO_GRADES: Array[String] = ["none", "D-00", "D-01"]
const VALID_MA_MODES: Array[String] = ["none", "contemplative", "anticipatory", "post_traumatic", "false_safety", "revelatory"]
const VALID_ANOMALY_STATES: Array[String] = ["none", "biofilm_anomalous"]
const VALID_LATENT_STATES: Array[String] = ["none", "dormant", "awakened"]
const VALID_SAFE_ROOM_SERVICES: Array[String] = ["recharge", "purge"]
const DEFAULT_SAFE_ROOM_IDS: Array[String] = ["s01_sensory", "s02_sensory", "s03_guardhouse"]

## J09-01: Canonical Planta v6.6 + Adendo PDF decoupled portal contracts.
## Possession/credential, authorization, physical unlock, power_extended, locked_from_inside, and lockdown
## are strictly independent dimensions. Each portal shares one bidirectional physical state.
const DEFAULT_PORTAL_CONTRACTS: Dictionary = {
	"s01_entry": {
		"unlocked_physical": false,
		"locked_from_inside": false,
		"requires_power_extended": false,
		"lockdown_sealed": false,
		"sealed_for_scope": false,
		"required_credentials_all": [],
		"required_credentials_any": ["operational_id", "supervisor_id", "executive_auth", "administrative_access_card"],
		"required_key_items_all": [],
		"required_flags_all": [],
		"required_flags_any": [],
		"exceptional_override_credentials": [],
	},
	"a04_key_cabinet": {
		"unlocked_physical": false,
		"locked_from_inside": false,
		"requires_power_extended": true,
		"lockdown_sealed": false,
		"sealed_for_scope": false,
		"required_credentials_all": [],
		"required_credentials_any": [],
		"required_key_items_all": [],
		"required_flags_all": [],
		"required_flags_any": [],
		"exceptional_override_credentials": [],
	},
	"a02_a09": {
		"unlocked_physical": false,
		"locked_from_inside": true,
		"requires_power_extended": false,
		"lockdown_sealed": false,
		"sealed_for_scope": false,
		"required_credentials_all": [],
		"required_credentials_any": [],
		"required_key_items_all": [],
		"required_flags_all": [],
		"required_flags_any": [],
		"exceptional_override_credentials": [],
	},
	"p13_entry": {
		"unlocked_physical": false,
		"locked_from_inside": false,
		"requires_power_extended": false,
		"lockdown_sealed": false,
		"sealed_for_scope": false,
		"required_credentials_all": [],
		"required_credentials_any": [],
		"required_key_items_all": ["meeting_room_key"],
		"required_flags_all": [],
		"required_flags_any": [],
		"exceptional_override_credentials": [],
	},
	"a01_entry": {
		"unlocked_physical": false,
		"locked_from_inside": false,
		"requires_power_extended": false,
		"lockdown_sealed": false,
		"sealed_for_scope": false,
		"required_credentials_all": [],
		"required_credentials_any": ["administrative_access_card"],
		"required_key_items_all": [],
		"required_flags_all": [],
		"required_flags_any": [],
		"exceptional_override_credentials": [],
	},
	"a03_entry": {
		"unlocked_physical": false,
		"locked_from_inside": false,
		"requires_power_extended": false,
		"lockdown_sealed": false,
		"sealed_for_scope": false,
		"required_credentials_all": [],
		"required_credentials_any": ["administrative_access_card"],
		"required_key_items_all": [],
		"required_flags_all": [],
		"required_flags_any": [],
		"exceptional_override_credentials": [],
	},
	"a06_entry": {
		"unlocked_physical": false,
		"locked_from_inside": false,
		"requires_power_extended": false,
		"lockdown_sealed": false,
		"sealed_for_scope": true,
		"required_credentials_all": [],
		"required_credentials_any": [],
		"required_key_items_all": [],
		"required_flags_all": [],
		"required_flags_any": [],
		"exceptional_override_credentials": [],
	},
	"el01_lift": {
		"unlocked_physical": false,
		"locked_from_inside": false,
		"requires_power_extended": true,
		"lockdown_sealed": false,
		"sealed_for_scope": false,
		"required_credentials_all": [],
		"required_credentials_any": ["administrative_access_card"],
		"required_key_items_all": [],
		"required_flags_all": [],
		"required_flags_any": [],
		"exceptional_override_credentials": [],
	},
	"t14_workshop": {
		"unlocked_physical": false,
		"locked_from_inside": false,
		"requires_power_extended": true,
		"lockdown_sealed": false,
		"sealed_for_scope": false,
		"required_credentials_all": [],
		"required_credentials_any": [],
		"required_key_items_all": [],
		"required_flags_all": ["t08_t14_release_command"],
		"required_flags_any": [],
		"exceptional_override_credentials": [],
	},
	"t09_x06": {
		"unlocked_physical": false,
		"locked_from_inside": false,
		"requires_power_extended": false,
		"lockdown_sealed": true,
		"sealed_for_scope": false,
		"required_credentials_all": [],
		"required_credentials_any": [],
		"required_key_items_all": [],
		"required_flags_all": [],
		"required_flags_any": [],
		"exceptional_override_credentials": ["service_access_card"],
	},
	"t16_x06": {
		"unlocked_physical": false,
		"locked_from_inside": false,
		"requires_power_extended": false,
		"lockdown_sealed": true,
		"sealed_for_scope": false,
		"required_credentials_all": [],
		"required_credentials_any": [],
		"required_key_items_all": [],
		"required_flags_all": [],
		"required_flags_any": [],
		"exceptional_override_credentials": ["service_access_card"],
	},
	"t02_x03": {
		"unlocked_physical": false,
		"locked_from_inside": false,
		"requires_power_extended": false,
		"lockdown_sealed": true,
		"sealed_for_scope": true,
		"required_credentials_all": [],
		"required_credentials_any": [],
		"required_key_items_all": [],
		"required_flags_all": [],
		"required_flags_any": [],
		"exceptional_override_credentials": [],
	},
	"t01_east": {
		"unlocked_physical": false,
		"locked_from_inside": false,
		"requires_power_extended": false,
		"lockdown_sealed": true,
		"sealed_for_scope": true,
		"required_credentials_all": [],
		"required_credentials_any": [],
		"required_key_items_all": [],
		"required_flags_all": [],
		"required_flags_any": [],
		"exceptional_override_credentials": [],
	},
	"t03_north": {
		"unlocked_physical": false,
		"locked_from_inside": false,
		"requires_power_extended": false,
		"lockdown_sealed": true,
		"sealed_for_scope": true,
		"required_credentials_all": [],
		"required_credentials_any": [],
		"required_key_items_all": [],
		"required_flags_all": [],
		"required_flags_any": [],
		"exceptional_override_credentials": [],
	},
	"x06_an01": {
		"unlocked_physical": false,
		"locked_from_inside": false,
		"requires_power_extended": false,
		"lockdown_sealed": false,
		"sealed_for_scope": false,
		"required_credentials_all": [],
		"required_credentials_any": [],
		"required_key_items_all": [],
		"required_flags_all": [],
		"required_flags_any": ["x06_accessible"],
		"exceptional_override_credentials": [],
	},
	"t09_arsenal_cabinet": {
		"unlocked_physical": false,
		"locked_from_inside": false,
		"requires_power_extended": false,
		"lockdown_sealed": false,
		"sealed_for_scope": false,
		"required_credentials_all": [],
		"required_credentials_any": [],
		"required_key_items_all": ["emergency_crank", "mechanical_adapter", "security_cabinet_key"],
		"required_flags_all": [],
		"required_flags_any": [],
		"exceptional_override_credentials": [],
	},
}

var world_eligible_sec: float = 0.0
var story_flags: Dictionary = {}
var unlocked_documents: Dictionary = {}
var enemies: Dictionary = {}
var npcs: Dictionary = {}
var ma_policies: Dictionary = {}
var installed_services: Dictionary = {}
var door_states: Dictionary = {}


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
	npcs = {}
	ma_policies = {}
	installed_services = {}
	door_states = {}
	seed_default_services()
	seed_default_portal_contracts()
	seed_all_rooms()


func seed_default_services() -> void:
	for srid in DEFAULT_SAFE_ROOM_IDS:
		if not installed_services.has(srid):
			installed_services[srid] = {"recharge": false, "purge": false}


func set_safe_room_service(safe_room_id: String, service_name: String, enabled: bool) -> bool:
	if safe_room_id == "" or not VALID_SAFE_ROOM_SERVICES.has(service_name):
		return false
	if not installed_services.has(safe_room_id):
		installed_services[safe_room_id] = {"recharge": false, "purge": false}
	var rec: Dictionary = installed_services[safe_room_id] as Dictionary
	rec[service_name] = enabled
	return true


func has_safe_room_service(safe_room_id: String, service_name: String) -> bool:
	if safe_room_id == "" or not VALID_SAFE_ROOM_SERVICES.has(service_name):
		return false
	if not installed_services.has(safe_room_id):
		return false
	return bool((installed_services[safe_room_id] as Dictionary).get(service_name, false))


func seed_default_portal_contracts() -> void:
	for pid_v in DEFAULT_PORTAL_CONTRACTS.keys():
		var pid: String = str(pid_v)
		if not door_states.has(pid):
			var tmpl: Dictionary = (DEFAULT_PORTAL_CONTRACTS[pid] as Dictionary).duplicate(true)
			tmpl["id"] = pid
			door_states[pid] = tmpl


func get_portal_state(portal_id: String) -> Dictionary:
	if door_states.has(portal_id):
		return (door_states[portal_id] as Dictionary).duplicate(true)
	return {}


func set_portal_physical_unlocked(portal_id: String, unlocked: bool = true) -> bool:
	if not door_states.has(portal_id):
		return false
	var rec: Dictionary = door_states[portal_id] as Dictionary
	if bool(rec.get("sealed_for_scope", false)) and unlocked:
		return false
	rec["unlocked_physical"] = unlocked
	if unlocked and (portal_id == "t09_x06" or portal_id == "t16_x06"):
		set_story_flag("x06_accessible")
	return true


func set_portal_locked_from_inside(portal_id: String, locked: bool) -> bool:
	if not door_states.has(portal_id):
		return false
	var rec: Dictionary = door_states[portal_id] as Dictionary
	rec["locked_from_inside"] = locked
	if not locked and portal_id == "a02_a09":
		rec["unlocked_physical"] = true
	return true


## Evaluates decoupled portal access rules in either direction using a single canonical portal state.
func evaluate_portal_access(portal_id: String, actor_credentials: Dictionary, actor_key_items: Dictionary, power_extended_flag: bool) -> Dictionary:
	if not door_states.has(portal_id):
		return {"allowed": false, "reason": "unknown_portal", "unlocked_by_exception": false}
	var rec: Dictionary = door_states[portal_id] as Dictionary
	if bool(rec.get("sealed_for_scope", false)):
		return {"allowed": false, "reason": "sealed_for_scope", "unlocked_by_exception": false}
	if bool(rec.get("locked_from_inside", false)):
		return {"allowed": false, "reason": "locked_from_inside", "unlocked_by_exception": false}
	# Bidirectional physical unlock persists for all characters & directions once unlocked,
	# provided power requirements (e.g. powered lift/terminal) are still satisfied.
	if bool(rec.get("unlocked_physical", false)):
		if bool(rec.get("requires_power_extended", false)) and not power_extended_flag:
			return {"allowed": false, "reason": "requires_power_extended", "unlocked_by_exception": false}
		return {"allowed": true, "reason": "unlocked_physical", "unlocked_by_exception": false}
	if bool(rec.get("requires_power_extended", false)) and not power_extended_flag:
		return {"allowed": false, "reason": "requires_power_extended", "unlocked_by_exception": false}

	# Lockdown check: only explicit exceptional override credentials can bypass lockdown_sealed
	# (never generators, never Agatha's administrative card, never global unsealing).
	var used_exception: bool = false
	if bool(rec.get("lockdown_sealed", false)):
		var exc_list: Array = rec.get("exceptional_override_credentials", []) as Array
		var has_exc: bool = false
		for ec_v in exc_list:
			if bool(actor_credentials.get(str(ec_v), false)):
				has_exc = true
				break
		if not has_exc:
			return {"allowed": false, "reason": "lockdown_sealed", "unlocked_by_exception": false}
		used_exception = true

	# AND credentials
	for req_c_v in (rec.get("required_credentials_all", []) as Array):
		if not bool(actor_credentials.get(str(req_c_v), false)):
			return {"allowed": false, "reason": "missing_credential", "unlocked_by_exception": false}
	# OR credentials
	var any_creds: Array = rec.get("required_credentials_any", []) as Array
	if not any_creds.is_empty():
		var matched_any_c: bool = false
		for ac_v in any_creds:
			if bool(actor_credentials.get(str(ac_v), false)):
				matched_any_c = true
				break
		if not matched_any_c:
			return {"allowed": false, "reason": "missing_credential", "unlocked_by_exception": false}

	# AND key items (order-independent, e.g., T09 optional arsenal requires all 3 items)
	for req_k_v in (rec.get("required_key_items_all", []) as Array):
		if not bool(actor_key_items.get(str(req_k_v), false)):
			return {"allowed": false, "reason": "missing_key_item", "unlocked_by_exception": false}

	# AND story flags
	for req_f_v in (rec.get("required_flags_all", []) as Array):
		if not has_story_flag(str(req_f_v)):
			return {"allowed": false, "reason": "missing_flag", "unlocked_by_exception": false}
	# OR story flags
	var any_flags: Array = rec.get("required_flags_any", []) as Array
	if not any_flags.is_empty():
		var matched_any_f: bool = false
		for af_v in any_flags:
			if has_story_flag(str(af_v)):
				matched_any_f = true
				break
		if not matched_any_f:
			return {"allowed": false, "reason": "missing_flag", "unlocked_by_exception": false}

	return {"allowed": true, "reason": "authorized", "unlocked_by_exception": used_exception}


## Attempts to physically unlock a portal. Persists unlocked_physical for both directions & both protagonists
## without ever transferring the actor's personal credentials.
func attempt_unlock_portal(portal_id: String, actor_credentials: Dictionary, actor_key_items: Dictionary, power_extended_flag: bool) -> Dictionary:
	var eval_res: Dictionary = evaluate_portal_access(portal_id, actor_credentials, actor_key_items, power_extended_flag)
	if bool(eval_res.get("allowed", false)):
		set_portal_physical_unlocked(portal_id, true)
	return eval_res


func seed_all_rooms() -> void:
	for rid_v in RoomDatabase.ROOM_META.keys():
		var rid: String = str(rid_v)
		var rdata: Dictionary = RoomDatabase.get_room(rid)
		if not rdata.is_empty():
			seed_room_from_data(rid, rdata)


## Registers explicit Ma room policy (C4-P10): rooms with allow_auto_spawn=false stay strictly free
## of automatic spawns or off-screen enemy migrations across revisits and world clock progression.
func register_room_ma_policy(room_id: String, ma_mode: String = "anticipatory", allow_auto_spawn: bool = false) -> void:
	if room_id == "":
		return
	var safe_mode: String = ma_mode if VALID_MA_MODES.has(ma_mode) else "none"
	ma_policies[room_id] = {
		"ma_mode": safe_mode,
		"allow_auto_spawn": allow_auto_spawn,
	}


func can_room_auto_spawn(room_id: String) -> bool:
	if not ma_policies.has(room_id):
		return true
	var pol: Dictionary = ma_policies[room_id] as Dictionary
	return bool(pol.get("allow_auto_spawn", true))


func get_room_ma_mode(room_id: String) -> String:
	if not ma_policies.has(room_id):
		return "none"
	return str((ma_policies[room_id] as Dictionary).get("ma_mode", "none"))


## Seeds stable individual records from room JSON without overwriting any already-tracked entity.
## Uses explicit "id" fields so reordering the JSON array never changes entity identity (C4-P03).
func seed_room_from_data(room_id: String, room_data: Dictionary) -> void:
	if not ma_policies.has(room_id):
		var no_spawn: bool = RoomDatabase.is_ma_no_spawn_room(room_data)
		var m_mode: String = str(room_data.get("ma_mode", "none"))
		register_room_ma_policy(room_id, m_mode, not no_spawn)
	seed_room_npcs_from_data(room_id, room_data)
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
		var anom_st: String = "none"
		var lat_st: String = "none"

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
			anom_st = str(ed.get("anomaly_state", anom_st))
			lat_st = str(ed.get("latent_state", lat_st))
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
			"anomaly_state": anom_st,
			"latent_state": lat_st,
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


## J09-07 / §6 / CF09-13 / J09-T15 [B]: Applies biofilm anomalous mutation ONLY to a LIVING individual,
## preserving its exact canonical ID, separating grade / archetype_id / anomaly_state, and NEVER resurrecting the dead.
func apply_anomalous_biofilm_mutation(entity_id: String, event_id: String = "biofilm_mutation_proto_b") -> Dictionary:
	var cid: String = resolve_canonical_id(entity_id)
	if cid == "" or not enemies.has(cid):
		return {"ok": false, "reason": "unknown_enemy", "entity_id": cid}
	var rec: Dictionary = enemies[cid] as Dictionary
	if not bool(rec.get("alive", true)) or int(rec.get("hp", 0)) <= 0:
		return {"ok": false, "reason": "dead_is_terminal", "entity_id": cid}
	if str(rec.get("anomaly_state", "none")) == "biofilm_anomalous":
		return {"ok": false, "reason": "already_anomalous", "entity_id": cid}
	rec["anomaly_state"] = "biofilm_anomalous"
	rec["is_visual_placeholder"] = true
	var cur_max: int = maxi(1, int(rec.get("max_hp", 110)))
	var cur_hp: int = clampi(int(rec.get("hp", cur_max)), 1, cur_max)
	rec["max_hp"] = cur_max + 60
	rec["hp"] = cur_hp + 60
	rec["move_speed"] = maxf(65.0, float(rec.get("move_speed", 74.0)) * 1.10)
	var base_name: String = str(rec.get("display_name", "Deformado"))
	if not base_name.contains("[ANÔMALO"):
		rec["display_name"] = "%s [ANÔMALO B]" % base_name
	var evs: Array = (rec.get("applied_event_ids", []) as Array).duplicate()
	if event_id != "" and not evs.has(event_id):
		evs.append(event_id)
	rec["applied_event_ids"] = evs
	enemies[cid] = rec
	return {
		"ok": true,
		"reason": "",
		"entity_id": cid,
		"grade": str(rec.get("grade", "D-01")),
		"archetype_id": str(rec.get("archetype_id", "")),
		"anomaly_state": str(rec.get("anomaly_state", "biofilm_anomalous")),
	}


## J09-07 / §6 / CF09-13 / J09-T15: Awakens a living dormant Latent mimetized in biofilm (dead stays dead).
func awaken_latent_enemy(entity_id: String) -> Dictionary:
	var cid: String = resolve_canonical_id(entity_id)
	if cid == "" or not enemies.has(cid):
		return {"ok": false, "reason": "unknown_enemy", "entity_id": cid}
	var rec: Dictionary = enemies[cid] as Dictionary
	if not bool(rec.get("alive", true)) or int(rec.get("hp", 0)) <= 0:
		return {"ok": false, "reason": "dead_is_terminal", "entity_id": cid}
	if str(rec.get("latent_state", "none")) != "dormant":
		return {"ok": false, "reason": "not_dormant", "entity_id": cid}
	rec["latent_state"] = "awakened"
	enemies[cid] = rec
	return {"ok": true, "reason": "", "entity_id": cid, "latent_state": "awakened"}


func set_story_flag(flag_id: String) -> bool:
	if flag_id == "":
		return false
	if story_flags.has(flag_id) and bool(story_flags[flag_id]):
		return false
	story_flags[flag_id] = true
	return true


func has_story_flag(flag_id: String) -> bool:
	return bool(story_flags.get(flag_id, false))


func clear_story_flag(flag_id: String) -> void:
	if story_flags.has(flag_id):
		story_flags.erase(flag_id)


## Relocates an existing NPC uniquely to target_room_id without ever duplicating the NPC record.
func move_npc_to_room(npc_id: String, target_room_id: String, target_pos: Vector2, mark_sheltered: bool = false) -> bool:
	if npc_id == "" or not npcs.has(npc_id) or not RoomDatabase.has_room(target_room_id):
		return false
	var rec: Dictionary = npcs[npc_id] as Dictionary
	var mst: String = str(rec.get("mission_state", "safe"))
	if mst == "dead" or mst == "turned_d01":
		return false
	rec["room_id"] = target_room_id
	rec["pos_x"] = target_pos.x
	rec["pos_y"] = target_pos.y
	if mark_sheltered:
		rec["escorted_to_safe"] = true
	return true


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
	# Also tick off-screen unstabilized D-00 contaminated NPCs (never ticks if stabilized, sheltered, dead, or turned)
	for nid_v in npcs.keys():
		var nrec: Dictionary = npcs[nid_v] as Dictionary
		var mst: String = str(nrec.get("mission_state", "safe"))
		if mst == "dead" or mst == "turned_d01":
			continue
		if str(nrec.get("bio_grade", "none")) != "D-00":
			continue
		if bool(nrec.get("stabilized", false)) or bool(nrec.get("escorted_to_safe", false)):
			continue
		if str(nrec.get("room_id", "")) != active_room_id:
			nrec["eligible_elapsed_sec"] = float(nrec.get("eligible_elapsed_sec", 0.0)) + delta
			nrec["infection"] = clampf(float(nrec.get("infection", 0.0)) + 0.187 * delta, 0.0, 100.0)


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
## Refuses if dead, invalid destination, Ma no-spawn room (C4-P10), already applied event_id, or active room.
func migrate_enemy_to_room(entity_id: String, target_room_id: String, target_pos: Vector2, active_room_id: String, event_id: String = "") -> bool:
	var cid: String = resolve_canonical_id(entity_id)
	if not enemies.has(cid):
		return false
	if not RoomDatabase.has_room(target_room_id):
		return false
	if not can_room_auto_spawn(target_room_id):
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


# --- BLOCO 3: PERSISTENT SURVIVOR NPCs (C4-P11, Cora §5.1, Ed's Friendly Fire & Stabilization) ---

func register_npc(npc_def: Dictionary) -> void:
	var nid: String = str(npc_def.get("id", "")).strip_edges()
	if nid == "" or npcs.has(nid):
		return
	var rid: String = str(npc_def.get("room_id", "gala_hall"))
	var mhp: int = maxi(1, int(npc_def.get("max_hp", 140)))
	var init_state: String = str(npc_def.get("mission_state", "safe"))
	if not VALID_NPC_STATES.has(init_state):
		init_state = "safe"
	var init_grade: String = str(npc_def.get("bio_grade", "none"))
	if not VALID_NPC_BIO_GRADES.has(init_grade):
		init_grade = "none"
	var pos_x: float = float(npc_def.get("pos_x", 0.0))
	var pos_y: float = float(npc_def.get("pos_y", 0.0))
	if npc_def.get("pos") is Array and (npc_def["pos"] as Array).size() >= 2:
		var parr: Array = npc_def["pos"] as Array
		pos_x = float(parr[0])
		pos_y = float(parr[1])
	var init_hp: int = 0 if (init_state == "dead" or init_state == "turned_d01") else clampi(int(npc_def.get("hp", mhp)), 1, mhp)
	npcs[nid] = {
		"id": nid,
		"display_name": str(npc_def.get("display_name", "Sobrevivente")),
		"atlas_id": str(npc_def.get("atlas_id", "felix")),
		"room_id": rid,
		"home_room_id": str(npc_def.get("home_room_id", rid)),
		"mission_state": init_state,
		"bio_grade": init_grade,
		"hp": init_hp,
		"max_hp": mhp,
		"infection": clampf(float(npc_def.get("infection", 0.0)), 0.0, 100.0),
		"stabilized": bool(npc_def.get("stabilized", false)),
		"escorted_to_safe": bool(npc_def.get("escorted_to_safe", false)),
		"pos_x": pos_x,
		"pos_y": pos_y,
		"spawn_x": float(npc_def.get("spawn_x", pos_x)),
		"spawn_y": float(npc_def.get("spawn_y", pos_y)),
		"move_speed": float(npc_def.get("move_speed", 68.0)),
		"clue_flag": str(npc_def.get("clue_flag", "")),
		"eligible_elapsed_sec": maxf(0.0, float(npc_def.get("eligible_elapsed_sec", 0.0))),
		"applied_event_ids": [],
		"converted_enemy_id": str(npc_def.get("converted_enemy_id", "")),
	}


func seed_room_npcs_from_data(room_id: String, room_data: Dictionary) -> void:
	var raw_npcs: Variant = room_data.get("sobreviventes", [])
	if not (raw_npcs is Array):
		return
	for entry in (raw_npcs as Array):
		if entry is Dictionary:
			var nd: Dictionary = (entry as Dictionary).duplicate(true)
			if not nd.has("room_id"):
				nd["room_id"] = room_id
			register_npc(nd)


func get_npc(npc_id: String) -> Dictionary:
	if npcs.has(npc_id):
		return npcs[npc_id] as Dictionary
	return {}


## Returns NPCs currently present in room_id that are still alive (safe/injured/contaminated).
## Dead or turned_d01 NPCs do not respawn as living survivors.
func get_active_npcs_for_room(room_id: String) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var keys: Array = npcs.keys()
	keys.sort()
	for k_v in keys:
		var rec: Dictionary = npcs[k_v] as Dictionary
		var mst: String = str(rec.get("mission_state", "safe"))
		if mst == "dead" or mst == "turned_d01":
			continue
		if str(rec.get("room_id", "")) == room_id:
			result.append(rec)
	return result


func snapshot_npc_node(node: Node, room_id: String) -> void:
	if node == null or not is_instance_valid(node) or not (node is Node2D):
		return
	var nid: String = str(node.get("npc_id"))
	if nid == "" or not npcs.has(nid):
		return
	var rec: Dictionary = npcs[nid] as Dictionary
	var mst: String = str(rec.get("mission_state", "safe"))
	if mst == "dead" or mst == "turned_d01":
		return
	var cur_hp: int = int(node.get("hp"))
	if cur_hp <= 0:
		rec["hp"] = 0
		rec["mission_state"] = "dead"
		return
	var n2d: Node2D = node as Node2D
	rec["room_id"] = room_id
	rec["hp"] = clampi(cur_hp, 1, int(rec.get("max_hp", 140)))
	rec["pos_x"] = n2d.global_position.x
	rec["pos_y"] = n2d.global_position.y
	rec["escorted_to_safe"] = bool(node.get("escorted_to_safe"))


func snapshot_live_npcs_in_tree(tree: SceneTree, room_id: String) -> void:
	if tree == null or room_id == "":
		return
	for node in tree.get_nodes_in_group("npcs"):
		snapshot_npc_node(node, room_id)


## Applies friendly-fire, hazard, or enemy damage (and optional Manna inoculation) to a persistent NPC.
## Never triggers Elisabeth's Game Over (C4-P11).
func apply_npc_damage(npc_id: String, dmg: int, inoculate_manna: float = 0.0) -> Dictionary:
	if not npcs.has(npc_id):
		return {"ok": false}
	var rec: Dictionary = npcs[npc_id] as Dictionary
	var mst: String = str(rec.get("mission_state", "safe"))
	if mst == "dead" or mst == "turned_d01":
		return {"ok": false, "mission_state": mst}
	var mhp: int = maxi(1, int(rec.get("max_hp", 140)))
	var new_hp: int = clampi(int(rec.get("hp", mhp)) - maxi(0, dmg), 0, mhp)
	rec["hp"] = new_hp
	if inoculate_manna > 0.0 and new_hp > 0:
		var mult: float = 0.35 if bool(rec.get("stabilized", false)) else 1.0
		rec["infection"] = clampf(float(rec.get("infection", 0.0)) + inoculate_manna * mult, 0.0, 100.0)
		rec["bio_grade"] = "D-00"
		rec["stabilized"] = false
		rec["mission_state"] = "contaminated"
	elif new_hp <= 0:
		rec["mission_state"] = "dead"
	elif mst != "contaminated" and new_hp < mhp:
		rec["mission_state"] = "injured"
	return {
		"ok": true,
		"hp": int(rec["hp"]),
		"max_hp": mhp,
		"mission_state": str(rec["mission_state"]),
		"bio_grade": str(rec["bio_grade"]),
		"infection": float(rec["infection"]),
	}


## Elisabeth uses a Medkit on a living injured survivor (Ed's Decision #2).
func treat_npc_with_medkit(npc_id: String, heal_amount: int = 100) -> Dictionary:
	if not npcs.has(npc_id):
		return {"ok": false, "reason": "unknown_npc"}
	var rec: Dictionary = npcs[npc_id] as Dictionary
	var mst: String = str(rec.get("mission_state", "safe"))
	if mst == "dead" or mst == "turned_d01":
		return {"ok": false, "reason": "not_alive"}
	var mhp: int = maxi(1, int(rec.get("max_hp", 140)))
	var cur_hp: int = int(rec.get("hp", mhp))
	if cur_hp >= mhp:
		return {"ok": false, "reason": "already_full_hp"}
	var healed: int = mini(mhp - cur_hp, maxi(1, heal_amount))
	rec["hp"] = cur_hp + healed
	if str(rec.get("bio_grade", "none")) == "none" and int(rec["hp"]) >= mhp:
		rec["mission_state"] = "safe"
	return {"ok": true, "healed": healed, "hp": int(rec["hp"]), "mission_state": str(rec["mission_state"])}


## Elisabeth uses a VitaTable Veggie Extract to stabilize a D-00 contaminated survivor (Ed's Decision #2).
## Freezes D-00 -> D-01 progression and grants mild HP relief while preserving biological truth (bio_grade="D-00").
func treat_npc_with_veggie_extract(npc_id: String, relief_hp: int = 35) -> Dictionary:
	if not npcs.has(npc_id):
		return {"ok": false, "reason": "unknown_npc"}
	var rec: Dictionary = npcs[npc_id] as Dictionary
	var mst: String = str(rec.get("mission_state", "safe"))
	if mst == "dead" or mst == "turned_d01":
		return {"ok": false, "reason": "not_alive"}
	if str(rec.get("bio_grade", "none")) != "D-00" or bool(rec.get("stabilized", false)):
		return {"ok": false, "reason": "not_unstabilized_d00"}
	var mhp: int = maxi(1, int(rec.get("max_hp", 140)))
	var cur_hp: int = int(rec.get("hp", mhp))
	var healed: int = mini(mhp - cur_hp, maxi(0, relief_hp))
	rec["hp"] = cur_hp + healed
	rec["stabilized"] = true
	rec["mission_state"] = "safe" if int(rec["hp"]) >= mhp else "injured"
	return {"ok": true, "healed": healed, "hp": int(rec["hp"]), "mission_state": str(rec["mission_state"]), "bio_grade": "D-00"}


## Converts an unstabilized D-00 survivor into a persistent D-01 enemy record once (off-screen, C4-P11).
func convert_npc_to_d01(npc_id: String, excluded_active_room_id: String = "", event_id: String = "") -> String:
	if not npcs.has(npc_id):
		return ""
	var rec: Dictionary = npcs[npc_id] as Dictionary
	var mst: String = str(rec.get("mission_state", "safe"))
	if mst == "dead" or mst == "turned_d01":
		return ""
	if str(rec.get("bio_grade", "none")) != "D-00":
		return ""
	if bool(rec.get("stabilized", false)) or bool(rec.get("escorted_to_safe", false)):
		return ""
	var room_id: String = str(rec.get("room_id", "gala_hall"))
	if excluded_active_room_id != "" and room_id == excluded_active_room_id:
		return ""
	if str(rec.get("converted_enemy_id", "")) != "":
		return ""
	var new_eid: String = "turned_%s" % npc_id
	rec["mission_state"] = "turned_d01"
	rec["bio_grade"] = "D-01"
	rec["hp"] = 0
	rec["converted_enemy_id"] = new_eid
	if event_id != "":
		var app: Array = rec.get("applied_event_ids", []) as Array
		if not app.has(event_id):
			app.append(event_id)
			rec["applied_event_ids"] = app
	if not enemies.has(new_eid):
		var px: float = float(rec.get("pos_x", 0.0))
		var py: float = float(rec.get("pos_y", 0.0))
		enemies[new_eid] = {
			"id": new_eid,
			"alive": true,
			"is_boss": false,
			"grade": "D-01",
			"archetype_id": "executiva_d01",
			"display_name": "%s (Deformado D-01)" % str(rec.get("display_name", "Sobrevivente")),
			"room_id": room_id,
			"home_room_id": room_id,
			"hp": 105,
			"max_hp": 105,
			"pos_x": px,
			"pos_y": py,
			"spawn_x": px,
			"spawn_y": py,
			"move_speed": 78.0,
			"attack_damage": 38,
			"detection_range": 360.0,
			"exp_reward": 5,
			"bp_reward": 20,
			"sensory_profile": "standard",
			"can_spit": false,
			"evolution_eligible": false,
			"eligible_elapsed_sec": 0.0,
			"applied_event_ids": [event_id] if event_id != "" else [],
			"reward_granted": false,
			"is_visual_placeholder": true,
		}
	return new_eid


## Evaluates off-screen biological progression for unstabilized D-00 survivors on room transition.
func evaluate_npc_progressions(excluded_active_room_id: String, min_elapsed_sec: float = 90.0) -> Array[String]:
	var turned_ids: Array[String] = []
	for nid_v in npcs.keys():
		var nid: String = str(nid_v)
		var rec: Dictionary = npcs[nid] as Dictionary
		var mst: String = str(rec.get("mission_state", "safe"))
		if mst == "dead" or mst == "turned_d01":
			continue
		if str(rec.get("bio_grade", "none")) != "D-00":
			continue
		if bool(rec.get("stabilized", false)) or bool(rec.get("escorted_to_safe", false)):
			continue
		if str(rec.get("room_id", "")) == excluded_active_room_id:
			continue
		var inf: float = float(rec.get("infection", 0.0))
		var elap: float = float(rec.get("eligible_elapsed_sec", 0.0))
		if inf >= 100.0 or (inf > 0.0 and elap >= min_elapsed_sec):
			var new_eid: String = convert_npc_to_d01(nid, excluded_active_room_id, "d00_progression_%s" % nid)
			if new_eid != "":
				turned_ids.append(new_eid)
	return turned_ids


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
			"anomaly_state": str(rec.get("anomaly_state", "none")),
			"latent_state": str(rec.get("latent_state", "none")),
		}
	var npcs_out: Dictionary = {}
	for nid_v in npcs.keys():
		var nid: String = str(nid_v)
		var nrec: Dictionary = npcs[nid] as Dictionary
		var nev_copy: Array = []
		for nev in (nrec.get("applied_event_ids", []) as Array):
			nev_copy.append(str(nev))
		npcs_out[nid] = {
			"id": nid,
			"display_name": str(nrec.get("display_name", "Sobrevivente")),
			"atlas_id": str(nrec.get("atlas_id", "felix")),
			"room_id": str(nrec.get("room_id", "gala_hall")),
			"home_room_id": str(nrec.get("home_room_id", nrec.get("room_id", "gala_hall"))),
			"mission_state": str(nrec.get("mission_state", "safe")),
			"bio_grade": str(nrec.get("bio_grade", "none")),
			"hp": int(nrec.get("hp", 0)),
			"max_hp": int(nrec.get("max_hp", 140)),
			"infection": float(nrec.get("infection", 0.0)),
			"stabilized": bool(nrec.get("stabilized", false)),
			"escorted_to_safe": bool(nrec.get("escorted_to_safe", false)),
			"pos_x": float(nrec.get("pos_x", 0.0)),
			"pos_y": float(nrec.get("pos_y", 0.0)),
			"spawn_x": float(nrec.get("spawn_x", nrec.get("pos_x", 0.0))),
			"spawn_y": float(nrec.get("spawn_y", nrec.get("pos_y", 0.0))),
			"move_speed": float(nrec.get("move_speed", 68.0)),
			"clue_flag": str(nrec.get("clue_flag", "")),
			"eligible_elapsed_sec": float(nrec.get("eligible_elapsed_sec", 0.0)),
			"applied_event_ids": nev_copy,
			"converted_enemy_id": str(nrec.get("converted_enemy_id", "")),
		}
	var doors_out: Dictionary = {}
	for pid_v in door_states.keys():
		var pid: String = str(pid_v)
		var drec: Dictionary = door_states[pid] as Dictionary
		doors_out[pid] = {
			"unlocked_physical": bool(drec.get("unlocked_physical", false)),
			"locked_from_inside": bool(drec.get("locked_from_inside", false)),
		}
	return {
		"world_eligible_sec": world_eligible_sec,
		"story_flags": story_flags.duplicate(),
		"unlocked_documents": unlocked_documents.duplicate(),
		"enemies": enemies_out,
		"npcs": npcs_out,
		"ma_policies": ma_policies.duplicate(true),
		"installed_services": installed_services.duplicate(true),
		"door_states": doors_out,
	}


func deserialize(data: Dictionary, valid_rooms: Dictionary) -> void:
	reset()
	world_eligible_sec = maxf(0.0, float(data.get("world_eligible_sec", 0.0)))
	if data.get("story_flags") is Dictionary:
		story_flags = (data["story_flags"] as Dictionary).duplicate()
	if data.get("unlocked_documents") is Dictionary:
		unlocked_documents = (data["unlocked_documents"] as Dictionary).duplicate()
	if data.get("ma_policies") is Dictionary:
		var raw_ma: Dictionary = data["ma_policies"] as Dictionary
		for mk_v in raw_ma.keys():
			var mrid: String = str(mk_v)
			if valid_rooms.has(mrid) and raw_ma[mk_v] is Dictionary:
				var pd: Dictionary = raw_ma[mk_v] as Dictionary
				register_room_ma_policy(mrid, str(pd.get("ma_mode", "none")), bool(pd.get("allow_auto_spawn", true)))
	if data.get("installed_services") is Dictionary:
		var raw_sv: Dictionary = data["installed_services"] as Dictionary
		for srid_v in raw_sv.keys():
			var srid: String = str(srid_v).strip_edges()
			if srid != "" and raw_sv[srid_v] is Dictionary:
				var sdict: Dictionary = raw_sv[srid_v] as Dictionary
				for sv_name in VALID_SAFE_ROOM_SERVICES:
					if sdict.has(sv_name):
						set_safe_room_service(srid, sv_name, bool(sdict[sv_name]))
	if data.get("door_states") is Dictionary:
		var raw_ds: Dictionary = data["door_states"] as Dictionary
		for pid_v in raw_ds.keys():
			var pid: String = str(pid_v)
			if door_states.has(pid) and raw_ds[pid_v] is Dictionary:
				var d_in: Dictionary = raw_ds[pid_v] as Dictionary
				var base_d: Dictionary = door_states[pid] as Dictionary
				if d_in.has("locked_from_inside"):
					base_d["locked_from_inside"] = bool(d_in["locked_from_inside"])
				if d_in.has("unlocked_physical") and not bool(base_d.get("sealed_for_scope", false)):
					base_d["unlocked_physical"] = bool(d_in["unlocked_physical"])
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
	if data.get("npcs") is Dictionary:
		var raw_npcs: Dictionary = data["npcs"] as Dictionary
		for nk_v in raw_npcs.keys():
			var nid: String = str(nk_v).strip_edges()
			if nid == "" or not (raw_npcs[nk_v] is Dictionary):
				continue
			var n_in: Dictionary = raw_npcs[nk_v] as Dictionary
			var nroom: String = str(n_in.get("room_id", ""))
			if nroom != "" and not valid_rooms.has(nroom):
				continue
			if not npcs.has(nid):
				var ndef: Dictionary = n_in.duplicate(true)
				ndef["id"] = nid
				register_npc(ndef)
			var nbase: Dictionary = npcs[nid] as Dictionary
			for k in n_in.keys():
				if k == "id":
					continue
				if k == "applied_event_ids" and n_in[k] is Array:
					var nevs: Array = []
					for nev in (n_in[k] as Array):
						nevs.append(str(nev))
					nbase["applied_event_ids"] = nevs
				else:
					nbase[k] = n_in[k]
			nbase["id"] = nid
			nbase["max_hp"] = maxi(1, int(nbase.get("max_hp", 140)))
			var mst: String = str(nbase.get("mission_state", "safe"))
			if mst == "dead" or mst == "turned_d01":
				nbase["hp"] = 0
			else:
				nbase["hp"] = clampi(int(nbase.get("hp", nbase["max_hp"])), 1, int(nbase["max_hp"]))


## Strict schema validation used by SaveService BEFORE reset_run() (C4-P09, C4-P10, C4-P11, J09-01).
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
	if ws.has("ma_policies"):
		if not (ws["ma_policies"] is Dictionary):
			return false
		var mp: Dictionary = ws["ma_policies"] as Dictionary
		for mrid_v in mp.keys():
			var mrid: String = str(mrid_v)
			if not valid_rooms.has(mrid) or not (mp[mrid_v] is Dictionary):
				return false
			var md: Dictionary = mp[mrid_v] as Dictionary
			if md.has("ma_mode") and not VALID_MA_MODES.has(str(md["ma_mode"])):
				return false
			if md.has("allow_auto_spawn") and typeof(md["allow_auto_spawn"]) != TYPE_BOOL:
				return false
	if ws.has("installed_services"):
		if not (ws["installed_services"] is Dictionary):
			return false
		var isv: Dictionary = ws["installed_services"] as Dictionary
		for srid_v in isv.keys():
			if typeof(srid_v) != TYPE_STRING or str(srid_v).strip_edges() == "" or not (isv[srid_v] is Dictionary):
				return false
			var sd: Dictionary = isv[srid_v] as Dictionary
			for sk_v in sd.keys():
				if typeof(sk_v) != TYPE_STRING or not VALID_SAFE_ROOM_SERVICES.has(str(sk_v)):
					return false
				if typeof(sd[sk_v]) != TYPE_BOOL:
					return false
	if ws.has("door_states"):
		if not (ws["door_states"] is Dictionary):
			return false
		var ds: Dictionary = ws["door_states"] as Dictionary
		for pid_v in ds.keys():
			var pid: String = str(pid_v)
			if typeof(pid_v) != TYPE_STRING or not DEFAULT_PORTAL_CONTRACTS.has(pid) or not (ds[pid_v] is Dictionary):
				return false
			var dd: Dictionary = ds[pid_v] as Dictionary
			if dd.has("unlocked_physical"):
				if typeof(dd["unlocked_physical"]) != TYPE_BOOL:
					return false
				var tmpl_d: Dictionary = DEFAULT_PORTAL_CONTRACTS[pid] as Dictionary
				if bool(tmpl_d.get("sealed_for_scope", false)) and bool(dd["unlocked_physical"]):
					return false
			if dd.has("locked_from_inside") and typeof(dd["locked_from_inside"]) != TYPE_BOOL:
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
			if rec.has("anomaly_state"):
				if typeof(rec["anomaly_state"]) != TYPE_STRING or not VALID_ANOMALY_STATES.has(str(rec["anomaly_state"])):
					return false
			if rec.has("latent_state"):
				if typeof(rec["latent_state"]) != TYPE_STRING or not VALID_LATENT_STATES.has(str(rec["latent_state"])):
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
	if ws.has("npcs"):
		if not (ws["npcs"] is Dictionary):
			return false
		var seen_nids: Dictionary = {}
		var npc_dict: Dictionary = ws["npcs"] as Dictionary
		for nk in npc_dict.keys():
			var nid: String = str(nk).strip_edges()
			if nid == "" or seen_nids.has(nid):
				return false
			seen_nids[nid] = true
			if not (npc_dict[nk] is Dictionary):
				return false
			var nrec: Dictionary = npc_dict[nk] as Dictionary
			if nrec.has("id") and str(nrec["id"]) != nid:
				return false
			if nrec.has("room_id"):
				var nrid: String = str(nrec["room_id"])
				if nrid == "" or not valid_rooms.has(nrid):
					return false
			var mst: String = str(nrec.get("mission_state", "safe"))
			if not VALID_NPC_STATES.has(mst):
				return false
			if nrec.has("bio_grade") and not VALID_NPC_BIO_GRADES.has(str(nrec["bio_grade"])):
				return false
			if nrec.has("max_hp"):
				var nmh: Variant = nrec["max_hp"]
				if not (typeof(nmh) == TYPE_INT or typeof(nmh) == TYPE_FLOAT) or is_nan(float(nmh)) or is_inf(float(nmh)) or int(nmh) <= 0:
					return false
			if nrec.has("hp"):
				var nhv: Variant = nrec["hp"]
				if not (typeof(nhv) == TYPE_INT or typeof(nhv) == TYPE_FLOAT) or is_nan(float(nhv)) or is_inf(float(nhv)) or int(nhv) < 0:
					return false
				if nrec.has("max_hp") and int(nhv) > int(nrec["max_hp"]):
					return false
				var n_alive: bool = (mst != "dead" and mst != "turned_d01")
				if n_alive and int(nhv) <= 0:
					return false
				if not n_alive and int(nhv) != 0:
					return false
			if nrec.has("infection"):
				var ninf: Variant = nrec["infection"]
				if not (typeof(ninf) == TYPE_INT or typeof(ninf) == TYPE_FLOAT) or is_nan(float(ninf)) or is_inf(float(ninf)):
					return false
				if float(ninf) < 0.0 or float(ninf) > 100.0:
					return false
			for fk_n in ["pos_x", "pos_y", "eligible_elapsed_sec", "move_speed"]:
				if nrec.has(fk_n):
					var nv2: Variant = nrec[fk_n]
					if not (typeof(nv2) == TYPE_INT or typeof(nv2) == TYPE_FLOAT) or is_nan(float(nv2)) or is_inf(float(nv2)):
						return false
					if fk_n == "eligible_elapsed_sec" and float(nv2) < 0.0:
						return false
					if fk_n == "move_speed" and float(nv2) <= 0.0:
						return false
			if nrec.has("applied_event_ids"):
				if not (nrec["applied_event_ids"] is Array):
					return false
				for nev in (nrec["applied_event_ids"] as Array):
					if typeof(nev) != TYPE_STRING:
						return false
	return true
