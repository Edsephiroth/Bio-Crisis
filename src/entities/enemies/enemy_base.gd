class_name EnemyBase
extends CharacterBody2D

enum AIState { IDLE, CHASE, WINDUP, SPIT_WINDUP, SHOCKWAVE_WINDUP, RELOAD_PERCEIVE, RELOAD_TELEGRAPH, RELOAD_LUNGE, RELOAD_RECOVERY, RELOAD_MISS, SHOCK, COOLDOWN, DYING }

@export var enemy_key: String = ""
@export var bestiary_id: String = "deformed_common"
@export var enemy_name: String = "Executiva Deformada"
@export var is_boss: bool = false
@export var can_spit: bool = false
@export var infection_inoculation: float = 14.0
@export var max_hp: int = 95
@export var move_speed: float = 76.0
@export var attack_damage: int = 38
@export var attack_range: float = 54.0
@export var detection_range: float = 360.0
@export var reload_sensory_profile: String = "standard" # "standard" (135px), "keen" (270px), "none" (0px)
@export var reload_hearing_range_px: float = -1.0 # >= 0 overrides profile range from combat_balance.json
@export var exp_reward: int = 4
@export var bp_reward: int = 18

@onready var sprite: Sprite2D = $Sprite2D
@onready var nav_agent: NavigationAgent2D = $NavigationAgent2D

var hp: int = 95
var restored_hp: int = -1
var bio_grade: String = "D-01"
var is_visual_placeholder: bool = false
var boss_phase: int = 1
var arms_hp: int = 160
var arms_broken: bool = false

var acid_dot_timer: float = 0.0
var _acid_accum: float = 0.0
var burn_timer: float = 0.0
var _burn_accum: float = 0.0
var frost_timer: float = 0.0
var scanned_marked: bool = false
var knockback_vel: Vector2 = Vector2.ZERO
var stagger_immunity_timer: float = 0.0
var _last_poise_notice_msec: int = 0

var state: AIState = AIState.IDLE
var state_timer: float = 0.0
var spit_cooldown: float = 3.2
var shockwave_cooldown: float = 4.5
var reload_reflex_cooldown: float = 0.0
var lunge_dir: Vector2 = Vector2.DOWN
var nav_repath_timer: float = 0.0
var anim_timer: float = 0.0
var anim_frame: int = 0
var dir_row: int = 0
var dir8: int = 0
var hit_flash_timer: float = 0.0
var is_in_tactical_range: bool = false
var is_targeted_hover: bool = false
var is_locked_target: bool = false

# CharacterAtlas support (Executiva Deformada 27-animation atlas for non-boss enemies)
var atlas: CharacterAtlas = null
var atlas_scale: float = 0.48
var anim_elapsed: float = 0.0
var active_anim_name: String = ""
var death_anim_name: String = "morte_death_baixo"
var death_fade_timer: float = 0.0


func _ready() -> void:
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	wall_min_slide_angle = 0.0
	hp = clampi(restored_hp, 1, max_hp) if restored_hp > 0 else max_hp
	add_to_group("enemies")
	EventBus.tactical_mode_changed.connect(_on_tactical_changed)
	if not is_boss:
		atlas = CharacterAtlas.get_atlas("executiva")
		if atlas != null:
			sprite.scale = Vector2(atlas_scale, atlas_scale)
			sprite.position = Vector2(0.0, 4.0)
			_play_atlas_action("idle", dir8, 0.0)
	if is_boss:
		EventBus.boss_status_changed.emit(true, enemy_name, hp, max_hp, boss_phase)


func _on_tactical_changed(_active: bool, _mode_type: String) -> void:
	queue_redraw()


func get_facing_vector() -> Vector2:
	match dir8:
		0: return Vector2.DOWN
		1: return Vector2.UP
		2: return Vector2.LEFT
		3: return Vector2.RIGHT
		4: return Vector2(-0.7071, 0.7071)
		5: return Vector2(0.7071, 0.7071)
		6: return Vector2(-0.7071, -0.7071)
		7: return Vector2(0.7071, -0.7071)
		_: return Vector2.DOWN


func is_stunned() -> bool:
	return state == AIState.SHOCK


func get_poise_immunity_duration() -> float:
	if is_boss:
		return GameState.get_balance("enemy_poise", "poise_immunity_boss_sec", 4.5)
	return GameState.get_balance("enemy_poise", "poise_immunity_common_sec", 3.2)


