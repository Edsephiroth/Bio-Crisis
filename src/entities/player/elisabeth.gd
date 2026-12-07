class_name ElisabethPlayer
extends CharacterBody2D

@export var walk_speed: float = 98.0
@export var run_speed: float = 210.0
@export var dash_speed: float = 440.0

@onready var sprite: Sprite2D = $Sprite2D
@onready var flashlight: PointLight2D = $Flashlight
@onready var camera: Camera2D = $Camera2D

var atlas: CharacterAtlas = null
var knife_atlas: CharacterAtlas = null
var pistol_atlas: CharacterAtlas = null
var shotgun_atlas: CharacterAtlas = null
var smg_atlas: CharacterAtlas = null
var fallback_walk_tex: Texture2D = null
var char_scale: float = 0.48
var fallback_scale: float = 0.76

# 8-direction rows: 0=D, 1=U, 2=L, 3=R, 4=DL, 5=DR, 6=UL, 7=UR
var facing_dir: Vector2 = Vector2.DOWN
var dir8: int = 0
var anim_elapsed: float = 0.0
var last_step_half: int = -1
var idle_timer: float = 0.0
var _step_sfx_cooldown: float = 0.0

# Typematic key-repeat debounce grace (bridges browser/OS 30Hz keyup+keydown repeat micro-gaps!)
const KEY_HOLD_GRACE: float = 0.095
var _hold_left: float = 0.0
var _hold_right: float = 0.0
var _hold_up: float = 0.0
var _hold_down: float = 0.0
var _hold_run: float = 0.0

var action_anim: String = ""
var action_anim_elapsed: float = 0.0
var action_anim_speed: float = 1.0
var pending_melee_payload: Dictionary = {}
var melee_impact_fired: bool = false
var pending_ranged_payload: Dictionary = {}
var ranged_shot_fired: bool = false
var pending_door_payload: Dictionary = {}
var _joy_running: bool = false
var _fever_pulse: float = 0.0
var _last_equipped_weapon_id: String = ""
signal melee_impact_frame(payload: Dictionary)
signal ranged_shot_frame(payload: Dictionary)
signal action_cancelled(action: String, reason: String)
signal open_door_finished(payload: Dictionary)

var dash_timer: float = 0.0
var dash_dir: Vector2 = Vector2.DOWN
var dash_cooldown: float = 0.0

var recoil_velocity: Vector2 = Vector2.ZERO
var recoil_lock_timer: float = 0.0

var y_scale_movimento: float = 0.8
var auto_walk_active: bool = false
var auto_walk_target: Vector2 = Vector2.ZERO
var auto_walk_start: Vector2 = Vector2.ZERO
var auto_walk_timer: float = 0.0
var auto_walk_duration: float = 1.0
signal auto_walk_finished

var shake_intensity: float = 0.0
var shake_timer: float = 0.0
var sphere_pulse: float = 0.0


func start_auto_walk(target_pos: Vector2, duration: float = 1.1) -> void:
	auto_walk_active = true
	auto_walk_start = global_position
	auto_walk_target = target_pos
	auto_walk_duration = maxf(0.2, duration)
	auto_walk_timer = 0.0
	dash_timer = 0.0
	recoil_lock_timer = 0.0
	recoil_velocity = Vector2.ZERO
	action_anim = ""
	pending_melee_payload = {}
	melee_impact_fired = false
	pending_ranged_payload = {}
	ranged_shot_fired = false
	pending_door_payload = {}
	var d: Vector2 = target_pos - global_position
	if d.length_squared() > 1.0:
		facing_dir = d.normalized()
		dir8 = _vec_to_dir8(facing_dir)


func play_action_anim(act: String, speed_mult: float = 1.0) -> void:
	if act == "":
		return
	if action_anim == "death" and GameState.is_game_over:
		return
	if action_anim == "open_door" and act != "death":
		return
	# BC-002 (decisão do Ed): ação interrompida ANTES do frame de impacto é CANCELADA.
	# Não sai tiro, não gasta munição; o tempo (cooldown) já investido é perdido.
	if act != action_anim:
		cancel_pending_actions(act)
	var target_atlas: CharacterAtlas = _pick_atlas_for_action(act, dir8)
	if target_atlas == null:
		return
	var res: Dictionary = target_atlas.resolve_8dir(act, dir8)
	if str(res.get("anim", "")) == "":
		return
	action_anim = act
	action_anim_elapsed = 0.0
	action_anim_speed = maxf(0.25, speed_mult)
	if act != "attack":
		pending_melee_payload = {}
		melee_impact_fired = false
	if act != "shoot":
		pending_ranged_payload = {}
		ranged_shot_fired = false


