class_name ChildrenFirstHall
extends Node2D

## Multi-room Prologue controller for Children First NGO (Gala Hall -> East Corridor -> Main Hall Boss).

const ENEMY_SCENE: PackedScene = preload("res://src/entities/enemies/deformed_common.tscn")
const LIGHT_RADIAL_TEX: Texture2D = preload("res://assets/lights/light_radial.png")

@onready var player: ElisabethPlayer = $Entities/Elisabeth
@onready var entities_root: Node2D = $Entities
@onready var fx_layer: Node2D = $FxLayer
@onready var canvas_modulate: CanvasModulate = $CanvasModulate
@onready var emergency_light: PointLight2D = $Lights/EmergencyLight
@onready var safe_light: PointLight2D = $Lights/SafeRoomLight
@onready var lights_root: Node2D = $Lights
@onready var walls_body: StaticBody2D = $WallsBody
@onready var nav_region: NavigationRegion2D = $NavigationRegion2D
@onready var occluders_root: Node2D = $Occluders
@onready var vignette_rect: ColorRect = $PostProcess/Vignette

var current_room: Dictionary = {}
var room_size: Vector2 = Vector2(768.0, 753.0)
var bg_sprite: Sprite2D = null
var bg_tex: Texture2D = null
var collision_img: Image = null
var debug_collision_polys: Array[PackedVector2Array] = []
var room_lights: Array[PointLight2D] = []
var foreground_occluders: Array[Node2D] = []
var skylight_puddle: PointLight2D = null
var skylight_beam: Sprite2D = null
var skylight_dust: CPUParticles2D = null
var skylight_time: float = 0.0
var debug_draw_enabled: bool = false

var safe_room_rect: Rect2 = Rect2()
var active_doors: Array = []
var active_pickups: Array = []
var active_hazards: Array[Dictionary] = []
var nearby_interactable: Dictionary = {}
var retrigger_blocked_door_id: String = ""

var tracer_lines: Array[Dictionary] = []
var impact_effects: Array[Dictionary] = []
var floating_texts: Array[Dictionary] = []
var enemy_projectiles: Array[Dictionary] = []
var pending_burst_shots: Array[Dictionary] = []
var emergency_time: float = 0.0
var pending_victory_after_dialogue: bool = false
var pending_boss3_felix_departure: bool = false
var locked_target: EnemyBase = null
var _room_generation: int = 0
var _loaded_room_id: String = ""
const CELESTIAL_ORDER_PANEL_SCRIPT: Script = preload("res://src/ui/celestial_order_panel.gd")

var current_safe_room_id: String = ""
var current_purge_station_id: String = ""
var celestial_panel: CanvasLayer = null



func _ready() -> void:
	var loaded_from_save: bool = false
	if GameState.pending_load_from_save:
		GameState.pending_load_from_save = false
		loaded_from_save = GameState.load_slot(GameState.pending_load_slot)
	if not loaded_from_save:
		GameState.reset_run()

	player.apply_active_character()
	player.melee_impact_frame.connect(_on_player_melee_impact)
	player.ranged_shot_frame.connect(_on_player_ranged_shot_frame)
	player.open_door_finished.connect(_on_player_open_door_finished)
	player.action_cancelled.connect(_on_player_action_cancelled)

	bg_sprite = Sprite2D.new()
	bg_sprite.name = "RoomBackground"
	bg_sprite.centered = false
	bg_sprite.position = Vector2.ZERO
	bg_sprite.z_index = 0
	add_child(bg_sprite)
	move_child(bg_sprite, 0)

	celestial_panel = CELESTIAL_ORDER_PANEL_SCRIPT.new() as CanvasLayer
	celestial_panel.name = "CelestialOrderPanel"
	add_child(celestial_panel)

	AudioManager.start_ambient_bgm()
	EventBus.enemy_defeated.connect(_on_enemy_defeated)
	EventBus.floating_text_requested.connect(_on_floating_text)
	EventBus.weapon_fired.connect(_on_weapon_fired)
	EventBus.enemy_projectile_spawned.connect(_on_enemy_projectile_spawned)
	EventBus.dialogue_finished.connect(_on_dialogue_finished)

	if loaded_from_save and GameState.saved_player_pos.x >= 0.0:
		load_room(GameState.current_room_id, "", GameState.saved_player_pos, true)
		EventBus.toast_message.emit("Jogo carregado com sucesso!", Color(0.4, 1.0, 0.72))
	else:
		load_room("gala_hall", "padrao", Vector2(-1.0, -1.0), true)


func _arr_to_vec2(arr: Array, fallback: Vector2 = Vector2.ZERO) -> Vector2:
	if arr.size() >= 2:
		return Vector2(float(arr[0]), float(arr[1]))
	return fallback


func _arr_to_rect2(arr: Array) -> Rect2:
	if arr.size() >= 4:
		var x0: float = float(arr[0])
		var y0: float = float(arr[1])
		var x1: float = float(arr[2])
		var y1: float = float(arr[3])
		return Rect2(x0, y0, x1 - x0, y1 - y0)
	return Rect2()


func load_room(room_id: String, spawn_name: String = "padrao", custom_world_pos: Vector2 = Vector2(-1.0, -1.0), skip_snapshot: bool = false) -> void:
	if not RoomDatabase.has_room(room_id):
		push_error("ChildrenFirstHall.load_room: unknown room_id '%s'" % room_id)
		return
	var next_room: Dictionary = RoomDatabase.get_room(room_id)
	if next_room.is_empty():
		return
	# Bloco 2 & 3: snapshot live enemies & NPCs of the room we are leaving BEFORE freeing nodes,
	# then evaluate off-screen biological evolutions & D-00 progressions (never inside active room).
	var prev_room_id: String = _loaded_room_id
	if not skip_snapshot and _loaded_room_id != "":
		GameState.world_state.snapshot_live_enemies_in_tree(get_tree(), _loaded_room_id)
		GameState.world_state.snapshot_live_npcs_in_tree(get_tree(), _loaded_room_id)
		if _loaded_room_id != room_id:
			GameState.world_state.evaluate_evolutions(_loaded_room_id)
			GameState.world_state.evaluate_npc_progressions(_loaded_room_id)
	_room_generation += 1
	pending_burst_shots.clear()
	impact_effects.clear()
	if player != null and is_instance_valid(player):
		player.cancel_pending_actions("room_change")
	current_room = next_room
	_loaded_room_id = room_id
	GameState.current_room_id = room_id

	var sz_arr: Array = current_room.get("tamanho_logico", [768, 753]) as Array
	room_size = _arr_to_vec2(sz_arr, Vector2(768.0, 753.0))
	var bg_scale: float = float(current_room.get("escala_sprite_fundo", 0.5))
	player.y_scale_movimento = float(current_room.get("y_scale_movimento", 0.8))

	var bg_p: String = str(current_room.get("bg_path", ""))
	bg_tex = (load(bg_p) as Texture2D) if bg_p != "" else null
	bg_sprite.texture = bg_tex
	bg_sprite.scale = Vector2(bg_scale, bg_scale)
	bg_sprite.position = Vector2.ZERO

	# Subtle ambient color that preserves painted artwork contrast (GUIA_JILL.md Section 7)
	canvas_modulate.color = current_room.get("ambient_color", Color(0.90, 0.90, 0.95, 1.0)) as Color
	emergency_light.visible = false

	# REV 1.1: Derived runtime service presence resets on every room transition (never leaks across rooms)
	GameState.active_save_terminal_id = ""
	GameState.active_workbench_station_id = ""
	GameState.active_purge_station_id = ""
	GameState.active_safe_room_id = ""
	GameState.reset_safe_room_autosave_latch()

	# Safe room zone & optional per-room Purge Station (C4-P13, A11)
	var zs_raw: Variant = current_room.get("zona_segura", null)
	if zs_raw is Array and (zs_raw as Array).size() >= 4:
		safe_room_rect = _arr_to_rect2(zs_raw as Array)
		GameState.active_safe_room_rect = safe_room_rect
		current_safe_room_id = str(current_room.get("safe_room_id", room_id + "_safe"))
		var ps_raw: Variant = current_room.get("purge_station", null)
		if ps_raw is Dictionary and bool((ps_raw as Dictionary).get("enabled", false)):
			current_purge_station_id = str((ps_raw as Dictionary).get("id", room_id + "_purge"))
		else:
			current_purge_station_id = ""
		safe_light.visible = true
		safe_light.position = safe_room_rect.get_center()
		safe_light.energy = 0.25
	else:
		safe_room_rect = Rect2()
		GameState.active_safe_room_rect = Rect2()
		current_safe_room_id = ""
		current_purge_station_id = ""
		safe_light.visible = false
		GameState.in_safe_room = false

	# Clean previous room nodes
	for child in walls_body.get_children():
		child.queue_free()
	for child in occluders_root.get_children():
		child.queue_free()
	for occ_node in foreground_occluders:
		if is_instance_valid(occ_node):
			occ_node.queue_free()
	foreground_occluders.clear()
	for lt in room_lights:
		if is_instance_valid(lt):
			lt.queue_free()
	room_lights.clear()
	if is_instance_valid(skylight_puddle):
		skylight_puddle.queue_free()
	skylight_puddle = null
	if is_instance_valid(skylight_beam):
		skylight_beam.queue_free()
	skylight_beam = null
	if is_instance_valid(skylight_dust):
		skylight_dust.queue_free()
	skylight_dust = null
	for node in get_tree().get_nodes_in_group("enemies"):
		node.remove_from_group("enemies")
		node.queue_free()
	for npc_node in get_tree().get_nodes_in_group("npcs"):
		npc_node.remove_from_group("npcs")
		npc_node.queue_free()

	tracer_lines.clear()
	floating_texts.clear()
	enemy_projectiles.clear()
	pending_burst_shots.clear()
	nearby_interactable = {}
	EventBus.interaction_prompt_changed.emit(false, "")
	EventBus.boss_status_changed.emit(false, "", 0, 1, 1)

	# Build collision polygons from alpha mask + foreground occluders + lights + navigation
	_build_collision_from_mask(str(current_room["collision_path"]))
	_build_foreground_occluders()
	_build_room_lights()
	_bake_navigation_mesh()

	# Load doors & pickups (logical pixels)
	active_doors = (current_room.get("portas", []) as Array).duplicate(true)
	active_pickups = []
	for p_var in (current_room.get("itens", []) as Array):
		if p_var is Dictionary:
			var pd: Dictionary = p_var as Dictionary
			if not GameState.collected_pickups.has(str(pd.get("id", ""))):
				active_pickups.append(pd.duplicate(true))

	# Spawn player & handle south-door automatic walk-in arrival (GUIA_JILL.md Section 9)
	var spawns: Dictionary = current_room.get("spawns", {}) as Dictionary
	var chosen_spawn_key: String = spawn_name if (spawn_name != "" and spawns.has(spawn_name)) else "padrao"
	var spawn_pos: Vector2 = custom_world_pos
	if spawn_pos.x < 0.0:
		spawn_pos = _arr_to_vec2(spawns.get(chosen_spawn_key, [300.0, 675.0]) as Array, Vector2(300.0, 675.0))
	player.global_position = spawn_pos
	player.auto_walk_active = false

	# Prevent immediate re-trigger on whichever door rect contains our spawn point
	retrigger_blocked_door_id = ""
	for d_var in active_doors:
		var dd: Dictionary = d_var as Dictionary
		var drect: Rect2 = _arr_to_rect2(dd.get("rect", []) as Array)
		if drect.grow(10.0).has_point(spawn_pos):
			retrigger_blocked_door_id = str(dd.get("id", ""))
			break

	var walk_in_map: Dictionary = current_room.get("chegada_andando_para", {}) as Dictionary
	if custom_world_pos.x < 0.0 and walk_in_map.has(chosen_spawn_key):
		var target_walk: Vector2 = _arr_to_vec2(walk_in_map[chosen_spawn_key] as Array, spawn_pos)
		player.start_auto_walk(target_walk, 1.05)

	pending_boss3_felix_departure = false
	var p13_event_dialogue: String = ""
	if room_id == "p13_meeting" and GameState.active_character_id == "elisabeth":
		var ag_res: Dictionary = GameState.on_elisabeth_enter_p13()
		if bool(ag_res.get("triggered", false)):
			p13_event_dialogue = str(ag_res.get("dialogue_id", ""))
	elif room_id == "b01_corridor" and GameState.active_character_id == "elisabeth":
		if GameState.is_felix_trapped_in_b01() and not GameState.has_story_flag("third_boss_defeated"):
			GameState.prepare_third_boss_b01_encounter()

	var felix_event_dialogue: String = ""
	if GameState.active_character_id == "felix":
		if prev_room_id == "a01_executive" and room_id == "a09_admin_hall" and GameState.is_felix_pursuer_intro_pending():
			var p_res: Dictionary = GameState.on_felix_exit_a01_to_a09(spawn_pos)
			if bool(p_res.get("triggered", false)):
				felix_event_dialogue = "felix_pursuer_intro"
		elif room_id == "t08_security" and GameState.is_felix_chase_active():
			if GameState.chase_session_checkpoints_enabled and GameState.get_latest_chase_checkpoint_label() != "chase_1st_floor":
				GameState.capture_chase_session_checkpoint("chase_1st_floor", spawn_pos)
		elif room_id == "b01_corridor" and GameState.is_felix_chase_active():
			var b01_res: Dictionary = GameState.complete_felix_chase_trapped_in_b01(spawn_pos)
			if bool(b01_res.get("ok", false)):
				player.apply_active_character()
				felix_event_dialogue = "felix_trapped_b01"

	_configure_camera()
	_spawn_room_enemies(room_id)
	_spawn_pursuer_if_chasing(room_id)
	_spawn_room_npcs(room_id)
	_spawn_room_hazards(room_id)

	queue_redraw()
	fx_layer.queue_redraw()

	var has_threats: bool = not get_tree().get_nodes_in_group("enemies").is_empty()
	AudioManager.set_combat_music(has_threats)
	if has_threats and GameState.has_weapon_perk("quickdraw"):
		GameState.focus_charge = 100.0
		EventBus.player_stats_changed.emit()

	var title: String = str(current_room.get("title", room_id))
	EventBus.room_changed.emit(title)
	EventBus.toast_message.emit(title, Color(0.75, 0.92, 1.0))

	if room_id == "s02_sensory" and not has_threats and GameState.is_s02_purge_available():
		GameState.try_trigger_lis_micro_line("s02_purge_ready", false)

	if p13_event_dialogue != "" and not GameState.seen_dialogues.has(p13_event_dialogue):
		GameState.seen_dialogues[p13_event_dialogue] = true
		call_deferred("_trigger_dialogue_by_id", p13_event_dialogue)
	elif felix_event_dialogue != "" and not GameState.seen_dialogues.has(felix_event_dialogue):
		GameState.seen_dialogues[felix_event_dialogue] = true
		call_deferred("_trigger_dialogue_by_id", felix_event_dialogue)
	else:
		var intro_id: String = str(current_room.get("intro_dialogue", ""))
		if intro_id != "" and not GameState.seen_dialogues.has(intro_id):
			GameState.seen_dialogues[intro_id] = true
			call_deferred("_trigger_dialogue_by_id", intro_id)


func _spawn_pursuer_if_chasing(room_id: String) -> void:
	if GameState.active_character_id != "felix" or not GameState.is_felix_chase_active():
		return
	var chase_rooms: Array[String] = ["a09_admin_hall", "a04_communications", "t08_security"]
	if not chase_rooms.has(room_id):
		return
	# Guarantee strictly at most ONE Pursuer node in the active room (never duplicated on re-entry/reload)
	for node in get_tree().get_nodes_in_group("enemies"):
		var en: EnemyBase = node as EnemyBase
		if en != null and is_instance_valid(en) and not en.is_queued_for_deletion() and en.enemy_key == GameState.PURSUER_ENEMY_ID:
			return
	var ppos: Vector2 = Vector2(room_size.x * 0.5, room_size.y * 0.5)
	match room_id:
		"a09_admin_hall":
			ppos = Vector2(260.0, 224.0)
		"a04_communications":
			ppos = Vector2(260.0, 125.0)
		"t08_security":
			ppos = Vector2(180.0, 120.0)
	var rec: Dictionary = GameState.advance_pursuer_to_room(room_id, ppos)
	if rec.is_empty():
		return
	_spawn_enemy_from_record(rec)
	if GameState.pursuer_delay_timer > 0.0:
		for node in get_tree().get_nodes_in_group("enemies"):
			var en2: EnemyBase = node as EnemyBase
			if en2 != null and is_instance_valid(en2) and en2.enemy_key == GameState.PURSUER_ENEMY_ID:
				en2.apply_stun_knockdown(GameState.pursuer_delay_timer, Vector2.ZERO, "ATRASADO!")


## J09-05 [B]: Restores the latest volatile RAM chase checkpoint and reloads room cleanly without touching disk saves.
func restore_chase_checkpoint_in_level() -> Dictionary:
	var res: Dictionary = GameState.restore_latest_chase_session_checkpoint()
	if not bool(res.get("ok", false)):
		return res
	if player != null and is_instance_valid(player):
		player.apply_active_character()
	load_room(GameState.current_room_id, "padrao", GameState.saved_player_pos, true)
	return res


func _configure_camera() -> void:
	if player == null or player.camera == null:
		return
	var cam: Camera2D = player.camera
	var zoom_val: float = 1.25
	cam.zoom = Vector2(zoom_val, zoom_val)
	var view_w: float = 960.0 / zoom_val # 768 logical px
	var view_h: float = 540.0 / zoom_val # 432 logical px
	if room_size.x <= view_w:
		var pad_x: int = int(ceil((view_w - room_size.x) * 0.5))
		cam.limit_left = -pad_x
		cam.limit_right = int(room_size.x) + pad_x
	else:
		cam.limit_left = 0
		cam.limit_right = int(room_size.x)
	if room_size.y <= view_h:
		var pad_y: int = int(ceil((view_h - room_size.y) * 0.5))
		cam.limit_top = -pad_y
		cam.limit_bottom = int(room_size.y) + pad_y
	else:
		cam.limit_top = 0
		cam.limit_bottom = int(room_size.y)


func _build_collision_from_mask(mask_path: String) -> void:
	debug_collision_polys.clear()
	collision_img = null
	if mask_path == "" or bool(current_room.get("greybox", false)):
		var gw: int = maxi(64, int(round(room_size.x)))
		var gh: int = maxi(64, int(round(room_size.y)))
		var img := Image.create(gw, gh, false, Image.FORMAT_RGBA8)
		img.fill(Color(0.0, 0.0, 0.0, 1.0)) # opaque = wall
		var walk_rects: Array = current_room.get("retangulos_andaveis", []) as Array
		for r_var in walk_rects:
			var r: Rect2 = _arr_to_rect2(r_var as Array)
			var rx0: int = clampi(int(floor(r.position.x)), 0, gw)
			var ry0: int = clampi(int(floor(r.position.y)), 0, gh)
			var rx1: int = clampi(int(ceil(r.end.x)), 0, gw)
			var ry1: int = clampi(int(ceil(r.end.y)), 0, gh)
			if rx1 > rx0 and ry1 > ry0:
				img.fill_rect(Rect2i(rx0, ry0, rx1 - rx0, ry1 - ry0), Color(0.0, 0.0, 0.0, 0.0))
		collision_img = img
	else:
		var mask_tex: Texture2D = load(mask_path) as Texture2D
		if mask_tex == null:
			push_warning("Collision mask not found: %s" % mask_path)
			return
		collision_img = mask_tex.get_image()
	var w: int = collision_img.get_width()
	var h: int = collision_img.get_height()
	var bm := BitMap.new()
	bm.create_from_image_alpha(collision_img, 0.5) # opaque (alpha 255) = blocked

	# Chunk into a 4x4 grid so the outer wall ring never encloses an untraced interior hole,
	# and offset each polygon by the chunk's (x0, y0) origin using BUILD_SOLIDS.
	var cols: int = 4
	var rows: int = 4
	var cw: int = int(ceil(float(w) / float(cols)))
	var ch: int = int(ceil(float(h) / float(rows)))
	for ry in range(rows):
		for rx in range(cols):
			var x0: int = rx * cw
			var y0: int = ry * ch
			var rw: int = mini(cw, w - x0)
			var rh: int = mini(ch, h - y0)
			if rw <= 0 or rh <= 0:
				continue
			var rect := Rect2i(x0, y0, rw, rh)
			var polys: Array[PackedVector2Array] = bm.opaque_to_polygons(rect, 0.8)
			var off := Vector2(float(x0), float(y0))
			for p in polys:
				if p.size() < 3:
					continue
				var shifted := PackedVector2Array()
				for pt in p:
					shifted.append(pt + off)
				debug_collision_polys.append(shifted)
				var cp := CollisionPolygon2D.new()
				cp.build_mode = CollisionPolygon2D.BUILD_SOLIDS
				cp.polygon = shifted
				walls_body.add_child(cp)