func apply_stun_knockdown(duration: float, push_vec: Vector2 = Vector2.ZERO, reason_label: String = "", bypass_poise: bool = true) -> void:
	if state == AIState.DYING or hp <= 0:
		return
	var just_staggered_this_frame: bool = (state == AIState.SHOCK and anim_elapsed <= 0.001)
	if not bypass_poise and stagger_immunity_timer > 0.0 and not just_staggered_this_frame:
		if push_vec.length_squared() > 1.0:
			var poise_push: float = GameState.get_balance("enemy_poise", "shotgun_poise_push_mult", 0.18)
			knockback_vel = push_vec * poise_push
		var now_ms: int = Time.get_ticks_msec()
		if now_ms - _last_poise_notice_msec >= 950:
			_last_poise_notice_msec = now_ms
			EventBus.floating_text_requested.emit("IMPACÁVEL!", global_position + Vector2(0, -68), Color(1.0, 0.62, 0.28))
		return
	state = AIState.SHOCK
	state_timer = maxf(state_timer, duration)
	anim_elapsed = 0.0
	if not bypass_poise:
		stagger_immunity_timer = maxf(stagger_immunity_timer, get_poise_immunity_duration())
	if push_vec.length_squared() > 1.0:
		knockback_vel = push_vec
	if reason_label != "":
		EventBus.floating_text_requested.emit(reason_label, global_position + Vector2(0, -68), Color(0.45, 0.95, 1.0))
	queue_redraw()


func apply_burn(duration: float = 5.0) -> void:
	if state == AIState.DYING or hp <= 0:
		return
	var was_burning: bool = burn_timer > 0.0
	burn_timer = maxf(burn_timer, duration)
	if not was_burning:
		EventBus.floating_text_requested.emit("BURN (FIREFLY)!", global_position + Vector2(0, -66), Color(1.0, 0.42, 0.12))


func _vec_to_dir8(v: Vector2) -> int:
	var deg: float = rad_to_deg(v.angle())
	if deg >= -22.5 and deg < 22.5:
		return 3 # R
	elif deg >= 22.5 and deg < 67.5:
		return 5 # DR
	elif deg >= 67.5 and deg < 112.5:
		return 0 # D
	elif deg >= 112.5 and deg < 157.5:
		return 4 # DL
	elif deg >= 157.5 or deg < -157.5:
		return 2 # L
	elif deg >= -157.5 and deg < -112.5:
		return 6 # UL
	elif deg >= -112.5 and deg < -67.5:
		return 1 # U
	else:
		return 7 # UR


func _play_atlas_action(action: String, d8: int, elapsed: float, speed_mult: float = 1.0) -> void:
	if atlas == null:
		return
	var res: Dictionary = atlas.resolve_8dir(action, d8)
	var aname: String = str(res.get("anim", ""))
	if aname == "":
		return
	var fidx: int = atlas.get_frame_index(aname, elapsed, speed_mult)
	atlas.apply_to_sprite(sprite, aname, fidx, bool(res.get("flip_h", false)))
	sprite.scale = Vector2(atlas_scale, atlas_scale)
	sprite.position = Vector2(0.0, 4.0)


func _play_atlas_exact(anim_name: String, elapsed: float, flip_h: bool = false, speed_mult: float = 1.0) -> void:
	if atlas == null or not atlas.has_anim(anim_name):
		return
	var fidx: int = atlas.get_frame_index(anim_name, elapsed, speed_mult)
	atlas.apply_to_sprite(sprite, anim_name, fidx, flip_h)
	sprite.scale = Vector2(atlas_scale, atlas_scale)
	sprite.position = Vector2(0.0, 4.0)


func _has_reload_faro_anims() -> bool:
	return atlas != null and atlas.has_anim("reload_sense_baixo")


func get_reload_hearing_range_px() -> float:
	if reload_hearing_range_px >= 0.0:
		return reload_hearing_range_px
	match reload_sensory_profile:
		"none":
			return 0.0
		"keen":
			return GameState.get_balance("reload_reflex", "hearing_range_keen_px", 270.0)
		_:
			return GameState.get_balance("reload_reflex", "hearing_range_px", 135.0)


func _faro_speed_mult(action: String, d8: int, target_dur: float) -> float:
	if atlas == null or target_dur <= 0.05:
		return 1.0
	var res: Dictionary = atlas.resolve_8dir(action, d8)
	var aname: String = str(res.get("anim", ""))
	if aname == "":
		return 1.0
	var nominal: float = atlas.get_clip_duration(aname)
	if nominal <= 0.01:
		return 1.0
	return clampf(nominal / target_dur, 0.4, 3.0)