## Cancels queued melee/shot actions before contact; on damage during a firearm shot windup,
## supports Ed's realistic flinch variance (either clean cancel or involuntary deflected shot with low accuracy).
func cancel_pending_actions(reason: String = "") -> void:
	var had_shot: bool = action_anim == "shoot" and not ranged_shot_fired and not pending_ranged_payload.is_empty()
	var had_melee: bool = action_anim == "attack" and not melee_impact_fired and not pending_melee_payload.is_empty()
	var saved_shot: Dictionary = pending_ranged_payload.duplicate() if had_shot else {}
	pending_ranged_payload = {}
	pending_melee_payload = {}
	if had_shot:
		ranged_shot_fired = true
	if had_melee:
		melee_impact_fired = true

	if had_shot and reason == "damage" and not GameState.is_game_over and GameState.hp > 0:
		var deflect_p: float = GameState.get_balance("flinch_shot", "deflect_chance", 0.50)
		if deflect_p > 0.0 and randf() < deflect_p:
			saved_shot["flinch_shot"] = true
			action_cancelled.emit("burst", reason)
			ranged_shot_frame.emit(saved_shot)
			return

	if had_shot or had_melee:
		action_cancelled.emit("shoot" if had_shot else "attack", reason)
		if reason == "damage":
			EventBus.floating_text_requested.emit("TIRO INTERROMPIDO" if had_shot else "GOLPE INTERROMPIDO", global_position + Vector2(0, -66), Color(0.78, 0.78, 0.82))
	elif reason == "damage" or reason == "death" or reason == "weapon_switch" or reason == "room_change":
		action_cancelled.emit("burst", reason)


func start_open_door(door_dir: Vector2, payload: Dictionary, speed_mult: float = 1.55) -> void:
	if action_anim == "open_door" or (action_anim == "death" and GameState.is_game_over):
		return
	if door_dir.length_squared() > 0.01:
		facing_dir = door_dir.normalized()
		dir8 = _vec_to_dir8(facing_dir)
	dash_timer = 0.0
	recoil_lock_timer = 0.0
	recoil_velocity = Vector2.ZERO
	pending_melee_payload = {}
	melee_impact_fired = false
	pending_ranged_payload = {}
	ranged_shot_fired = false
	var target_atlas: CharacterAtlas = _pick_atlas_for_action("open_door", dir8)
	if target_atlas == null or str(target_atlas.resolve_8dir("open_door", dir8).get("anim", "")) == "":
		open_door_finished.emit(payload)
		return
	pending_door_payload = payload
	action_anim = "open_door"
	action_anim_elapsed = 0.0
	action_anim_speed = maxf(0.5, speed_mult)


func start_melee_attack(payload: Dictionary, speed_mult: float = 1.10) -> void:
	if action_anim == "open_door" or (action_anim == "death" and GameState.is_game_over):
		return
	pending_melee_payload = payload
	melee_impact_fired = false
	var target_atlas: CharacterAtlas = _pick_atlas_for_action("attack", dir8)
	if target_atlas == null or str(target_atlas.resolve_8dir("attack", dir8).get("anim", "")) == "":
		melee_impact_fired = true
		melee_impact_frame.emit(payload)
		pending_melee_payload = {}
		return
	action_anim = "attack"
	action_anim_elapsed = 0.0
	action_anim_speed = maxf(0.5, speed_mult)


func start_ranged_shot(shot_dir: Vector2, payload: Dictionary, speed_mult: float = 1.0) -> void:
	if action_anim == "open_door" or (action_anim == "death" and GameState.is_game_over):
		return
	if shot_dir.length_squared() > 0.01:
		facing_dir = shot_dir.normalized()
		dir8 = _vec_to_dir8(facing_dir)
	var target_atlas: CharacterAtlas = _pick_atlas_for_action("shoot", dir8)
	if target_atlas == null or str(target_atlas.resolve_8dir("shoot", dir8).get("anim", "")) == "":
		ranged_shot_frame.emit(payload)
		return
	pending_ranged_payload = payload
	ranged_shot_fired = false
	action_anim = "shoot"
	action_anim_elapsed = 0.0
	action_anim_speed = maxf(0.6, speed_mult)


func _ready() -> void:
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	wall_min_slide_angle = 0.0
	add_to_group("player")
	apply_active_character()
	EventBus.screen_shake_requested.connect(_on_screen_shake)
	EventBus.tactical_mode_changed.connect(_on_tactical_changed)
	EventBus.player_stats_changed.connect(_on_player_stats_changed)
	EventBus.player_hit_flinch.connect(_on_player_hit_flinch)
	EventBus.game_over_triggered.connect(_on_game_over_triggered)


func _on_game_over_triggered() -> void:
	if action_anim != "death":
		play_action_anim("death", 1.0)


func _on_player_hit_flinch() -> void:
	if GameState.is_game_over or GameState.hp <= 0 or is_invulnerable():
		return
	if action_anim != "death":
		play_action_anim("damage", 1.85)


