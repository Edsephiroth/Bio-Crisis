class_name SurvivorNPC
extends CharacterBody2D

## Bloco 3: Persistent Survivor NPC entity (C4-P11, Cora §5.1, Ed's Friendly Fire & Stabilization).
## Reuses existing survivor CharacterAtlas assets (e.g. felix/agatha/lucia/emilly) with clear
## flee/follow/safe-shelter AI, danger signals, and persistent state synced with WorldState.
## Failure/death of a SurvivorNPC NEVER triggers Elisabeth's Game Over.

enum NPCBehavior { IDLE, FOLLOW_PLAYER, FLEE_THREAT, SAFE_SHELTER, DEAD }

@export var npc_id: String = ""
@export var display_name: String = "Sobrevivente"
@export var atlas_id: String = "felix"
@export var max_hp: int = 140
@export var move_speed: float = 68.0
@export var threat_flee_radius: float = 155.0

var hp: int = 140
var restored_hp: int = -1
var mission_state: String = "safe"
var bio_grade: String = "none"
var infection: float = 0.0
var stabilized: bool = false
var escorted_to_safe: bool = false
var follow_player: bool = false
var behavior: NPCBehavior = NPCBehavior.IDLE
var y_scale_movimento: float = 0.8

var sprite: Sprite2D = null
var atlas: CharacterAtlas = null
var atlas_scale: float = 0.48
var dir8: int = 0
var anim_elapsed: float = 0.0
var hit_flash_timer: float = 0.0
var in_danger: bool = false


func _ready() -> void:
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	wall_min_slide_angle = 0.0
	collision_layer = 0
	collision_mask = 1 # Collides with room walls (layer 1) without physically snagging Elisabeth
	hp = clampi(restored_hp, 0, max_hp) if restored_hp >= 0 else max_hp
	if hp <= 0 or mission_state == "dead" or mission_state == "turned_d01":
		hp = 0
		behavior = NPCBehavior.DEAD
	else:
		add_to_group("npcs")
		add_to_group("survivors")
		if escorted_to_safe:
			behavior = NPCBehavior.SAFE_SHELTER

	var col := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 8.0
	col.shape = shape
	add_child(col)

	sprite = Sprite2D.new()
	sprite.name = "Sprite2D"
	sprite.position = Vector2(0.0, 4.0)
	add_child(sprite)

	atlas = CharacterAtlas.get_atlas(atlas_id)
	if atlas != null:
		sprite.scale = Vector2(atlas_scale, atlas_scale)
		_play_atlas_action("idle", dir8, 0.0)
	queue_redraw()


func _vec_to_dir8(v: Vector2) -> int:
	if v.length_squared() < 0.001:
		return dir8
	var deg: float = rad_to_deg(v.angle())
	if deg >= -22.5 and deg < 22.5:
		return 3
	elif deg >= 22.5 and deg < 67.5:
		return 5
	elif deg >= 67.5 and deg < 112.5:
		return 0
	elif deg >= 112.5 and deg < 157.5:
		return 4
	elif deg >= 157.5 or deg < -157.5:
		return 2
	elif deg >= -157.5 and deg < -112.5:
		return 6
	elif deg >= -112.5 and deg < -67.5:
		return 1
	return 7


func _play_atlas_action(action: String, d8: int, elapsed: float, speed_mult: float = 1.0) -> void:
	if atlas == null or sprite == null:
		return
	var res: Dictionary = atlas.resolve_8dir(action, d8)
	var aname: String = str(res.get("anim", ""))
	if aname == "":
		return
	var fidx: int = atlas.get_frame_index(aname, elapsed, speed_mult)
	atlas.apply_to_sprite(sprite, aname, fidx, bool(res.get("flip_h", false)))
	sprite.scale = Vector2(atlas_scale, atlas_scale)
	sprite.position = Vector2(0.0, 4.0)


func sync_from_world_state() -> void:
	if npc_id == "":
		return
	var rec: Dictionary = GameState.world_state.get_npc(npc_id)
	if rec.is_empty():
		return
	max_hp = maxi(1, int(rec.get("max_hp", max_hp)))
	hp = clampi(int(rec.get("hp", hp)), 0, max_hp)
	mission_state = str(rec.get("mission_state", mission_state))
	bio_grade = str(rec.get("bio_grade", bio_grade))
	infection = float(rec.get("infection", infection))
	stabilized = bool(rec.get("stabilized", stabilized))
	escorted_to_safe = bool(rec.get("escorted_to_safe", escorted_to_safe))
	if hp <= 0 or mission_state == "dead" or mission_state == "turned_d01":
		behavior = NPCBehavior.DEAD
		remove_from_group("npcs")
		remove_from_group("survivors")
	queue_redraw()


