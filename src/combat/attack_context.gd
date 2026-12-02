class_name AttackContext
extends RefCounted

## BC-011 Module #2: Immutable snapshot of a player attack action.
## Prevents weapon-switch, ammo-change, or room-transition drift between windup and contact frame.

var action: String = "" # "melee", "ranged", "hazard"
var weapon_id: String = ""
var ammo_type: String = ""
var target: EnemyBase = null
var hazard: Dictionary = {}
var shot_dir: Vector2 = Vector2.RIGHT
var max_r: float = 0.0
var room_gen: int = 0
var flinch_shot: bool = false
var weapon_ref: WeaponData = null


static func for_melee(weapon: WeaponData, target_en: EnemyBase, dir: Vector2, range_px: float, gen: int) -> AttackContext:
	var ctx := AttackContext.new()
	ctx.action = "melee"
	ctx.weapon_ref = weapon
	ctx.weapon_id = weapon.id if weapon != null else ""
	ctx.target = target_en
	ctx.shot_dir = dir
	ctx.max_r = range_px
	ctx.room_gen = gen
	return ctx


static func for_ranged(weapon: WeaponData, target_en: EnemyBase, dir: Vector2, gen: int) -> AttackContext:
	var ctx := AttackContext.new()
	ctx.action = "ranged"
	ctx.weapon_ref = weapon
	ctx.weapon_id = weapon.id if weapon != null else ""
	ctx.ammo_type = weapon.loaded_ammo_type if weapon != null else ""
	ctx.target = target_en
	ctx.shot_dir = dir
	ctx.room_gen = gen
	return ctx


static func for_hazard(weapon: WeaponData, hz: Dictionary, dir: Vector2, gen: int) -> AttackContext:
	var ctx := AttackContext.new()
	ctx.action = "hazard"
	ctx.weapon_ref = weapon
	ctx.weapon_id = weapon.id if weapon != null else ""
	ctx.ammo_type = weapon.loaded_ammo_type if weapon != null else ""
	ctx.hazard = hz
	ctx.shot_dir = dir
	ctx.room_gen = gen
	return ctx


static func from_payload(payload: Dictionary, default_room_gen: int) -> AttackContext:
	var ctx := AttackContext.new()
	var kind: String = str(payload.get("kind", ""))
	if kind == "hazard":
		ctx.action = "hazard"
		ctx.hazard = payload.get("hazard", {}) as Dictionary
	elif payload.has("max_r") or payload.has("weapon"):
		ctx.action = "melee"
	else:
		ctx.action = "ranged"
	var w_var: Variant = payload.get("weapon", null)
	if w_var is WeaponData:
		ctx.weapon_ref = w_var as WeaponData
	ctx.weapon_id = str(payload.get("weapon_id", ctx.weapon_ref.id if ctx.weapon_ref != null else ""))
	ctx.ammo_type = str(payload.get("ammo_type", ""))
	var t_var: Variant = payload.get("target", null)
	if is_instance_valid(t_var) and t_var is EnemyBase:
		ctx.target = t_var as EnemyBase
	var d_var: Variant = payload.get("shot_dir", Vector2.ZERO)
	if d_var is Vector2:
		ctx.shot_dir = d_var as Vector2
	ctx.max_r = float(payload.get("max_r", 0.0))
	ctx.room_gen = int(payload.get("room_gen", default_room_gen))
	ctx.flinch_shot = bool(payload.get("flinch_shot", false))
	return ctx


func to_payload() -> Dictionary:
	if action == "melee":
		return {
			"target": target,
			"weapon": weapon_ref,
			"weapon_id": weapon_id,
			"shot_dir": shot_dir,
			"max_r": max_r,
			"room_gen": room_gen,
		}
	if action == "hazard":
		return {
			"kind": "hazard",
			"hazard": hazard,
			"weapon_id": weapon_id,
			"ammo_type": ammo_type,
			"room_gen": room_gen,
		}
	return {
		"kind": "enemy",
		"target": target,
		"weapon_id": weapon_id,
		"ammo_type": ammo_type,
		"room_gen": room_gen,
		"flinch_shot": flinch_shot,
	}


func is_valid_for(current_room_gen: int, equipped: WeaponData, check_ammo: bool = true) -> bool:
	if room_gen != current_room_gen:
		return false
	if equipped == null:
		return false
	if weapon_id != "" and equipped.id != weapon_id:
		return false
	if check_ammo and ammo_type != "" and equipped.loaded_ammo_type != ammo_type:
		return false
	return true