func _build_foreground_occluders() -> void:
	if bg_tex == null:
		return
	var occs: Variant = current_room.get("ocluidores", {})
	if not (occs is Dictionary):
		return
	var occ_dict: Dictionary = occs as Dictionary
	for ok in occ_dict.keys():
		var od: Dictionary = occ_dict[ok] as Dictionary
		var sort_y: float = float(od.get("sort_y", 0.0))
		var raw_pts: Array = od.get("poligono", []) as Array
		if raw_pts.size() < 3:
			continue
		var holder := Node2D.new()
		holder.name = "Occ_%s" % str(ok)
		holder.position = Vector2(0.0, sort_y)

		var poly := Polygon2D.new()
		poly.texture = bg_tex
		var local_pts := PackedVector2Array()
		var uv_pts := PackedVector2Array()
		for pt_v in raw_pts:
			var pt: Vector2 = _arr_to_vec2(pt_v as Array)
			local_pts.append(Vector2(pt.x, pt.y - sort_y))
			uv_pts.append(pt * 2.0) # background art is 2x logical resolution
		poly.polygon = local_pts
		poly.uv = uv_pts
		holder.add_child(poly)
		entities_root.add_child(holder)
		foreground_occluders.append(holder)


func _build_room_lights() -> void:
	var luzes: Array = current_room.get("luzes", []) as Array
	for l_var in luzes:
		if not (l_var is Dictionary):
			continue
		var ld: Dictionary = l_var as Dictionary
		var pos: Vector2 = _arr_to_vec2(ld.get("pos", [0, 0]) as Array)
		var c_arr: Array = ld.get("cor", [1.0, 0.25, 0.25]) as Array
		var col := Color(float(c_arr[0]), float(c_arr[1]), float(c_arr[2]), 1.0) if c_arr.size() >= 3 else Color(1.0, 0.25, 0.25)
		var pt := PointLight2D.new()
		pt.texture = LIGHT_RADIAL_TEX
		pt.position = pos
		pt.color = col
		pt.energy = 0.28
		pt.texture_scale = 1.6
		pt.shadow_enabled = false
		lights_root.add_child(pt)
		room_lights.append(pt)

	# Phase 5 Skylight (Claraboia) in Gala Hall per GUIA_JILL.md Section 10 & LEIA-ME_animacao.txt
	var clar_raw: Variant = current_room.get("claraboia", null)
	if clar_raw is Dictionary:
		var cd: Dictionary = clar_raw as Dictionary
		var cpos: Vector2 = _arr_to_vec2(cd.get("pos", [384.0, 350.0]) as Array)
		var poca_sz: Vector2 = _arr_to_vec2(cd.get("poca_tamanho_logico", [206, 128]) as Array, Vector2(206, 128))
		var feixe_sz: Vector2 = _arr_to_vec2(cd.get("feixe_tamanho_logico", [188, 400]) as Array, Vector2(188, 400))

		var poca_tex: Texture2D = load("res://assets/rooms/luz/luz_claraboia_poca_quebrada_cookie.png") as Texture2D
		if poca_tex != null:
			skylight_puddle = PointLight2D.new()
			skylight_puddle.name = "SkylightPuddle"
			skylight_puddle.texture = poca_tex
			skylight_puddle.position = cpos
			skylight_puddle.texture_scale = poca_sz.x / float(poca_tex.get_width())
			skylight_puddle.color = Color(0.88, 0.94, 1.0, 1.0)
			skylight_puddle.energy = 0.36
			lights_root.add_child(skylight_puddle)

		var feixe_tex: Texture2D = load("res://assets/rooms/luz/luz_claraboia_feixe.png") as Texture2D
		if feixe_tex != null:
			skylight_beam = Sprite2D.new()
			skylight_beam.name = "SkylightBeam"
			skylight_beam.texture = feixe_tex
			skylight_beam.position = cpos + Vector2(0.0, -feixe_sz.y * 0.45)
			skylight_beam.scale = Vector2(feixe_sz.x / float(feixe_tex.get_width()), feixe_sz.y / float(feixe_tex.get_height()))
			skylight_beam.z_index = 15
			var mat := CanvasItemMaterial.new()
			mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
			skylight_beam.material = mat
			skylight_beam.modulate = Color(0.86, 0.93, 1.0, 0.24)
			add_child(skylight_beam)

		var dust_tex: Texture2D = load("res://assets/rooms/luz/poeira_particula.png") as Texture2D
		if dust_tex != null:
			skylight_dust = CPUParticles2D.new()
			skylight_dust.name = "SkylightDust"
			skylight_dust.texture = dust_tex
			skylight_dust.position = cpos + Vector2(0.0, -110.0)
			skylight_dust.z_index = 16
			skylight_dust.amount = 18
			skylight_dust.lifetime = 4.5
			skylight_dust.preprocess = 2.0
			skylight_dust.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
			skylight_dust.emission_rect_extents = Vector2(80.0, 130.0)
			skylight_dust.direction = Vector2(0.2, 1.0)
			skylight_dust.spread = 45.0
			skylight_dust.gravity = Vector2(0.0, 2.0)
			skylight_dust.initial_velocity_min = 3.0
			skylight_dust.initial_velocity_max = 9.0
			skylight_dust.scale_amount_min = 0.25
			skylight_dust.scale_amount_max = 0.55
			skylight_dust.color = Color(0.92, 0.96, 1.0, 0.35)
			add_child(skylight_dust)


func _bake_navigation_mesh() -> void:
	var nav_poly := NavigationPolygon.new()
	nav_poly.agent_radius = 8.0
	var source_data := NavigationMeshSourceGeometryData2D.new()

	var walk_rects: Array = current_room.get("retangulos_andaveis", []) as Array
	for r_var in walk_rects:
		var r: Rect2 = _arr_to_rect2(r_var as Array)
		if r.size.x > 0.0 and r.size.y > 0.0:
			source_data.add_traversable_outline(PackedVector2Array([
				Vector2(r.position.x, r.position.y),
				Vector2(r.end.x, r.position.y),
				Vector2(r.end.x, r.end.y),
				Vector2(r.position.x, r.end.y),
			]))

	var cutouts: Array = current_room.get("recortes_andaveis_removidos", []) as Array
	for c_var in cutouts:
		var cr: Rect2 = _arr_to_rect2(c_var as Array)
		if cr.size.x > 0.0 and cr.size.y > 0.0:
			source_data.add_obstruction_outline(PackedVector2Array([
				Vector2(cr.position.x, cr.position.y),
				Vector2(cr.end.x, cr.position.y),
				Vector2(cr.end.x, cr.end.y),
				Vector2(cr.position.x, cr.end.y),
			]))

	var obs_raw: Variant = current_room.get("obstaculos_base", [])
	if obs_raw is Array:
		for o_var in (obs_raw as Array):
			var pts_arr: Array = []
			if o_var is Dictionary:
				pts_arr = (o_var as Dictionary).get("poligono", []) as Array
			elif o_var is Array:
				pts_arr = o_var as Array
			if pts_arr.size() >= 3:
				var pvec := PackedVector2Array()
				for pt_v in pts_arr:
					pvec.append(_arr_to_vec2(pt_v as Array))
				source_data.add_obstruction_outline(pvec)
	elif obs_raw is Dictionary:
		for ok in (obs_raw as Dictionary).keys():
			var ov: Variant = (obs_raw as Dictionary)[ok]
			var pts_arr: Array = []
			if ov is Dictionary:
				pts_arr = (ov as Dictionary).get("poligono", []) as Array
			elif ov is Array:
				pts_arr = ov as Array
			if pts_arr.size() >= 3:
				var pvec := PackedVector2Array()
				for pt_v in pts_arr:
					pvec.append(_arr_to_vec2(pt_v as Array))
				source_data.add_obstruction_outline(pvec)

	# C4-P13: Keep enemies from pathing into an active Safe Room zone
	if safe_room_rect.has_area():
		var sr_guard: Rect2 = safe_room_rect.grow(8.0)
		source_data.add_obstruction_outline(PackedVector2Array([
			Vector2(sr_guard.position.x, sr_guard.position.y),
			Vector2(sr_guard.end.x, sr_guard.position.y),
			Vector2(sr_guard.end.x, sr_guard.end.y),
			Vector2(sr_guard.position.x, sr_guard.end.y),
		]))

	NavigationServer2D.bake_from_source_geometry_data(nav_poly, source_data)
	nav_region.navigation_polygon = nav_poly


func _trigger_dialogue_by_id(dialogue_id: String) -> void:
	var lines: Array[Dictionary] = RoomDatabase.get_dialogue(dialogue_id)
	if not lines.is_empty():
		EventBus.dialogue_requested.emit(lines)


func _spawn_room_enemies(room_id: String) -> void:
	GameState.world_state.seed_room_from_data(room_id, current_room)
	# C4-P10: Ma room with allow_auto_spawn=false stays strictly free of unplanned spawns
	if not GameState.world_state.can_room_auto_spawn(room_id):
		return
	var alive_recs: Array[Dictionary] = GameState.world_state.get_alive_enemies_for_room(room_id)
	for rec in alive_recs:
		var eid: String = str(rec.get("id", ""))
		if eid == "" or GameState.is_enemy_defeated(eid):
			continue
		_spawn_enemy_from_record(rec)


func _spawn_room_npcs(room_id: String) -> void:
	GameState.world_state.seed_room_npcs_from_data(room_id, current_room)
	var active_npcs: Array[Dictionary] = GameState.world_state.get_active_npcs_for_room(room_id)
	for rec in active_npcs:
		_spawn_npc_from_record(rec)


func _spawn_npc_from_record(rec: Dictionary) -> SurvivorNPC:
	var npc := SurvivorNPC.new()
	var pos := Vector2(float(rec.get("pos_x", 0.0)), float(rec.get("pos_y", 0.0)))
	if _is_point_blocked_by_mask(pos):
		pos = Vector2(float(rec.get("spawn_x", pos.x)), float(rec.get("spawn_y", pos.y)))
	npc.global_position = pos
	npc.npc_id = str(rec.get("id", ""))
	npc.display_name = str(rec.get("display_name", "Sobrevivente"))
	npc.atlas_id = str(rec.get("atlas_id", "felix"))
	npc.max_hp = maxi(1, int(rec.get("max_hp", 140)))
	npc.restored_hp = clampi(int(rec.get("hp", npc.max_hp)), 0, npc.max_hp)
	npc.mission_state = str(rec.get("mission_state", "safe"))
	npc.bio_grade = str(rec.get("bio_grade", "none"))
	npc.infection = float(rec.get("infection", 0.0))
	npc.stabilized = bool(rec.get("stabilized", false))
	npc.escorted_to_safe = bool(rec.get("escorted_to_safe", false))
	npc.move_speed = float(rec.get("move_speed", 68.0))
	npc.y_scale_movimento = player.y_scale_movimento if player != null else 0.8
	entities_root.add_child(npc)
	return npc


func _spawn_enemy_from_record(rec: Dictionary) -> void:
	var enemy: EnemyBase = ENEMY_SCENE.instantiate() as EnemyBase
	var pos := Vector2(float(rec.get("pos_x", 0.0)), float(rec.get("pos_y", 0.0)))
	if _is_point_blocked_by_mask(pos) or (safe_room_rect.has_area() and safe_room_rect.grow(10.0).has_point(pos)):
		pos = Vector2(float(rec.get("spawn_x", pos.x)), float(rec.get("spawn_y", pos.y)))
	enemy.global_position = pos
	enemy.enemy_key = str(rec.get("id", ""))
	enemy.bio_grade = str(rec.get("grade", "D-01"))
	enemy.is_visual_placeholder = bool(rec.get("is_visual_placeholder", false))
	enemy.is_boss = bool(rec.get("is_boss", false))
	enemy.enemy_name = str(rec.get("display_name", "Executiva Deformada"))
	enemy.max_hp = maxi(1, int(rec.get("max_hp", 95)))
	enemy.restored_hp = clampi(int(rec.get("hp", enemy.max_hp)), 1, enemy.max_hp)
	enemy.move_speed = float(rec.get("move_speed", 76.0))
	enemy.attack_damage = int(rec.get("attack_damage", 38))
	enemy.detection_range = float(rec.get("detection_range", 360.0))
	enemy.exp_reward = int(rec.get("exp_reward", 4))
	enemy.bp_reward = int(rec.get("bp_reward", 18))
	enemy.reload_sensory_profile = str(rec.get("sensory_profile", "standard"))
	enemy.can_spit = bool(rec.get("can_spit", false))
	if enemy.is_boss:
		enemy.bestiary_id = "alpha_mutant"
		enemy.scale = Vector2(1.42, 1.42)
	else:
		enemy.bestiary_id = str(rec.get("archetype_id", "deformed_common"))
	entities_root.add_child(enemy)


func _spawn_enemy(pos: Vector2, is_alpha: bool, idx: int, key: String) -> void:
	var rec: Dictionary = {
		"id": key,
		"is_boss": is_alpha,
		"grade": "ALFA" if is_alpha else "D-01",
		"archetype_id": "alpha_mutant" if is_alpha else "executiva_d01",
		"display_name": "MUTANTE ALFA (ORGANISMUS PRIMUS)" if is_alpha else ("Executiva Deformada #%d" % (idx + 1)),
		"max_hp": 520 if is_alpha else (95 + (idx % 2) * 20),
		"hp": 520 if is_alpha else (95 + (idx % 2) * 20),
		"pos_x": pos.x,
		"pos_y": pos.y,
		"spawn_x": pos.x,
		"spawn_y": pos.y,
		"move_speed": 86.0 if is_alpha else (74.0 + float(idx % 3) * 6.0),
		"attack_damage": 58 if is_alpha else 38,
		"detection_range": 700.0 if is_alpha else 360.0,
		"exp_reward": 25 if is_alpha else 4,
		"bp_reward": 120 if is_alpha else 18,
		"sensory_profile": "none" if is_alpha else "standard",
		"can_spit": is_alpha,
		"is_visual_placeholder": false,
	}
	_spawn_enemy_from_record(rec)


func _spawn_room_hazards(room_id: String) -> void:
	active_hazards.clear()
	if room_id == "gala_hall":
		active_hazards.append({
			"id": "gala_gas_1",
			"kind": "gas_cylinder",
			"label": "CILINDRO DE GÁS",
			"pos": Vector2(585.0, 515.0),
			"radius": GameState.get_balance("hazards", "gas_cylinder_radius_px", 115.0),
			"enemy_dmg": int(GameState.get_balance("hazards", "gas_cylinder_enemy_dmg", 145.0)),
			"player_dmg": int(GameState.get_balance("hazards", "gas_cylinder_player_dmg", 110.0)),
			"triggered": GameState.triggered_hazards.has("gala_gas_1"),
		})
		active_hazards.append({
			"id": "gala_chandelier_1",
			"kind": "chandelier",
			"label": "LUSTRE SUSPENSO",
			"pos": Vector2(384.0, 345.0),
			"radius": GameState.get_balance("hazards", "chandelier_radius_px", 105.0),
			"enemy_dmg": int(GameState.get_balance("hazards", "chandelier_enemy_dmg", 165.0)),
			"player_dmg": int(GameState.get_balance("hazards", "chandelier_player_dmg", 95.0)),
			"triggered": GameState.triggered_hazards.has("gala_chandelier_1"),
		})
	elif room_id == "corridor":
		active_hazards.append({
			"id": "corridor_electric_1",
			"kind": "electric_panel",
			"label": "QUADRO ELÉTRICO + POÇA",
			"pos": Vector2(260.0, 355.0),
			"radius": GameState.get_balance("hazards", "electric_panel_radius_px", 110.0),
			"enemy_dmg": int(GameState.get_balance("hazards", "electric_panel_enemy_dmg", 85.0)),
			"player_dmg": int(GameState.get_balance("hazards", "electric_panel_player_dmg", 65.0)),
			"stun_sec": GameState.get_balance("hazards", "electric_stun_sec", 2.8),
			"triggered": GameState.triggered_hazards.has("corridor_electric_1"),
		})



func _is_point_blocked_by_mask(pos: Vector2) -> bool:
	return CombatResolver.is_point_blocked(collision_img, pos)


func _has_line_of_sight(from_pos: Vector2, to_pos: Vector2) -> bool:
	return CombatResolver.has_line_of_sight(collision_img, from_pos, to_pos)


func _raycast_wall_impact(from_pos: Vector2, dir: Vector2, max_dist: float) -> Dictionary:
	return CombatResolver.raycast_wall_impact(collision_img, from_pos, dir, max_dist)


func _spawn_miss_impact(shot_dir: Vector2, target_pos: Vector2, max_dist: float, tracer_col: Color, is_flinch: bool = false) -> void:
	var spread_rad: float = GameState.get_balance("flinch_shot", "deflect_spread_rad", 0.38)
	var built: Dictionary = CombatResolver.build_miss_impact(
		collision_img, player.global_position, shot_dir, target_pos, max_dist, tracer_col, is_flinch, spread_rad
	)
	tracer_lines.append(built["tracer"] as Dictionary)
	impact_effects.append(built["impact"] as Dictionary)
	var hit_wall: bool = bool(built["hit_wall"])
	AudioManager.play_sfx("step", -7.5 if hit_wall else -9.0, 0.38 if hit_wall else 0.15)
	fx_layer.queue_redraw()


func _on_player_action_cancelled(_action: String, reason: String) -> void:
	# R-02 (Ed's decision #1): taking damage, dying, switching weapon, or changing room
	# cancels all queued burst shots so only bullets already fired are consumed.
	if reason == "damage" or reason == "death" or reason == "weapon_switch" or reason == "room_change":
		pending_burst_shots.clear()