const WEAPON_ATLAS_IDS: Dictionary = {
	"kitchen_knife": "elisabeth_knife",
	"tactical_9mm": "elisabeth_9mm",
	"m870": "elisabeth_m870",
	"mp5a5": "elisabeth_mp5",
}
var _active_atlas_id: String = "elisabeth"
var _current_weapon_atlas_id: String = ""
var _warm_weapon_atlas_id: String = ""


func _sync_weapon_atlas(weapon_id: String) -> void:
	if _active_atlas_id != "elisabeth":
		knife_atlas = null
		pistol_atlas = null
		shotgun_atlas = null
		smg_atlas = null
		_current_weapon_atlas_id = ""
		_warm_weapon_atlas_id = ""
		return
	var target_aid: String = str(WEAPON_ATLAS_IDS.get(weapon_id, ""))
	if target_aid != "" and target_aid != _current_weapon_atlas_id:
		if _current_weapon_atlas_id != "":
			_warm_weapon_atlas_id = _current_weapon_atlas_id
		_current_weapon_atlas_id = target_aid
	elif target_aid == "":
		_current_weapon_atlas_id = ""

	# Keep base atlas + active weapon atlas + at most 1 warm previous weapon atlas (T4-04 VRAM budget)
	var keep: Array[String] = ["elisabeth"]
	if _current_weapon_atlas_id != "":
		keep.append(_current_weapon_atlas_id)
	if _warm_weapon_atlas_id != "" and not keep.has(_warm_weapon_atlas_id):
		keep.append(_warm_weapon_atlas_id)
	CharacterAtlas.evict_matching_except("elisabeth_", keep)

	knife_atlas = CharacterAtlas.get_atlas("elisabeth_knife") if keep.has("elisabeth_knife") else null
	pistol_atlas = CharacterAtlas.get_atlas("elisabeth_9mm") if keep.has("elisabeth_9mm") else null
	shotgun_atlas = CharacterAtlas.get_atlas("elisabeth_m870") if keep.has("elisabeth_m870") else null
	smg_atlas = CharacterAtlas.get_atlas("elisabeth_mp5") if keep.has("elisabeth_mp5") else null


func has_ranged_anim_for(weapon_id: String) -> bool:
	if _active_atlas_id != "elisabeth":
		return false
	if weapon_id == "tactical_9mm" or weapon_id == "m870" or weapon_id == "mp5a5":
		_sync_weapon_atlas(weapon_id)
		return (weapon_id == "tactical_9mm" and pistol_atlas != null) or (weapon_id == "m870" and shotgun_atlas != null) or (weapon_id == "mp5a5" and smg_atlas != null)
	return false


func _on_player_stats_changed() -> void:
	var cur_w: WeaponData = GameState.get_equipped_weapon()
	var cur_w_id: String = cur_w.id if cur_w != null else ""
	_sync_weapon_atlas(cur_w_id)
	if _last_equipped_weapon_id != "" and cur_w_id != _last_equipped_weapon_id:
		_last_equipped_weapon_id = cur_w_id
		# BC-002 / R-02: trocar de arma cancela disparo, golpe ou rajada da arma anterior
		cancel_pending_actions("weapon_switch")
		if action_anim == "shoot" or action_anim == "attack":
			action_anim = ""
		if has_ranged_anim_for(cur_w_id) and not GameState.is_game_over and action_anim != "open_door":
			var fam: float = GameState.get_weapon_familiarity(cur_w)
			var is_m870: bool = (cur_w_id == "m870")
			var is_mp5: bool = (cur_w_id == "mp5a5")
			var draw_spd: float = lerpf(1.0, 1.30 if is_m870 else 1.35, fam)
			var base_draw_t: float = 0.78 if is_m870 else (0.62 if is_mp5 else 0.54)
			var draw_time: float = base_draw_t / draw_spd
			GameState.weapon_cooldown = maxf(GameState.weapon_cooldown, draw_time)
			GameState.weapon_cooldown_max = maxf(GameState.weapon_cooldown_max, GameState.weapon_cooldown)
			GameState.weapon_cooldowns_by_id[cur_w_id] = GameState.weapon_cooldown
			AudioManager.play_sfx("reload", -4.5 if is_m870 else (-5.0 if is_mp5 else -5.5), -0.10 if is_m870 else (0.08 if is_mp5 else 0.22))
			if not get_tree().get_nodes_in_group("enemies").is_empty():
				var draw_lbl: String = "SACANDO M870" if is_m870 else ("SACANDO MP5" if is_mp5 else "SACANDO 9MM")
				EventBus.floating_text_requested.emit(draw_lbl, global_position + Vector2(0, -58), Color(0.82, 0.92, 1.0))
			play_action_anim("draw", draw_spd)
			queue_redraw()
			return
	elif _last_equipped_weapon_id == "":
		_last_equipped_weapon_id = cur_w_id

	if GameState.is_game_over or GameState.hp <= 0:
		if action_anim != "death":
			play_action_anim("death", 1.0)
	elif not auto_walk_active and action_anim == "" and velocity.length_squared() < 4.0:
		if GameState.is_reloading and cur_w_id == "m870" and shotgun_atlas != null:
			var rel_dur0: float = maxf(0.2, GameState.reload_duration)
			var rel_elapsed0: float = maxf(0.0, rel_dur0 - GameState.reload_timer)
			var rres0: Dictionary = shotgun_atlas.resolve_8dir("reload", dir8)
			var clip_dur0: float = shotgun_atlas.get_clip_duration(str(rres0.get("anim", "")))
			var rel_spd0: float = (clip_dur0 / rel_dur0) if clip_dur0 > 0.0 else 1.0
			_render_pose("reload", dir8, rel_elapsed0, false, rel_spd0)
		else:
			_render_pose("idle", dir8, idle_timer, true)
	queue_redraw()