func _process(delta: float) -> void:
	if state == AIState.DYING:
		if not GameState.is_world_paused():
			anim_elapsed += delta
			if atlas != null and atlas.has_anim(death_anim_name):
				_play_atlas_exact(death_anim_name, anim_elapsed, false, 1.35)
				if atlas.is_one_shot_finished(death_anim_name, anim_elapsed, 1.35):
					death_fade_timer += delta
					sprite.modulate = Color(1.0, 1.0, 1.0, clampf(1.0 - death_fade_timer / 0.75, 0.0, 1.0))
					if death_fade_timer >= 0.75:
						queue_free()
			else:
				queue_free()
		return

	if not GameState.is_world_paused():
		if frost_timer > 0.0:
			frost_timer = maxf(0.0, frost_timer - delta)
		if acid_dot_timer > 0.0:
			acid_dot_timer = maxf(0.0, acid_dot_timer - delta)
			_acid_accum += delta
			if _acid_accum >= 1.0:
				_acid_accum -= 1.0
				take_damage(10, false, "body", true)
		if burn_timer > 0.0:
			burn_timer = maxf(0.0, burn_timer - delta)
			_burn_accum += delta
			if _burn_accum >= 0.85:
				_burn_accum -= 0.85
				take_damage(14, false, "body", true)
				# PE2 Firefly contagious fire: spreads to nearby non-burning enemies!
				for node in get_tree().get_nodes_in_group("enemies"):
					var other: EnemyBase = node as EnemyBase
					if other != null and other != self and other.hp > 0 and other.burn_timer <= 0.0:
						if global_position.distance_to(other.global_position) <= 68.0:
							other.apply_burn(4.2)

	if hit_flash_timer > 0.0:
		hit_flash_timer = maxf(0.0, hit_flash_timer - delta)
		sprite.modulate = Color(2.4, 1.4, 1.4, 1.0)
	elif state == AIState.SHOCK:
		sprite.modulate = Color(0.7, 0.95, 1.6, 1.0)
	elif burn_timer > 0.0:
		sprite.modulate = Color(1.6, 0.72, 0.35, 1.0)
	elif state == AIState.WINDUP or state == AIState.SHOCKWAVE_WINDUP:
		sprite.modulate = Color(1.5, 0.65, 0.65, 1.0)
	elif state == AIState.SPIT_WINDUP:
		sprite.modulate = Color(0.55, 1.55, 0.55, 1.0)
	elif frost_timer > 0.0:
		sprite.modulate = Color(0.55, 0.82, 1.4, 1.0)
	elif acid_dot_timer > 0.0:
		sprite.modulate = Color(0.7, 1.25, 0.55, 1.0)
	elif is_boss and boss_phase == 2:
		sprite.modulate = Color(1.25, 0.8, 0.95, 1.0)
	elif is_visual_placeholder:
		sprite.modulate = Color(1.08, 0.88, 1.16, 1.0)
	else:
		sprite.modulate = Color.WHITE

	var player: ElisabethPlayer = _get_player()
	if player != null:
		var dist: float = GameState.get_perspective_distance(global_position, player.global_position, player.y_scale_movimento)
		is_in_tactical_range = dist <= GameState.get_current_range_px()
	if is_locked_target or scanned_marked or hp < max_hp or state != AIState.IDLE:
		queue_redraw()


func _clamp_outside_safe_room(sr: Rect2) -> void:
	if not sr.has_area():
		return
	var guard: Rect2 = sr.grow(10.0)
	if not guard.has_point(global_position):
		return
	var d_left: float = absf(global_position.x - guard.position.x)
	var d_right: float = absf(guard.end.x - global_position.x)
	var d_top: float = absf(global_position.y - guard.position.y)
	var d_bot: float = absf(guard.end.y - global_position.y)
	var m: float = minf(minf(d_left, d_right), minf(d_top, d_bot))
	if m == d_right:
		global_position.x = guard.end.x + 1.0
	elif m == d_top:
		global_position.y = guard.position.y - 1.0
	elif m == d_left:
		global_position.x = guard.position.x - 1.0
	else:
		global_position.y = guard.end.y + 1.0