func _process(delta: float) -> void:
	var is_moving_fast: bool = player != null and player.velocity.length() > 80.0
	GameState.tick_realtime(delta, is_moving_fast)
	_update_locked_target()

	emergency_time += delta * 2.8
	var pulse_energy: float = 0.20 + 0.14 * sin(emergency_time)
	for lt in room_lights:
		if is_instance_valid(lt):
			lt.energy = pulse_energy

	if vignette_rect != null and vignette_rect.material is ShaderMaterial:
		var smat: ShaderMaterial = vignette_rect.material as ShaderMaterial
		if GameState.infection >= 70.0:
			var hb: float = 0.5 + 0.5 * sin(emergency_time * 1.65)
			smat.set_shader_parameter("bio_tint", Vector3(0.42, 0.05, 0.12))
			smat.set_shader_parameter("bio_strength", 0.45 + 0.35 * hb)
		elif GameState.infection >= 40.0:
			var hb2: float = 0.5 + 0.5 * sin(emergency_time * 0.95)
			smat.set_shader_parameter("bio_tint", Vector3(0.30, 0.18, 0.05))
			smat.set_shader_parameter("bio_strength", 0.22 + 0.16 * hb2)
		else:
			smat.set_shader_parameter("bio_strength", 0.0)

	# Phase B Skylight heartbeat pulse (0.9 Hz dual-peak + rare 2-frame flicker every ~3s per LEIA-ME_animacao.txt)
	if is_instance_valid(skylight_puddle) or is_instance_valid(skylight_beam):
		skylight_time += delta
		var cycle_phase: float = fmod(skylight_time * 0.9, 1.0)
		var p1: float = 0.55 * exp(-pow((cycle_phase - 0.10) / 0.06, 2.0))
		var p2: float = 0.40 * exp(-pow((cycle_phase - 0.32) / 0.07, 2.0))
		var pulse_mult: float = 0.82 + 0.36 * (p1 + p2)
		if fmod(skylight_time, 3.0) < 0.16:
			pulse_mult *= 0.55
		if is_instance_valid(skylight_puddle):
			skylight_puddle.energy = 0.38 * pulse_mult
		if is_instance_valid(skylight_beam):
			skylight_beam.modulate.a = 0.24 * pulse_mult

	# Check Safe Room entry/exit, Purge Station presence (A11), and independent Autosave on settled entry (A05/A05b)
	var now_safe: bool = safe_room_rect.size.x > 0.0 and safe_room_rect.has_point(player.global_position)
	if now_safe != GameState.in_safe_room:
		GameState.in_safe_room = now_safe
		GameState.active_safe_room_id = current_safe_room_id if now_safe else ""
		GameState.active_purge_station_id = current_purge_station_id if now_safe else ""
		if not now_safe:
			GameState.reset_safe_room_autosave_latch()
		EventBus.safe_room_state_changed.emit(now_safe)
		if now_safe:
			EventBus.toast_message.emit("SAFE ROOM: Contaminação Manna pausada, Bateria e resfriamento ativos.", Color(0.3, 1.0, 0.55))
	if now_safe and current_safe_room_id != "" and not player.auto_walk_active and not GameState.is_world_paused() and GameState.hp > 0:
		if GameState.autosave_safe_room(current_safe_room_id, player.global_position):
			EventBus.toast_message.emit("AUTOSAVE: Progresso seguro registrado na Safe Room.", Color(0.35, 0.95, 0.78))

	_update_nearby_interactable()

	var redraw_fx: bool = true
	for i in range(tracer_lines.size() - 1, -1, -1):
		tracer_lines[i]["ttl"] = float(tracer_lines[i]["ttl"]) - delta
		if float(tracer_lines[i]["ttl"]) <= 0.0:
			tracer_lines.remove_at(i)

	for i in range(impact_effects.size() - 1, -1, -1):
		impact_effects[i]["ttl"] = float(impact_effects[i]["ttl"]) - delta
		if float(impact_effects[i]["ttl"]) <= 0.0:
			impact_effects.remove_at(i)

	for i in range(floating_texts.size() - 1, -1, -1):
		floating_texts[i]["ttl"] = float(floating_texts[i]["ttl"]) - delta
		floating_texts[i]["pos"] = (floating_texts[i]["pos"] as Vector2) + Vector2(0, -34.0 * delta)
		if float(floating_texts[i]["ttl"]) <= 0.0:
			floating_texts.remove_at(i)

	# Update enemy projectiles using exact alpha collision mask
	if not GameState.is_world_paused():
		for i in range(enemy_projectiles.size() - 1, -1, -1):
			var pr: Dictionary = enemy_projectiles[i]
			pr["ttl"] = float(pr["ttl"]) - delta
			var ppos: Vector2 = (pr["pos"] as Vector2) + (pr["vel"] as Vector2) * delta
			pr["pos"] = ppos
			var hit_wall: bool = _is_point_blocked_by_mask(ppos)
			var hit_safe_room: bool = safe_room_rect.has_area() and safe_room_rect.has_point(ppos)
			if hit_wall or hit_safe_room or float(pr["ttl"]) <= 0.0:
				enemy_projectiles.remove_at(i)
				continue
			var hit_npc: bool = false
			for npc_n in get_tree().get_nodes_in_group("npcs"):
				if npc_n is Node2D and npc_n.has_method("take_friendly_or_hostile_damage"):
					var npos: Vector2 = (npc_n as Node2D).global_position
					if safe_room_rect.has_area() and safe_room_rect.has_point(npos):
						continue
					if ppos.distance_to(npos + Vector2(0, -18)) <= 20.0:
						var proj_inoc_npc: float = GameState.get_balance("manna", "hit_inoculation_projectile", 10.0)
						npc_n.call("take_friendly_or_hostile_damage", int(pr["damage"]), "enemy", proj_inoc_npc)
						enemy_projectiles.remove_at(i)
						hit_npc = true
						break
			if hit_npc:
				continue
			if ppos.distance_to(player.global_position + Vector2(0, -18)) <= 20.0:
				if GameState.in_safe_room:
					enemy_projectiles.remove_at(i)
					continue
				if not player.is_invulnerable():
					GameState.apply_damage(int(pr["damage"]), player.global_position)
					var proj_inoc: float = GameState.get_balance("manna", "hit_inoculation_projectile", 10.0)
					GameState.add_infection(proj_inoc, player.global_position)
					var st: String = str(pr.get("status", ""))
					if st != "" and randf() < 0.65:
						GameState.apply_status(st, 7.0, player.global_position)
				else:
					EventBus.floating_text_requested.emit("ESQUIVOU!", player.global_position + Vector2(0, -52), Color(0.35, 0.95, 1.0))
				enemy_projectiles.remove_at(i)

	if not GameState.is_world_paused():
		var idx_b: int = 0
		while idx_b < pending_burst_shots.size():
			var shot: Dictionary = pending_burst_shots[idx_b]
			shot["delay"] = float(shot["delay"]) - delta
			if float(shot["delay"]) <= 0.0:
				pending_burst_shots.remove_at(idx_b)
				_execute_single_queued_bullet(shot)
			else:
				idx_b += 1

	if redraw_fx or not impact_effects.is_empty():
		fx_layer.queue_redraw()


func _update_locked_target() -> void:
	if locked_target != null and (not is_instance_valid(locked_target) or locked_target.hp <= 0):
		locked_target = null
	# R-01 (Ed's decision #2): drop lock if wall blocks LOS to the locked target
	if locked_target != null and player != null and not _has_line_of_sight(player.global_position, locked_target.global_position):
		locked_target = null
	if locked_target == null:
		locked_target = get_nearest_enemy_in_range(true)
	for node in get_tree().get_nodes_in_group("enemies"):
		var en: EnemyBase = node as EnemyBase
		if en != null:
			en.is_locked_target = (en == locked_target)


func cycle_locked_target() -> void:
	var enemies: Array[EnemyBase] = []
	for node in get_tree().get_nodes_in_group("enemies"):
		var en: EnemyBase = node as EnemyBase
		if en != null and en.hp > 0:
			enemies.append(en)
	if enemies.is_empty():
		locked_target = null
		return
	var cur_idx: int = enemies.find(locked_target)
	locked_target = enemies[(cur_idx + 1) % enemies.size()]
	_update_locked_target()
	AudioManager.play_sfx("atb_ready", -6.0, 0.08)
	EventBus.toast_message.emit("Mira travada: %s (%d/%d HP)" % [locked_target.enemy_name, locked_target.hp, locked_target.max_hp], Color(0.35, 0.95, 1.0))


func _update_nearby_interactable() -> void:
	if GameState.is_world_paused() or player.auto_walk_active:
		if not nearby_interactable.is_empty():
			nearby_interactable = {}
			EventBus.interaction_prompt_changed.emit(false, "")
		return

	# Re-arm door only after player leaves its rect (GUIA_JILL.md Section 9)
	if retrigger_blocked_door_id != "":
		var still_inside: bool = false
		for door_v in active_doors:
			var dd: Dictionary = door_v as Dictionary
			if str(dd.get("id", "")) == retrigger_blocked_door_id:
				var dr: Rect2 = _arr_to_rect2(dd.get("rect", []) as Array)
				if dr.grow(6.0).has_point(player.global_position):
					still_inside = true
				break
		if not still_inside:
			retrigger_blocked_door_id = ""

	var found: Dictionary = {}
	var best_dist: float = 9999.0

	# Pickups (logical pixels with optional interact_from & raio)
	var nearby_save_term_id: String = ""
	var nearby_workbench_id: String = ""
	for p in active_pickups:
		var pd: Dictionary = p as Dictionary
		if bool(pd.get("pendente", false)):
			continue
		var pkind: String = str(pd.get("kind", "supply"))
		# REV 1.1 (A25): Debug character switcher is hidden/inactive in campaign mode.
		if pkind == "char_switcher" and GameState.campaign_mode:
			continue
		# Adendo §1 & §4: Hidden key items & credentials emit zero prompt or highlight until authorized.
		if pkind == "key_item" and not GameState.is_item_visible_to_character(str(pd.get("key_item_id", ""))):
			continue
		if pkind == "credential" and not GameState.is_item_visible_to_character(str(pd.get("credential_id", ""))):
			continue
		if pkind == "felix_shipment_ref" and GameState.active_character_id != "felix":
			continue
		if pkind == "chase_obstacle":
			if not GameState.is_felix_chase_active() or bool(GameState.triggered_hazards.get(str(pd.get("id", "")), false)):
				continue
		var pos: Vector2 = _arr_to_vec2(pd.get("interact_from", pd.get("pos", [0, 0])) as Array)
		var radius: float = float(pd.get("raio", 36.0))
		var d: float = player.global_position.distance_to(pos)
		if d <= radius:
			if pkind == "save_terminal" or pkind == "save_point":
				nearby_save_term_id = str(pd.get("id", "save_point"))
			elif pkind == "workbench":
				nearby_workbench_id = str(pd.get("id", "t08_workbench"))
			if d < best_dist:
				best_dist = d
				found = {"type": "pickup", "data": pd}
	GameState.active_save_terminal_id = nearby_save_term_id
	GameState.active_workbench_station_id = nearby_workbench_id

	# Doors (logical pixel rects)
	for door in active_doors:
		var dd: Dictionary = door as Dictionary
		var did: String = str(dd.get("id", ""))
		if did == retrigger_blocked_door_id:
			continue
		var drect: Rect2 = _arr_to_rect2(dd.get("rect", []) as Array)
		if drect.grow(8.0).has_point(player.global_position):
			var d_center: float = player.global_position.distance_to(drect.get_center())
			if d_center < best_dist or found.is_empty():
				best_dist = d_center
				found = {"type": "door", "data": dd}

	# Survivor NPCs (stabilize D-00 with Veggie Extract, heal with Medkit, or escort follow/wait)
	for npc_v in get_tree().get_nodes_in_group("npcs"):
		var npc: SurvivorNPC = npc_v as SurvivorNPC
		if npc == null or not is_instance_valid(npc) or npc.hp <= 0:
			continue
		var nd: float = player.global_position.distance_to(npc.global_position)
		if nd <= 48.0 and nd < best_dist:
			var nlbl: String = ""
			var nact: String = "toggle_follow"
			if npc.bio_grade == "D-00" and not npc.stabilized and GameState.veggie_extracts > 0:
				nlbl = "Estabilizar %s (Extrato Vegetal)" % npc.display_name
				nact = "veggie_extract"
			elif npc.hp < npc.max_hp and GameState.medkits > 0:
				nlbl = "Curar %s (Medkit)" % npc.display_name
				nact = "medkit"
			elif not npc.escorted_to_safe:
				nlbl = ("Aguardar aqui (%s)" if npc.follow_player else "Chamar %s (Seguir)") % npc.display_name
				nact = "toggle_follow"
			else:
				continue
			best_dist = nd
			found = {
				"type": "npc",
				"data": {
					"id": "npc_%s_%s" % [npc.npc_id, nact],
					"npc_id": npc.npc_id,
					"npc_node": npc,
					"action": nact,
					"label": nlbl,
				},
			}

	var prev_id: String = str(nearby_interactable.get("data", {}).get("id", ""))
	var new_id: String = str(found.get("data", {}).get("id", ""))
	nearby_interactable = found
	if prev_id != new_id:
		if found.is_empty():
			EventBus.interaction_prompt_changed.emit(false, "")
		else:
			var data: Dictionary = found["data"] as Dictionary
			var lbl: String = str(data.get("label", "Interagir"))
			if found["type"] == "door":
				if bool(data.get("requires_keycard", false)) and not GameState.has_keycard:
					lbl = "TRANCADA (Precisa do Keycard)"
				elif _is_door_locked(data):
					lbl = str(data.get("label", "Porta Trancada"))
			EventBus.interaction_prompt_changed.emit(true, lbl)


## REV 1.1 (TM-01 / A19 / A20) + J09-01: Decoupled portal_id support + generic unlock_flag + legacy gala_south fallback.
func _is_door_locked(door_data: Dictionary) -> bool:
	var portal_id: String = str(door_data.get("portal_id", ""))
	if portal_id != "":
		return not GameState.can_pass_portal(portal_id)
	if not bool(door_data.get("locked", false)):
		return false
	var uflag: String = str(door_data.get("unlock_flag", ""))
	if uflag != "":
		if uflag == "gala_south_door_unlocked" and GameState.gala_south_door_unlocked:
			return false
		return not GameState.has_story_flag(uflag)
	return not GameState.gala_south_door_unlocked