func apply_active_character() -> void:
	var ch: Dictionary = GameState.get_active_character()
	var atlas_id: String = str(ch.get("atlas_id", "elisabeth"))
	_active_atlas_id = atlas_id
	_current_weapon_atlas_id = ""
	_warm_weapon_atlas_id = ""
	atlas = CharacterAtlas.get_atlas(atlas_id)
	char_scale = float(ch.get("scale", 0.48))
	fallback_scale = float(ch.get("fallback_scale", 0.76))
	var fb_path: String = str(ch.get("fallback_walk", ""))
	fallback_walk_tex = (load(fb_path) as Texture2D) if fb_path != "" else null
	anim_elapsed = 0.0
	action_anim = ""
	pending_door_payload = {}
	pending_ranged_payload = {}
	ranged_shot_fired = false
	var w0: WeaponData = GameState.get_equipped_weapon()
	_last_equipped_weapon_id = w0.id if w0 != null else ""
	_sync_weapon_atlas(_last_equipped_weapon_id)
	_render_pose("idle", dir8, 0.0, true)


func is_invulnerable() -> bool:
	return dash_timer > 0.0 or auto_walk_active or action_anim == "open_door"


func apply_recoil(shot_dir: Vector2, push_speed: float, recovery_time: float) -> void:
	if shot_dir.length_squared() < 0.001:
		return
	var back_dir: Vector2 = -shot_dir.normalized()
	recoil_velocity = Vector2(back_dir.x, back_dir.y * y_scale_movimento) * push_speed
	recoil_lock_timer = maxf(recoil_lock_timer, recovery_time)
	facing_dir = shot_dir.normalized()
	dir8 = _vec_to_dir8(facing_dir)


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


func trigger_dash() -> void:
	if auto_walk_active or action_anim == "open_door" or GameState.is_world_paused() or dash_cooldown > 0.0 or dash_timer > 0.0:
		return
	var input_vec: Vector2 = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if input_vec.length() < 0.05 and GameState.virtual_move_vector.length() > 0.05:
		input_vec = GameState.virtual_move_vector
	dash_dir = input_vec.normalized() if input_vec.length() > 0.1 else facing_dir
	dir8 = _vec_to_dir8(dash_dir)
	dash_timer = 0.24
	dash_cooldown = 2.0
	AudioManager.play_sfx("dash", -4.0, 0.06)


func _on_screen_shake(intensity: float, duration: float) -> void:
	shake_intensity = maxf(shake_intensity, intensity)
	shake_timer = maxf(shake_timer, duration)


func _on_tactical_changed(_active: bool, _mode_type: String) -> void:
	queue_redraw()


func _input(event: InputEvent) -> void:
	# Bridge browser/OS typematic key-repeat micro-gaps: refresh hold timer on every key press (including echo=true!)
	if event is InputEventKey:
		var kev: InputEventKey = event as InputEventKey
		if kev.pressed:
			if event.is_action("move_left"):
				_hold_left = KEY_HOLD_GRACE
				if not kev.echo:
					_hold_right = 0.0
			if event.is_action("move_right"):
				_hold_right = KEY_HOLD_GRACE
				if not kev.echo:
					_hold_left = 0.0
			if event.is_action("move_up"):
				_hold_up = KEY_HOLD_GRACE
				if not kev.echo:
					_hold_down = 0.0
			if event.is_action("move_down"):
				_hold_down = KEY_HOLD_GRACE
				if not kev.echo:
					_hold_up = 0.0
			if event.is_action("run"):
				_hold_run = KEY_HOLD_GRACE