func set_follow_player(enabled: bool) -> void:
	if behavior == NPCBehavior.DEAD or behavior == NPCBehavior.SAFE_SHELTER:
		return
	follow_player = enabled
	behavior = NPCBehavior.FOLLOW_PLAYER if enabled else NPCBehavior.IDLE
	EventBus.floating_text_requested.emit(
		"SEGUINDO!" if enabled else "AGUARDANDO",
		global_position + Vector2(0, -56),
		Color(0.45, 0.95, 1.0) if enabled else Color(0.88, 0.88, 0.92)
	)
	queue_redraw()


## Applies friendly-fire, environmental hazard, or enemy damage to this survivor.
## Strictly NEVER triggers Elisabeth's Game Over (C4-P11).
func take_friendly_or_hostile_damage(amount: int, source_kind: String = "enemy", inoculate_manna: float = 0.0) -> void:
	if behavior == NPCBehavior.DEAD or hp <= 0:
		return
	var res: Dictionary = GameState.world_state.apply_npc_damage(npc_id, amount, inoculate_manna)
	if bool(res.get("ok", false)):
		hp = int(res["hp"])
		mission_state = str(res["mission_state"])
		bio_grade = str(res["bio_grade"])
		infection = float(res["infection"])
		if inoculate_manna > 0.0:
			stabilized = false
	else:
		hp = maxi(0, hp - maxi(0, amount))
		if hp <= 0:
			mission_state = "dead"
		elif inoculate_manna > 0.0:
			bio_grade = "D-00"
			mission_state = "contaminated"
			infection = clampf(infection + inoculate_manna, 0.0, 100.0)
		elif mission_state != "contaminated":
			mission_state = "injured"

	hit_flash_timer = 0.22
	AudioManager.play_sfx("player_hurt", -4.5, 0.12)
	var lbl: String = "-%d" % amount
	var col := Color(1.0, 0.42, 0.32)
	if source_kind == "friendly_fire":
		lbl = "FOGO AMIGO! -%d" % amount
		col = Color(1.0, 0.62, 0.22)
	elif source_kind == "hazard":
		lbl = "PERIGO! -%d" % amount
		col = Color(1.0, 0.45, 0.18)
	EventBus.floating_text_requested.emit(lbl, global_position + Vector2(0, -56), col)
	if inoculate_manna > 0.0 and hp > 0:
		EventBus.floating_text_requested.emit("CONTAMINADO (D-00)!", global_position + Vector2(0, -72), Color(1.0, 0.35, 0.62))

	if hp <= 0:
		behavior = NPCBehavior.DEAD
		follow_player = false
		in_danger = false
		velocity = Vector2.ZERO
		remove_from_group("npcs")
		remove_from_group("survivors")
		EventBus.toast_message.emit("%s não resistiu aos ferimentos." % display_name, Color(0.95, 0.42, 0.42))
	queue_redraw()


func _process(delta: float) -> void:
	if hit_flash_timer > 0.0:
		hit_flash_timer = maxf(0.0, hit_flash_timer - delta)
	if sprite != null:
		if behavior == NPCBehavior.DEAD:
			sprite.modulate = Color(0.55, 0.55, 0.60, 0.65)
		elif hit_flash_timer > 0.0:
			sprite.modulate = Color(2.1, 1.2, 1.2, 1.0)
		elif bio_grade == "D-00" and not stabilized:
			sprite.modulate = Color(0.95, 0.85, 1.0, 1.0)
		else:
			sprite.modulate = Color.WHITE