func trigger_interact() -> void:
	if GameState.is_world_paused() or player.auto_walk_active or nearby_interactable.is_empty():
		return

	var itype: String = str(nearby_interactable["type"])
	var data: Dictionary = nearby_interactable["data"] as Dictionary

	if itype == "npc":
		var npc_var: Variant = data.get("npc_node")
		var npc: SurvivorNPC = (npc_var as SurvivorNPC) if is_instance_valid(npc_var) else null
		if npc == null or npc.hp <= 0:
			return
		var nact: String = str(data.get("action", "toggle_follow"))
		if nact == "veggie_extract":
			if GameState.use_veggie_extract_on_npc(npc.npc_id, npc.global_position):
				npc.sync_from_world_state()
		elif nact == "medkit":
			if GameState.use_medkit_on_npc(npc.npc_id, npc.global_position):
				npc.sync_from_world_state()
		else:
			npc.set_follow_player(not npc.follow_player)
		nearby_interactable = {}
		EventBus.interaction_prompt_changed.emit(false, "")
		return

	if itype == "pickup":
		var pid: String = str(data["id"])
		var kind: String = str(data.get("kind", "supply"))
		if kind == "char_switcher":
			if GameState.campaign_mode:
				return
			var ch: Dictionary = GameState.cycle_playable_character()
			player.apply_active_character()
			AudioManager.play_sfx("atb_ready", -2.5, 0.04)
			var cname: String = str(ch["name"])
			EventBus.floating_text_requested.emit("PERSONAGEM: %s" % cname.to_upper(), player.global_position + Vector2(0, -58), Color(1.0, 0.88, 0.28))
			EventBus.toast_message.emit("Testando personagem: %s (interaja novamente para trocar)" % cname, Color(1.0, 0.88, 0.3))
			return
		elif kind == "save_terminal" or kind == "save_point":
			# REV 1.1 (A01-A04): Strict Relógio de Ponto manual save — zero Safe Room benefits,
			# immediate-danger check outside Safe Rooms, and confirmation ONLY if write succeeded.
			var sres: Dictionary = GameState.save_game_at_terminal(pid, player.global_position, get_tree(), collision_img)
			if bool(sres.get("ok", false)):
				EventBus.floating_text_requested.emit("REGISTRO EFETUADO!", player.global_position + Vector2(0, -56), Color(0.35, 1.0, 0.8))
			else:
				var sreason: String = str(sres.get("reason", ""))
				if sreason == "immediate_danger" or sreason == "recent_damage":
					AudioManager.play_sfx("player_hurt", -6.0, 0.1)
					EventBus.floating_text_requested.emit("PERIGO IMEDIATO!", player.global_position + Vector2(0, -56), Color(1.0, 0.38, 0.28))
			return
		elif kind == "workbench":
			# REV 1.1 (TS-03 / A15-A17): T08 Security Central workbench presence & gate check.
			GameState.active_workbench_station_id = pid
			if not GameState.is_workbench_available():
				AudioManager.play_sfx("player_hurt", -6.0, 0.1)
				EventBus.toast_message.emit(GameState._workbench_locked_message(), Color(1.0, 0.55, 0.35))
				return
			var hud_node: Node = get_node_or_null("HUD")
			if hud_node != null and hud_node.has_node("InventoryMenu"):
				var inv_menu: Node = hud_node.get_node("InventoryMenu")
				if inv_menu.has_method("open_menu"):
					inv_menu.call("open_menu", "status")
			return
		elif kind == "dialogue":
			GameState.collected_pickups[pid] = true
			GameState.unlock_document(str(data.get("dialogue_id", pid)))
			active_pickups.erase(data)
			AudioManager.play_sfx("atb_ready", -4.0, 0.02)
			_trigger_dialogue_by_id(str(data.get("dialogue_id", "")))
		elif kind == "keycard":
			GameState.collected_pickups[pid] = true
			GameState.has_keycard = true
			GameState.grant_credential("legacy_evac_keycard")
			GameState.set_story_flag("corridor_keycard_obtained")
			active_pickups.erase(data)
			AudioManager.play_sfx("level_up", -2.5, 0.0)
			player.play_action_anim("collect", 1.65)
			EventBus.player_stats_changed.emit()
			EventBus.floating_text_requested.emit("KEYCARD OBTIDO!", player.global_position + Vector2(0, -56), Color(1.0, 0.88, 0.25))
			_trigger_dialogue_by_id(str(data.get("dialogue_id", "")))
		elif kind == "key_item":
			var ki_id: String = str(data.get("key_item_id", ""))
			if ki_id == "" or not GameState.is_item_visible_to_character(ki_id):
				return
			if ki_id == "equipment_manifest":
				var mres: Dictionary = GameState.collect_felix_equipment_manifest()
				if bool(mres.get("ok", false)):
					active_pickups.erase(data)
					AudioManager.play_sfx("level_up", -3.0, 0.0)
					player.play_action_anim("collect", 1.65)
					EventBus.toast_message.emit("Equipment Manifest recolhido (A01).", Color(1.0, 0.88, 0.3))
					if not GameState.seen_dialogues.has("felix_a01_manifest_collected"):
						GameState.seen_dialogues["felix_a01_manifest_collected"] = true
						_trigger_dialogue_by_id("felix_a01_manifest_collected")
				else:
					var mr: String = str(mres.get("reason", ""))
					if mr == "missing_a03_ref":
						EventBus.toast_message.emit("Conferir primeiro a referência de remessa no Financeiro (A03).", Color(0.85, 0.9, 1.0))
					return
			elif GameState.grant_key_item(ki_id):
				GameState.collected_pickups[pid] = true
				active_pickups.erase(data)
				AudioManager.play_sfx("level_up", -3.0, 0.0)
				player.play_action_anim("collect", 1.65)
				EventBus.toast_message.emit("Item-chave obtido: %s" % str(data.get("label", ki_id)), Color(1.0, 0.88, 0.3))
		elif kind == "felix_shipment_ref":
			var rres: Dictionary = GameState.inspect_felix_a03_shipment_reference()
			if bool(rres.get("ok", false)):
				AudioManager.play_sfx("atb_ready", -3.5, 0.02)
				EventBus.toast_message.emit("Referência de remessa %s anotada (Financeiro A03)." % str(rres.get("ref_code", "EM-17")), Color(1.0, 0.88, 0.32))
				if not GameState.seen_dialogues.has("felix_a03_shipment_ref"):
					GameState.seen_dialogues["felix_a03_shipment_ref"] = true
					_trigger_dialogue_by_id("felix_a03_shipment_ref")
			return
		elif kind == "chase_obstacle":
			var dsec: float = float(data.get("delay_sec", 3.5))
			var ores: Dictionary = GameState.trigger_chase_obstacle(pid, dsec)
			if bool(ores.get("ok", false)):
				AudioManager.play_sfx("tactical_open", -2.0, 0.08)
				EventBus.screen_shake_requested.emit(4.5, 0.16)
				for node in get_tree().get_nodes_in_group("enemies"):
					var en: EnemyBase = node as EnemyBase
					if en != null and is_instance_valid(en) and en.enemy_key == GameState.PURSUER_ENEMY_ID:
						en.apply_stun_knockdown(dsec, Vector2.ZERO, "ATRASADO!")
				EventBus.floating_text_requested.emit("PERSEGUIDOR ATRASADO (%.1fs)!" % dsec, player.global_position + Vector2(0, -56), Color(1.0, 0.78, 0.25))
				EventBus.toast_message.emit("Obstáculo acionado! O Perseguidor foi atrasado por %.1fs." % dsec, Color(1.0, 0.82, 0.3))
			return
		elif kind == "generator_console":
			if GameState.is_power_extended():
				EventBus.toast_message.emit("Energia ampliada já está ativa (A04, T08 e TVs energizados).", Color(0.45, 0.92, 1.0))
				return
			if GameState.activate_power_extended():
				AudioManager.play_sfx("level_up", -2.0, 0.0)
				EventBus.floating_text_requested.emit("ENERGIA AMPLIADA ATIVA!", player.global_position + Vector2(0, -56), Color(1.0, 0.88, 0.25))
				EventBus.toast_message.emit("Geradores reativados! A04, T08 e TVs energizados (EL01 e saídas permanecem selados).", Color(0.4, 1.0, 0.72))
			else:
				AudioManager.play_sfx("player_hurt", -6.0, 0.1)
				EventBus.toast_message.emit("Ameaça ativa na sala dos geradores! Derrote o chefe antes de reativar.", Color(1.0, 0.5, 0.3))
			return
		elif kind == "t14_terminal":
			var tres: Dictionary = GameState.issue_t08_t14_release_command()
			if bool(tres.get("ok", false)):
				AudioManager.play_sfx("atb_ready", -2.5, 0.0)
				EventBus.toast_message.emit("Terminal T08: trava da Oficina de Manutenção (T14) liberada!", Color(0.4, 1.0, 0.72))
			else:
				AudioManager.play_sfx("player_hurt", -6.0, 0.1)
				EventBus.toast_message.emit("Terminal T08 sem energia ampliada! Reative os geradores em B04.", Color(1.0, 0.55, 0.35))
			return
		elif kind == "camera_console":
			var feed: Dictionary = GameState.inspect_t08_b01_camera_feed()
			if bool(feed.get("online", false)):
				AudioManager.play_sfx("atb_ready", -3.0, 0.0)
				var alive_n: int = int(feed.get("alive_count", 0))
				var dead_n: int = (feed.get("dead_enemy_ids", []) as Array).size()
				if bool(feed.get("rescue_event_triggered", false)):
					EventBus.toast_message.emit("CFTV B01 ONLINE: Felix encurralado no subsolo (%d ameaça(s))! Objetivo: Save Felix." % alive_n, Color(1.0, 0.85, 0.28))
				else:
					EventBus.toast_message.emit("CFTV B01 ONLINE: %d ameaça(s) ativa(s), %d abatida(s). Rede externa offline." % [alive_n, dead_n], Color(0.45, 0.92, 1.0))
			else:
				AudioManager.play_sfx("player_hurt", -6.0, 0.1)
				EventBus.toast_message.emit("Monitores CFTV offline: exige energia ampliada (geradores B04).", Color(1.0, 0.55, 0.35))
			return
		elif kind == "credential":
			var cred_id: String = str(data.get("credential_id", ""))
			if cred_id == "" or not GameState.is_item_visible_to_character(cred_id):
				return
			var granted_ok: bool = false
			if cred_id == "service_access_card":
				granted_ok = GameState.collect_service_access_card(GameState.active_character_id)
			else:
				granted_ok = GameState.grant_credential(cred_id)
			if granted_ok:
				GameState.collected_pickups[pid] = true
				active_pickups.erase(data)
				AudioManager.play_sfx("level_up", -2.5, 0.0)
				player.play_action_anim("collect", 1.65)
				if cred_id == "service_access_card":
					EventBus.toast_message.emit("Cartão de Acesso de Serviço recolhido (T09–X06 / T16–X06).", Color(1.0, 0.88, 0.28))
					_trigger_dialogue_by_id("doc_service_access_card_pickup")
				else:
					EventBus.toast_message.emit("Credencial obtida: %s" % str(data.get("label", cred_id)), Color(1.0, 0.88, 0.28))
		elif kind == "key_cabinet":
			var kres: Dictionary = GameState.claim_a04_meeting_room_key()
			if bool(kres.get("ok", false)):
				GameState.collected_pickups[pid] = true
				active_pickups.erase(data)
				AudioManager.play_sfx("level_up", -2.5, 0.0)
				player.play_action_anim("collect", 1.65)
				EventBus.toast_message.emit("Meeting Room Key (P13) obtida no armário de A04!", Color(1.0, 0.88, 0.28))
			else:
				AudioManager.play_sfx("player_hurt", -6.0, 0.1)
				var kr: String = str(kres.get("reason", ""))
				if kr == "already_collected":
					EventBus.toast_message.emit("O armário de chaves de A04 já está vazio.", Color(0.75, 0.85, 0.95))
				else:
					EventBus.toast_message.emit("Armário de chaves A04 bloqueado: exige energia ampliada (B04).", Color(1.0, 0.55, 0.35))
				return
		elif kind == "tv_monitor":
			if not GameState.is_power_extended():
				AudioManager.play_sfx("player_hurt", -6.0, 0.1)
				EventBus.toast_message.emit("Televisor sem energia elétrica (reative os geradores em B04).", Color(1.0, 0.55, 0.35))
				return
			AudioManager.play_sfx("atb_ready", -4.0, 0.02)
			_trigger_dialogue_by_id("a04_tv_broadcast")
			return
		elif kind == "piercing_unlock":
			var pures: Dictionary = GameState.unlock_piercing_after_t14()
			if bool(pures.get("ok", false)):
				GameState.collected_pickups[pid] = true
				active_pickups.erase(data)
				AudioManager.play_sfx("level_up", -2.5, 0.0)
				player.play_action_anim("collect", 1.65)
				EventBus.toast_message.emit("Kit Perfurante (T14) obtido: +12x 9mm Spartan & Piercing disponível!", Color(0.45, 0.95, 1.0))
			else:
				AudioManager.play_sfx("player_hurt", -6.0, 0.1)
				EventBus.toast_message.emit("Kit Perfurante indisponível.", Color(1.0, 0.55, 0.35))
				return
		elif kind == "arsenal_cabinet":
			var ares: Dictionary = GameState.claim_t09_arsenal_reward()
			if bool(ares.get("ok", false)):
				GameState.collected_pickups[pid] = true
				active_pickups.erase(data)
				AudioManager.play_sfx("level_up", -2.0, 0.0)
				player.play_action_anim("collect", 1.65)
				EventBus.toast_message.emit("Compartimento T09 aberto! Pistola Secundária 9mm [PROTO B] adicionada ao arsenal.", Color(1.0, 0.85, 0.28))
			else:
				AudioManager.play_sfx("player_hurt", -6.0, 0.1)
				var ar: String = str(ares.get("reason", ""))
				if ar == "already_claimed":
					EventBus.toast_message.emit("Compartimento do arsenal T09 já foi aberto.", Color(0.75, 0.85, 0.95))
				else:
					EventBus.toast_message.emit("Atuador avariado: exige Emergency Crank (B06) + Mechanical Adapter (T14) + Security Cabinet Key (P13).", Color(1.0, 0.55, 0.35))
				return
		elif kind == "agatha_dest_choice":
			var target_sr: String = str(data.get("target_safe_room", ""))
			var dres: Dictionary = GameState.set_agatha_intended_destination(target_sr)
			if bool(dres.get("ok", false)):
				AudioManager.play_sfx("atb_ready", -3.0, 0.0)
				var sr_lbl: String = "S01 (1st Floor)" if target_sr == "s01_sensory" else "S02 (2nd Floor)"
				EventBus.toast_message.emit("Destino pretendido de Agatha definido: %s. Use o elevador EL01 em A09 para descer." % sr_lbl, Color(0.4, 1.0, 0.78))
			else:
				AudioManager.play_sfx("player_hurt", -6.0, 0.1)
				EventBus.toast_message.emit("Não é possível alterar o destino de Agatha agora.", Color(1.0, 0.55, 0.35))
			return
		elif kind == "el01_console":
			var target_fl: String = str(data.get("target_floor", ""))
			var eres: Dictionary = GameState.execute_el01_trip(target_fl)
			if bool(eres.get("ok", false)):
				AudioManager.play_sfx("tactical_open", -2.5, 0.0)
				var dest_room: String = str(eres.get("target_room", ""))
				var arr_dlg: String = str(eres.get("arrival_dialogue_id", ""))
				if dest_room != "":
					load_room(dest_room, "vindo_de_el01")
					if arr_dlg != "" and not GameState.seen_dialogues.has(arr_dlg):
						GameState.seen_dialogues[arr_dlg] = true
						call_deferred("_trigger_dialogue_by_id", arr_dlg)
			else:
				AudioManager.play_sfx("player_hurt", -6.0, 0.1)
				EventBus.toast_message.emit("EL01 indisponível: exige energia ampliada (B04) e Cartão Administrativo de Agatha (paradas: 1st/2nd/3rd Floor).", Color(1.0, 0.55, 0.35))
			return
		elif kind == "biofilm_inert":
			EventBus.toast_message.emit("Massa inerte de biofilme pálido. Sem reação nem movimento.", Color(0.76, 0.85, 0.72))
			return
		elif kind == "scene93_cutoff":
			GameState.trigger_v09_scene93_cutoff()
			AudioManager.play_sfx("atb_ready", -3.0, 0.0)
			_trigger_dialogue_by_id("an06_scene93_cutoff_dialogue")
			return
		elif kind == "celestial_order":
			if GameState.is_celestial_order_solved():
				EventBus.toast_message.emit("Compartimento A01 aberto (The Celestial Order já resolvido).", Color(0.45, 0.92, 1.0))
				return
			if celestial_panel != null and celestial_panel.has_method("open_panel"):
				celestial_panel.call("open_panel")
			return
		elif kind == "s02_purge_console":
			var pres_s02: Dictionary = GameState.interact_s02_purge_station(player.global_position)
			if not bool(pres_s02.get("ok", false)):
				AudioManager.play_sfx("player_hurt", -6.0, 0.1)
				var s02r: String = str(pres_s02.get("reason", ""))
				if s02r == "purge_milestone_missing":
					EventBus.toast_message.emit("Estação de Purga (S02) ainda indisponível: exige marco administrativo (A01).", Color(1.0, 0.55, 0.35))
			return
		elif kind == "supply":
			GameState.collected_pickups[pid] = true
			active_pickups.erase(data)
			var parts: PackedStringArray = PackedStringArray()
			if data.has("medkits_s"):
				GameState.add_medkit_tier("s", int(data["medkits_s"]))
				parts.append("+%d Medkit S" % int(data["medkits_s"]))
			if data.has("medkits_m"):
				GameState.add_medkit_tier("m", int(data["medkits_m"]))
				parts.append("+%d Medkit M" % int(data["medkits_m"]))
			if data.has("medkits_l"):
				GameState.add_medkit_tier("l", int(data["medkits_l"]))
				parts.append("+%d Medkit L" % int(data["medkits_l"]))
			if data.has("medkits"):
				GameState.add_medkit_tier("s", int(data["medkits"]))
				parts.append("+%d Medkit S" % int(data["medkits"]))
			if data.has("battery_cells"):
				GameState.battery_cells += int(data["battery_cells"])
				parts.append("+%d Célula BAT" % int(data["battery_cells"]))
			if data.has("veggie_extracts"):
				GameState.veggie_extracts += int(data["veggie_extracts"])
				parts.append("+%d Extrato Vegetal" % int(data["veggie_extracts"]))
			if data.has("purge_cartridges"):
				GameState.purge_cartridges += int(data["purge_cartridges"])
				parts.append("+%d Cartucho Purga" % int(data["purge_cartridges"]))
			if data.has("tools"):
				GameState.tools += int(data["tools"])
				parts.append("+%d Kit de Armeiro" % int(data["tools"]))
			if data.has("super_tools"):
				GameState.super_tools += int(data["super_tools"])
				parts.append("+%d Kit de Precisão" % int(data["super_tools"]))
			if data.has("ammo_type"):
				var atype: String = str(data["ammo_type"])
				var aamt: int = int(data.get("ammo_amount", 12))
				var aname: String = GameState.add_ammo(atype, aamt)
				parts.append("+%d %s" % [aamt, aname])
			elif data.has("ammo_caliber"):
				var cal: String = str(data["ammo_caliber"])
				var amt: int = int(data["ammo_amount"])
				var aname2: String = GameState.add_ammo(cal, amt)
				parts.append("+%d %s" % [amt, aname2])
			AudioManager.play_sfx("heal", -4.0, 0.05)
			player.play_action_anim("collect", 1.65)
			EventBus.player_stats_changed.emit()
			EventBus.toast_message.emit("Coletado: %s" % ", ".join(parts), Color(0.4, 1.0, 0.65))
		nearby_interactable = {}
		EventBus.interaction_prompt_changed.emit(false, "")

	elif itype == "door":
		var door_portal_id: String = str(data.get("portal_id", ""))
		if door_portal_id != "":
			var pres: Dictionary = GameState.attempt_unlock_portal(door_portal_id)
			if not bool(pres.get("allowed", false)):
				AudioManager.play_sfx("player_hurt", -6.0, 0.1)
				var pmsg: String = str(data.get("locked_message", "Esta porta está trancada."))
				EventBus.toast_message.emit(pmsg, Color(1.0, 0.55, 0.35))
				return
		elif _is_door_locked(data):
			AudioManager.play_sfx("player_hurt", -6.0, 0.1)
			var msg: String = str(data.get("locked_message", "Esta porta está trancada."))
			EventBus.toast_message.emit(msg, Color(1.0, 0.55, 0.35))
			return
		if bool(data.get("sealed", false)):
			AudioManager.play_sfx("player_hurt", -6.0, 0.1)
			EventBus.toast_message.emit("Portas de evacuação seladas pelo sistema de contenção!", Color(1.0, 0.45, 0.35))
			return
		if GameState.current_room_id == "main_hall" and not GameState.is_enemy_defeated("cf_main_hall_alpha_01"):
			AudioManager.play_sfx("player_hurt", -6.0, 0.1)
			EventBus.toast_message.emit("LOCKDOWN ATIVO! Derrote o Mutante Alfa para destrancar a saída!", Color(1.0, 0.35, 0.35))
			return
		if bool(data.get("requires_keycard", false)) and not GameState.has_keycard:
			AudioManager.play_sfx("player_hurt", -6.0, 0.1)
			EventBus.toast_message.emit("Porta selada! Encontre o Keycard de Evacuação no Corredor Leste.", Color(1.0, 0.45, 0.35))
			return
		var target_room_v: Variant = data.get("target_room", null)
		if target_room_v == null or str(target_room_v) == "":
			return
		if player.action_anim == "open_door":
			return
		AudioManager.play_sfx("tactical_open", -3.0, 0.04)
		var target_room: String = str(target_room_v)
		var target_spawn_name: String = str(data.get("target_spawn", "padrao"))
		var drect: Rect2 = _arr_to_rect2(data.get("rect", []) as Array)
		var explicit_dir: String = str(data.get("dir", "")).to_lower()
		var door_dir: Vector2 = Vector2.UP
		match explicit_dir:
			"up", "cima", "n", "north":
				door_dir = Vector2.UP
			"down", "baixo", "s", "south":
				door_dir = Vector2.DOWN
			"left", "esquerda", "w", "west":
				door_dir = Vector2.LEFT
			"right", "direita", "e", "east":
				door_dir = Vector2.RIGHT
			_:
				if drect.size.length_squared() > 1.0:
					var dc: Vector2 = drect.get_center()
					if drect.size.x >= drect.size.y:
						door_dir = Vector2.UP if dc.y < room_size.y * 0.5 else Vector2.DOWN
					else:
						door_dir = Vector2.LEFT if dc.x < room_size.x * 0.5 else Vector2.RIGHT
		nearby_interactable = {}
		EventBus.interaction_prompt_changed.emit(false, "")
		player.start_open_door(door_dir, {
			"target_room": target_room,
			"target_spawn": target_spawn_name,
		}, 1.55)


func _on_player_open_door_finished(payload: Dictionary) -> void:
	var target_room: String = str(payload.get("target_room", ""))
	if target_room == "":
		return
	var target_spawn_name: String = str(payload.get("target_spawn", "padrao"))
	load_room(target_room, target_spawn_name)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey:
		var kev: InputEventKey = event as InputEventKey
		if kev.pressed and not kev.echo and kev.keycode == KEY_F3:
			debug_draw_enabled = not debug_draw_enabled
			EventBus.toast_message.emit("MODO DEBUG (F3): %s" % ("LIGADO" if debug_draw_enabled else "DESLIGADO"), Color(0.4, 1.0, 0.8))
			fx_layer.queue_redraw()
			get_viewport().set_input_as_handled()
			return
		if kev.pressed and not kev.echo and not GameState.is_world_paused() and not player.auto_walk_active and player.action_anim != "open_door":
			if kev.keycode == KEY_F:
				execute_attachment_action()
				get_viewport().set_input_as_handled()
				return
			elif kev.keycode == KEY_V:
				GameState.cycle_equipped_ammo_type()
				get_viewport().set_input_as_handled()
				return
			elif kev.keycode == KEY_TAB:
				cycle_locked_target()
				get_viewport().set_input_as_handled()
				return

	if GameState.is_game_over or GameState.is_victory or GameState.is_dialogue_open or GameState.is_menu_open or player.auto_walk_active or player.action_anim == "open_door":
		return

	if event.is_action_pressed("reload"):
		GameState.reload_equipped_weapon(false)
		get_viewport().set_input_as_handled()
		return

	if event.is_action_pressed("interact"):
		trigger_interact()
		get_viewport().set_input_as_handled()
		return

	if event.is_action_pressed("fire_weapon"):
		if GameState.dialogue_close_grace_timer <= 0.0:
			execute_quick_tactical_fire()
		get_viewport().set_input_as_handled()
		return

	if event.is_action_pressed("cryo_self"):
		cast_cryo_self()
		get_viewport().set_input_as_handled()
		return

	if event.is_action_pressed("cryo_shock"):
		cast_cryo_shock()
		get_viewport().set_input_as_handled()
		return

	if event.is_action_pressed("veggie_extract"):
		GameState.use_veggie_extract(player.global_position)
		get_viewport().set_input_as_handled()
		return

	# Clicking/tapping directly on an enemy or environmental hazard fires in real-time
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if GameState.dialogue_close_grace_timer > 0.0:
			return
		var world_pos: Vector2 = get_global_mouse_position()
		var hz: Dictionary = _find_hazard_near_point(world_pos, 46.0)
		if not hz.is_empty():
			shoot_hazard(hz)
			get_viewport().set_input_as_handled()
			return
		var target: EnemyBase = _find_enemy_near_point(world_pos, 58.0)
		if target != null:
			locked_target = target
			_update_locked_target()
			execute_weapon_attack_on(target)
			get_viewport().set_input_as_handled()


func _find_enemy_near_point(world_pos: Vector2, pick_radius: float) -> EnemyBase:
	var best: EnemyBase = null
	var best_dist: float = pick_radius
	for node in get_tree().get_nodes_in_group("enemies"):
		var en: EnemyBase = node as EnemyBase
		if en == null:
			continue
		var d: float = en.global_position.distance_to(world_pos)
		if d < best_dist:
			best_dist = d
			best = en
	return best


func _find_hazard_near_point(world_pos: Vector2, pick_radius: float) -> Dictionary:
	var best: Dictionary = {}
	var best_dist: float = pick_radius
	for hz in active_hazards:
		if bool(hz.get("triggered", false)):
			continue
		var hpos: Vector2 = hz.get("pos", Vector2.ZERO) as Vector2
		var d: float = hpos.distance_to(world_pos)
		if d < best_dist:
			best_dist = d
			best = hz
	return best


