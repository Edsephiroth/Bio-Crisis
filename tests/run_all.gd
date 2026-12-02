extends SceneTree

## Bio Crisis: Dark Metropolis — Permanent Headless Regression Suite
## Run with: godot --headless --audio-driver Dummy --path . -s res://tests/run_all.gd

var _passed: int = 0
var _failed: int = 0


func _check(cond: bool, label: String) -> void:
	if cond:
		_passed += 1
		print("[PASS] ", label)
	else:
		_failed += 1
		push_error("[FAIL] " + label)
		print("[FAIL] ", label)


func _initialize() -> void:
	var gs: Node = root.get_node("GameState")
	var eb: Node = root.get_node("EventBus")

	await _test_bc001_fps_independent_heal(gs)
	await _test_bc003_save_integrity(gs)
	await _test_bc005_bc013_manna_and_balance(gs)

	# Load real gameplay scene for BC-002, BC-006, BC-007, BC-009
	var lvl_scene: PackedScene = load("res://src/levels/children_first_hall.tscn") as PackedScene
	var lvl: Node = lvl_scene.instantiate()
	root.add_child(lvl)
	await process_frame
	await process_frame
	gs.is_dialogue_open = false
	gs.is_menu_open = false
	await process_frame

	await _test_bc002_shot_cancel_and_context(gs, lvl)
	await _test_bc007_wall_los_and_ap_pierce(gs, lvl)
	await _test_bc009_multitouch_and_focus_reset(gs, lvl)
	await _test_bc006_manna_death_sync(gs, eb, lvl)

	print("=== SUITE RESULT: %d passed, %d failed ===" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)


func _test_bc001_fps_independent_heal(gs: Node) -> void:
	for fps in [30, 60, 120]:
		gs.reset_run()
		gs.in_safe_room = true
		gs.max_hp = 500
		gs.hp = 100
		var dt: float = 1.0 / float(fps)
		for _i in range(fps * 10):
			gs.tick_realtime(dt, false)
		var gained: int = gs.hp - 100
		_check(abs(gained - 180) <= 1, "BC-001: 10s safe room heal at %d FPS = %d HP (expected 180 +-1)" % [fps, gained])

	# Leaving safe room resets fractional accumulator
	gs.reset_run()
	gs.in_safe_room = true
	gs.max_hp = 500
	gs.hp = 499
	gs.tick_realtime(0.5, false)
	_check(gs.hp == 500 and is_zero_approx(gs._safe_heal_accum), "BC-001: remainder cleared at max_hp")
	gs.hp = 400
	gs.tick_realtime(0.03, false) # 0.54 HP accumulated
	gs.in_safe_room = false
	gs.tick_realtime(0.03, false)
	_check(is_zero_approx(gs._safe_heal_accum), "BC-001: remainder cleared upon leaving safe room")