func _get_debounced_keyboard_vector(delta: float) -> Vector2:
	if Input.is_action_pressed("move_left"):
		_hold_left = KEY_HOLD_GRACE
	else:
		_hold_left = maxf(0.0, _hold_left - delta)
	if Input.is_action_pressed("move_right"):
		_hold_right = KEY_HOLD_GRACE
	else:
		_hold_right = maxf(0.0, _hold_right - delta)
	if Input.is_action_pressed("move_up"):
		_hold_up = KEY_HOLD_GRACE
	else:
		_hold_up = maxf(0.0, _hold_up - delta)
	if Input.is_action_pressed("move_down"):
		_hold_down = KEY_HOLD_GRACE
	else:
		_hold_down = maxf(0.0, _hold_down - delta)
	if Input.is_action_pressed("run"):
		_hold_run = KEY_HOLD_GRACE
	else:
		_hold_run = maxf(0.0, _hold_run - delta)

	var kx: float = (1.0 if _hold_right > 0.0 else 0.0) - (1.0 if _hold_left > 0.0 else 0.0)
	var ky: float = (1.0 if _hold_down > 0.0 else 0.0) - (1.0 if _hold_up > 0.0 else 0.0)
	var kv := Vector2(kx, ky)
	return kv.normalized() if kv.length_squared() > 1.0 else kv


func _unhandled_input(event: InputEvent) -> void:
	if auto_walk_active:
		return
	if event.is_action_pressed("dash"):
		trigger_dash()
		get_viewport().set_input_as_handled()


func _process(delta: float) -> void:
	if dash_cooldown > 0.0 and not GameState.is_world_paused():
		dash_cooldown = maxf(0.0, dash_cooldown - delta)

	if shake_timer > 0.0:
		shake_timer = maxf(0.0, shake_timer - delta)
		camera.offset = Vector2(
			randf_range(-shake_intensity, shake_intensity),
			randf_range(-shake_intensity, shake_intensity)
		)
	else:
		camera.offset = Vector2.ZERO

	if GameState.is_reloading or GameState.weapon_cooldown > 0.0 or GameState.battery_overheat_timer > 0.0 or not get_tree().get_nodes_in_group("enemies").is_empty():
		sphere_pulse += delta * 3.0
		queue_redraw()


func _pick_atlas_for_action(action: String, d8: int) -> CharacterAtlas:
	var w: WeaponData = GameState.get_equipped_weapon()
	if knife_atlas != null and (action == "attack" or (w != null and w.is_melee)):
		var kres: Dictionary = knife_atlas.resolve_8dir(action, d8)
		var kanim: String = str(kres.get("anim", ""))
		if kanim != "" and not (action == "run" and not kanim.begins_with("run_")):
			return knife_atlas
	if shotgun_atlas != null and w != null and w.id == "m870":
		var sres: Dictionary = shotgun_atlas.resolve_8dir(action, d8)
		var sanim: String = str(sres.get("anim", ""))
		if sanim != "" and not (action == "run" and not sanim.begins_with("run_")):
			return shotgun_atlas
	if smg_atlas != null and w != null and w.id == "mp5a5":
		var mres: Dictionary = smg_atlas.resolve_8dir(action, d8)
		var manim: String = str(mres.get("anim", ""))
		if manim != "" and not (action == "run" and not manim.begins_with("run_")):
			return smg_atlas
	if pistol_atlas != null and ((w != null and w.id == "tactical_9mm") or (w == null and (action == "shoot" or action == "draw"))):
		var pres: Dictionary = pistol_atlas.resolve_8dir(action, d8)
		var panim: String = str(pres.get("anim", ""))
		if panim != "" and not (action == "run" and not panim.begins_with("run_")):
			return pistol_atlas
	return atlas


func _render_pose(action: String, d8: int, elapsed: float, is_idle: bool, speed_mult: float = 1.0) -> void:
	var active_atlas: CharacterAtlas = _pick_atlas_for_action(action, d8)
	var resolved: Dictionary = active_atlas.resolve_8dir(action, d8) if active_atlas != null else {"anim": "", "flip_h": false}
	var anim_name: String = str(resolved.get("anim", ""))
	if active_atlas != null and anim_name == "" and action == "idle" and atlas != null:
		active_atlas = atlas
		resolved = active_atlas.resolve_8dir("walk", d8)
		anim_name = str(resolved.get("anim", ""))
	if active_atlas != null and anim_name != "":
		var is_real_idle_anim: bool = (action == "idle" and anim_name.begins_with("idle"))
		var fidx: int = 0 if (is_idle and not is_real_idle_anim) else active_atlas.get_frame_index(anim_name, elapsed, speed_mult)
		active_atlas.apply_to_sprite(sprite, anim_name, fidx, bool(resolved.get("flip_h", false)))
		if is_idle and not is_real_idle_anim:
			var wave: float = sin(idle_timer * 3.2)
			sprite.scale = Vector2(char_scale * (1.0 - 0.008 * wave), char_scale * (1.0 + 0.018 * wave))
			sprite.position = Vector2(0.0, 4.0 - 0.6 * wave)
		else:
			sprite.scale = Vector2(char_scale, char_scale)
			sprite.position = Vector2(0.0, 4.0)
	elif fallback_walk_tex != null:
		sprite.texture = fallback_walk_tex
		sprite.hframes = 8
		sprite.vframes = 8
		sprite.centered = false
		sprite.offset = Vector2(-48.0, -110.0)
		sprite.flip_h = false
		var fidx_fb: int = 0 if is_idle else (int(elapsed * 9.5 * speed_mult) % 8)
		sprite.frame = d8 * 8 + fidx_fb
		if is_idle:
			var wave2: float = sin(idle_timer * 3.2)
			sprite.scale = Vector2(fallback_scale * (1.0 - 0.008 * wave2), fallback_scale * (1.0 + 0.018 * wave2))
			sprite.position = Vector2(0.0, 4.0 - 0.6 * wave2)
		else:
			sprite.scale = Vector2(fallback_scale, fallback_scale)
			sprite.position = Vector2(0.0, 4.0)