func shoot_hazard(hz: Dictionary, _from_anim: bool = false, flinch_shot: bool = false) -> void:
	if hz.is_empty() or bool(hz.get("triggered", false)):
		return
	if GameState.is_reloading:
		if not _from_anim:
			EventBus.toast_message.emit("Aguarde a recarga terminar (%.1fs)!" % GameState.reload_timer, Color(1.0, 0.75, 0.3))
		return
	if not _from_anim and GameState.weapon_cooldown > 0.02:
		return

	var weapon: WeaponData = GameState.get_equipped_weapon()
	var hpos: Vector2 = hz.get("pos", Vector2.ZERO) as Vector2
	var shot_dir: Vector2 = (hpos - player.global_position).normalized()
	if shot_dir.length_squared() > 0.01:
		player.facing_dir = shot_dir
		player.dir8 = player._vec_to_dir8(shot_dir)

	if not _has_line_of_sight(player.global_position, hpos):
		if not _from_anim:
			EventBus.floating_text_requested.emit("SEM LINHA DE TIRO", player.global_position + Vector2(0, -64), Color(1.0, 0.7, 0.35))
		return

	if weapon.is_melee:
		EventBus.toast_message.emit("Use uma arma de fogo para detonar %s à distância!" % str(hz.get("label", "o perigo")), Color(1.0, 0.78, 0.3))
		return
	if weapon.mag_current <= 0:
		if not _from_anim:
			GameState.reload_equipped_weapon(false)
		return

	if not _from_anim and player.has_ranged_anim_for(weapon.id):
		if player.action_anim == "shoot" and not player.ranged_shot_fired:
			return
		GameState.start_weapon_cooldown(weapon)
		var shoot_spd: float = lerpf(1.0, 1.35, GameState.get_weapon_familiarity(weapon))
		var hctx: AttackContext = AttackContext.for_hazard(weapon, hz, shot_dir, _room_generation)
		player.start_ranged_shot(shot_dir, hctx.to_payload(), shoot_spd)
		return

	# BC-015: resolve accuracy & flinch deflection identically to enemy shots
	var hdist: float = GameState.get_perspective_distance(player.global_position, hpos, player.y_scale_movimento)
	var max_r: float = GameState.get_current_range_px()
	var h_hit: float = GameState.compute_hit_chance(weapon, hdist)
	if flinch_shot:
		h_hit *= GameState.get_balance("flinch_shot", "hit_chance_mult", 0.25)
	var darkness_miss: bool = GameState.darkness_timer > 0.0 and randf() < 0.35
	if darkness_miss or h_hit <= 0.0 or randf() > h_hit:
		GameState.consume_mag_ammo(1)
		AudioManager.play_weapon_sfx(weapon.id, false)
		var ammo_info_h: Dictionary = BioDatabase.get_ammo_info(weapon.loaded_ammo_type)
		var ammo_col_h: Color = ammo_info_h.get("color", Color(1.0, 0.92, 0.55, 1.0)) as Color
		_spawn_miss_impact(shot_dir, hpos, maxf(max_r * 1.45, hdist + 90.0), ammo_col_h, flinch_shot)
		GameState.record_weapon_fire(weapon)
		GameState.focus_charge = 25.0 if weapon.perks.has("quickdraw") else 10.0
		GameState.start_weapon_cooldown(weapon)
		return

	# Consume 1 bullet and resolve physical interception along the line to the hazard
	GameState.consume_mag_ammo(1)
	GameState.focus_charge = 25.0 if weapon.perks.has("quickdraw") else 10.0
	GameState.start_weapon_cooldown(weapon)
	AudioManager.play_weapon_sfx(weapon.id, false)

	var ammo_info_ok: Dictionary = BioDatabase.get_ammo_info(weapon.loaded_ammo_type)
	var ammo_pierce_h: bool = bool(ammo_info_ok.get("pierce_line", false))
	var has_overpen_h: bool = weapon.perks.has("overpen")
	var can_pierce_h: bool = ammo_pierce_h or has_overpen_h
	var pierce_extra_h: int = 3 if (ammo_pierce_h and has_overpen_h) else (2 if has_overpen_h else 1)
	var p_first: float = GameState.get_balance("ballistics", "pierce_falloff_first", 0.72)
	var p_step: float = GameState.get_balance("ballistics", "pierce_falloff_step", 0.85)
	var p_min: float = GameState.get_balance("ballistics", "pierce_falloff_min", 0.25)
	var body_r: float = GameState.get_balance("ballistics", "body_intercept_radius_px", 22.0)
	var hz_r: float = GameState.get_balance("ballistics", "hazard_intercept_radius_px", 22.0)

	var kind: String = str(hz.get("kind", "gas_cylinder"))
	if kind != "chandelier":
		var raw_hdist: float = player.global_position.distance_to(hpos)
		var trace_dist: float = maxf(raw_hdist + (70.0 if can_pierce_h else 12.0), max_r + 30.0)
		var line_hits: Array[Dictionary] = CombatResolver.trace_bullet_line(
			collision_img, player.global_position, shot_dir, trace_dist,
			get_tree().get_nodes_in_group("enemies"), active_hazards,
			can_pierce_h, pierce_extra_h, p_first, p_step, p_min, body_r, hz_r, null,
			get_tree().get_nodes_in_group("npcs")
		)
		if not line_hits.is_empty():
			var flinch_mult_h: float = GameState.get_balance("flinch_shot", "dmg_mult", 0.70) if flinch_shot else 1.0
			var heat_mult_h: float = 1.22 if weapon.perks.has("heat") else 1.0
			var raw_weapon_base: float = float(GameState.get_total_attack()) * 1.45 * float(ammo_info_ok.get("dmg_mult", 1.0)) * heat_mult_h * flinch_mult_h
			var farthest_h_pos: Vector2 = hpos
			for lh in line_hits:
				var h_idx: int = int(lh["hit_index"])
				var lpos: Vector2 = lh["pos"] as Vector2
				farthest_h_pos = lpos
				var lkind: String = str(lh["kind"])
				if lkind == "enemy":
					var hit_en: EnemyBase = lh["enemy"] as EnemyBase
					if is_instance_valid(hit_en) and hit_en.hp > 0:
						# C4-B02 / T4-05: compute attenuation, back-attack & flinch on the ACTUAL intercepted body
						var en_dist: float = GameState.get_perspective_distance(player.global_position, hit_en.global_position, player.y_scale_movimento)
						var en_in_r: bool = en_dist <= max_r
						var en_falloff: float = CombatResolver.compute_pe2_attenuation(en_dist, max_r)
						var en_back: bool = shot_dir.dot(hit_en.get_facing_vector()) > 0.38
						var en_dmg_hit: int = maxi(1, int(round(raw_weapon_base * en_falloff * (1.35 if en_back else 1.0) * float(lh["dmg_mult"]))))
						var tag_h: String = " [PERFUROU]" if h_idx > 0 else (" [DESVIO]" if flinch_shot else (" [COSTAS +35%]" if en_back else ""))
						hit_en.take_damage(en_dmg_hit, false, "body", false, h_idx == 0 and en_in_r, tag_h, en_in_r)
				elif lkind == "ally":
					var hit_al: Node = lh["ally"] as Node
					if is_instance_valid(hit_al) and hit_al.has_method("take_friendly_or_hostile_damage"):
						var al_dist: float = GameState.get_perspective_distance(player.global_position, (hit_al as Node2D).global_position, player.y_scale_movimento)
						var al_falloff: float = CombatResolver.compute_pe2_attenuation(al_dist, max_r)
						var al_dmg: int = maxi(1, int(round(raw_weapon_base * al_falloff * float(lh["dmg_mult"]))))
						hit_al.call("take_friendly_or_hostile_damage", al_dmg, "friendly_fire", 0.0)
				else:
					var hit_hz: Dictionary = lh["hazard"] as Dictionary
					_detonate_hazard(hit_hz, weapon.id, h_idx > 0, false)
			tracer_lines.append({
				"from": player.global_position + Vector2(0, -24),
				"to": farthest_h_pos + Vector2(0, -18),
				"color": ammo_info_ok.get("color", Color(1.0, 0.92, 0.55, 1.0)) as Color,
				"width": 2.6,
				"ttl": 0.16,
			})
			GameState.record_weapon_fire(weapon)
			fx_layer.queue_redraw()
			return

	_detonate_hazard(hz, weapon.id, false, true)
	GameState.record_weapon_fire(weapon)
	fx_layer.queue_redraw()


func _detonate_hazard(hz: Dictionary, _weapon_id: String, via_pierce: bool = false, emit_tracer: bool = true) -> void:
	if bool(hz.get("triggered", false)):
		return
	hz["triggered"] = true
	var hid: String = str(hz.get("id", ""))
	if hid != "":
		GameState.triggered_hazards[hid] = true

	var hpos: Vector2 = hz.get("pos", Vector2.ZERO) as Vector2
	var kind: String = str(hz.get("kind", "gas_cylinder"))
	var rad: float = float(hz.get("radius", 110.0))
	var en_dmg: int = int(hz.get("enemy_dmg", 140))
	var pl_dmg: int = int(hz.get("player_dmg", 95))
	var burst_col: Color = Color(1.0, 0.48, 0.14, 1.0)
	var event_title: String = "EXPLOSÃO DE GÁS!"
	if kind == "chandelier":
		burst_col = Color(0.95, 0.88, 0.55, 1.0)
		event_title = "LUSTRE DESABOU!"
	elif kind == "electric_panel":
		burst_col = Color(0.35, 0.92, 1.0, 1.0)
		event_title = "CURTO-CIRCUITO!"

	EventBus.screen_shake_requested.emit(9.5, 0.32)
	if emit_tracer:
		tracer_lines.append({
			"from": player.global_position + Vector2(0, -24),
			"to": hpos,
			"color": Color(1.0, 0.92, 0.55, 1.0),
			"width": 2.6,
			"ttl": 0.16,
		})
	# Radial blast lines for immediate visual impact
	for i in range(10):
		var ang: float = (TAU / 10.0) * float(i)
		tracer_lines.append({
			"from": hpos,
			"to": hpos + Vector2(cos(ang), sin(ang)) * rad * 0.78,
			"color": burst_col,
			"width": 3.4,
			"ttl": 0.24,
		})

	var hit_enemies: int = 0
	for node in get_tree().get_nodes_in_group("enemies"):
		var en: EnemyBase = node as EnemyBase
		if en == null or en.hp <= 0:
			continue
		var d: float = GameState.get_perspective_distance(hpos, en.global_position, player.y_scale_movimento)
		if d <= rad:
			hit_enemies += 1
			var push_dir: Vector2 = (en.global_position - hpos).normalized()
			if push_dir.length_squared() < 0.01:
				push_dir = Vector2.DOWN
			if kind == "gas_cylinder":
				en.apply_burn(6.0)
				en.apply_stun_knockdown(1.5, push_dir * 185.0, "QUEIMADURA!")
			elif kind == "chandelier":
				en.apply_stun_knockdown(2.2, push_dir * 140.0, "ESMAGADO!")
			elif kind == "electric_panel":
				var stun_s: float = float(hz.get("stun_sec", 2.8))
				en.apply_stun_knockdown(stun_s, push_dir * 95.0, "ELETROCUTADO!")
			en.take_damage(en_dmg, true, "body", false, true, " [AMBIENTAL]")

	# Bloco 3 / Ed #1: Environmental hazards also damage allied SurvivorNPCs inside blast radius
	for npc_n in get_tree().get_nodes_in_group("npcs"):
		if npc_n is Node2D and npc_n.has_method("take_friendly_or_hostile_damage"):
			var nd_hz: float = GameState.get_perspective_distance(hpos, (npc_n as Node2D).global_position, player.y_scale_movimento)
			if nd_hz <= rad:
				var npc_hz_dmg: int = maxi(1, int(round(float(pl_dmg) * 0.85)))
				npc_n.call("take_friendly_or_hostile_damage", npc_hz_dmg, "hazard", 0.0)

	# Dual-Risk: Elisabeth ALSO takes heavy damage if standing inside the blast radius (unless invulnerable)!
	var pl_dist: float = GameState.get_perspective_distance(hpos, player.global_position, player.y_scale_movimento)
	var hit_player: bool = pl_dist <= rad and not player.is_invulnerable()
	if hit_player:
		GameState.apply_damage(pl_dmg, player.global_position)
		EventBus.floating_text_requested.emit("PERIGO AMBIENTAL! -%d HP" % pl_dmg, player.global_position + Vector2(0, -64), Color(1.0, 0.28, 0.22))

	var title_out: String = (event_title + " [PERFUROU]") if via_pierce else event_title
	EventBus.floating_text_requested.emit(title_out, hpos + Vector2(0, -44), burst_col)
	var summary_msg: String = "%s (%d ameaça(s) atingida(s))" % [title_out, hit_enemies]
	if hit_player:
		summary_msg += " — Elisabeth sofreu -%d HP!" % pl_dmg
	EventBus.toast_message.emit(summary_msg, burst_col)
	fx_layer.queue_redraw()



func get_nearest_enemy_in_range(require_los: bool = true) -> EnemyBase:
	if player == null:
		return null
	return CombatResolver.find_nearest_enemy(
		collision_img, player.global_position, player.y_scale_movimento,
		get_tree().get_nodes_in_group("enemies"), require_los
	)


func execute_quick_tactical_fire() -> void:
	if GameState.is_dialogue_open or GameState.is_menu_open or GameState.is_game_over or GameState.is_victory or GameState.dialogue_close_grace_timer > 0.0:
		return
	if not GameState.can_use_firearms():
		EventBus.toast_message.emit("Felix não porta armas de fogo neste segmento.", Color(0.82, 0.88, 0.96))
		return
	_update_locked_target()
	var target: EnemyBase = locked_target if (locked_target != null and is_instance_valid(locked_target) and locked_target.hp > 0) else get_nearest_enemy_in_range(true)
	if target == null:
		if get_nearest_enemy_in_range(false) != null:
			EventBus.floating_text_requested.emit("SEM LINHA DE TIRO", player.global_position + Vector2(0, -64), Color(1.0, 0.7, 0.35))
		else:
			EventBus.toast_message.emit("Nenhuma ameaça na sala!", Color(1.0, 0.72, 0.3))
		return
	locked_target = target
	_update_locked_target()
	execute_weapon_attack_on(target)


func execute_attachment_action() -> void:
	if GameState.is_world_paused() or player.auto_walk_active:
		return
	if not GameState.can_use_firearms():
		return
	if GameState.attachment_cooldown > 0.01:
		EventBus.toast_message.emit("Acessório recarregando (%.1fs)..." % GameState.attachment_cooldown, Color(1.0, 0.72, 0.3))
		return

	var w: WeaponData = GameState.get_equipped_weapon()
	if not w.supports_attachment or w.attachment_id == "":
		EventBus.toast_message.emit("%s não possui trilho para acessório físico!" % w.display_name, Color(1.0, 0.72, 0.3))
		return
	var att_id: String = w.attachment_id
	var att_info: Dictionary = BioDatabase.get_attachment_info(att_id)
	var cd: float = float(att_info.get("cooldown", 3.0))

	_update_locked_target()
	var target: EnemyBase = locked_target if (locked_target != null and is_instance_valid(locked_target)) else get_nearest_enemy_in_range()
	var aim_dir: Vector2 = (target.global_position - player.global_position).normalized() if target != null else player.facing_dir
	if aim_dir.length_squared() < 0.01:
		aim_dir = Vector2.DOWN
	player.facing_dir = aim_dir
	player.dir8 = player._vec_to_dir8(aim_dir)

	match att_id:
		"strobe_light":
			# PE2 Strobe Flashlight: blinds & stuns all enemies in frontal cone without spending ammo!
			GameState.attachment_cooldown = cd
			AudioManager.play_sfx("atb_ready", -1.5, 0.14)
			EventBus.screen_shake_requested.emit(3.5, 0.12)
			for ang in [-0.36, -0.18, 0.0, 0.18, 0.36]:
				var ray_end: Vector2 = player.global_position + aim_dir.rotated(ang) * 165.0
				tracer_lines.append({
					"from": player.global_position + Vector2(0, -22),
					"to": ray_end + Vector2(0, -22),
					"color": Color(0.92, 0.98, 1.0, 0.95),
					"width": 3.5,
					"ttl": 0.18,
				})
			var stunned_count: int = 0
			for node in get_tree().get_nodes_in_group("enemies"):
				var en: EnemyBase = node as EnemyBase
				if en == null or en.hp <= 0:
					continue
				var rel: Vector2 = en.global_position - player.global_position
				var dist: float = GameState.get_perspective_distance(player.global_position, en.global_position, player.y_scale_movimento)
				if dist <= 175.0 and (dist <= 48.0 or absf(aim_dir.angle_to(rel.normalized())) <= 0.68):
					en.apply_stun_knockdown(2.4, aim_dir * 95.0, "FLASH STUN!")
					stunned_count += 1
			EventBus.floating_text_requested.emit("LANTERNA FLASH!", player.global_position + Vector2(0, -58), Color(0.85, 0.98, 1.0))
			if stunned_count > 0:
				EventBus.toast_message.emit("Lanterna Estroboscópica: %d ameaça(s) ofuscada(s) (+25%% dano)!" % stunned_count, Color(0.65, 0.95, 1.0))
			fx_layer.queue_redraw()

		"tactical_bayonet":
			# PE2 M9 Bayonet / Buttstock strike: physical close-quarters strike + knockback
			GameState.attachment_cooldown = cd
			AudioManager.play_sfx("hit_enemy", -1.5, 0.12)
			EventBus.screen_shake_requested.emit(4.5, 0.14)
			var slash_end: Vector2 = player.global_position + aim_dir * 78.0
			tracer_lines.append({
				"from": player.global_position + Vector2(0, -22),
				"to": slash_end + Vector2(0, -22),
				"color": Color(1.0, 0.85, 0.45, 0.95),
				"width": 4.2,
				"ttl": 0.14,
			})
			var base_melee: int = int(round(float(GameState.get_total_attack()) * 1.15))
			var hit_any: bool = false
			for node in get_tree().get_nodes_in_group("enemies"):
				var en: EnemyBase = node as EnemyBase
				if en == null or en.hp <= 0:
					continue
				var rel: Vector2 = en.global_position - player.global_position
				var dist: float = GameState.get_perspective_distance(player.global_position, en.global_position, player.y_scale_movimento)
				if dist <= 94.0 and (dist <= 44.0 or absf(aim_dir.angle_to(rel.normalized())) <= 0.78):
					en.apply_stun_knockdown(1.4, aim_dir * 235.0, "EMPURRÃO!")
					en.take_damage(base_melee, false, "body", false, true, " [BAIONETA]")
					hit_any = true
			if not hit_any:
				EventBus.floating_text_requested.emit("GOLPE BAIONETA!", player.global_position + Vector2(0, -56), Color(1.0, 0.85, 0.4))
			fx_layer.queue_redraw()

		"laser_sight":
			# Laser Sight Active Lock: 100% critical lock + weakpoint scan mark
			GameState.attachment_cooldown = cd
			GameState.laser_crit_ready = true
			GameState.focus_charge = 100.0
			AudioManager.play_sfx("atb_ready", -2.5, 0.06)
			if target != null:
				target.scanned_marked = true
				tracer_lines.append({
					"from": player.global_position + Vector2(0, -24),
					"to": target.global_position + Vector2(0, -26),
					"color": Color(1.0, 0.18, 0.25, 0.95),
					"width": 1.8,
					"ttl": 0.28,
				})
			EventBus.floating_text_requested.emit("MIRA LASER: 100% CRIT!", player.global_position + Vector2(0, -58), Color(1.0, 0.35, 0.35))
			EventBus.player_stats_changed.emit()
			fx_layer.queue_redraw()

		"underbarrel_taser":
			# PE2 Hammer Underbarrel Taser: consumes 14% Battery, high voltage stun + Thermal Shock combo
			if not GameState.can_use_tech_module(14.0):
				return
			if target == null:
				EventBus.toast_message.emit("Nenhum alvo para o Taser Sub-Cano!", Color(1.0, 0.7, 0.3))
				return
			GameState.attachment_cooldown = cd
			GameState.consume_battery_and_add_heat(14.0, 22.0, player.global_position)
			AudioManager.play_sfx("energy_shot", -2.0, 0.14)
			EventBus.screen_shake_requested.emit(5.2, 0.18)
			tracer_lines.append({
				"from": player.global_position + Vector2(0, -24),
				"to": target.global_position + Vector2(0, -24),
				"color": Color(0.35, 0.95, 1.0, 1.0),
				"width": 4.2,
				"ttl": 0.22,
			})
			var taser_dmg: float = float(GameState.get_total_attack()) * 1.35
			var tag: String = " [TASER]"
			if target.is_chilled():
				taser_dmg *= 1.5
				tag = " [CHOQUE TÉRMICO +50%]"
			target.apply_stun_knockdown(2.2, aim_dir * 120.0, "PARALISADO!")
			target.take_damage(int(round(taser_dmg)), true, GameState.selected_boss_part, false, true, tag)
			fx_layer.queue_redraw()

		"ext_mag":
			# Fast-Mag Eject & Instant Tactical Reload
			GameState.attachment_cooldown = cd
			if GameState.reload_equipped_weapon(true):
				GameState.focus_charge = 100.0
				EventBus.floating_text_requested.emit("FAST-MAG RELOAD!", player.global_position + Vector2(0, -58), Color(0.45, 0.95, 1.0))