func _test_bc003_save_integrity(gs: Node) -> void:
	var save_p: String = gs.SAVE_PATH
	var bak_p: String = gs.SAVE_BAK_PATH
	var tmp_p: String = gs.SAVE_TMP_PATH
	for p in [save_p, bak_p, tmp_p]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(p))

	# 1. Clean round-trip
	gs.reset_run()
	gs.level = 3
	gs.hp = 312
	gs.max_hp = 520
	gs.bp = 777
	gs.current_room_id = "corridor"
	var saved: bool = gs.save_game(Vector2(210.0, 340.0))
	_check(saved, "BC-003: save_game succeeds")

	# Save a second time so backup exists
	gs.bp = 888
	_check(gs.save_game(Vector2(220.0, 350.0)), "BC-003: second save creates backup")
	_check(FileAccess.file_exists(bak_p), "BC-003: backup file created")

	gs.reset_run()
	_check(gs.load_game(), "BC-003: load_game round-trip succeeds")
	_check(gs.level == 3 and gs.hp == 312 and gs.bp == 888 and gs.current_room_id == "corridor", "BC-003: loaded fields match saved state")

	# 2. Truncated primary recovers from backup (bp == 777)
	var f_trunc := FileAccess.open(save_p, FileAccess.WRITE)
	f_trunc.store_string("{ \"version\": 3, \"hp\": 100")
	f_trunc.close()
	gs.reset_run()
	_check(gs.load_game() and gs.bp == 777, "BC-003: truncated primary recovers from verified backup")

	# Remove backup so subsequent corruption tests have no fallback
	DirAccess.remove_absolute(ProjectSettings.globalize_path(bak_p))

	# 3. Future version rejected without wiping current run
	var f_fut := FileAccess.open(save_p, FileAccess.WRITE)
	f_fut.store_string(JSON.stringify({"version": 99, "room_id": "gala_hall", "hp": 100, "max_hp": 445, "level": 1}))
	f_fut.close()
	gs.bp = 1234
	_check(not gs.load_game(), "BC-003: future save version (v99) rejected")
	_check(gs.bp == 1234, "BC-003: failed load does NOT reset active run")

	# 4. Negative values rejected
	var f_neg := FileAccess.open(save_p, FileAccess.WRITE)
	f_neg.store_string(JSON.stringify({"version": 3, "room_id": "gala_hall", "hp": 100, "max_hp": 445, "level": 1, "medkits": -5}))
	f_neg.close()
	_check(not gs.load_game(), "BC-003: negative medkits rejected")

	# 5. Unknown room_id rejected
	var f_room := FileAccess.open(save_p, FileAccess.WRITE)
	f_room.store_string(JSON.stringify({"version": 3, "room_id": "nonexistent_room", "hp": 100, "max_hp": 445, "level": 1}))
	f_room.close()
	_check(not gs.load_game(), "BC-003: unknown room_id rejected")

	# 6. Explicit v2 migration works
	var f_v2 := FileAccess.open(save_p, FileAccess.WRITE)
	f_v2.store_string(JSON.stringify({"version": 2, "room_id": "gala_hall", "hp": 250, "max_hp": 445, "level": 2, "pe": 65.0, "max_pe": 100.0, "pe_lights": 4}))
	f_v2.close()
	_check(gs.load_game() and gs.hp == 250 and is_equal_approx(gs.battery, 65.0) and gs.battery_cells == 4, "BC-003: v2 save migrates cleanly to v3")

	# Clean up test save files
	for p in [save_p, bak_p, tmp_p]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(p))


func _test_bc005_bc013_manna_and_balance(gs: Node) -> void:
	gs.reset_run()
	gs.load_balance_config()
	var rate: float = gs.get_balance("manna", "growth_per_sec", -1.0)
	_check(is_equal_approx(rate, 0.187), "BC-005: growth_per_sec is 0.187 pp/s")
	var sec_to_crisis: float = (70.0 - 14.0) / rate
	_check(sec_to_crisis >= 240.0 and sec_to_crisis <= 360.0, "BC-005: 14%%->70%% crisis in %.1fs (within 4-6 min M4 window)" % sec_to_crisis)

	# BC-013: pause_in_safe_room flag in balance_config actually controls proliferation
	gs.in_safe_room = true
	gs.infection = 20.0
	gs.balance_config["manna"]["pause_in_safe_room"] = true
	gs.tick_realtime(2.0, false)
	_check(is_equal_approx(gs.infection, 20.0), "BC-013: pause_in_safe_room=true pauses MANNA in safe room")
	gs.balance_config["manna"]["pause_in_safe_room"] = false
	gs.tick_realtime(2.0, false)
	_check(gs.infection > 20.1, "BC-013: pause_in_safe_room=false allows MANNA growth in safe room")
	gs.load_balance_config()


func _test_bc002_shot_cancel_and_context(gs: Node, lvl: Node) -> void:
	gs.reset_run()
	gs.is_dialogue_open = false
	gs.is_menu_open = false
	var player: Node = lvl.player
	# Equip tactical_9mm (index 1 in starter weapons)
	var pistol_idx: int = -1
	var knife_idx: int = -1
	for i in range(gs.weapons.size()):
		if gs.weapons[i].id == "tactical_9mm":
			pistol_idx = i
		elif gs.weapons[i].is_melee:
			knife_idx = i
	_check(pistol_idx >= 0 and knife_idx >= 0, "BC-002: found tactical_9mm and melee weapon")
	gs.equip_weapon(pistol_idx)
	gs.weapon_cooldown = 0.0
	player.action_anim = ""

	# Spawn a dummy enemy in clear LOS near player
	var enemy_scene: PackedScene = load("res://src/entities/enemies/deformed_common.tscn") as PackedScene
	var en: Node = enemy_scene.instantiate()
	lvl.add_child(en)
	en.global_position = player.global_position + Vector2(60.0, 0.0)
	var hp_before: int = en.hp
	var mag_before: int = gs.get_equipped_weapon().mag_current

	# Start 9mm shot, then immediately interrupt with damage BEFORE frame 4
	lvl.collision_img = null # clear mask for pure cancel test
	lvl.execute_weapon_attack_on(en, false)
	_check(player.action_anim == "shoot" and not player.ranged_shot_fired, "BC-002: 9mm enters pre-contact shoot anim")
	player.play_action_anim("damage", 1.85)
	_check(en.hp == hp_before and gs.get_equipped_weapon().mag_current == mag_before, "BC-002: damage before shot frame CANCELS shot (0 dmg, 0 ammo spent)")

	# Start 9mm shot, then switch to knife BEFORE frame 4 -> cancelled, no wrong weapon fire
	gs.weapon_cooldown = 0.0
	player.action_anim = ""
	lvl.execute_weapon_attack_on(en, false)
	_check(player.action_anim == "shoot", "BC-002: 9mm starts 2nd shot")
	gs.equip_weapon(knife_idx)
	_check(en.hp == hp_before and gs.weapons[pistol_idx].mag_current == mag_before, "BC-002: weapon switch before shot frame CANCELS shot cleanly")

	# Stale payload with old room_gen is ignored
	lvl._on_player_ranged_shot_frame({
		"kind": "enemy",
		"target": en,
		"weapon_id": "tactical_9mm",
		"ammo_type": "9mm_pb",
		"room_gen": lvl._room_generation - 1,
	})
	_check(en.hp == hp_before, "BC-002: stale room_gen payload ignored")

	en.queue_free()
	await process_frame