func _physics_process(delta: float) -> void:
	if _step_sfx_cooldown > 0.0:
		_step_sfx_cooldown = maxf(0.0, _step_sfx_cooldown - delta)

	if auto_walk_active:
		auto_walk_timer += delta
		var t: float = clampf(auto_walk_timer / auto_walk_duration, 0.0, 1.0)
		global_position = auto_walk_start.lerp(auto_walk_target, t)
		velocity = Vector2.ZERO
		anim_elapsed += delta
		_render_pose("walk", dir8, anim_elapsed, false, 1.0)
		flashlight.position = Vector2(0, -18) + facing_dir * 34.0
		if t >= 1.0:
			auto_walk_active = false
			auto_walk_finished.emit()
		return

	# Allow death animation to play out even during game_over pause
	if action_anim == "death":
		velocity = Vector2.ZERO
		action_anim_elapsed += delta
		_render_pose("death", dir8, action_anim_elapsed, false, action_anim_speed)
		return

	if GameState.is_world_paused():
		velocity = Vector2.ZERO
		return

	if GameState.poison_timer > 0.0:
		sprite.modulate = Color(0.75, 1.15, 0.72, 1.0)
	elif GameState.stiff_timer > 0.0:
		sprite.modulate = Color(0.7, 0.8, 1.2, 1.0)
	elif GameState.infection >= 70.0:
		_fever_pulse += delta * 4.2
		var fp: float = 0.5 + 0.5 * sin(_fever_pulse)
		sprite.modulate = Color(1.0, 0.89 - 0.09 * fp, 0.86 - 0.09 * fp, 1.0)
	elif GameState.infection >= 40.0:
		_fever_pulse += delta * 2.2
		var fp2: float = 0.5 + 0.5 * sin(_fever_pulse)
		sprite.modulate = Color(0.97, 0.96 - 0.04 * fp2, 0.91 - 0.04 * fp2, 1.0)
	else:
		sprite.modulate = Color.WHITE

	if recoil_lock_timer > 0.0 or recoil_velocity.length() > 8.0:
		recoil_lock_timer = maxf(0.0, recoil_lock_timer - delta)
		velocity = recoil_velocity
		move_and_slide()
		recoil_velocity = recoil_velocity.move_toward(Vector2.ZERO, 920.0 * delta)
		if action_anim == "":
			_render_pose("idle", dir8, idle_timer, true)
		if recoil_lock_timer > 0.0 and action_anim == "":
			return

	if dash_timer > 0.0:
		dash_timer -= delta
		velocity = Vector2(dash_dir.x, dash_dir.y * y_scale_movimento) * dash_speed
		move_and_slide()
		anim_elapsed += delta
		_render_pose("run", dir8, anim_elapsed, false, 1.75)
		flashlight.position = Vector2(0, -18) + dash_dir * 34.0
		return

	# Always tick debounced keyboard state so holding keys across action_anim stays smooth
	var kb_vec: Vector2 = _get_debounced_keyboard_vector(delta)

	# Lock movement during 'attack', 'shoot' (aim+recoil frames 0..11), 'draw' (real tactical holster draw cost!), 'damage', 'collect', 'scare', and 'open_door'!
	if action_anim == "attack" or action_anim == "shoot" or action_anim == "draw" or action_anim == "damage" or action_anim == "collect" or action_anim == "scare" or action_anim == "open_door":
		var act_atlas: CharacterAtlas = _pick_atlas_for_action(action_anim, dir8)
		var act_res: Dictionary = act_atlas.resolve_8dir(action_anim, dir8) if act_atlas != null else {"anim": ""}
		var act_anim_name: String = str(act_res.get("anim", ""))
		action_anim_elapsed += delta
		var cur_fidx: int = act_atlas.get_frame_index(act_anim_name, action_anim_elapsed, action_anim_speed) if (act_atlas != null and act_anim_name != "") else 999

		# Allow crisp movement cancel after firearm shot recoil (event "cancel": 9mm=12, M870=18) or Knife follow-through (frame >= 19)
		var cancel_f: int = act_atlas.get_clip_event_frame(act_anim_name, "cancel", 12) if (act_atlas != null and act_anim_name != "") else 12
		var has_move_intent: bool = kb_vec.length() > 0.14 or GameState.virtual_move_vector.length() > 0.14
		var wants_move_after_shot: bool = (action_anim == "shoot" and ranged_shot_fired and cur_fidx >= cancel_f and has_move_intent) or (action_anim == "attack" and melee_impact_fired and cur_fidx >= 19 and has_move_intent)
		if not wants_move_after_shot:
			velocity = Vector2.ZERO
			_render_pose(action_anim, dir8, action_anim_elapsed, false, action_anim_speed)
			if act_atlas == null or act_anim_name == "":
				var finished_act: String = action_anim
				action_anim = ""
				if finished_act == "attack" and not melee_impact_fired and not pending_melee_payload.is_empty():
					melee_impact_fired = true
					var mp: Dictionary = pending_melee_payload
					pending_melee_payload = {}
					melee_impact_frame.emit(mp)
				elif finished_act == "shoot" and not ranged_shot_fired and not pending_ranged_payload.is_empty():
					ranged_shot_fired = true
					var rp: Dictionary = pending_ranged_payload
					pending_ranged_payload = {}
					ranged_shot_frame.emit(rp)
				elif finished_act == "open_door" and not pending_door_payload.is_empty():
					var dp: Dictionary = pending_door_payload
					pending_door_payload = {}
					open_door_finished.emit(dp)
			else:
				if action_anim == "attack" and not melee_impact_fired and not pending_melee_payload.is_empty():
					var hit_f: int = 13
					if act_anim_name.find("lateral") >= 0:
						hit_f = 14
					elif act_anim_name.find("cima") >= 0:
						hit_f = 16
					if cur_fidx >= hit_f:
						melee_impact_fired = true
						var mp2: Dictionary = pending_melee_payload
						pending_melee_payload = {}
						melee_impact_frame.emit(mp2)
				elif action_anim == "shoot" and not ranged_shot_fired and not pending_ranged_payload.is_empty():
					# Sync exact muzzle-flash frame from atlas metadata (9mm default=4, M870=6)
					var muzzle_f: int = act_atlas.get_clip_event_frame(act_anim_name, "muzzle", 4)
					if cur_fidx >= muzzle_f:
						ranged_shot_fired = true
						var rp2: Dictionary = pending_ranged_payload
						pending_ranged_payload = {}
						ranged_shot_frame.emit(rp2)
				var done: bool = act_atlas.is_one_shot_finished(act_anim_name, action_anim_elapsed, action_anim_speed)
				if action_anim == "attack" and melee_impact_fired and cur_fidx >= 21:
					done = true
				elif action_anim == "damage" and cur_fidx >= 18:
					done = true
				elif action_anim == "collect" and cur_fidx >= 26:
					done = true
				elif action_anim == "open_door" and cur_fidx >= 27:
					done = true
				if done:
					var finished_act2: String = action_anim
					action_anim = ""
					if finished_act2 == "attack" and not melee_impact_fired and not pending_melee_payload.is_empty():
						melee_impact_fired = true
						var mp3: Dictionary = pending_melee_payload
						pending_melee_payload = {}
						melee_impact_frame.emit(mp3)
					elif finished_act2 == "shoot" and not ranged_shot_fired and not pending_ranged_payload.is_empty():
						ranged_shot_fired = true
						var rp3: Dictionary = pending_ranged_payload
						pending_ranged_payload = {}
						ranged_shot_frame.emit(rp3)
					elif finished_act2 == "open_door" and not pending_door_payload.is_empty():
						var dp2: Dictionary = pending_door_payload
						pending_door_payload = {}
						open_door_finished.emit(dp2)
			flashlight.position = Vector2(0, -18) + facing_dir * 34.0
			return
		else:
			action_anim = ""

	var input_vec: Vector2 = kb_vec
	var using_joy: bool = false
	if input_vec.length() < 0.08 and GameState.virtual_move_vector.length() > 0.08:
		input_vec = GameState.virtual_move_vector
		using_joy = true

	var raw_len: float = input_vec.length()
	var is_moving: bool = raw_len > 0.14
	var is_running: bool = false
	if is_moving:
		if using_joy:
			if raw_len >= 0.82:
				_joy_running = true
			elif raw_len < 0.60:
				_joy_running = false
			is_running = _joy_running
		else:
			_joy_running = false
			is_running = _hold_run > 0.0
	else:
		_joy_running = false

	if GameState.is_reloading:
		is_running = false

	var speed_mult: float = 1.0
	if GameState.infection >= 70.0:
		speed_mult *= 0.82
	if GameState.stiff_timer > 0.0:
		speed_mult *= 0.55
	if GameState.is_reloading:
		speed_mult *= 0.78

	var base_spd: float = run_speed if is_running else walk_speed
	if is_moving:
		var move_dir: Vector2 = input_vec.normalized()
		velocity = Vector2(move_dir.x, move_dir.y * y_scale_movimento) * base_spd * speed_mult
	else:
		velocity = Vector2.ZERO
	move_and_slide()

	if is_moving and action_anim != "":
		action_anim = ""

	if action_anim != "":
		action_anim_elapsed += delta
		var nc_atlas: CharacterAtlas = _pick_atlas_for_action(action_anim, dir8)
		var nc_res: Dictionary = nc_atlas.resolve_8dir(action_anim, dir8) if nc_atlas != null else {"anim": ""}
		var nc_anim_name: String = str(nc_res.get("anim", ""))
		_render_pose(action_anim, dir8, action_anim_elapsed, false, action_anim_speed)
		if nc_atlas == null or nc_anim_name == "" or nc_atlas.is_one_shot_finished(nc_anim_name, action_anim_elapsed, action_anim_speed):
			action_anim = ""
		flashlight.position = Vector2(0, -18) + facing_dir * 34.0
		return

	if is_moving:
		facing_dir = input_vec.normalized()
		dir8 = _vec_to_dir8(facing_dir)
		var anim_speed: float = (1.05 if is_running else 1.18) * (0.85 if GameState.infection >= 70.0 else 1.0)
		anim_elapsed += delta
		_render_pose("run" if is_running else "walk", dir8, anim_elapsed, false, anim_speed)

		var step_rate: float = (3.4 if is_running else 1.95) * (0.85 if GameState.infection >= 70.0 else 1.0)
		var step_tick: int = int(anim_elapsed * step_rate)
		if step_tick != last_step_half and _step_sfx_cooldown <= 0.0:
			last_step_half = step_tick
			_step_sfx_cooldown = 0.25 if is_running else 0.42
			AudioManager.play_sfx("step", -11.0, 0.14)
	else:
		idle_timer += delta
		last_step_half = -1
		var eq_w: WeaponData = GameState.get_equipped_weapon()
		if GameState.is_reloading and eq_w != null and eq_w.id == "m870" and shotgun_atlas != null:
			var rres: Dictionary = shotgun_atlas.resolve_8dir("reload", dir8)
			var ranim: String = str(rres.get("anim", ""))
			var rel_dur: float = maxf(0.2, GameState.reload_duration)
			var rel_elapsed: float = maxf(0.0, rel_dur - GameState.reload_timer)
			var clip_dur: float = shotgun_atlas.get_clip_duration(ranim)
			var rel_spd: float = (clip_dur / rel_dur) if clip_dur > 0.0 else 1.0
			_render_pose("reload", dir8, rel_elapsed, false, rel_spd)
		else:
			_render_pose("idle", dir8, idle_timer, true)

	flashlight.position = Vector2(0, -18) + facing_dir * 34.0