func _compute_pe2_attenuation(dist: float, max_r: float) -> float:
	return CombatResolver.compute_pe2_attenuation(dist, max_r)


func _on_player_melee_impact(payload: Dictionary) -> void:
	if GameState.is_game_over or GameState.is_victory:
		return
	var ctx: AttackContext = AttackContext.from_payload(payload, _room_generation)
	var equipped: WeaponData = GameState.get_equipped_weapon()
	if not ctx.is_valid_for(_room_generation, equipped, false):
		return
	var weapon: WeaponData = ctx.weapon_ref if ctx.weapon_ref != null else equipped
	if ctx.max_r <= 0.0:
		ctx.max_r = GameState.get_current_range_px()

	var res: Dictionary = CombatResolver.resolve_melee_cleave(
		ctx, player.global_position, player.facing_dir, player.y_scale_movimento,
		collision_img, get_tree().get_nodes_in_group("enemies"),
		GameState.get_total_attack(), GameState.selected_boss_part
	)
	for tr in (res["tracers"] as Array):
		tracer_lines.append(tr as Dictionary)
	var hit_count: int = int(res["hit_count"])

	GameState.start_weapon_cooldown(weapon)
	if hit_count > 0:
		AudioManager.play_sfx("hit_enemy", -2.5, 0.16)
		EventBus.screen_shake_requested.emit(4.2 if hit_count == 1 else 5.8, 0.12)
		GameState.record_weapon_fire(weapon)
		if hit_count >= 2:
			EventBus.floating_text_requested.emit("CORTE EM ÁREA (%dx)!" % hit_count, player.global_position + Vector2(0, -64), Color(0.95, 0.95, 1.0))
	else:
		AudioManager.play_sfx("step", -6.0, 0.35)
	fx_layer.queue_redraw()


func _on_player_ranged_shot_frame(payload: Dictionary) -> void:
	if GameState.is_game_over or GameState.is_victory:
		return
	var ctx: AttackContext = AttackContext.from_payload(payload, _room_generation)
	if not ctx.is_valid_for(_room_generation, GameState.get_equipped_weapon(), true):
		return
	if ctx.action == "hazard":
		shoot_hazard(ctx.hazard, true, ctx.flinch_shot)
	else:
		var target: EnemyBase = ctx.target
		if target == null or not is_instance_valid(target) or target.hp <= 0:
			target = get_nearest_enemy_in_range(true)
		if target != null:
			execute_weapon_attack_on(target, true, ctx.flinch_shot)


func execute_weapon_attack_on(target: EnemyBase, _from_anim: bool = false, flinch_shot: bool = false) -> void:
	if GameState.is_game_over or GameState.is_victory:
		return
	if target == null or not is_instance_valid(target) or target.hp <= 0:
		return
	if GameState.is_reloading:
		if not _from_anim:
			EventBus.toast_message.emit("Aguarde a recarga terminar (%.1fs)!" % GameState.reload_timer, Color(1.0, 0.75, 0.3))
		return
	if not _from_anim and GameState.weapon_cooldown > 0.02:
		return

	# BC-007: walls block both melee and ranged attacks
	if not _has_line_of_sight(player.global_position, target.global_position):
		if not _from_anim:
			EventBus.floating_text_requested.emit("SEM LINHA DE TIRO", player.global_position + Vector2(0, -64), Color(1.0, 0.7, 0.35))
		return

	var dist: float = GameState.get_perspective_distance(player.global_position, target.global_position, player.y_scale_movimento)
	var max_r: float = GameState.get_current_range_px()
	var in_range: bool = dist <= max_r
	var is_point_blank: bool = dist <= 68.0
	var falloff_mult: float = _compute_pe2_attenuation(dist, max_r)
	var shot_dir: Vector2 = (target.global_position - player.global_position).normalized()
	if shot_dir.length_squared() > 0.01:
		player.facing_dir = shot_dir
		player.dir8 = player._vec_to_dir8(shot_dir)

	var weapon: WeaponData = GameState.get_equipped_weapon()
	if weapon.is_melee:
		if player.action_anim == "attack":
			return
		if dist > max_r + 18.0:
			EventBus.toast_message.emit("Aproxime-se para golpear com %s!" % weapon.display_name, Color(1.0, 0.75, 0.35))
			return
		# Natural melee familiarity progression: light blade has very fast post-impact recovery (set on melee_impact_frame)
		var fam_melee: float = GameState.get_weapon_familiarity(weapon)
		var melee_anim_spd: float = lerpf(1.18, 1.80, fam_melee)
		GameState.weapon_cooldown = 0.48
		var mctx: AttackContext = AttackContext.for_melee(weapon, target, shot_dir, max_r, _room_generation)
		player.start_melee_attack(mctx.to_payload(), melee_anim_spd)
		return

	if true:
		if weapon.mag_current <= 0:
			if not _from_anim:
				GameState.reload_equipped_weapon(false)
			return
		if not _from_anim and player.has_ranged_anim_for(weapon.id):
			if player.action_anim == "shoot" and not player.ranged_shot_fired:
				return
			GameState.start_weapon_cooldown(weapon)
			var shoot_spd: float = lerpf(1.0, 1.35, GameState.get_weapon_familiarity(weapon))
			var rctx: AttackContext = AttackContext.for_ranged(weapon, target, shot_dir, _room_generation)
			player.start_ranged_shot(shot_dir, rctx.to_payload(), shoot_spd)
			return
		var ammo_info: Dictionary = BioDatabase.get_ammo_info(weapon.loaded_ammo_type)
		var ammo_dmg_mult: float = float(ammo_info.get("dmg_mult", 1.0))
		var ammo_crit_bonus: float = float(ammo_info.get("crit_bonus", 0.0))
		var ammo_stagger_chance: float = float(ammo_info.get("stagger_chance", 0.25))
		var ammo_burn: bool = bool(ammo_info.get("burn", false))
		var ammo_pierce_line: bool = bool(ammo_info.get("pierce_line", false))
		var ammo_color: Color = ammo_info.get("color", Color(1.0, 0.92, 0.55, 1.0)) as Color
		var out_stag_mult: float = GameState.get_balance("enemy_poise", "out_of_range_stagger_mult", 0.08)

		if GameState.darkness_timer > 0.0 and randf() < 0.35:
			GameState.consume_mag_ammo(1)
			AudioManager.play_weapon_sfx(weapon.id, false)
			_spawn_miss_impact(shot_dir, target.global_position, maxf(max_r * 1.4, dist + 80.0), ammo_color, flinch_shot)
			GameState.start_weapon_cooldown(weapon)
			return

		# PE2 Back Attack detection: shooting from behind enemy's facing direction deals +35% damage (& knocks down inside range!)
		var is_back_attack: bool = shot_dir.dot(target.get_facing_vector()) > 0.38
		var back_mult: float = 1.35 if is_back_attack else 1.0

		# PE2 Critical Focus Ring + Weapon Perks + Scanner Mark
		var focus_ready: bool = GameState.focus_charge >= 85.0 or GameState.laser_crit_ready
		var crit_chance: float = (0.35 if GameState.level >= 5 else 0.16) + ammo_crit_bonus
		if weapon.perks.has("critup"):
			crit_chance += 0.22
		if weapon.fire_pattern == "precision":
			crit_chance += 0.15
		if target.scanned_marked:
			crit_chance += 0.20
		if focus_ready and in_range:
			crit_chance += 0.55
		if GameState.laser_crit_ready:
			crit_chance = 1.0
			GameState.laser_crit_ready = false

		var base_total: float = float(GameState.get_total_attack()) * 1.45 * falloff_mult * ammo_dmg_mult * back_mult
		if weapon.perks.has("heat"):
			base_total *= 1.22

		var hit_tags: String = ""
		if flinch_shot:
			base_total *= GameState.get_balance("flinch_shot", "dmg_mult", 0.70)
			hit_tags += " [DESVIO]"
		if is_back_attack:
			hit_tags += " [COSTAS +35%]"
		elif is_point_blank:
			hit_tags += " [QUEIMA-ROUPA]"
		elif not in_range:
			EventBus.floating_text_requested.emit("ATENUAÇÃO (DISTÂNCIA)", target.global_position + Vector2(0, -72), Color(1.0, 0.65, 0.25))

		var hit_chance: float = GameState.compute_hit_chance(weapon, dist)
		if flinch_shot:
			hit_chance *= GameState.get_balance("flinch_shot", "hit_chance_mult", 0.25)

		var hit_part: String = GameState.selected_boss_part if (in_range or bool(ammo_info.get("armor_pierce", false))) else "body"
		var fam: float = GameState.get_weapon_familiarity(weapon)
		var pellets_override: int = int(ammo_info.get("pellets", 5))
		var extra_burst_dur: float = 0.0

		if weapon.fire_pattern == "spread" and pellets_override > 1:
			if randf() > hit_chance:
				GameState.consume_mag_ammo(1)
				AudioManager.play_weapon_sfx(weapon.id, false)
				_spawn_miss_impact(shot_dir, target.global_position, maxf(max_r * 1.45, dist + 90.0), ammo_color, flinch_shot)
				GameState.record_weapon_fire(weapon)
				GameState.focus_charge = 25.0 if weapon.perks.has("quickdraw") else 10.0
				GameState.start_weapon_cooldown(weapon)
				return
			GameState.consume_mag_ammo(1)
			# SHOTGUN (12G Buckshot / 12G Firefly): Wide cone + heavy physical recoil + stopping/pushback inside radius (gated by enemy poise!)
			var pellet_count: int = pellets_override
			var dmg_per_pellet: int = maxi(4, int(round(base_total / float(pellet_count))))
			AudioManager.play_weapon_sfx(weapon.id, false)
			var recoil_push: float = lerpf(265.0, 90.0, fam)
			var recoil_rec: float = lerpf(0.34, 0.10, fam)
			var shake_pwr: float = lerpf(8.5, 4.5, fam)
			player.apply_recoil(shot_dir, recoil_push, recoil_rec)
			EventBus.screen_shake_requested.emit(shake_pwr, 0.24)
			var sg_overpen: bool = weapon.perks.has("overpen")
			var sg_pierce: bool = ammo_pierce_line or sg_overpen
			var sg_extra: int = 3 if (ammo_pierce_line and sg_overpen) else (2 if sg_overpen else 1)
			var p_first_sg: float = GameState.get_balance("ballistics", "pierce_falloff_first", 0.72)
			var p_step_sg: float = GameState.get_balance("ballistics", "pierce_falloff_step", 0.85)
			var p_min_sg: float = GameState.get_balance("ballistics", "pierce_falloff_min", 0.25)
			var sp_res: Dictionary = CombatResolver.resolve_shotgun_spread(
				collision_img, player.global_position, target, shot_dir,
				player.y_scale_movimento, max_r, dist, in_range, fam, ammo_color,
				get_tree().get_nodes_in_group("enemies"), active_hazards,
				sg_pierce, sg_extra, p_first_sg, p_step_sg, p_min_sg,
				get_tree().get_nodes_in_group("npcs")
			)
			for tr in (sp_res["tracers"] as Array):
				tracer_lines.append(tr as Dictionary)
			var enemies_hit: Dictionary = sp_res["enemies_hit"] as Dictionary
			var pb_push: float = GameState.get_balance("enemy_poise", "shotgun_point_blank_push_px", 185.0)
			var mid_push: float = GameState.get_balance("enemy_poise", "shotgun_mid_range_push_px", 120.0)
			for en_key in enemies_hit.keys():
				var en: EnemyBase = en_key as EnemyBase
				if is_instance_valid(en):
					var pellets_weight: float = float(enemies_hit[en_key])
					var en_dist: float = GameState.get_perspective_distance(player.global_position, en.global_position, player.y_scale_movimento)
					var en_in_range: bool = en_dist <= max_r
					var en_pb: bool = en_dist <= 78.0
					var is_c: bool = en_in_range and (randf() < crit_chance)
					var total_en_dmg: int = maxi(1, int(round(float(dmg_per_pellet) * pellets_weight * (1.45 if is_c else 1.0))))
					var stagger_hit: bool = en_in_range or (randf() < (ammo_stagger_chance * out_stag_mult))
					en.take_damage(total_en_dmg, is_c, hit_part, false, stagger_hit, hit_tags, en_in_range)
					if is_instance_valid(en) and en.hp > 0:
						if en_in_range:
							var en_dir: Vector2 = (en.global_position - player.global_position).normalized()
							if en_dir.length_squared() < 0.01:
								en_dir = shot_dir
							var push_px: float = pb_push if en_pb else mid_push
							var stag_dur: float = 0.85 if en_pb else 0.58
							en.apply_stun_knockdown(stag_dur, en_dir * push_px, "RECUOU!" if en_pb else "", false)
						if ammo_burn:
							en.apply_burn(5.0)
						en.apply_weapon_perks(weapon.perks)
			var allies_hit_sg: Dictionary = sp_res.get("allies_hit", {}) as Dictionary
			for al_key in allies_hit_sg.keys():
				var al_node: Node = al_key as Node
				if is_instance_valid(al_node) and al_node.has_method("take_friendly_or_hostile_damage"):
					var al_w: float = float(allies_hit_sg[al_key])
					var al_sg_dmg: int = maxi(1, int(round(float(dmg_per_pellet) * al_w)))
					al_node.call("take_friendly_or_hostile_damage", al_sg_dmg, "friendly_fire", 0.0)
			for hz_hit_v in (sp_res.get("hazards_hit", []) as Array):
				if hz_hit_v is Dictionary:
					_detonate_hazard(hz_hit_v as Dictionary, weapon.id, sg_pierce, false)
			GameState.record_weapon_fire(weapon)
			fx_layer.queue_redraw()
		else:
			# SEQUENTIAL SHOTS (SMG 4x / M93R 3x / Rifle / Pistol / 12G R.Slug single heavy slug)
			# R-02 (Ed's decision #1): consume 1 bullet per round ONLY when that round actually fires.
			var num_bullets: int = 1 if (flinch_shot or weapon.loaded_ammo_type == "12g_rslug") else maxi(1, mini(weapon.rate_of_fire, weapon.mag_current))
			var per_bullet_base: float = base_total / float(num_bullets)
			var tracer_col: Color = ammo_color
			if weapon.perks.has("frost") and weapon.loaded_ammo_type == "9mm_pb":
				tracer_col = Color(0.45, 0.9, 1.0, 1.0)
			elif weapon.perks.has("acid") and weapon.loaded_ammo_type == "9mm_pb":
				tracer_col = Color(0.6, 1.0, 0.35, 1.0)

			var interval: float = maxf(0.05, weapon.shot_interval * lerpf(1.0, 0.82, fam))
			extra_burst_dur = float(maxi(0, num_bullets - 1)) * interval
			var base_jit: float = 15.0 if weapon.fire_pattern == "auto" else (7.0 if weapon.fire_pattern == "burst" else 3.0)
			var jit: float = base_jit * lerpf(1.25, 0.60, fam)
			var per_recoil: float = 0.0
			var per_rec_t: float = 0.0
			if weapon.loaded_ammo_type == "12g_rslug":
				per_recoil = lerpf(240.0, 85.0, fam)
				per_rec_t = lerpf(0.28, 0.09, fam)
			elif weapon.fire_pattern == "precision":
				per_recoil = lerpf(115.0, 40.0, fam)
				per_rec_t = lerpf(0.16, 0.05, fam)
			elif weapon.fire_pattern == "auto":
				per_recoil = lerpf(55.0, 18.0, fam)
				per_rec_t = lerpf(0.06, 0.02, fam)

			var has_overpen: bool = weapon.perks.has("overpen")
			var can_pierce: bool = ammo_pierce_line or has_overpen
			var pierce_extra: int = 3 if (ammo_pierce_line and has_overpen) else (2 if has_overpen else 1)

			var flinch_dmg_mult_seq: float = GameState.get_balance("flinch_shot", "dmg_mult", 0.70) if flinch_shot else 1.0
			var heat_mult_seq: float = 1.22 if weapon.perks.has("heat") else 1.0
			var projectile_base: float = (float(GameState.get_total_attack()) * 1.45 * ammo_dmg_mult * heat_mult_seq * flinch_dmg_mult_seq) / float(num_bullets)
			var crit_base: float = (0.35 if GameState.level >= 5 else 0.16) + ammo_crit_bonus + (0.22 if weapon.perks.has("critup") else 0.0) + (0.15 if weapon.fire_pattern == "precision" else 0.0)
			if crit_chance >= 1.0:
				crit_base = 1.0

			var burst_norm: float = 1.0 / sqrt(float(maxi(1, num_bullets)))
			var eff_stag_prob: float = ammo_stagger_chance * burst_norm * (1.0 if in_range else out_stag_mult)
			for b_i in range(num_bullets):
				var is_c: bool = (in_range or bool(ammo_info.get("armor_pierce", false))) and (randf() < crit_chance)
				var b_dmg: int = maxi(3, int(round(per_bullet_base * (1.45 if is_c else 1.0))))
				var stagger_hit: bool = (is_back_attack and in_range) or (randf() < eff_stag_prob)
				var bullet_data: Dictionary = {
					"delay": float(b_i) * interval,
					"target": target,
					"shot_dir": shot_dir,
					"damage": b_dmg,
					"projectile_base": projectile_base,
					"crit_base": crit_base,
					"focus_ready": focus_ready,
					"armor_pierce": bool(ammo_info.get("armor_pierce", false)),
					"is_crit": is_c,
					"hit_part": hit_part,
					"perks": weapon.perks,
					"weapon_id": weapon.id,
					"consume_ammo": true,
					"color": tracer_col,
					"width": 3.8 if weapon.loaded_ammo_type == "12g_rslug" else (2.3 if weapon.fire_pattern == "precision" else 2.5),
					"jitter": jit,
					"recoil_push": per_recoil,
					"recoil_rec": per_rec_t,
					"apply_perks": b_i == num_bullets - 1,
					"force_stagger": stagger_hit,
					"in_range": in_range,
					"bonus_tag": hit_tags if b_i == 0 else "",
					"burn": ammo_burn,
					"pierce_line": can_pierce,
					"pierce_max_extra": pierce_extra,
					"hit_chance": hit_chance,
					"flinch_shot": flinch_shot,
					"max_r": max_r,
					"room_gen": _room_generation,
					"push_back": 150.0 if weapon.loaded_ammo_type == "12g_rslug" else (75.0 if weapon.loaded_ammo_type == "9mm_hydra" else 0.0),
				}
				if b_i == 0:
					_execute_single_queued_bullet(bullet_data)
				else:
					pending_burst_shots.append(bullet_data)
			GameState.record_weapon_fire(weapon)

		# Firing resets Critical Focus Ring so steady shots are rewarded over blind button mashing
		GameState.focus_charge = 25.0 if weapon.perks.has("quickdraw") else 10.0
		GameState.start_weapon_cooldown(weapon, extra_burst_dur)