func _physics_process(delta: float) -> void:
	if state == AIState.DYING:
		velocity = Vector2.ZERO
		return
	if GameState.is_world_paused():
		velocity = Vector2.ZERO
		return

	if knockback_vel.length_squared() > 9.0:
		velocity = knockback_vel
		move_and_slide()
		knockback_vel = knockback_vel.move_toward(Vector2.ZERO, 760.0 * delta)
		if GameState.active_safe_room_rect.has_area():
			_clamp_outside_safe_room(GameState.active_safe_room_rect)

	var player: ElisabethPlayer = _get_player()
	if player == null:
		return

	# C4-P13: Safe Room AI barrier — enemies cannot invade a Safe Room or attack Elisabeth while she is inside it.
	if GameState.active_safe_room_rect.has_area():
		_clamp_outside_safe_room(GameState.active_safe_room_rect)
		if GameState.in_safe_room:
			if state != AIState.SHOCK and state != AIState.COOLDOWN:
				state = AIState.IDLE
				velocity = Vector2.ZERO
				if atlas != null:
					anim_elapsed += delta
					_play_atlas_action("idle", dir8, anim_elapsed, 1.0)
				return

	var to_player: Vector2 = player.global_position - global_position
	var dist: float = GameState.get_perspective_distance(global_position, player.global_position, player.y_scale_movimento)

	if state != AIState.SHOCK and stagger_immunity_timer > 0.0:
		stagger_immunity_timer = maxf(0.0, stagger_immunity_timer - delta)
	if spit_cooldown > 0.0:
		spit_cooldown -= delta
	if is_boss and boss_phase == 2 and shockwave_cooldown > 0.0:
		shockwave_cooldown -= delta

	match state:
		AIState.IDLE:
			velocity = Vector2.ZERO
			if atlas != null:
				anim_elapsed += delta
				_play_atlas_action("idle", dir8, anim_elapsed, 1.0)
			if dist <= detection_range:
				state = AIState.CHASE
				anim_elapsed = 0.0

		AIState.CHASE:
			if is_boss and boss_phase == 2 and shockwave_cooldown <= 0.0 and dist <= 140.0:
				state = AIState.SHOCKWAVE_WINDUP
				state_timer = 0.85
				velocity = Vector2.ZERO
				AudioManager.play_sfx("tactical_open", -3.0, 0.15)
				queue_redraw()
			elif dist <= attack_range:
				state = AIState.WINDUP
				state_timer = 0.50 if (is_boss and boss_phase == 2) else 0.65
				anim_elapsed = 0.0
				dir8 = _vec_to_dir8(to_player.normalized())
				velocity = Vector2.ZERO
				queue_redraw()
			elif (is_boss or can_spit) and spit_cooldown <= 0.0 and dist > 105.0 and dist <= 290.0:
				state = AIState.SPIT_WINDUP
				state_timer = 0.55
				dir8 = _vec_to_dir8(to_player.normalized())
				velocity = Vector2.ZERO
				queue_redraw()
			elif not is_boss and GameState.is_reloading and reload_reflex_cooldown <= 0.0 and get_reload_hearing_range_px() > 0.0 and dist <= get_reload_hearing_range_px():
				# Reflexo Predatório (M10 / Cora Faro): percepção + aviso contínuos -> investida -> recuperação (acerto) ou erro
				state = AIState.RELOAD_PERCEIVE
				state_timer = GameState.get_balance("reload_reflex", "perception_sec", 0.22)
				anim_elapsed = 0.0
				lunge_dir = to_player.normalized()
				dir8 = _vec_to_dir8(lunge_dir)
				velocity = Vector2.ZERO
				queue_redraw()
			elif dist > detection_range * 1.45 and not is_boss:
				state = AIState.IDLE
				anim_elapsed = 0.0
				velocity = Vector2.ZERO
			else:
				if reload_reflex_cooldown > 0.0:
					reload_reflex_cooldown = maxf(0.0, reload_reflex_cooldown - delta)
				nav_repath_timer -= delta
				if nav_repath_timer <= 0.0:
					nav_repath_timer = 0.16
					nav_agent.target_position = player.global_position

				var next_pos: Vector2 = nav_agent.get_next_path_position()
				var dir: Vector2 = (next_pos - global_position)
				if dir.length_squared() < 4.0:
					dir = to_player
				dir = dir.normalized()

				var spd: float = move_speed * (1.28 if (is_boss and boss_phase == 2) else 1.0)
				var slow_mult: float = 0.52 if frost_timer > 0.0 else 1.0
				velocity = Vector2(dir.x, dir.y * player.y_scale_movimento) * spd * slow_mult
				move_and_slide()
				if GameState.active_safe_room_rect.has_area():
					_clamp_outside_safe_room(GameState.active_safe_room_rect)

				if atlas != null:
					dir8 = _vec_to_dir8(dir)
					anim_elapsed += delta
					_play_atlas_action("walk", dir8, anim_elapsed, 1.35 * slow_mult)
				else:
					dir_row = 1 if dir.y < -0.2 else 0
					sprite.flip_h = dir.x < -0.15
					anim_timer += delta * 7.5 * slow_mult
					if anim_timer >= 1.0:
						anim_timer -= 1.0
						anim_frame = (anim_frame + 1) % 6
					sprite.frame = dir_row * 6 + anim_frame

		AIState.RELOAD_PERCEIVE:
			velocity = Vector2.ZERO
			state_timer -= delta
			if _has_reload_faro_anims():
				var sense_total: float = GameState.get_balance("reload_reflex", "perception_sec", 0.22) + GameState.get_balance("reload_reflex", "telegraph_sec", 0.43)
				anim_elapsed += delta
				_play_atlas_action("reload_sense", dir8, anim_elapsed, _faro_speed_mult("reload_sense", dir8, sense_total))
			if state_timer <= 0.0:
				state = AIState.RELOAD_TELEGRAPH
				state_timer = GameState.get_balance("reload_reflex", "telegraph_sec", 0.43)
				# Keep anim_elapsed accumulating smoothly across PERCEIVE -> TELEGRAPH (Cora step 3)
				if not _has_reload_faro_anims():
					lunge_dir = to_player.normalized()
					dir8 = _vec_to_dir8(lunge_dir)
				AudioManager.play_sfx("player_hurt", -6.0, -0.35)
				EventBus.floating_text_requested.emit("! REFLEXO !", global_position + Vector2(0, -68), Color(1.0, 0.72, 0.22))
				queue_redraw()

		AIState.RELOAD_TELEGRAPH:
			velocity = Vector2.ZERO
			state_timer -= delta
			if _has_reload_faro_anims():
				var sense_total2: float = GameState.get_balance("reload_reflex", "perception_sec", 0.22) + GameState.get_balance("reload_reflex", "telegraph_sec", 0.43)
				anim_elapsed += delta
				_play_atlas_action("reload_sense", dir8, anim_elapsed, _faro_speed_mult("reload_sense", dir8, sense_total2))
			else:
				sprite.modulate = Color(1.45, 0.95, 0.35, 1.0)
			queue_redraw()
			if state_timer <= 0.0:
				state = AIState.RELOAD_LUNGE
				state_timer = GameState.get_balance("reload_reflex", "lunge_sec", 0.30)
				anim_elapsed = 0.0
				lunge_dir = (player.global_position - global_position).normalized()
				dir8 = _vec_to_dir8(lunge_dir)
				queue_redraw()

		AIState.RELOAD_LUNGE:
			state_timer -= delta
			var lunge_mult: float = GameState.get_balance("reload_reflex", "lunge_speed_mult", 2.05)
			var slow_m: float = 0.52 if frost_timer > 0.0 else 1.0
			velocity = Vector2(lunge_dir.x, lunge_dir.y * player.y_scale_movimento) * move_speed * lunge_mult * slow_m
			move_and_slide()
			if GameState.active_safe_room_rect.has_area():
				_clamp_outside_safe_room(GameState.active_safe_room_rect)
			if atlas != null:
				anim_elapsed += delta
				if _has_reload_faro_anims():
					var lunge_dur: float = GameState.get_balance("reload_reflex", "lunge_sec", 0.30)
					_play_atlas_action("reload_charge", dir8, anim_elapsed, _faro_speed_mult("reload_charge", dir8, lunge_dur) * slow_m)
				else:
					_play_atlas_action("walk", dir8, anim_elapsed, 2.2 * slow_m)
			if dist <= attack_range + 8.0:
				reload_reflex_cooldown = GameState.get_balance("reload_reflex", "cooldown_sec", 5.5)
				velocity = Vector2.ZERO
				anim_elapsed = 0.0
				if not player.is_invulnerable():
					GameState.apply_damage(attack_damage, player.global_position)
					var lunge_inoc: float = GameState.get_balance("manna", "hit_inoculation_boss" if is_boss else "hit_inoculation_common", 22.0 if is_boss else infection_inoculation)
					GameState.add_infection(lunge_inoc, player.global_position)
					state = AIState.RELOAD_RECOVERY
					state_timer = GameState.get_balance("reload_reflex", "recovery_sec", 0.55)
				else:
					# Dodged / invulnerable contact -> explicit RELOAD_MISS recovery (Cora step 4)
					state = AIState.RELOAD_MISS
					state_timer = GameState.get_balance("reload_reflex", "miss_recovery_sec", 0.90)
				queue_redraw()
			elif state_timer <= 0.0:
				reload_reflex_cooldown = GameState.get_balance("reload_reflex", "cooldown_sec", 5.5)
				velocity = Vector2.ZERO
				anim_elapsed = 0.0
				state = AIState.RELOAD_MISS
				state_timer = GameState.get_balance("reload_reflex", "miss_recovery_sec", 0.90)
				queue_redraw()

		AIState.RELOAD_RECOVERY:
			velocity = Vector2.ZERO
			state_timer -= delta
			if atlas != null:
				anim_elapsed += delta
				if _has_reload_faro_anims():
					var rec_dur: float = GameState.get_balance("reload_reflex", "recovery_sec", 0.55)
					_play_atlas_action("reload_recovery", dir8, anim_elapsed, _faro_speed_mult("reload_recovery", dir8, rec_dur))
				else:
					_play_atlas_action("idle", dir8, anim_elapsed, 1.0)
			if state_timer <= 0.0:
				state = AIState.CHASE
				anim_elapsed = 0.0
				queue_redraw()

		AIState.RELOAD_MISS:
			velocity = Vector2.ZERO
			state_timer -= delta
			if atlas != null:
				anim_elapsed += delta
				if _has_reload_faro_anims():
					var miss_dur: float = GameState.get_balance("reload_reflex", "miss_recovery_sec", 0.90)
					_play_atlas_action("reload_miss", dir8, anim_elapsed, _faro_speed_mult("reload_miss", dir8, miss_dur))
				else:
					_play_atlas_action("idle", dir8, anim_elapsed, 1.0)
			if state_timer <= 0.0:
				state = AIState.CHASE
				anim_elapsed = 0.0
				queue_redraw()

		AIState.WINDUP:
			velocity = Vector2.ZERO
			state_timer -= delta
			if atlas != null:
				anim_elapsed += delta
				_play_atlas_action("attack", dir8, anim_elapsed, 2.8)
			if state_timer <= 0.0:
				var melee_dmg: int = int(round(float(attack_damage) * (0.65 if arms_broken else 1.0)))
				var hit_inoc: float = GameState.get_balance("manna", "hit_inoculation_boss" if is_boss else "hit_inoculation_common", 22.0 if is_boss else infection_inoculation)
				if dist <= attack_range + 24.0 and not player.is_invulnerable():
					GameState.apply_damage(melee_dmg, player.global_position)
					GameState.add_infection(hit_inoc, player.global_position)
					if is_boss and randf() < 0.35:
						GameState.apply_status("stiff", 5.0, player.global_position)
				# Also strike exposed SurvivorNPCs within melee reach (outside Safe Room)
				for npc_n in get_tree().get_nodes_in_group("npcs"):
					if npc_n is Node2D and npc_n.has_method("take_friendly_or_hostile_damage"):
						var npos: Vector2 = (npc_n as Node2D).global_position
						if GameState.active_safe_room_rect.has_area() and GameState.active_safe_room_rect.has_point(npos):
							continue
						var ndist: float = GameState.get_perspective_distance(global_position, npos, player.y_scale_movimento)
						if ndist <= attack_range + 22.0:
							npc_n.call("take_friendly_or_hostile_damage", melee_dmg, "enemy", hit_inoc)
				state = AIState.COOLDOWN
				state_timer = 0.95 if (is_boss and boss_phase == 2) else 1.15
				anim_elapsed = 0.0
				queue_redraw()

		AIState.SPIT_WINDUP:
			velocity = Vector2.ZERO
			state_timer -= delta
			if atlas != null:
				anim_elapsed += delta
				_play_atlas_action("attack", dir8, anim_elapsed, 2.2)
			if state_timer <= 0.0:
				var dir: Vector2 = (player.global_position - global_position).normalized()
				var proj_dmg: int = int(round(float(attack_damage) * 0.65))
				var status_fx: String = "darkness" if is_boss else "poison"
				EventBus.enemy_projectile_spawned.emit(global_position + Vector2(0, -24), dir, proj_dmg, status_fx)
				spit_cooldown = 3.4 if is_boss else 4.8
				state = AIState.COOLDOWN
				state_timer = 0.65
				anim_elapsed = 0.0
				queue_redraw()

		AIState.SHOCKWAVE_WINDUP:
			velocity = Vector2.ZERO
			state_timer -= delta
			queue_redraw()
			if state_timer <= 0.0:
				AudioManager.play_sfx("energy_shot", -2.0, 0.15)
				EventBus.screen_shake_requested.emit(9.0, 0.3)
				if dist <= 122.0 and not player.is_invulnerable():
					var dmg: int = int(round(float(attack_damage) * (0.85 if arms_broken else 1.35)))
					GameState.apply_damage(dmg, player.global_position)
					GameState.add_infection(18.0, player.global_position)
				shockwave_cooldown = 5.0
				state = AIState.COOLDOWN
				state_timer = 1.0
				queue_redraw()

		AIState.SHOCK:
			velocity = Vector2.ZERO
			state_timer -= delta
			if atlas != null:
				anim_elapsed += delta
				var shock_anim: String = "choque_shock_cima" if (dir8 == 1 or dir8 == 6 or dir8 == 7) else "choque_shock_baixo"
				_play_atlas_exact(shock_anim, anim_elapsed, false, 2.4)
			if state_timer <= 0.0:
				state = AIState.CHASE
				anim_elapsed = 0.0

		AIState.COOLDOWN:
			velocity = Vector2.ZERO
			state_timer -= delta
			if atlas != null:
				anim_elapsed += delta
				_play_atlas_action("idle", dir8, anim_elapsed, 1.0)
			if state_timer <= 0.0:
				state = AIState.CHASE
				anim_elapsed = 0.0