func _test_bc007_wall_los_and_ap_pierce(gs: Node, lvl: Node) -> void:
	gs.reset_run()
	gs.is_dialogue_open = false
	gs.is_menu_open = false
	var player: Node = lvl.player
	player.global_position = Vector2(100.0, 100.0)

	# Build a synthetic 400x200 collision mask with a vertical solid wall at x=150..158
	var img := Image.create(400, 200, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for x in range(150, 159):
		for y in range(0, 200):
			img.set_pixel(x, y, Color(1, 1, 1, 1))
	lvl.collision_img = img

	_check(lvl._has_line_of_sight(Vector2(100, 100), Vector2(140, 100)), "BC-007: clear LOS before wall")
	_check(not lvl._has_line_of_sight(Vector2(100, 100), Vector2(190, 100)), "BC-007: wall blocks LOS")

	var enemy_scene: PackedScene = load("res://src/entities/enemies/deformed_common.tscn") as PackedScene
	var blocked_en: Node = enemy_scene.instantiate()
	lvl.add_child(blocked_en)
	blocked_en.global_position = Vector2(190.0, 100.0)
	var b_hp: int = blocked_en.hp

	# Cryo-Shock must not hit enemy behind wall
	gs.battery = 100.0
	gs.battery_heat = 0.0
	lvl.cast_cryo_shock()
	_check(blocked_en.frost_timer <= 0.0, "BC-007: Cryo-Shock blocked by wall")

	# Melee cleave must not hit enemy behind wall
	lvl._on_player_melee_impact({
		"target": blocked_en,
		"weapon": gs.weapons[0],
		"weapon_id": gs.weapons[0].id,
		"shot_dir": Vector2.RIGHT,
		"max_r": 140.0,
		"room_gen": lvl._room_generation,
	})
	_check(blocked_en.hp == b_hp, "BC-007: melee cleave blocked by wall")
	blocked_en.queue_free()

	# AP pierce test: front (x=140), primary (x=180), back1 (x=220), back2 (x=260) in clear room
	lvl.collision_img = null
	var e_front: Node = enemy_scene.instantiate()
	var e_prim: Node = enemy_scene.instantiate()
	var e_back1: Node = enemy_scene.instantiate()
	var e_back2: Node = enemy_scene.instantiate()
	for e in [e_front, e_prim, e_back1, e_back2]:
		lvl.add_child(e)
	e_front.global_position = Vector2(140.0, 100.0)
	e_prim.global_position = Vector2(180.0, 100.0)
	e_back1.global_position = Vector2(220.0, 100.0)
	e_back2.global_position = Vector2(260.0, 100.0)

	var hf0: int = e_front.hp
	var hp0: int = e_prim.hp
	var hb10: int = e_back1.hp
	var hb20: int = e_back2.hp

	# Default AP (pierce_max_extra = 1): hits primary + back1, NOT front, NOT back2
	lvl._execute_single_queued_bullet({
		"target": e_prim,
		"damage": 20,
		"is_crit": false,
		"hit_part": "body",
		"perks": PackedStringArray([]),
		"weapon_id": "m4a1",
		"in_range": true,
		"force_stagger": false,
		"pierce_line": true,
		"pierce_max_extra": 1,
		"room_gen": lvl._room_generation,
	})
	_check(e_prim.hp < hp0, "BC-007: AP hits primary")
	_check(e_front.hp == hf0, "BC-007: AP does NOT pierce enemy in FRONT of primary")
	_check(e_back1.hp < hb10, "BC-007: AP pierces 1st enemy behind primary")
	_check(e_back2.hp == hb20, "BC-007: default AP stops after 1 extra target")

	# Upgraded AP (overpen -> pierce_max_extra = 3): hits back1 AND back2
	var hb2_before: int = e_back2.hp
	lvl._execute_single_queued_bullet({
		"target": e_prim,
		"damage": 20,
		"is_crit": false,
		"hit_part": "body",
		"perks": PackedStringArray(["overpen"]),
		"weapon_id": "m4a1",
		"in_range": true,
		"force_stagger": false,
		"pierce_line": true,
		"pierce_max_extra": 3,
		"room_gen": lvl._room_generation,
	})
	_check(e_back2.hp < hb2_before, "BC-007: overpen upgrade pierces multiple enemies behind primary")

	for e in [e_front, e_prim, e_back1, e_back2]:
		e.queue_free()
	await process_frame


func _test_bc009_multitouch_and_focus_reset(gs: Node, lvl: Node) -> void:
	gs.reset_run()
	gs.is_dialogue_open = false
	gs.is_menu_open = false
	await process_frame
	var hud: Node = lvl.get_node("HUD")
	var joy: Control = hud.get_node("VirtualJoystick")
	var bt: Button = hud.btn_tactical

	# Finger 0 holds joystick, finger 1 opens belt
	var jc: Vector2 = joy.get_global_transform_with_canvas() * (joy.size * 0.5)
	var t0 := InputEventScreenTouch.new(); t0.index = 0; t0.pressed = true; t0.position = jc
	joy._input(t0); hud._input(t0)
	var d0 := InputEventScreenDrag.new(); d0.index = 0; d0.position = jc + Vector2(40, 0)
	joy._input(d0); hud._input(d0)
	var bc: Vector2 = bt.get_global_transform_with_canvas() * (bt.size * 0.5)
	var t1 := InputEventScreenTouch.new(); t1.index = 1; t1.pressed = true; t1.position = bc
	hud._input(t1)
	_check(hud.tactical_panel.visible and joy.active_touch_index == 0, "BC-009: 2nd finger opens belt while joystick held")

	# Focus out clears joystick vector and HUD active touches
	joy.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	hud.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	_check(joy.active_touch_index == -1 and gs.virtual_move_vector == Vector2.ZERO, "BC-009: focus-out resets joystick & move vector")
	_check(hud._active_touches.is_empty(), "BC-009: focus-out clears HUD active touches")
	hud.tactical_panel.visible = false


func _test_bc006_manna_death_sync(gs: Node, eb: Node, lvl: Node) -> void:
	var go_count: Array[int] = [0]
	var cb: Callable = func() -> void: go_count[0] += 1
	eb.game_over_triggered.connect(cb)

	# Path 1: MANNA growth reaches 100% with HP > 0
	gs.reset_run()
	gs.is_dialogue_open = false
	gs.is_menu_open = false
	lvl.player.action_anim = ""
	gs.hp = 300
	gs.infection = 99.9
	gs.in_safe_room = false
	gs.tick_realtime(2.0, false)
	_check(gs.is_game_over and gs.hp > 0, "BC-006: MANNA growth 100%% triggers game over with HP > 0")
	_check(lvl.player.action_anim == "death", "BC-006: Elisabeth plays death anim on MANNA growth death")
	_check(go_count[0] == 1, "BC-006: game_over_triggered fires exactly once (growth)")

	# Path 2: MANNA contact reaches 100% with HP > 0
	go_count[0] = 0
	gs.reset_run()
	gs.is_dialogue_open = false
	gs.is_menu_open = false
	lvl.player.action_anim = ""
	gs.hp = 300
	gs.infection = 92.0
	gs.add_infection(14.0, lvl.player.global_position)
	_check(gs.is_game_over and gs.hp > 0, "BC-006: MANNA contact 100%% triggers game over with HP > 0")
	_check(lvl.player.action_anim == "death", "BC-006: Elisabeth plays death anim on MANNA contact death")
	_check(go_count[0] == 1, "BC-006: game_over_triggered fires exactly once (contact)")

	eb.game_over_triggered.disconnect(cb)