func _execute_single_queued_bullet(shot: Dictionary) -> void:
	if GameState.is_game_over or GameState.is_victory:
		return
	if int(shot.get("room_gen", _room_generation)) != _room_generation:
		return
	if bool(shot.get("consume_ammo", false)):
		var eq_w: WeaponData = GameState.get_equipped_weapon()
		var expected_wid: String = str(shot.get("weapon_id", ""))
		if eq_w == null or (expected_wid != "" and eq_w.id != expected_wid) or eq_w.mag_current <= 0:
			return

	# C4-B05 (Ed's decision #3): if original target died or was freed mid-burst, NEVER auto-redirect to
	# another enemy; keep firing along the original saved shot_dir!
	var target_var: Variant = shot.get("target")
	var target: EnemyBase = (target_var as EnemyBase) if is_instance_valid(target_var) else null
	var target_alive: bool = target != null and target.hp > 0
	var saved_dir: Vector2 = shot.get("shot_dir", Vector2.ZERO) as Vector2
	var sdir: Vector2 = Vector2.ZERO
	if target_alive:
		if not _has_line_of_sight(player.global_position, target.global_position):
			return
		sdir = (target.global_position - player.global_position).normalized()
	elif saved_dir.length_squared() > 0.001:
		sdir = saved_dir.normalized()
	else:
		return
	if sdir.length_squared() < 0.001:
		sdir = player.facing_dir if player.facing_dir.length_squared() > 0.001 else Vector2.RIGHT

	if bool(shot.get("consume_ammo", false)):
		GameState.consume_mag_ammo(1)
	var jit: float = float(shot.get("jitter", 5.0))
	var offset := Vector2(randf_range(-jit, jit), randf_range(-jit, jit))
	var rec_push: float = float(shot.get("recoil_push", 0.0))
	if rec_push > 0.0:
		player.apply_recoil(sdir, rec_push, float(shot.get("recoil_rec", 0.04)))
	AudioManager.play_weapon_sfx(str(shot.get("weapon_id", "m93r")), false)
	var cur_r: float = float(shot.get("max_r", GameState.get_current_range_px()))
	var ref_pos: Vector2 = target.global_position if target_alive else (player.global_position + sdir * cur_r)
	# BC-018: per-bullet accuracy roll (each bullet in a burst rolls independently; misses hit wall/floor physically)
	var b_hit: float = float(shot.get("hit_chance", 1.0))
	if b_hit <= 0.0 or randf() > b_hit:
		var b_dist: float = player.global_position.distance_to(ref_pos)
		_spawn_miss_impact(
			sdir, ref_pos, maxf(cur_r * 1.45, b_dist + 90.0),
			shot.get("color", Color(1.0, 0.92, 0.55, 1.0)) as Color,
			bool(shot.get("flinch_shot", false))
		)
		return
	EventBus.screen_shake_requested.emit(2.6, 0.08)
	var can_pierce: bool = bool(shot.get("pierce_line", false))
	var max_extra: int = maxi(1, int(shot.get("pierce_max_extra", 1)))
	var p_first: float = GameState.get_balance("ballistics", "pierce_falloff_first", 0.72)
	var p_step: float = GameState.get_balance("ballistics", "pierce_falloff_step", 0.85)
	var p_min: float = GameState.get_balance("ballistics", "pierce_falloff_min", 0.25)
	var body_r: float = GameState.get_balance("ballistics", "body_intercept_radius_px", 22.0)
	var hz_r: float = GameState.get_balance("ballistics", "hazard_intercept_radius_px", 22.0)
	var target_raw_dist: float = player.global_position.distance_to(ref_pos)
	var trace_max_dist: float = maxf(cur_r + 60.0, target_raw_dist + (70.0 if can_pierce else 16.0))

	var line_hits: Array[Dictionary] = CombatResolver.trace_bullet_line(
		collision_img, player.global_position, sdir, trace_max_dist,
		get_tree().get_nodes_in_group("enemies"), active_hazards,
		can_pierce, max_extra, p_first, p_step, p_min, body_r, hz_r, target if target_alive else null,
		get_tree().get_nodes_in_group("npcs")
	)
	# C4-B01: strict ballistics — if ray hits nothing (e.g. target died mid-burst & line is clear),
	# round flies along sdir into wall/floor instead of forcing a hit.
	if line_hits.is_empty():
		var wall_ray: Dictionary = CombatResolver.raycast_wall_impact(collision_img, player.global_position, sdir, cur_r + 48.0)
		var end_p: Vector2 = (wall_ray["pos"] as Vector2) + Vector2(0, -18 if bool(wall_ray["hit_wall"]) else -2)
		tracer_lines.append({
			"from": player.global_position + Vector2(0, -24),
			"to": end_p,
			"color": shot.get("color", Color(1.0, 0.92, 0.55, 1.0)) as Color,
			"width": float(shot.get("width", 2.4)),
			"ttl": 0.12,
		})
		impact_effects.append({
			"surface": "wall" if bool(wall_ray["hit_wall"]) else "floor",
			"pos": end_p,
			"ttl": 0.36,
			"max_ttl": 0.36,
			"chips": [],
			"flinch": false,
		})
		fx_layer.queue_redraw()
		return

	var force_stag: bool = bool(shot.get("force_stagger", false))
	var push_back: float = float(shot.get("push_back", 0.0))
	var base_dmg: float = float(shot["damage"])
	var has_proj_base: bool = shot.has("projectile_base")
	var proj_base: float = float(shot.get("projectile_base", 0.0))
	var crit_base: float = float(shot.get("crit_base", 0.16))
	var focus_ready_s: bool = bool(shot.get("focus_ready", false))
	var armor_pierce_s: bool = bool(shot.get("armor_pierce", false))
	var is_flinch_s: bool = bool(shot.get("flinch_shot", false))
	var is_crit_legacy: bool = bool(shot["is_crit"])
	var weapon_id_s: String = str(shot.get("weapon_id", "m93r"))
	var farthest_pos: Vector2 = ref_pos

	for entry in line_hits:
		var h_idx: int = int(entry["hit_index"])
		var epos: Vector2 = entry["pos"] as Vector2
		farthest_pos = epos
		var ekind: String = str(entry["kind"])
		if ekind == "hazard":
			var hit_hz: Dictionary = entry["hazard"] as Dictionary
			_detonate_hazard(hit_hz, weapon_id_s, h_idx > 0, false)
			continue
		if ekind == "ally":
			var hit_al: Node = entry["ally"] as Node
			if hit_al != null and is_instance_valid(hit_al) and hit_al.has_method("take_friendly_or_hostile_damage"):
				var al_mult: float = float(entry["dmg_mult"])
				var al_dmg_s: int = 1
				if has_proj_base:
					var al_dist: float = GameState.get_perspective_distance(player.global_position, (hit_al as Node2D).global_position, player.y_scale_movimento)
					var al_att: float = CombatResolver.compute_pe2_attenuation(al_dist, cur_r)
					al_dmg_s = maxi(1, int(round(proj_base * al_att * al_mult)))
				else:
					al_dmg_s = maxi(1, int(round(base_dmg * al_mult)))
				hit_al.call("take_friendly_or_hostile_damage", al_dmg_s, "friendly_fire", 0.0)
			continue
		var hit_en: EnemyBase = entry["enemy"] as EnemyBase
		if hit_en == null or not is_instance_valid(hit_en) or hit_en.hp <= 0:
			continue
		var dmg_mult: float = float(entry["dmg_mult"])
		var hit_in_r: bool = true
		var final_dmg: int = 1
		var hit_crit: bool = is_crit_legacy
		var part_str: String = str(shot["hit_part"]) if (h_idx == 0 and hit_en == target) else "body"
		var tag_str: String = ""
		var stag_now: bool = force_stag if h_idx == 0 else true
		if has_proj_base:
			# C4-B03: compute distance attenuation, back-attack & crit on the ACTUAL body hit
			var en_dist: float = GameState.get_perspective_distance(player.global_position, hit_en.global_position, player.y_scale_movimento)
			hit_in_r = en_dist <= cur_r
			var en_falloff: float = CombatResolver.compute_pe2_attenuation(en_dist, cur_r)
			var en_back: bool = sdir.dot(hit_en.get_facing_vector()) > 0.38
			var en_crit_p: float = crit_base + (0.20 if hit_en.scanned_marked else 0.0) + (0.55 if (focus_ready_s and hit_in_r) else 0.0)
			hit_crit = (hit_in_r or armor_pierce_s) and (randf() < en_crit_p)
			final_dmg = maxi(1, int(round(proj_base * en_falloff * (1.35 if en_back else 1.0) * (1.45 if hit_crit else 1.0) * dmg_mult)))
			if h_idx > 0:
				tag_str = " [PERFUROU]"
			else:
				if is_flinch_s:
					tag_str += " [DESVIO]"
				if en_back:
					tag_str += " [COSTAS +35%]"
				elif en_dist <= 68.0:
					tag_str += " [QUEIMA-ROUPA]"
			stag_now = (en_back and hit_in_r) or (force_stag if h_idx == 0 else hit_in_r)
		else:
			hit_in_r = bool(shot.get("in_range", true)) if (h_idx == 0 and hit_en == target) else (float(entry["proj"]) <= cur_r)
			final_dmg = maxi(1, int(round(base_dmg * dmg_mult)))
			tag_str = str(shot.get("bonus_tag", "")) if h_idx == 0 else " [PERFUROU]"
			stag_now = force_stag if h_idx == 0 else hit_in_r

		hit_en.take_damage(final_dmg, hit_crit, part_str, false, stag_now, tag_str, hit_in_r)
		if is_instance_valid(hit_en) and hit_en.hp > 0:
			if h_idx == 0 and hit_in_r and push_back > 0.0 and stag_now:
				hit_en.apply_stun_knockdown(0.75, sdir * push_back, "RECUOU!" if push_back >= 130.0 else "", false)
			if bool(shot.get("burn", false)):
				hit_en.apply_burn(5.0)
			if h_idx == 0 and bool(shot.get("apply_perks", false)):
				hit_en.apply_weapon_perks(shot["perks"] as PackedStringArray)

	tracer_lines.append({
		"from": player.global_position + Vector2(0, -24),
		"to": farthest_pos + Vector2(0, -24) + offset,
		"color": shot.get("color", Color(1.0, 0.92, 0.55, 1.0)) as Color,
		"width": float(shot.get("width", 2.4)),
		"ttl": 0.12,
	})
	fx_layer.queue_redraw()


func cast_cryo_self() -> void:
	if not GameState.has_cryo_belt_equipped():
		return
	var bat_cost: float = GameState.get_balance("cryo_belt", "cryo_self_battery_cost", 35.0)
	var heat_cost: float = GameState.get_balance("cryo_belt", "cryo_self_heat_cost", 52.0)
	var pause_sec: float = GameState.get_balance("cryo_belt", "cryo_self_pause_sec", 22.0)
	var min_residual: float = GameState.get_balance("cryo_belt", "cryo_self_min_residual_pct", 5.0)
	if not GameState.can_use_tech_module(bat_cost):
		return
	GameState.consume_battery_and_add_heat(bat_cost, heat_cost, player.global_position)
	AudioManager.play_sfx("heal", -2.5, 0.08)
	var red: float = GameState.get_cryo_self_reduction()
	var prev_inf: float = GameState.infection
	if prev_inf > 0.0:
		# Ed's decision #1 (§6.1): CRIO-AUTO contains Manna down to residual floor; full 0% purge requires Purge Station + Purge Cartridge!
		var floor_pct: float = minf(prev_inf, min_residual)
		GameState.infection = maxf(floor_pct, prev_inf - red)
	var actual_red: float = maxf(0.0, prev_inf - GameState.infection)
	GameState.infection_pause_timer = maxf(GameState.infection_pause_timer, pause_sec)
	GameState.purify_statuses(player.global_position)
	if prev_inf > 0.0 and actual_red < 0.5:
		EventBus.floating_text_requested.emit("CONTENÇÃO MÍNIMA (%ds) — USE ESTAÇÃO DE PURGA" % int(round(pause_sec)), player.global_position + Vector2(0, -64), Color(0.45, 0.95, 1.0))
	else:
		EventBus.floating_text_requested.emit("CRIO-CONTENÇÃO (-%d%% MANNA / %ds)" % [int(round(actual_red)), int(round(pause_sec))], player.global_position + Vector2(0, -64), Color(0.45, 0.95, 1.0))
	EventBus.toast_message.emit("Pulso Criogênico Interno (Nv.%d): multiplicação congelada por %ds (-%d%% carga; purga total apenas na Estação)!" % [GameState.cryo_pulse_level, int(round(pause_sec)), int(round(actual_red))], Color(0.45, 0.95, 1.0))


func cast_cryo_shock() -> void:
	if not GameState.has_cryo_belt_equipped():
		return
	# Offensive Dual-Use Cryo Pulse: drops enemy temperature -> CRIO-SHOCK + Slow + opens Choque Térmico combo!
	var bat_cost: float = GameState.get_balance("cryo_belt", "cryo_shock_battery_cost", 30.0)
	var heat_cost: float = GameState.get_balance("cryo_belt", "cryo_shock_heat_cost", 54.0)
	if not GameState.can_use_tech_module(bat_cost):
		return
	GameState.consume_battery_and_add_heat(bat_cost, heat_cost, player.global_position)
	AudioManager.play_sfx("tactical_open", -2.5, 0.08)
	var shock_dur: float = GameState.get_cryo_shock_duration()
	var frost_dur: float = GameState.get_balance("cryo_belt", "cryo_shock_frost_duration_sec", 8.0)
	var shock_range: float = GameState.get_current_range_px() + 40.0
	var shocked_count: int = 0
	for node in get_tree().get_nodes_in_group("enemies"):
		var en: EnemyBase = node as EnemyBase
		if en == null or en.hp <= 0:
			continue
		var d: float = GameState.get_perspective_distance(player.global_position, en.global_position, player.y_scale_movimento)
		if d <= shock_range and _has_line_of_sight(player.global_position, en.global_position):
			en.frost_timer = frost_dur
			var pdir: Vector2 = (en.global_position - player.global_position).normalized()
			en.apply_stun_knockdown(shock_dur, pdir * 85.0, "CRIO-SHOCK!")
			shocked_count += 1
	EventBus.floating_text_requested.emit("PULSO CRIOGÊNICO (Nv.%d)!" % GameState.cryo_pulse_level, player.global_position + Vector2(0, -54), Color(0.55, 0.88, 1.0))
	EventBus.toast_message.emit("Pulso Criogênico Ofensivo: %d alvo(s) em CRIO-SHOCK (%.1fs) e prontos para Choque Térmico!" % [shocked_count, shock_dur], Color(0.55, 0.88, 1.0))


func set_crt_visible(enabled: bool) -> void:
	GameState.crt_enabled = enabled
	if vignette_rect != null:
		vignette_rect.visible = enabled


func _on_weapon_fired(from_pos: Vector2, to_pos: Vector2, is_energy_shot: bool) -> void:
	AudioManager.play_weapon_sfx(GameState.get_equipped_weapon().id, is_energy_shot)
	tracer_lines.append({
		"from": from_pos,
		"to": to_pos,
		"color": Color(0.35, 0.92, 1.0, 1.0) if is_energy_shot else Color(1.0, 0.92, 0.55, 1.0),
		"width": 5.5 if is_energy_shot else 2.5,
		"ttl": 0.24 if is_energy_shot else 0.14,
	})
	fx_layer.queue_redraw()


func _on_floating_text(text: String, world_pos: Vector2, color: Color) -> void:
	floating_texts.append({
		"text": text,
		"pos": world_pos,
		"color": color,
		"ttl": 0.95,
	})
	fx_layer.queue_redraw()


func _on_enemy_projectile_spawned(origin: Vector2, dir: Vector2, damage: int, status_effect: String) -> void:
	enemy_projectiles.append({
		"pos": origin,
		"vel": dir * 195.0,
		"damage": damage,
		"status": status_effect,
		"ttl": 3.0,
	})


func _on_enemy_defeated(e_name: String, exp_r: int, bp_r: int, pos: Vector2) -> void:
	EventBus.toast_message.emit("%s eliminado! +%d EXP / +%d Créditos" % [e_name, exp_r, bp_r], Color(0.55, 1.0, 0.72))

	# 68% chance to drop a glowing supply pickup on defeat (Special Ammo, VitaTable Veggie, Purge Cartridge, Tools)
	if randf() < 0.68:
		var drop_pos: Array = [pos.x, pos.y]
		var drop_id: String = "drop_%d_%d" % [int(pos.x), Time.get_ticks_msec()]
		var roll: float = randf()
		if roll < 0.45:
			var special_pool: Array[Array] = [
				["9mm_hydra", 16, "9mm Hydra", Color(0.35, 0.92, 1.0)],
				["9mm_spartan", 12, "9mm Spartan", Color(1.0, 0.45, 0.35)],
				["12g_firefly", 8, "12G Firefly (Incendiária)", Color(1.0, 0.38, 0.15)],
				["12g_rslug", 6, "12G R.Slug (Balote)", Color(1.0, 0.92, 0.35)],
				["556_ap", 14, "5.56mm Tungsten AP", Color(0.55, 0.98, 1.0)],
			]
			var pick: Array = special_pool[randi() % special_pool.size()]
			active_pickups.append({
				"id": drop_id, "pos": drop_pos, "raio": 34.0, "kind": "supply",
				"label": "Pegar Drop: %s" % str(pick[2]),
				"ammo_type": str(pick[0]), "ammo_amount": int(pick[1]),
				"color": pick[3] as Color,
			})
		elif roll < 0.65:
			active_pickups.append({
				"id": drop_id, "pos": drop_pos, "raio": 34.0, "kind": "supply",
				"label": "Pegar Drop: Extrato Vegetal VitaTable",
				"veggie_extracts": 1, "color": Color(0.4, 1.0, 0.45),
			})
		elif roll < 0.80:
			# REV 1.1 (TS-01): Random Medkit drops are strictly disabled in campaign mode (world/authored pickups only).
			var allow_med_drop: bool = GameState.get_balance_bool("medkits", "campaign_random_drops_enabled", false) if GameState.campaign_mode else GameState.get_balance_bool("medkits", "debug_random_drops_enabled", true)
			if allow_med_drop:
				active_pickups.append({
					"id": drop_id, "pos": drop_pos, "raio": 34.0, "kind": "supply",
					"label": "Pegar Drop: Medkit S",
					"medkits_s": 1, "color": Color(0.35, 1.0, 0.6),
				})
		elif roll < 0.90:
			active_pickups.append({
				"id": drop_id, "pos": drop_pos, "raio": 34.0, "kind": "supply",
				"label": "Pegar Drop Raro: Cartucho de Purga",
				"purge_cartridges": 1, "color": Color(0.35, 0.95, 1.0),
			})
		elif roll < 0.96:
			active_pickups.append({
				"id": drop_id, "pos": drop_pos, "raio": 34.0, "kind": "supply",
				"label": "Pegar Drop: Kit de Armeiro",
				"tools": 1, "color": Color(0.95, 0.68, 0.25),
			})
		else:
			active_pickups.append({
				"id": drop_id, "pos": drop_pos, "raio": 34.0, "kind": "supply",
				"label": "Pegar Drop Raro: Kit de Precisão",
				"super_tools": 1, "color": Color(1.0, 0.45, 0.95),
			})

	if GameState.current_room_id == "b01_corridor" and GameState.is_enemy_defeated(GameState.PURSUER_ENEMY_ID) and not GameState.has_story_flag("boss3_post_dialogue_seen") and not pending_boss3_felix_departure:
		pending_boss3_felix_departure = true
		call_deferred("_trigger_dialogue_by_id", "boss3_felix_rescue_dialogue")

	call_deferred("_check_room_cleared")


func _check_room_cleared() -> void:
	if get_tree().get_nodes_in_group("enemies").is_empty():
		AudioManager.set_combat_music(false)
		GameState.bp += 15
		# Post-Battle Battery recovery + Thermal cooldown
		GameState.battery = minf(GameState.max_battery, GameState.battery + 25.0)
		GameState.battery_heat = 0.0
		GameState.battery_overheat_timer = 0.0
		EventBus.toast_message.emit("Área limpa! +15 Créditos e +25% Bateria recuperada.", Color(0.35, 1.0, 0.72))
		EventBus.player_stats_changed.emit()
		if GameState.current_room_id == "main_hall" and GameState.is_enemy_defeated("cf_main_hall_alpha_01") and not pending_victory_after_dialogue and not GameState.is_victory:
			pending_victory_after_dialogue = true
			call_deferred("_trigger_dialogue_by_id", "prologue_victory")