func is_chilled() -> bool:
	return frost_timer > 0.0


func apply_weapon_perks(perks: PackedStringArray) -> void:
	if state == AIState.DYING:
		return
	if perks.has("acid"):
		acid_dot_timer = 6.0
		EventBus.floating_text_requested.emit("ACID!", global_position + Vector2(0, -68), Color(0.55, 1.0, 0.35))
	if perks.has("frost"):
		frost_timer = 6.0
		EventBus.floating_text_requested.emit("FROST!", global_position + Vector2(0, -68), Color(0.45, 0.85, 1.0))
	if perks.has("heat"):
		apply_burn(4.5)


func take_damage(amount: int, is_crit: bool = false, hit_part: String = "body", is_dot: bool = false, force_stagger: bool = false, bonus_tag: String = "", in_effective_range: bool = true) -> void:
	if state == AIState.DYING:
		return
	var final_dmg: int = amount
	var extra_tag: String = bonus_tag

	# PE2 Rule: Enemies stunned/knocked down in SHOCK state take +25% bonus damage!
	if state == AIState.SHOCK and not is_dot:
		final_dmg = int(round(float(final_dmg) * 1.25))
		if extra_tag == "":
			extra_tag = " [VULNERÁVEL]"

	if is_boss and not is_dot:
		if hit_part == "core":
			final_dmg = int(round(float(final_dmg) * 1.45))
			is_crit = true
			extra_tag += " [NÚCLEO]"
		elif hit_part == "arms" and not arms_broken:
			arms_hp = maxi(0, arms_hp - final_dmg)
			extra_tag += " [BRAÇOS]"
			if arms_hp <= 0:
				arms_broken = true
				EventBus.toast_message.emit("BRAÇOS DO MUTANTE ALFA DESTRUÍDOS! Ataque reduzido em 35%!", Color(1.0, 0.82, 0.25))
				EventBus.floating_text_requested.emit("BRAÇOS QUEBRADOS!", global_position + Vector2(0, -78), Color(1.0, 0.82, 0.25))

	hp = maxi(0, hp - final_dmg)
	hit_flash_timer = 0.14 if is_dot else 0.16
	if not is_dot:
		AudioManager.play_sfx("hit_enemy", -3.0, 0.09)

	var col: Color = Color(1.0, 0.55, 0.2) if (is_dot and burn_timer > 0.0) else (Color(0.55, 1.0, 0.4) if is_dot else (Color(1.0, 0.9, 0.25) if is_crit else Color(1.0, 0.95, 0.95)))
	var label: String = ("%d CRIT!%s" % [final_dmg, extra_tag]) if is_crit else ("%d%s" % [final_dmg, extra_tag])
	EventBus.floating_text_requested.emit(label, global_position + Vector2(0, -52), col)

	if is_boss and boss_phase == 1 and hp > 0 and hp <= int(max_hp * 0.5):
		boss_phase = 2
		AudioManager.play_sfx("energy_shot", -1.5, 0.12)
		EventBus.screen_shake_requested.emit(8.0, 0.35)
		EventBus.toast_message.emit("FASE 2: MUTANTE ALFA EM SOBRECARGA!", Color(1.0, 0.32, 0.38))

	if is_boss:
		EventBus.boss_status_changed.emit(hp > 0, enemy_name, hp, max_hp, boss_phase)

	# Trigger shock/stagger ONLY if not poise-immune, and NEVER auto-stagger from mere damage/crit outside effective radius!
	if hp > 0 and not is_dot:
		var can_auto_stagger: bool = in_effective_range and (is_crit or final_dmg >= 48)
		if force_stagger or can_auto_stagger:
			if state != AIState.SHOCK and stagger_immunity_timer <= 0.0:
				var stag_dur: float = (0.62 if force_stagger else 0.42) if in_effective_range else 0.28
				state = AIState.SHOCK
				state_timer = maxf(state_timer, stag_dur)
				anim_elapsed = 0.0
				stagger_immunity_timer = maxf(stagger_immunity_timer, get_poise_immunity_duration())

	queue_redraw()

	if hp <= 0:
		var first_reward: bool = GameState.mark_enemy_defeated(enemy_key) if enemy_key != "" else true
		if first_reward:
			GameState.register_bestiary_kill(bestiary_id)
		remove_from_group("enemies")
		collision_layer = 0
		collision_mask = 0
		EventBus.enemy_defeated.emit(enemy_name, exp_reward if first_reward else 0, bp_reward if first_reward else 0, global_position)
		if first_reward:
			GameState.award_exp_and_bp(exp_reward, bp_reward, global_position)
		if atlas != null:
			state = AIState.DYING
			anim_elapsed = 0.0
			death_fade_timer = 0.0
			var facing_up: bool = (dir8 == 1 or dir8 == 6 or dir8 == 7)
			if is_crit or final_dmg >= 45 or force_stagger:
				death_anim_name = "morte_forte_forte_cima_1" if facing_up else "morte_forte_forte_baixo_1"
			else:
				death_anim_name = "morte_death_baixo"
			queue_redraw()
		else:
			queue_free()