func _draw() -> void:
	draw_set_transform(Vector2(0, 4), 0.0, Vector2(1.0, 0.45))
	draw_circle(Vector2.ZERO, 14.0, Color(0.0, 0.0, 0.0, 0.42))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# Real-time reload bar overhead (cancelable on hit!)
	if GameState.is_reloading and GameState.reload_duration > 0.01:
		var prog: float = clampf(1.0 - (GameState.reload_timer / GameState.reload_duration), 0.0, 1.0)
		var bw: float = 48.0
		var bh: float = 5.5
		var tl := Vector2(-bw * 0.5, -90.0)
		draw_rect(Rect2(tl, Vector2(bw, bh)), Color(0.05, 0.08, 0.12, 0.92))
		draw_rect(Rect2(tl, Vector2(bw * prog, bh)), Color(0.25, 0.92, 1.0, 0.98))
		draw_rect(Rect2(tl, Vector2(bw, bh)), Color(0.85, 0.96, 1.0, 0.8), false, 1.0)
	elif GameState.weapon_cooldown > 0.06 and GameState.weapon_cooldown_max >= 0.65:
		# Subtle mechanical pump / recoil recovery bar for firearms
		var cprog: float = clampf(1.0 - (GameState.weapon_cooldown / GameState.weapon_cooldown_max), 0.0, 1.0)
		var cbw: float = 38.0
		var cbh: float = 3.8
		var ctl := Vector2(-cbw * 0.5, -88.0)
		draw_rect(Rect2(ctl, Vector2(cbw, cbh)), Color(0.08, 0.06, 0.04, 0.85))
		draw_rect(Rect2(ctl, Vector2(cbw * cprog, cbh)), Color(0.96, 0.72, 0.26, 0.92))
		draw_rect(Rect2(ctl, Vector2(cbw, cbh)), Color(0.95, 0.85, 0.65, 0.55), false, 1.0)