func _on_dialogue_finished() -> void:
	if pending_victory_after_dialogue:
		pending_victory_after_dialogue = false
		GameState.is_victory = true
		EventBus.victory_triggered.emit()
	if pending_boss3_felix_departure:
		pending_boss3_felix_departure = false
		GameState.complete_boss3_post_dialogue()
		GameState.complete_felix_departure_after_boss3()
		# Remove live npc_felix cleanly with ZERO falling-card animation, sound, or text hint (Adendo §4)
		for npc_v in get_tree().get_nodes_in_group("npcs"):
			var npc: SurvivorNPC = npc_v as SurvivorNPC
			if npc != null and is_instance_valid(npc) and npc.npc_id == "npc_felix":
				npc.remove_from_group("npcs")
				npc.queue_free()
		fx_layer.queue_redraw()


func _draw() -> void:
	# Dark surround backdrop for narrow rooms (Corridor 512px, Main Hall 480px)
	draw_rect(Rect2(-600, -400, room_size.x + 1200, room_size.y + 800), Color(0.04, 0.04, 0.06, 1.0))
	if bg_tex != null:
		draw_texture_rect(bg_tex, Rect2(Vector2.ZERO, room_size), false)
	elif bool(current_room.get("greybox", false)):
		# J09-02 [B]: Crisp architectural greybox blueprint (placeholder geometry until Cora delivers painted PNGs)
		draw_rect(Rect2(Vector2.ZERO, room_size), Color(0.10, 0.11, 0.14, 1.0))
		draw_rect(Rect2(Vector2.ZERO, room_size), Color(0.28, 0.34, 0.42, 0.9), false, 2.0)
		var gfont: Font = ThemeDB.fallback_font
		for r_var in (current_room.get("retangulos_andaveis", []) as Array):
			var wr: Rect2 = _arr_to_rect2(r_var as Array)
			draw_rect(wr, Color(0.17, 0.19, 0.23, 1.0))
			var gx: float = wr.position.x + 32.0
			while gx < wr.end.x:
				draw_line(Vector2(gx, wr.position.y), Vector2(gx, wr.end.y), Color(0.23, 0.27, 0.33, 0.45), 1.0)
				gx += 32.0
			var gy: float = wr.position.y + 32.0
			while gy < wr.end.y:
				draw_line(Vector2(wr.position.x, gy), Vector2(wr.end.x, gy), Color(0.23, 0.27, 0.33, 0.45), 1.0)
				gy += 32.0
			draw_rect(wr, Color(0.45, 0.56, 0.68, 0.9), false, 2.0)
		for pr_v in (current_room.get("props_greybox", []) as Array):
			if pr_v is Dictionary:
				var pd: Dictionary = pr_v as Dictionary
				var pr: Rect2 = _arr_to_rect2(pd.get("rect", []) as Array)
				var pc_arr: Array = pd.get("color", [0.28, 0.36, 0.44]) as Array
				var pcol := Color(float(pc_arr[0]), float(pc_arr[1]), float(pc_arr[2]), 0.88) if pc_arr.size() >= 3 else Color(0.28, 0.36, 0.44, 0.88)
				draw_rect(pr, pcol)
				draw_rect(pr, Color(0.75, 0.85, 0.95, 0.75), false, 1.2)
				draw_string(gfont, pr.position + Vector2(4.0, pr.size.y * 0.5 + 4.0), str(pd.get("label", "")), HORIZONTAL_ALIGNMENT_CENTER, pr.size.x - 8.0, 10, Color(0.92, 0.96, 1.0, 0.92))
		for d_var in active_doors:
			var dd: Dictionary = d_var as Dictionary
			var dr: Rect2 = _arr_to_rect2(dd.get("rect", []) as Array)
			var d_locked: bool = _is_door_locked(dd) or bool(dd.get("sealed", false))
			var dcol: Color = Color(0.85, 0.25, 0.22, 0.65) if d_locked else Color(0.22, 0.78, 0.92, 0.55)
			draw_rect(dr, dcol)
			draw_rect(dr, Color(0.92, 0.96, 1.0, 0.85), false, 1.4)
		var hdr: String = "[GREYBOX %s] %s" % [str(current_room.get("plan_code", "")), str(current_room.get("title", ""))]
		draw_string(gfont, Vector2(14.0, 22.0), hdr, HORIZONTAL_ALIGNMENT_LEFT, room_size.x - 28.0, 12, Color(0.65, 0.88, 1.0, 0.9))


func draw_fx_layer() -> void:
	var pulse: float = 0.6 + 0.4 * sin(emergency_time * 1.8)
	var fx_font: Font = ThemeDB.fallback_font

	# J09-07 [B]: Non-destructive configurable biofilm overlay layer (zero automatic contact damage / airborne contagion)
	var bf_intensity: float = GameState.get_room_biofilm_intensity(GameState.current_room_id)
	if bf_intensity > 0.0:
		var patches: Array = current_room.get("biofilm_patches", []) as Array
		if patches.is_empty():
			# Early pale corner traces during/after Felix segment 2 without replacing final room artwork
			patches = [
				{"pos": [82.0, 96.0], "rx": 34.0, "ry": 16.0},
				{"pos": [room_size.x - 92.0, room_size.y - 96.0], "rx": 38.0, "ry": 18.0},
			]
		for bp_v in patches:
			if bp_v is Dictionary:
				var bpd: Dictionary = bp_v as Dictionary
				var bpos: Vector2 = _arr_to_vec2(bpd.get("pos", [0.0, 0.0]) as Array)
				var rx: float = float(bpd.get("rx", 44.0))
				var ry: float = float(bpd.get("ry", 24.0))
				var pts := PackedVector2Array()
				for si in range(16):
					var ang: float = TAU * float(si) / 16.0
					pts.append(bpos + Vector2(cos(ang) * rx, sin(ang) * ry))
				fx_layer.draw_colored_polygon(pts, Color(0.68, 0.78, 0.64, 0.16 * bf_intensity))
				fx_layer.draw_polyline(pts + PackedVector2Array([pts[0]]), Color(0.82, 0.90, 0.76, 0.32 * bf_intensity), 1.4, true)

	# Discrete readable tells for living dormant Latents & biofilm-anomalous enemies (distinct from static inert masses)
	for en_v in get_tree().get_nodes_in_group("enemies"):
		var en: EnemyBase = en_v as EnemyBase
		if en == null or not is_instance_valid(en) or en.hp <= 0:
			continue
		var erec: Dictionary = GameState.world_state.get_enemy(en.enemy_key)
		var lstate: String = str(erec.get("latent_state", "none"))
		var astate: String = str(erec.get("anomaly_state", "none"))
		if lstate == "dormant":
			var breath: float = 14.0 + 3.0 * sin(emergency_time * 3.2)
			fx_layer.draw_arc(en.global_position, breath, 0.0, TAU, 20, Color(0.88, 0.96, 0.72, 0.48), 1.6, true)
		if astate == "biofilm_anomalous":
			fx_layer.draw_arc(en.global_position, 22.0 + 2.0 * pulse, 0.0, TAU, 24, Color(0.95, 0.42, 0.85, 0.62), 2.0, true)

	# Subtle pickup markers on floor (skip pending items unless in debug mode)
	for p in active_pickups:
		var pd: Dictionary = p as Dictionary
		if bool(pd.get("pendente", false)):
			continue
		var kind: String = str(pd.get("kind", ""))
		if kind == "char_switcher" and GameState.campaign_mode:
			continue
		if kind == "key_item" and not GameState.is_item_visible_to_character(str(pd.get("key_item_id", ""))):
			continue
		if kind == "credential" and not GameState.is_item_visible_to_character(str(pd.get("credential_id", ""))):
			continue
		if kind == "felix_shipment_ref" and GameState.active_character_id != "felix":
			continue
		if kind == "chase_obstacle":
			if not GameState.is_felix_chase_active() or bool(GameState.triggered_hazards.get(str(pd.get("id", "")), false)):
				continue
		var pos: Vector2 = _arr_to_vec2(pd.get("pos", [0, 0]) as Array)
		var col_raw: Variant = pd.get("color", Color(0.4, 1.0, 0.7))
		var col: Color = Color(0.4, 1.0, 0.7)
		if col_raw is Color:
			col = col_raw as Color
		elif col_raw is Array and (col_raw as Array).size() >= 3:
			var ca: Array = col_raw as Array
			col = Color(float(ca[0]), float(ca[1]), float(ca[2]), 1.0)
		fx_layer.draw_circle(pos, 7.0, Color(col.r, col.g, col.b, 0.28 * pulse))
		fx_layer.draw_arc(pos, 11.0 + 2.5 * pulse, 0.0, TAU, 24, Color(col.r, col.g, col.b, 0.78), 1.8, true)
		if kind == "char_switcher":
			fx_layer.draw_string(fx_font, pos + Vector2(-58, -18), "TROCAR PERSONAGEM", HORIZONTAL_ALIGNMENT_CENTER, 116, 11, Color(1.0, 0.9, 0.35, 0.95))

	# Environmental Hazards (subtle diegetic cues + Cora's Golden Diamond '!' reticle in combat/aim)
	var has_combat_threats: bool = not get_tree().get_nodes_in_group("enemies").is_empty()
	var mouse_w: Vector2 = get_global_mouse_position()
	for hz in active_hazards:
		var hpos: Vector2 = hz.get("pos", Vector2.ZERO) as Vector2
		var hkind: String = str(hz.get("kind", "gas_cylinder"))
		var is_trig: bool = bool(hz.get("triggered", false))
		if is_trig:
			# Subtle aftermath scorch / debris mark
			var mark_col: Color = Color(0.08, 0.08, 0.1, 0.42) if hkind == "gas_cylinder" else Color(0.75, 0.78, 0.85, 0.25)
			fx_layer.draw_circle(hpos, 18.0, mark_col)
			continue

		# Subtle diegetic cue (never neon red barrels during exploration!)
		if hkind == "gas_cylinder":
			fx_layer.draw_rect(Rect2(hpos + Vector2(-7, -18), Vector2(14, 22)), Color(0.32, 0.36, 0.40, 0.85), true)
			fx_layer.draw_rect(Rect2(hpos + Vector2(-7, -18), Vector2(14, 22)), Color(0.62, 0.66, 0.70, 0.85), false, 1.2)
			# Faint gas hiss puff
			var hiss_a: float = clampf(sin(emergency_time * 3.4) * 0.5 + 0.5, 0.0, 1.0) * 0.28
			fx_layer.draw_circle(hpos + Vector2(0, -22), 5.0 + hiss_a * 8.0, Color(0.85, 0.9, 0.95, hiss_a))
		elif hkind == "chandelier":
			# Subtle overhead shadow on floor indicating suspended chandelier
			fx_layer.draw_circle(hpos, 26.0, Color(0.04, 0.05, 0.08, 0.22))
			fx_layer.draw_arc(hpos, 16.0, 0.0, TAU, 20, Color(0.92, 0.85, 0.60, 0.22), 1.0, true)
		elif hkind == "electric_panel":
			# Subtle water puddle + occasional tiny electrical spark
			fx_layer.draw_circle(hpos + Vector2(0, 6), 24.0, Color(0.20, 0.35, 0.48, 0.24))
			if sin(emergency_time * 7.5) > 0.72:
				fx_layer.draw_line(hpos + Vector2(-6, -12), hpos + Vector2(4, -4), Color(0.65, 0.95, 1.0, 0.85), 1.6)
				fx_layer.draw_line(hpos + Vector2(4, -4), hpos + Vector2(-2, 4), Color(0.65, 0.95, 1.0, 0.85), 1.6)

		# Cora's Golden Diamond '!' reticle appears when combat is active or player hovers/targets it
		var hovered: bool = mouse_w.distance_to(hpos) <= 58.0
		if has_combat_threats or hovered:
			var d_rad: float = (13.0 if hovered else 10.5) + 1.5 * pulse
			var d_col: Color = Color(1.0, 0.82, 0.24, 0.96 if hovered else 0.78)
			var pts := PackedVector2Array([
				hpos + Vector2(0.0, -d_rad),
				hpos + Vector2(d_rad, 0.0),
				hpos + Vector2(0.0, d_rad),
				hpos + Vector2(-d_rad, 0.0),
				hpos + Vector2(0.0, -d_rad),
			])
			fx_layer.draw_polyline(pts, d_col, 2.0 if hovered else 1.6, true)
			fx_layer.draw_string(fx_font, hpos + Vector2(-4, 5), "!", HORIZONTAL_ALIGNMENT_CENTER, 8, 13, d_col)
			if hovered:
				var hlbl: String = str(hz.get("label", "PERIGO"))
				fx_layer.draw_string(fx_font, hpos + Vector2(-64, -d_rad - 6), hlbl, HORIZONTAL_ALIGNMENT_CENTER, 128, 10, d_col)

	# Weapon tracers + muzzle flash & impact burst
	for line_data in tracer_lines:
		var from_p: Vector2 = line_data["from"] as Vector2
		var to_p: Vector2 = line_data["to"] as Vector2
		var col: Color = line_data["color"] as Color
		var ttl: float = float(line_data["ttl"])
		fx_layer.draw_line(from_p, to_p, col, float(line_data["width"]), true)
		var burst_r: float = clampf(ttl * 70.0, 4.0, 18.0)
		fx_layer.draw_circle(from_p, burst_r * 0.65, Color(1.0, 0.96, 0.72, clampf(ttl * 5.0, 0.0, 0.9)))
		fx_layer.draw_arc(to_p, burst_r, 0.0, TAU, 16, col, 2.0, true)

	# Physical bullet miss impacts (wall sparks/chips or floor scuff/dust — no 'ERROU!' text)
	for imp in impact_effects:
		var ipos: Vector2 = imp["pos"] as Vector2
		var ittl: float = float(imp["ttl"])
		var imax: float = maxf(0.05, float(imp.get("max_ttl", 0.45)))
		var prog: float = clampf(1.0 - (ittl / imax), 0.0, 1.0)
		var alpha: float = clampf(ittl / imax, 0.0, 1.0)
		var is_wall: bool = str(imp.get("surface", "floor")) == "wall"
		var chips: Array = imp.get("chips", []) as Array
		if is_wall:
			# Wall chip mark + bright brief spark + flying stone/plaster dust
			fx_layer.draw_circle(ipos, 2.6, Color(0.10, 0.09, 0.08, alpha * 0.78))
			if prog < 0.35:
				var sp_a: float = (1.0 - prog / 0.35)
				fx_layer.draw_circle(ipos, 4.5 * sp_a + 1.5, Color(1.0, 0.92, 0.65, sp_a * 0.92))
			fx_layer.draw_circle(ipos, 4.0 + prog * 9.0, Color(0.76, 0.73, 0.68, alpha * 0.32))
			for cv in chips:
				var v: Vector2 = cv as Vector2
				var tip: Vector2 = ipos + v * prog
				if prog < 0.45:
					fx_layer.draw_line(ipos + v * (prog * 0.45), tip, Color(1.0, 0.86, 0.48, alpha * 0.85), 1.4, true)
				else:
					fx_layer.draw_circle(tip + Vector2(0, prog * 5.0), 1.4, Color(0.68, 0.65, 0.60, alpha * 0.65))
		else:
			# Floor bullet scuff + low dust puff
			fx_layer.draw_circle(ipos, 3.2, Color(0.08, 0.08, 0.09, alpha * 0.55))
			fx_layer.draw_circle(ipos + Vector2(0, -prog * 4.0), 5.0 + prog * 11.0, Color(0.66, 0.63, 0.58, alpha * 0.34))
			for cv in chips:
				var v2: Vector2 = cv as Vector2
				var p2: Vector2 = ipos + v2 * prog + Vector2(0, -sin(prog * PI) * 4.0)
				fx_layer.draw_circle(p2, 1.3, Color(0.74, 0.70, 0.64, alpha * 0.62))

	# Enemy acid / darkness projectiles
	for pr in enemy_projectiles:
		var ppos: Vector2 = pr["pos"] as Vector2
		var is_dark: bool = str(pr.get("status", "")) == "darkness"
		var pcol: Color = Color(0.75, 0.35, 1.0) if is_dark else Color(0.35, 1.0, 0.35)
		fx_layer.draw_circle(ppos, 10.0, Color(pcol.r, pcol.g, pcol.b, 0.35))
		fx_layer.draw_circle(ppos, 5.5, pcol)
		fx_layer.draw_arc(ppos, 9.0, 0.0, TAU, 16, Color.WHITE, 1.2, true)

	# Floating combat numbers
	for ft in floating_texts:
		var alpha: float = clampf(float(ft["ttl"]) / 0.35, 0.0, 1.0)
		var col: Color = ft["color"] as Color
		col.a = alpha
		var pos: Vector2 = ft["pos"] as Vector2
		var txt: String = str(ft["text"])
		fx_layer.draw_string(fx_font, pos + Vector2(1, 1), txt, HORIZONTAL_ALIGNMENT_CENTER, -1, 16, Color(0, 0, 0, alpha * 0.85))
		fx_layer.draw_string(fx_font, pos, txt, HORIZONTAL_ALIGNMENT_CENTER, -1, 16, col)

	# Debug Mode Overlay (F3) per GUIA_JILL.md Section 13
	if debug_draw_enabled:
		# Collision polygons (red)
		for poly in debug_collision_polys:
			if poly.size() >= 2:
				var closed := poly.duplicate()
				closed.append(poly[0])
				fx_layer.draw_polyline(closed, Color(1.0, 0.25, 0.25, 0.85), 1.5, true)
		# Doors (cyan / orange if locked/sealed)
		for door in active_doors:
			var dd: Dictionary = door as Dictionary
			var drect: Rect2 = _arr_to_rect2(dd.get("rect", []) as Array)
			var is_lck: bool = bool(dd.get("locked", false)) or bool(dd.get("sealed", false))
			var dcol: Color = Color(1.0, 0.55, 0.15, 0.9) if is_lck else Color(0.2, 0.95, 1.0, 0.9)
			fx_layer.draw_rect(drect, Color(dcol.r, dcol.g, dcol.b, 0.22), true)
			fx_layer.draw_rect(drect, dcol, false, 1.5)
			fx_layer.draw_string(fx_font, drect.position + Vector2(2, -4), str(dd.get("id", "")), HORIZONTAL_ALIGNMENT_LEFT, -1, 10, dcol)
		# Items + interaction radii (green / yellow for pending)
		for p in active_pickups:
			var pd: Dictionary = p as Dictionary
			var pos: Vector2 = _arr_to_vec2(pd.get("interact_from", pd.get("pos", [0, 0])) as Array)
			var rad: float = float(pd.get("raio", 30.0))
			var icol: Color = Color(1.0, 0.8, 0.2, 0.7) if bool(pd.get("pendente", false)) else Color(0.3, 1.0, 0.5, 0.85)
			fx_layer.draw_arc(pos, rad, 0.0, TAU, 24, icol, 1.2, true)
			fx_layer.draw_string(fx_font, pos + Vector2(4, -4), str(pd.get("id", "")), HORIZONTAL_ALIGNMENT_LEFT, -1, 10, icol)
		# Spawns (white crosses)
		var spawns: Dictionary = current_room.get("spawns", {}) as Dictionary
		for sk in spawns.keys():
			var sp: Vector2 = _arr_to_vec2(spawns[sk] as Array)
			fx_layer.draw_line(sp + Vector2(-6, 0), sp + Vector2(6, 0), Color.WHITE, 1.5)
			fx_layer.draw_line(sp + Vector2(0, -6), sp + Vector2(0, 6), Color.WHITE, 1.5)
			fx_layer.draw_string(fx_font, sp + Vector2(6, -4), str(sk), HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color.WHITE)
		# Safe room (emerald)
		if safe_room_rect.size.x > 0.0:
			fx_layer.draw_rect(safe_room_rect, Color(0.2, 1.0, 0.5, 0.16), true)
			fx_layer.draw_rect(safe_room_rect, Color(0.2, 1.0, 0.5, 0.85), false, 1.5)
		# Player 8px foot collider circle (magenta)
		fx_layer.draw_arc(player.global_position, 8.0, 0.0, TAU, 20, Color(1.0, 0.3, 1.0, 0.95), 1.5, true)