func _get_player() -> ElisabethPlayer:
	var nodes: Array[Node] = get_tree().get_nodes_in_group("player")
	if nodes.is_empty():
		return null
	return nodes[0] as ElisabethPlayer


func _draw() -> void:
	if state == AIState.DYING:
		return

	draw_set_transform(Vector2(0, 4), 0.0, Vector2(1.0, 0.45))
	draw_circle(Vector2.ZERO, 17.0, Color(0.0, 0.0, 0.0, 0.45))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	if state == AIState.WINDUP:
		draw_arc(Vector2.ZERO, 28.0, 0.0, TAU, 32, Color(1.0, 0.2, 0.2, 0.88), 2.5, true)
	elif state == AIState.SPIT_WINDUP:
		draw_arc(Vector2(0, -24), 22.0, 0.0, TAU, 24, Color(0.4, 1.0, 0.35, 0.9), 2.2, true)
	elif state == AIState.SHOCKWAVE_WINDUP:
		var prog: float = clampf(1.0 - (state_timer / 0.85), 0.0, 1.0)
		var rad: float = lerpf(32.0, 120.0, prog)
		draw_circle(Vector2.ZERO, rad, Color(1.0, 0.15, 0.35, 0.16))
		draw_arc(Vector2.ZERO, 120.0, 0.0, TAU, 48, Color(1.0, 0.2, 0.3, 0.85), 2.5, true)
		draw_arc(Vector2.ZERO, rad, 0.0, TAU, 48, Color(1.0, 0.8, 0.3, 0.9), 2.0, true)

	elif state == AIState.RELOAD_TELEGRAPH:
		draw_arc(Vector2(0, -34), 24.0, 0.0, TAU, 24, Color(1.0, 0.72, 0.2, 0.9), 2.4, true)

	# Cora's Accessible 3-State Lock-On Reticle (shape + motion, not just color!)
	if is_locked_target:
		var focus_ratio: float = clampf(GameState.focus_charge / 100.0, 0.0, 1.0)
		var crit_ready: bool = (focus_ratio >= 0.85 or GameState.laser_crit_ready) and is_in_tactical_range
		var center: Vector2 = Vector2(0.0, -26.0)
		if crit_ready:
			# State 1 — Foco Crítico: contracted, steady double ring + center dot
			var c_col := Color(0.28, 0.95, 0.68, 0.98)
			draw_arc(center, 18.0, 0.0, TAU, 32, c_col, 2.4, true)
			draw_arc(center, 11.0, 0.0, TAU, 24, Color(1.0, 0.92, 0.35, 0.95), 1.8, true)
			draw_circle(center, 2.5, c_col)
			draw_line(center + Vector2(-24, 0), center + Vector2(-13, 0), c_col, 2.2)
			draw_line(center + Vector2(13, 0), center + Vector2(24, 0), c_col, 2.2)
			draw_line(center + Vector2(0, -24), center + Vector2(0, -13), c_col, 2.2)
			draw_line(center + Vector2(0, 13), center + Vector2(0, 24), c_col, 2.2)
		elif is_in_tactical_range:
			# State 2 — Raio Efetivo: continuous centered ring, closing with focus
			var r_col := Color(0.88, 0.94, 0.96, 0.92)
			var outer_r: float = lerpf(32.0, 20.0, focus_ratio)
			draw_arc(center, outer_r, 0.0, TAU, 32, r_col, 2.0, true)
			draw_line(center + Vector2(-outer_r - 6, 0), center + Vector2(-outer_r + 4, 0), r_col, 1.8)
			draw_line(center + Vector2(outer_r - 4, 0), center + Vector2(outer_r + 6, 0), r_col, 1.8)
			draw_line(center + Vector2(0, -outer_r - 6), center + Vector2(0, -outer_r + 4), r_col, 1.8)
			draw_line(center + Vector2(0, outer_r - 4), center + Vector2(0, outer_r + 6), r_col, 1.8)
		else:
			# State 3 — Fora do Raio: expanded, segmented (dashed) & oscillating reticle!
			var t_sec: float = float(Time.get_ticks_msec()) * 0.006
			var jitter: Vector2 = Vector2(sin(t_sec * 1.7) * 2.8, cos(t_sec * 1.3) * 2.2)
			var o_center: Vector2 = center + jitter
			var o_r: float = 34.0 + sin(t_sec * 2.1) * 2.5
			var o_col := Color(0.95, 0.62, 0.22, 0.88)
			for seg in range(8):
				var a0: float = float(seg) * (TAU / 8.0) + t_sec * 0.35
				var a1: float = a0 + (TAU / 14.0)
				draw_arc(o_center, o_r, a0, a1, 6, o_col, 2.0, true)
			draw_line(o_center + Vector2(-o_r - 5, 0), o_center + Vector2(-o_r + 5, 0), o_col, 1.8)
			draw_line(o_center + Vector2(o_r - 5, 0), o_center + Vector2(o_r + 5, 0), o_col, 1.8)
			draw_line(o_center + Vector2(0, -o_r - 5), o_center + Vector2(0, -o_r + 5), o_col, 1.8)
			draw_line(o_center + Vector2(0, o_r - 5), o_center + Vector2(0, o_r + 5), o_col, 1.8)

	if not is_boss and (hp < max_hp or is_locked_target or scanned_marked):
		var bar_w: float = 44.0
		var bar_h: float = 5.0
		var top_left: Vector2 = Vector2(-bar_w * 0.5, -72.0)
		draw_rect(Rect2(top_left, Vector2(bar_w, bar_h)), Color(0.08, 0.08, 0.12, 0.85))
		var ratio: float = clampf(float(hp) / float(max_hp), 0.0, 1.0)
		draw_rect(Rect2(top_left, Vector2(bar_w * ratio, bar_h)), Color(0.92, 0.22, 0.28, 0.95))