func _physics_process(delta: float) -> void:
	if behavior == NPCBehavior.DEAD or GameState.is_world_paused():
		velocity = Vector2.ZERO
		return

	# Check Safe Room arrival -> automatic shelter!
	if GameState.active_safe_room_rect.has_area() and GameState.active_safe_room_rect.has_point(global_position):
		if not escorted_to_safe:
			escorted_to_safe = true
			follow_player = false
			behavior = NPCBehavior.SAFE_SHELTER
			var rec: Dictionary = GameState.world_state.get_npc(npc_id)
			if not rec.is_empty():
				rec["escorted_to_safe"] = true
				if str(rec.get("bio_grade", "none")) == "none" and hp >= max_hp:
					rec["mission_state"] = "safe"
					mission_state = "safe"
			EventBus.floating_text_requested.emit("EM SEGURANÇA!", global_position + Vector2(0, -58), Color(0.35, 1.0, 0.68))
			EventBus.toast_message.emit("%s chegou à área segura." % display_name, Color(0.35, 1.0, 0.72))

	if behavior == NPCBehavior.SAFE_SHELTER:
		in_danger = false
		velocity = Vector2.ZERO
		if atlas != null:
			anim_elapsed += delta
			_play_atlas_action("idle", dir8, anim_elapsed, 0.85)
		return

	# Detect nearest live enemy threat for survival flee reflex (§5.1)
	var nearest_threat: Node2D = null
	var nearest_dist: float = threat_flee_radius
	for en in get_tree().get_nodes_in_group("enemies"):
		if en is Node2D and int(en.get("hp")) > 0:
			var d: float = global_position.distance_to((en as Node2D).global_position)
			if d < nearest_dist:
				nearest_dist = d
				nearest_threat = en as Node2D

	in_danger = nearest_threat != null
	var move_dir: Vector2 = Vector2.ZERO

	if nearest_threat != null:
		behavior = NPCBehavior.FLEE_THREAT
		# Prefer fleeing toward Safe Room if one exists in this room; otherwise away from threat
		var away: Vector2 = (global_position - nearest_threat.global_position).normalized()
		if GameState.active_safe_room_rect.has_area():
			var to_safe: Vector2 = (GameState.active_safe_room_rect.get_center() - global_position).normalized()
			move_dir = (away * 0.65 + to_safe * 0.35).normalized()
		else:
			move_dir = away
	elif follow_player:
		behavior = NPCBehavior.FOLLOW_PLAYER
		var pl_nodes: Array[Node] = get_tree().get_nodes_in_group("player")
		if not pl_nodes.is_empty() and pl_nodes[0] is Node2D:
			var pl_pos: Vector2 = (pl_nodes[0] as Node2D).global_position
			var to_pl: Vector2 = pl_pos - global_position
			if to_pl.length() > 54.0:
				move_dir = to_pl.normalized()
	else:
		behavior = NPCBehavior.IDLE

	if move_dir.length_squared() > 0.01:
		var spd: float = move_speed * (1.18 if behavior == NPCBehavior.FLEE_THREAT else 1.0)
		velocity = Vector2(move_dir.x, move_dir.y * y_scale_movimento) * spd
		move_and_slide()
		dir8 = _vec_to_dir8(move_dir)
		if atlas != null:
			anim_elapsed += delta
			_play_atlas_action("walk", dir8, anim_elapsed, 1.15)
	else:
		velocity = Vector2.ZERO
		if atlas != null:
			anim_elapsed += delta
			_play_atlas_action("idle", dir8, anim_elapsed, 1.0)
	queue_redraw()


func _draw() -> void:
	draw_set_transform(Vector2(0, 4), 0.0, Vector2(1.0, 0.45))
	draw_circle(Vector2.ZERO, 14.0, Color(0.0, 0.0, 0.0, 0.40))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	if atlas == null:
		var body_col := Color(0.35, 0.78, 0.95, 0.92) if behavior != NPCBehavior.DEAD else Color(0.45, 0.45, 0.5, 0.65)
		draw_circle(Vector2(0, -22), 11.0, body_col)

	if behavior == NPCBehavior.DEAD:
		return

	# Subtle ally ring so player can clearly distinguish a survivor from enemies
	var ring_col := Color(0.35, 0.95, 0.68, 0.65) if behavior == NPCBehavior.SAFE_SHELTER else (Color(1.0, 0.68, 0.25, 0.85) if in_danger else Color(0.35, 0.82, 1.0, 0.62))
	draw_arc(Vector2(0, 2), 18.0, 0.0, TAU, 24, ring_col, 1.6, true)

	# Danger exclamation or D-00 badge
	var font: Font = ThemeDB.fallback_font
	if in_danger:
		draw_string(font, Vector2(-4, -76), "!", HORIZONTAL_ALIGNMENT_CENTER, -1, 16, Color(1.0, 0.35, 0.25))
	elif bio_grade == "D-00":
		var badge: String = "D-00 ESTÁVEL" if stabilized else "D-00!"
		var bcol := Color(0.45, 1.0, 0.68) if stabilized else Color(1.0, 0.42, 0.68)
		draw_string(font, Vector2(-28, -76), badge, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, bcol)

	# HP bar when wounded or contaminated
	if hp < max_hp or bio_grade == "D-00":
		var bw: float = 38.0
		var bh: float = 4.0
		var tl := Vector2(-bw * 0.5, -66.0)
		draw_rect(Rect2(tl, Vector2(bw, bh)), Color(0.08, 0.08, 0.12, 0.85))
		var ratio: float = clampf(float(hp) / float(maxi(1, max_hp)), 0.0, 1.0)
		draw_rect(Rect2(tl, Vector2(bw * ratio, bh)), Color(0.32, 0.92, 0.62, 0.95))
