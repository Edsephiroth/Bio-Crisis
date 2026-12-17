extends SceneTree

## Bio Crisis: Dark Metropolis — Permanent Headless Regression Suite
## Covers Audit 001 (BC-001..013) + Tifa Spec (T-00..T-03, R-01..R-23) + Flinch-Shot & Miss Impact VFX
## Run: godot --headless --audio-driver Dummy --path . -s res://tests/run_all.gd
## CI Canary (T-01): BC_CANARY=fail godot --headless --audio-driver Dummy --path . -s res://tests/run_all.gd

var _passed: int = 0
var _failed: int = 0
const TEST_SAVE_PATH: String = "user://_test_bio_crisis_save.json"
const TEST_AUTOSAVE_PATH: String = "user://_test_bio_crisis_autosave.json"


func _check(cond: bool, label: String) -> void:
	if cond:
		_passed += 1
		print("[PASS] ", label)
	else:
		_failed += 1
		push_error("[FAIL] " + label)
		print("[FAIL] ", label)


func _cleanup_test_saves(gs: Node) -> void:
	for pset in [gs.get_save_paths(), gs.get_autosave_paths()]:
		var paths: Dictionary = pset as Dictionary
		for k in ["primary", "tmp", "bak"]:
			var p: String = str(paths.get(k, ""))
			if p != "" and FileAccess.file_exists(p):
				DirAccess.remove_absolute(ProjectSettings.globalize_path(p))


func _initialize() -> void:
	var gs: Node = root.get_node("GameState")
	var eb: Node = root.get_node("EventBus")

	# T-01: CI canary check
	if OS.get_environment("BC_CANARY") == "fail":
		_check(false, "T-01: CI canary forced failure (BC_CANARY=fail)")
		print("=== SUITE RESULT: %d passed, %d failed ===" % [_passed, _failed])
		quit(1)
		return

	# T-00: Isolate manual & autosave paths so player's real saves are NEVER touched
	gs.save_path_override = TEST_SAVE_PATH
	gs.autosave_path_override = TEST_AUTOSAVE_PATH
	_cleanup_test_saves(gs)

	await _test_t00_real_save_untouched(gs)
	await _test_bc001_fps_independent_heal(gs)
	await _test_bc003_r20_r21_save_service(gs)
	await _test_bc005_bc013_t02_manna_and_balance(gs)
	await _test_r04_overpen_data_and_bench(gs)
	await _test_r11_reload_cancel(gs)
	await _test_r12_cooldowns_and_poise(gs)
	await _test_bc011_combat_resolver_and_context(gs)

	# Load real gameplay scene for interactive/combat/room/UI tests
	var lvl_scene: PackedScene = load("res://src/levels/children_first_hall.tscn") as PackedScene
	var lvl: Node = lvl_scene.instantiate()
	root.add_child(lvl)
	await process_frame
	await process_frame
	gs.is_dialogue_open = false
	gs.is_menu_open = false
	await process_frame

	await _test_bc002_t03_flinch_and_miss_vfx(gs, eb, lvl)
	await _test_r01_autoaim_and_lock_los(gs, lvl)
	await _test_r02_damage_cancels_burst(gs, lvl)
	await _test_bc007_wall_los_and_ap_pierce(gs, lvl)
	await _test_r10_room_progression_and_doors(gs, lvl)
	await _test_r13_hazards_and_persistence(gs, lvl)
	await _test_r33_bc015_flinch_hazard(gs, lvl)
	await _test_r34_bc018_burst_per_bullet_accuracy(gs, lvl)
	await _test_r30_executiva_faro_atlas_and_states(gs, lvl)
	await _test_r35_m870_atlas_and_top_door(gs, lvl)
	await _test_r36_mp5_atlas_and_burst_sync(gs, lvl)
	await _test_r37_physical_interception_pierce_falloff_and_hazards(gs, lvl)
	await _test_r38_bloco1_hygiene_memory_and_ballistics(gs, lvl)
	await _test_r39_bloco2_world_state_persistence_and_save_v4(gs, lvl)
	await _test_r40_bloco3_ma_rooms_and_survivor_npcs(gs, lvl)
	await _test_r41_bloco4_rev11_services_medkits_autosave_and_gates(gs, eb, lvl)
	await _test_r42_j09_01_contracts_nomenclature_portals_services_and_save_v4(gs, lvl)
	await _test_r43_j09_02_greybox_power_t08_a04_t14_and_arsenal(gs, lvl)
	await _test_r44_j09_03_laura_emilly_agatha_a01_a03_el01_and_s01_s02(gs, lvl)
	await _test_r45_j09_04_celestial_order_s02_purge_and_lis_micro_lines(gs, lvl)
	await _test_r46_j09_05_felix_segment2_manifest_pursuer_and_gameover(gs, eb, lvl)
	await _test_r47_j09_06_t08_rescue_boss3_felix_departure_and_service_card(gs, lvl)
	await _test_r48_j09_07_x06_west_annex_biofilm_latents_mutation_and_scene93(gs, lvl)
	await _test_r49_j09_08_cross_audit_and_scope_boundaries(gs, lvl)
	await _test_bc009_r23_multitouch_focus_and_canceled(gs, lvl)
	await _test_bc006_r22_end_run_idempotent(gs, eb, lvl)

	_cleanup_test_saves(gs)
	gs.save_path_override = ""
	gs.autosave_path_override = ""

	# T4-08: explicit scene, audio & static atlas cache teardown before quit to isolate real leaks
	lvl.queue_free()
	var am: Node = root.get_node_or_null("AudioManager")
	if am != null and am.has_method("stop_all"):
		am.call("stop_all")
	await process_frame
	await process_frame
	var atlas_cls_end: Script = load("res://src/utils/character_atlas.gd") as Script
	atlas_cls_end.call("clear_cache")

	print("=== SUITE RESULT: %d passed, %d failed ===" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)


func _test_t00_real_save_untouched(gs: Node) -> void:
	var paths: Dictionary = gs.get_save_paths()
	_check(str(paths["primary"]) == TEST_SAVE_PATH and str(paths["primary"]) != gs.SAVE_PATH, "T-00: test suite uses isolated save_path_override")


func _test_bc001_fps_independent_heal(gs: Node) -> void:
	# Ed's decision #2 (§6.2): default Safe Room does NOT auto-heal HP (hp_regen_per_sec == 0.0)
	gs.reset_run()
	gs.load_balance_config()
	gs.in_safe_room = true
	gs.max_hp = 500
	gs.hp = 100
	for _k in range(600):
		gs.tick_realtime(1.0 / 60.0, false)
	_check(gs.hp == 100, "BC-001/Ed#2: default Safe Room does NOT auto-heal HP (hp=%d)" % gs.hp)

	# Verify fractional accumulator stays FPS-independent if hp_regen_per_sec is configured > 0
	for fps in [30, 60, 120]:
		gs.reset_run()
		gs.balance_config["safe_room"]["hp_regen_per_sec"] = 18.0
		gs.in_safe_room = true
		gs.max_hp = 500
		gs.hp = 100
		var dt: float = 1.0 / float(fps)
		for _i in range(fps * 10):
			gs.tick_realtime(dt, false)
		var gained: int = gs.hp - 100
		_check(abs(gained - 180) <= 1, "BC-001: 10s configured regen at %d FPS = %d HP (expected 180 +-1)" % [fps, gained])

	# Leaving safe room or hitting max_hp clears remainder (verified via observable behavior, no private field)
	gs.reset_run()
	gs.balance_config["safe_room"]["hp_regen_per_sec"] = 18.0
	gs.in_safe_room = true
	gs.max_hp = 500
	gs.hp = 499
	gs.tick_realtime(0.5, false)
	_check(gs.hp == 500, "BC-001: safe room heal caps cleanly at max_hp")
	gs.hp = 400
	gs.tick_realtime(0.05, false) # 0.90 HP accumulated (< 1)
	gs.in_safe_room = false
	gs.tick_realtime(0.05, false) # clears remainder
	gs.in_safe_room = true
	gs.tick_realtime(0.01, false) # only 0.18 HP -> must NOT spill old 0.90 into +1 HP
	_check(gs.hp == 400, "BC-001: fractional remainder cleared upon leaving safe room")
	gs.load_balance_config()


func _test_bc003_r20_r21_save_service(gs: Node) -> void:
	_cleanup_test_saves(gs)
	var paths: Dictionary = gs.get_save_paths()
	var save_p: String = str(paths["primary"])
	var bak_p: String = str(paths["bak"])

	# 1. Clean round-trip + backup creation
	gs.reset_run()
	gs.level = 3
	gs.hp = 312
	gs.max_hp = 520
	gs.bp = 777
	gs.current_room_id = "corridor"
	gs.triggered_hazards["gala_gas_1"] = true
	_check(gs.save_game(Vector2(210.0, 340.0)), "BC-003: SaveService first save succeeds")

	gs.bp = 888
	_check(gs.save_game(Vector2(220.0, 350.0)), "BC-003: second save creates backup")
	_check(FileAccess.file_exists(bak_p), "BC-003: backup .bak file created")

	gs.reset_run()
	_check(gs.load_game(), "BC-003: load_game round-trip succeeds")
	_check(gs.level == 3 and gs.hp == 312 and gs.bp == 888 and gs.current_room_id == "corridor" and gs.triggered_hazards.has("gala_gas_1"), "BC-003: loaded fields & triggered_hazards match")

	# 2. Truncated primary recovers from verified backup (bp == 777)
	var f_trunc := FileAccess.open(save_p, FileAccess.WRITE)
	f_trunc.store_string("{ \"version\": 3, \"hp\": 100")
	f_trunc.close()
	gs.reset_run()
	_check(gs.load_game() and gs.bp == 777, "BC-003: truncated primary recovers from backup")

	DirAccess.remove_absolute(ProjectSettings.globalize_path(bak_p))

	# 3. Future version rejected without mutating active run
	var f_fut := FileAccess.open(save_p, FileAccess.WRITE)
	f_fut.store_string(JSON.stringify({"version": 99, "room_id": "gala_hall", "hp": 100, "max_hp": 445, "level": 1}))
	f_fut.close()
	gs.bp = 1234
	_check(not gs.load_game() and gs.bp == 1234, "BC-003: future version (v99) rejected without resetting run")

	# 4. Negative counter rejected
	var f_neg := FileAccess.open(save_p, FileAccess.WRITE)
	f_neg.store_string(JSON.stringify({"version": 3, "room_id": "gala_hall", "hp": 100, "max_hp": 445, "level": 1, "medkits": -5}))
	f_neg.close()
	_check(not gs.load_game() and gs.bp == 1234, "BC-003: negative medkits rejected")

	# 5. Unknown room_id rejected
	var f_room := FileAccess.open(save_p, FileAccess.WRITE)
	f_room.store_string(JSON.stringify({"version": 3, "room_id": "nonexistent_room", "hp": 100, "max_hp": 445, "level": 1}))
	f_room.close()
	_check(not gs.load_game(), "BC-003: unknown room_id rejected")

	# 6. R-20: defective weapons rejected before reset_run()
	var bad_weapon_cases: Array[Dictionary] = [
		{"label": "unknown weapon id", "weapons": [{"id": "alien_laser", "capacity": 10, "mag_current": 5, "perks": []}]},
		{"label": "perks not array", "weapons": [{"id": "tactical_9mm", "capacity": 15, "mag_current": 10, "perks": "quickdraw"}]},
		{"label": "mag_current > capacity", "weapons": [{"id": "tactical_9mm", "capacity": 15, "mag_current": 99, "perks": []}]},
		{"label": "negative capacity", "weapons": [{"id": "tactical_9mm", "capacity": -3, "mag_current": 0, "perks": []}]},
	]
	for bc in bad_weapon_cases:
		var fw := FileAccess.open(save_p, FileAccess.WRITE)
		fw.store_string(JSON.stringify({"version": 3, "room_id": "gala_hall", "hp": 100, "max_hp": 445, "level": 1, "weapons": bc["weapons"]}))
		fw.close()
		gs.bp = 4321
		_check(not gs.load_game() and gs.bp == 4321, "R-20: defective save (%s) rejected without wiping run" % str(bc["label"]))

	# 7. R-21 (Ed's decision #5): hp > max_hp and battery > max_battery rejected
	var f_hp := FileAccess.open(save_p, FileAccess.WRITE)
	f_hp.store_string(JSON.stringify({"version": 3, "room_id": "gala_hall", "hp": 999, "max_hp": 445, "level": 1}))
	f_hp.close()
	_check(not gs.load_game() and gs.bp == 4321, "R-21: hp > max_hp rejected")

	var f_bat := FileAccess.open(save_p, FileAccess.WRITE)
	f_bat.store_string(JSON.stringify({"version": 3, "room_id": "gala_hall", "hp": 200, "max_hp": 445, "level": 1, "battery": 150.0, "max_battery": 100.0}))
	f_bat.close()
	_check(not gs.load_game() and gs.bp == 4321, "R-21: battery > max_battery rejected")

	# 7b. R-31 / BC-016: invalid types/ranges on exp_to_next, range_px, rate_of_fire, shot_interval rejected before reset_run
	var bc016_cases: Array[Dictionary] = [
		{"label": "exp_to_next array", "data": {"version": 3, "room_id": "gala_hall", "hp": 200, "max_hp": 445, "level": 1, "exp_to_next": []}},
		{"label": "negative rate_of_fire", "data": {"version": 3, "room_id": "gala_hall", "hp": 200, "max_hp": 445, "level": 1, "weapons": [{"id": "tactical_9mm", "rate_of_fire": -1, "capacity": 15, "mag_current": 10, "perks": []}]}},
		{"label": "zero range_px", "data": {"version": 3, "room_id": "gala_hall", "hp": 200, "max_hp": 445, "level": 1, "weapons": [{"id": "tactical_9mm", "range_px": 0.0, "capacity": 15, "mag_current": 10, "perks": []}]}},
		{"label": "negative shot_interval", "data": {"version": 3, "room_id": "gala_hall", "hp": 200, "max_hp": 445, "level": 1, "weapons": [{"id": "tactical_9mm", "shot_interval": -0.2, "capacity": 15, "mag_current": 10, "perks": []}]}},
	]
	for c16 in bc016_cases:
		var f16 := FileAccess.open(save_p, FileAccess.WRITE)
		f16.store_string(JSON.stringify(c16["data"]))
		f16.close()
		gs.bp = 5432
		_check(not gs.load_game() and gs.bp == 5432, "R-31/BC-016: %s rejected before reset_run" % str(c16["label"]))

	# 8. Explicit v2 -> v3 migration
	var f_v2 := FileAccess.open(save_p, FileAccess.WRITE)
	f_v2.store_string(JSON.stringify({"version": 2, "room_id": "gala_hall", "hp": 250, "max_hp": 445, "level": 2, "pe": 65.0, "max_pe": 100.0, "pe_lights": 4}))
	f_v2.close()
	_check(gs.load_game() and gs.hp == 250 and is_equal_approx(gs.battery, 65.0) and gs.battery_cells == 4, "BC-003: v2 save migrates cleanly to v3")

	_cleanup_test_saves(gs)


func _test_bc005_bc013_t02_manna_and_balance(gs: Node) -> void:
	gs.reset_run()
	gs.load_balance_config()
	# T-02: test by M4 target window (4-6 min), NOT hardcoded constant
	var rate: float = gs.get_balance("manna", "growth_per_sec", -1.0)
	_check(rate > 0.0, "T-02/BC-005: growth_per_sec positive (%.4f)" % rate)
	var sec_to_crisis: float = (70.0 - 14.0) / rate
	_check(sec_to_crisis >= 240.0 and sec_to_crisis <= 360.0, "T-02/BC-005: 14%%->70%% crisis in %.1fs (within 240-360s M4 window)" % sec_to_crisis)

	# BC-013: pause_in_safe_room flag controls proliferation
	gs.in_safe_room = true
	gs.infection = 20.0
	gs.balance_config["manna"]["pause_in_safe_room"] = true
	gs.tick_realtime(2.0, false)
	_check(is_equal_approx(gs.infection, 20.0), "BC-013: pause_in_safe_room=true pauses MANNA")
	gs.balance_config["manna"]["pause_in_safe_room"] = false
	gs.tick_realtime(2.0, false)
	_check(gs.infection > 20.1, "BC-013: pause_in_safe_room=false allows MANNA growth")
	gs.load_balance_config()


func _test_r04_overpen_data_and_bench(gs: Node) -> void:
	# Natural on 5.56mm rifle
	var rifle: WeaponData = BioDatabase.create_rifle_556()
	_check(rifle.perks.has("overpen"), "R-04: 5.56mm rifle naturally includes 'overpen' perk")

	# Rare bench mod on firearm (45 BP + 1 SuperTool)
	gs.reset_run()
	gs.equip_weapon(0) # knife (melee)
	gs.bp = 100
	gs.super_tools = 2
	gs.spend_bp_upgrade("gun_overpen")
	_check(not gs.get_equipped_weapon().perks.has("overpen"), "R-04: bench rejects 'overpen' on melee weapon")

	gs.equip_weapon(1) # tactical_9mm
	gs.bp = 20 # insufficient
	gs.spend_bp_upgrade("gun_overpen")
	_check(not gs.get_equipped_weapon().perks.has("overpen"), "R-04: bench rejects 'overpen' when BP < 45")

	gs.bp = 60
	gs.super_tools = 0 # insufficient SuperTool
	gs.spend_bp_upgrade("gun_overpen")
	_check(not gs.get_equipped_weapon().perks.has("overpen"), "R-04: bench rejects 'overpen' when SuperTools == 0")

	gs.super_tools = 1
	gs.spend_bp_upgrade("gun_overpen")
	_check(gs.get_equipped_weapon().perks.has("overpen") and gs.bp == 15 and gs.super_tools == 0, "R-04: rare bench mod installs 'overpen' via real path (45 BP + 1 SuperTool)")


func _test_r11_reload_cancel(gs: Node) -> void:
	gs.reset_run()
	gs.equip_weapon(1) # tactical_9mm
	var w: WeaponData = gs.get_equipped_weapon()
	w.mag_current = 5
	gs.ammo_by_type["9mm_pb"] = 30
	_check(gs.reload_equipped_weapon(false) and gs.is_reloading, "R-11: reload starts")
	gs.apply_damage(10, Vector2(100, 100))
	_check(not gs.is_reloading and is_zero_approx(gs.reload_timer), "R-11: apply_damage cancels reload")
	_check(w.mag_current == 5 and gs.get_ammo_for_type("9mm_pb") == 30, "R-11: cancelled reload leaves mag & reserve untouched")

	# Weapon switch during reload also cancels cleanly
	_check(gs.reload_equipped_weapon(false) and gs.is_reloading, "R-11: second reload starts")
	gs.equip_weapon(0)
	_check(not gs.is_reloading and is_zero_approx(gs.reload_timer), "R-11: weapon switch cancels reload cleanly")


func _test_r12_cooldowns_and_poise(gs: Node) -> void:
	gs.reset_run()
	var knife: WeaponData = gs.weapons[0]
	var pistol: WeaponData = gs.weapons[1]
	var shotgun: WeaponData = gs.weapons[2]
	var rifle: WeaponData = BioDatabase.create_rifle_556()

	gs.weapon_familiarity.clear()
	gs.start_weapon_cooldown(knife)
	var cd_knife: float = gs.weapon_cooldown
	gs.start_weapon_cooldown(pistol)
	var cd_pistol_novice: float = gs.weapon_cooldown
	gs.start_weapon_cooldown(shotgun)
	var cd_shotgun_novice: float = gs.weapon_cooldown
	gs.start_weapon_cooldown(rifle)
	var cd_rifle_novice: float = gs.weapon_cooldown
	_check(cd_knife < cd_pistol_novice and cd_pistol_novice < cd_rifle_novice and cd_rifle_novice < cd_shotgun_novice,
		"R-12: novice cooldown ordering melee (%.2f) < pistol (%.2f) < rifle (%.2f) < shotgun (%.2f)" % [cd_knife, cd_pistol_novice, cd_rifle_novice, cd_shotgun_novice])

	# Familiarity reduces cooldown between novice and expert (via real record_weapon_fire path)
	for _k in range(15):
		gs.record_weapon_fire(shotgun)
	gs.start_weapon_cooldown(shotgun)
	var cd_shotgun_expert: float = gs.weapon_cooldown
	_check(cd_shotgun_expert < cd_shotgun_novice, "R-12: familiarity shortens shotgun cooldown (%.2f -> %.2f)" % [cd_shotgun_novice, cd_shotgun_expert])


func _test_bc011_combat_resolver_and_context(gs: Node) -> void:
	gs.reset_run()
	var ac_cls: Script = load("res://src/combat/attack_context.gd") as Script
	var cr_cls: Script = load("res://src/combat/combat_resolver.gd") as Script
	var pistol: WeaponData = gs.weapons[1]
	var knife: WeaponData = gs.weapons[0]
	var ctx: RefCounted = ac_cls.call("for_ranged", pistol, null, Vector2.RIGHT, 5)
	_check(ctx.call("is_valid_for", 5, pistol, true), "BC-011 #2: AttackContext valid for matching weapon/ammo/room_gen")
	_check(not ctx.call("is_valid_for", 6, pistol, true), "BC-011 #2: AttackContext rejects stale room_gen")
	_check(not ctx.call("is_valid_for", 5, knife, true), "BC-011 #2: AttackContext rejects mismatched weapon")

	# Standalone wall vs floor miss impact raycast (no scene required)
	var wall_img := Image.create(300, 200, false, Image.FORMAT_RGBA8)
	wall_img.fill(Color(0, 0, 0, 0))
	for x in range(140, 160):
		for y in range(0, 200):
			wall_img.set_pixel(x, y, Color(1, 1, 1, 1))
	var wall_imp: Dictionary = cr_cls.call("build_miss_impact", wall_img, Vector2(100, 100), Vector2.RIGHT, Vector2(130, 100), 220.0, Color.YELLOW, false, 0.38)
	_check(bool(wall_imp["hit_wall"]) and str((wall_imp["impact"] as Dictionary)["surface"]) == "wall", "BC-011 #2: CombatResolver detects visible wall miss impact")
	var floor_imp: Dictionary = cr_cls.call("build_miss_impact", null, Vector2(100, 100), Vector2.RIGHT, Vector2(160, 100), 220.0, Color.YELLOW, true, 0.38)
	_check(not bool(floor_imp["hit_wall"]) and str((floor_imp["impact"] as Dictionary)["surface"]) == "floor", "BC-011 #2: CombatResolver falls back to floor scuff/dust impact when open")

	# R-32 / BC-019: thin 3px wall cannot slip through 2px LOS / raycast step
	var thin_img := Image.create(300, 200, false, Image.FORMAT_RGBA8)
	thin_img.fill(Color(0, 0, 0, 0))
	for x in range(150, 153):
		for y in range(0, 200):
			thin_img.set_pixel(x, y, Color(1, 1, 1, 1))
	_check(not cr_cls.call("has_line_of_sight", thin_img, Vector2(100, 100), Vector2(200, 100)), "R-32/BC-019: thin 3px wall blocks LOS")
	var thin_ray: Dictionary = cr_cls.call("raycast_wall_impact", thin_img, Vector2(100, 100), Vector2.RIGHT, 200.0)
	_check(bool(thin_ray["hit_wall"]), "R-32/BC-019: thin 3px wall detected by raycast_wall_impact")


func _test_bc002_t03_flinch_and_miss_vfx(gs: Node, eb: Node, lvl: Node) -> void:
	gs.reset_run()
	gs.is_dialogue_open = false
	gs.is_menu_open = false
	var player: Node = lvl.player
	var pistol_idx: int = 1
	var knife_idx: int = 0
	gs.equip_weapon(pistol_idx)
	gs.weapon_cooldown = 0.0
	player.action_anim = ""
	player.dash_timer = 0.0

	var enemy_scene: PackedScene = load("res://src/entities/enemies/deformed_common.tscn") as PackedScene
	var en: Node = enemy_scene.instantiate()
	lvl.add_child(en)
	en.global_position = player.global_position + Vector2(60.0, 0.0)
	var hp_before: int = en.hp
	var mag_before: int = gs.get_equipped_weapon().mag_current

	# Capture floating texts to ensure NO "ERROU!" text ever appears on misses
	var miss_texts: Array[String] = []
	var ft_cb: Callable = func(txt: String, _pos: Vector2, _col: Color) -> void:
		if txt.find("ERROU") >= 0:
			miss_texts.append(txt)
	eb.floating_text_requested.connect(ft_cb)

	# T-03: Damage via REAL GameState.apply_damage path with deflect_chance=0 -> clean cancel (0 dmg, 0 ammo)
	lvl.collision_img = null
	gs.balance_config["flinch_shot"]["deflect_chance"] = 0.0
	lvl.execute_weapon_attack_on(en, false)
	var cd_started: float = gs.weapon_cooldown
	_check(player.action_anim == "shoot" and not player.ranged_shot_fired, "BC-002: 9mm enters pre-contact shoot anim")
	gs.apply_damage(10, player.global_position)
	_check(en.hp == hp_before and gs.get_equipped_weapon().mag_current == mag_before, "T-03/BC-002: real apply_damage cancels shot cleanly when deflect=0 (0 dmg, 0 ammo)")
	_check(gs.weapon_cooldown >= cd_started - 0.01, "R-12: cancelled shot preserves cooldown penalty")

	# Ed's realism directive: deflect_chance=1.0 + hit_chance_mult=0.0 -> flinch shot misses into floor/wall with physical VFX, NO "ERROU!" text
	gs.weapon_cooldown = 0.0
	player.action_anim = ""
	player.dash_timer = 0.0
	lvl.impact_effects.clear()
	# Put a synthetic wall behind the enemy so stray shots can hit wall or floor
	var img := Image.create(400, 300, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for x in range(250, 265):
		for y in range(0, 300):
			img.set_pixel(x, y, Color(1, 1, 1, 1))
	player.global_position = Vector2(100, 150)
	en.global_position = Vector2(160, 150)
	lvl.collision_img = img
	gs.balance_config["flinch_shot"]["deflect_chance"] = 1.0
	gs.balance_config["flinch_shot"]["hit_chance_mult"] = 0.0
	lvl.execute_weapon_attack_on(en, false)
	gs.apply_damage(10, player.global_position)
	_check(en.hp == hp_before and gs.get_equipped_weapon().mag_current == mag_before - 1, "BC-002/Flinch: deflected flinch shot spends 1 round and misses")
	_check(not lvl.impact_effects.is_empty(), "Flinch/Miss VFX: physical wall/floor impact spawned (surface=%s)" % str(lvl.impact_effects[0]["surface"] if not lvl.impact_effects.is_empty() else "none"))
	_check(miss_texts.is_empty(), "Miss VFX: zero 'ERROU!' floating text emitted")

	# Weapon switch before shot frame ALWAYS cancels cleanly (even when deflect_chance=1.0)
	gs.weapon_cooldown = 0.0
	player.action_anim = ""
	var mag_before_sw: int = gs.get_equipped_weapon().mag_current
	lvl.execute_weapon_attack_on(en, false)
	gs.equip_weapon(knife_idx)
	_check(en.hp == hp_before and gs.weapons[pistol_idx].mag_current == mag_before_sw, "BC-002: weapon switch before shot frame ALWAYS cancels cleanly")

	# Stale room_gen ignored
	lvl._on_player_ranged_shot_frame({
		"kind": "enemy",
		"target": en,
		"weapon_id": "tactical_9mm",
		"ammo_type": "9mm_pb",
		"room_gen": lvl._room_generation - 1,
	})
	_check(en.hp == hp_before, "BC-002: stale room_gen payload ignored")

	eb.floating_text_requested.disconnect(ft_cb)
	gs.load_balance_config()
	en.queue_free()
	await process_frame


func _test_r01_autoaim_and_lock_los(gs: Node, lvl: Node) -> void:
	gs.reset_run()
	gs.is_dialogue_open = false
	gs.is_menu_open = false
	gs.equip_weapon(3) # mp5a5 (instant fire without pre-contact shoot windup)
	gs.weapon_cooldown = 0.0
	lvl.pending_burst_shots.clear()
	var player: Node = lvl.player
	player.action_anim = ""
	player.global_position = Vector2(100, 100)

	# Wall at x=130..138 separating player(100,100) from e_wall(155,100)
	var img := Image.create(400, 300, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for x in range(130, 139):
		for y in range(0, 300):
			img.set_pixel(x, y, Color(1, 1, 1, 1))
	lvl.collision_img = img

	var enemy_scene: PackedScene = load("res://src/entities/enemies/deformed_common.tscn") as PackedScene
	var e_wall: Node = enemy_scene.instantiate()
	var e_vis: Node = enemy_scene.instantiate()
	lvl.add_child(e_wall)
	lvl.add_child(e_vis)
	e_wall.global_position = Vector2(155, 100) # closer (55px) but behind wall
	e_vis.global_position = Vector2(100, 180)  # farther (80px) but clear LOS

	lvl.locked_target = null
	var mag0: int = gs.get_equipped_weapon().mag_current
	lvl.execute_quick_tactical_fire()
	player._physics_process(0.15) # crosses MP5 muzzle frame 3 (0.107s)
	lvl.pending_burst_shots.clear()
	player.action_anim = ""
	_check(lvl.locked_target == e_vis, "R-01: auto-aim selects visible enemy over closer occluded enemy")
	_check(gs.get_equipped_weapon().mag_current == mag0 - 1, "R-01: shot fired once at visible enemy")

	# Remove visible enemy -> only occluded enemy left -> no ammo spent, no cooldown started
	e_vis.queue_free()
	await process_frame
	gs.weapon_cooldown = 0.0
	var mag1: int = gs.get_equipped_weapon().mag_current
	lvl.locked_target = e_wall # simulate lock held when enemy moves behind wall
	lvl._update_locked_target()
	_check(lvl.locked_target == null, "R-01: lock drops when LOS to locked target is lost (Ed's decision #2)")
	lvl.execute_quick_tactical_fire()
	_check(gs.get_equipped_weapon().mag_current == mag1 and is_zero_approx(gs.weapon_cooldown), "R-01: occluded-only target spends 0 ammo and triggers no cooldown")

	e_wall.queue_free()
	await process_frame


func _test_r02_damage_cancels_burst(gs: Node, lvl: Node) -> void:
	gs.reset_run()
	gs.is_dialogue_open = false
	gs.is_menu_open = false
	gs.equip_weapon(3) # mp5a5 (rate_of_fire = 4)
	gs.weapon_cooldown = 0.0
	lvl.collision_img = null
	lvl.player.action_anim = ""
	lvl.player.dash_timer = 0.0

	var enemy_scene: PackedScene = load("res://src/entities/enemies/deformed_common.tscn") as PackedScene
	var en: Node = enemy_scene.instantiate()
	lvl.add_child(en)
	en.global_position = lvl.player.global_position + Vector2(55, 0)
	en.max_hp = 500
	en.hp = 500

	# Force 100% hit chance for deterministic burst queueing
	gs.balance_config["accuracy"]["in_range_smg"] = 1.0
	var mag0: int = gs.get_equipped_weapon().mag_current
	lvl.execute_weapon_attack_on(en, false)
	lvl.player._physics_process(0.15) # crosses MP5 muzzle frame 3 -> bullet 0 fires, 3 queued
	_check(gs.get_equipped_weapon().mag_current == mag0 - 1, "R-02: only 1st bullet of 4-round SMG burst spent immediately")
	_check(lvl.pending_burst_shots.size() == 3, "R-02: remaining 3 burst bullets queued")

	# Take damage via real apply_damage before 2nd bullet fires
	gs.apply_damage(10, lvl.player.global_position)
	_check(lvl.pending_burst_shots.is_empty(), "R-02: apply_damage clears remaining pending_burst_shots")
	_check(gs.get_equipped_weapon().mag_current == mag0 - 1, "R-02: only bullets already fired were spent (Ed's decision #1)")

	gs.load_balance_config()
	en.queue_free()
	await process_frame


func _test_bc007_wall_los_and_ap_pierce(gs: Node, lvl: Node) -> void:
	gs.reset_run()
	gs.is_dialogue_open = false
	gs.is_menu_open = false
	var player: Node = lvl.player
	player.global_position = Vector2(100.0, 100.0)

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

	gs.battery = 100.0
	gs.battery_heat = 0.0
	lvl.cast_cryo_shock()
	_check(blocked_en.frost_timer <= 0.0, "BC-007: Cryo-Shock blocked by wall")

	lvl._on_player_melee_impact({
		"target": blocked_en,
		"weapon": gs.weapons[0],
		"weapon_id": gs.weapons[0].id,
		"shot_dir": Vector2.RIGHT,
		"max_r": 140.0,
		"room_gen": lvl._room_generation,
	})
	_check(blocked_en.hp == b_hp, "BC-007: melee cleave blocked by wall")
	for old_en in lvl.get_tree().get_nodes_in_group("enemies"):
		old_en.queue_free()
	await process_frame

	# AP & overpen pierce: behind_player(60), front(140), primary(180), back1(220), back2(260)
	lvl.collision_img = null
	lvl.active_hazards.clear()
	player.global_position = Vector2(100.0, 100.0)
	var e_behind: Node = enemy_scene.instantiate()
	var e_front: Node = enemy_scene.instantiate()
	var e_prim: Node = enemy_scene.instantiate()
	var e_back1: Node = enemy_scene.instantiate()
	var e_back2: Node = enemy_scene.instantiate()
	for e in [e_behind, e_front, e_prim, e_back1, e_back2]:
		lvl.add_child(e)
		e.set_physics_process(false)
		e.max_hp = 200
		e.hp = 200
	e_behind.global_position = Vector2(60.0, 100.0)
	e_front.global_position = Vector2(140.0, 100.0)
	e_prim.global_position = Vector2(180.0, 100.0)
	e_back1.global_position = Vector2(220.0, 100.0)
	e_back2.global_position = Vector2(260.0, 100.0)

	lvl._execute_single_queued_bullet({
		"target": e_prim, "damage": 20, "is_crit": false, "hit_part": "body",
		"perks": PackedStringArray([]), "weapon_id": "m4a1", "in_range": true,
		"force_stagger": false, "pierce_line": true, "pierce_max_extra": 1, "max_r": 260.0, "room_gen": lvl._room_generation,
	})
	_check(e_behind.hp == 200 and e_front.hp < 200 and e_prim.hp < 200 and e_back1.hp == 200 and e_back2.hp == 200,
		"BC-007: default AP hits interceptor + target behind (2 total), skips behind-player & further enemies")

	var hb2_before: int = e_back2.hp
	lvl._execute_single_queued_bullet({
		"target": e_prim, "damage": 20, "is_crit": false, "hit_part": "body",
		"perks": PackedStringArray(["overpen"]), "weapon_id": "m4a1", "in_range": true,
		"force_stagger": false, "pierce_line": true, "pierce_max_extra": 3, "max_r": 260.0, "room_gen": lvl._room_generation,
	})
	_check(e_behind.hp == 200 and e_back2.hp < hb2_before, "R-04/BC-007: overpen pierces multiple enemies along ray without hitting behind player")

	for e in [e_behind, e_front, e_prim, e_back1, e_back2]:
		e.queue_free()
	await process_frame


func _test_r10_room_progression_and_doors(gs: Node, lvl: Node) -> void:
	gs.reset_run()
	gs.is_dialogue_open = false
	gs.is_menu_open = false
	lvl.load_room("corridor", "padrao")
	await process_frame
	gs.is_dialogue_open = false

	# Find corridor_to_main_hall door (requires_keycard = true)
	var hall_door: Dictionary = {}
	for d in lvl.active_doors:
		if str((d as Dictionary).get("id", "")) == "corridor_to_main_hall":
			hall_door = d as Dictionary
			break
	_check(not hall_door.is_empty(), "R-10: found corridor_to_main_hall door")

	# Without keycard: door refuses transition
	gs.has_keycard = false
	lvl.nearby_interactable = {"type": "door", "data": hall_door, "label": "Porta"}
	lvl.trigger_interact()
	_check(gs.current_room_id == "corridor" and lvl.player.action_anim != "open_door", "R-10: keycard door stays locked when has_keycard=false")

	# With keycard: enters open_door (invulnerable) and refuses double trigger
	gs.has_keycard = true
	lvl.nearby_interactable = {"type": "door", "data": hall_door, "label": "Porta"}
	lvl.trigger_interact()
	var invuln_during_door: bool = lvl.player.is_invulnerable()
	if lvl.player.action_anim == "open_door":
		_check(invuln_during_door, "R-10: Elisabeth is invulnerable during open_door")
		lvl._on_player_open_door_finished(lvl.player.pending_door_payload)
		lvl.player.action_anim = ""
		lvl.player.pending_door_payload = {}
	_check(gs.current_room_id == "main_hall", "R-10: keycard opens transition to main_hall")

	# Save & reload preserves keycard and defeated enemy keys
	gs.defeated_enemy_keys["corridor_0"] = true
	_check(gs.save_game(Vector2(200, 300)), "R-10: save preserves room & keycard")
	gs.reset_run()
	_check(gs.load_game() and gs.has_keycard and gs.defeated_enemy_keys.has("corridor_0"), "R-10: reload restores keycard & defeated enemies")
	_cleanup_test_saves(gs)


func _test_r13_hazards_and_persistence(gs: Node, lvl: Node) -> void:
	gs.reset_run()
	gs.is_dialogue_open = false
	gs.is_menu_open = false
	lvl.load_room("gala_hall", "padrao")
	await process_frame
	gs.is_dialogue_open = false
	_check(not lvl.active_hazards.is_empty(), "R-13: gala_hall spawns hazards")
	var hz: Dictionary = lvl.active_hazards[0]
	var hpos: Vector2 = hz["pos"] as Vector2

	# Knife cannot detonate hazard
	gs.equip_weapon(0)
	lvl.collision_img = null
	lvl.player.global_position = hpos + Vector2(-40, 0)
	lvl.shoot_hazard(hz, false)
	_check(not bool(hz["triggered"]), "R-13: melee knife cannot detonate environmental hazard")

	# Wall blocking LOS prevents detonation & spends 0 ammo
	gs.equip_weapon(3) # mp5a5 (instant fire without pre-contact shoot windup)
	gs.weapon_cooldown = 0.0
	lvl.player.action_anim = ""
	var img := Image.create(700, 600, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var wall_x: int = int(hpos.x - 20)
	for x in range(wall_x, wall_x + 6):
		for y in range(0, 600):
			img.set_pixel(x, y, Color(1, 1, 1, 1))
	lvl.collision_img = img
	var mag_before: int = gs.get_equipped_weapon().mag_current
	lvl.shoot_hazard(hz, false)
	_check(not bool(hz["triggered"]) and gs.get_equipped_weapon().mag_current == mag_before, "R-13: hazard blocked by wall does not detonate & spends 0 ammo")

	# Clear LOS: detonates, hurts Elisabeth without 1-shotting full HP, idempotent, persists on room reload & save
	lvl.collision_img = null
	gs.balance_config["accuracy"]["in_range_smg"] = 1.0
	gs.hp = gs.max_hp
	lvl.player.dash_timer = 0.0
	lvl.shoot_hazard(hz, false)
	lvl.player._physics_process(0.15) # crosses MP5 muzzle frame 3
	lvl.player.action_anim = ""
	gs.load_balance_config()
	_check(bool(hz["triggered"]), "R-13: firearm detonates hazard with clear LOS")
	_check(gs.hp < gs.max_hp and gs.hp > 0, "R-13: hazard blast hurts nearby Elisabeth without 1-shotting full HP")
	var hp_after_blast: int = gs.hp
	gs.weapon_cooldown = 0.0
	lvl.shoot_hazard(hz, false)
	_check(gs.hp == hp_after_blast, "R-13: detonated hazard is idempotent (cannot trigger twice)")

	# Re-entering gala_hall keeps hazard triggered (Ed's decision #4)
	lvl.load_room("gala_hall", "padrao")
	await process_frame
	gs.is_dialogue_open = false
	_check(bool(lvl.active_hazards[0]["triggered"]), "R-13: detonated hazard stays triggered upon re-entering room")


func _test_r33_bc015_flinch_hazard(gs: Node, lvl: Node) -> void:
	gs.reset_run()
	gs.is_dialogue_open = false
	gs.is_menu_open = false
	lvl.load_room("gala_hall", "padrao")
	await process_frame
	gs.is_dialogue_open = false
	lvl.collision_img = null
	gs.equip_weapon(1) # tactical_9mm (uses pre-contact shoot windup)
	var hz: Dictionary = lvl.active_hazards[0]
	var hpos: Vector2 = hz["pos"] as Vector2
	lvl.player.global_position = hpos + Vector2(-80, 0)
	lvl.player.dash_timer = 0.0
	lvl.player.auto_walk_active = false

	# Case 1 (Cora's acceptance): deflect=0 -> 0 ammo spent, hazard NOT triggered
	gs.weapon_cooldown = 0.0
	lvl.player.action_anim = ""
	gs.balance_config["flinch_shot"]["deflect_chance"] = 0.0
	var mag0: int = gs.get_equipped_weapon().mag_current
	lvl.shoot_hazard(hz, false)
	gs.apply_damage(10, lvl.player.global_position)
	_check(not bool(hz["triggered"]) and gs.get_equipped_weapon().mag_current == mag0, "R-33/BC-015: hazard shot with deflect=0 cancels cleanly (0 ammo, not triggered)")

	# Case 2: deflect=1 + hit_chance_mult=0 -> 1 ammo spent, hazard NOT triggered, physical miss VFX spawned
	gs.weapon_cooldown = 0.0
	lvl.player.action_anim = ""
	lvl.impact_effects.clear()
	gs.balance_config["flinch_shot"]["deflect_chance"] = 1.0
	gs.balance_config["flinch_shot"]["hit_chance_mult"] = 0.0
	var mag1: int = gs.get_equipped_weapon().mag_current
	lvl.shoot_hazard(hz, false)
	gs.apply_damage(10, lvl.player.global_position)
	_check(not bool(hz["triggered"]) and gs.get_equipped_weapon().mag_current == mag1 - 1 and not lvl.impact_effects.is_empty(),
		"R-33/BC-015: flinch hazard shot with 0%% hit spends 1 round, does NOT detonate, spawns miss VFX")

	# Case 3: deflect=1 + hit_chance=100% -> 1 ammo spent, hazard detonated once
	gs.weapon_cooldown = 0.0
	lvl.player.action_anim = ""
	gs.balance_config["flinch_shot"]["deflect_chance"] = 1.0
	gs.balance_config["flinch_shot"]["hit_chance_mult"] = 10.0
	gs.balance_config["accuracy"]["in_range_pistol"] = 1.0
	var mag2: int = gs.get_equipped_weapon().mag_current
	lvl.shoot_hazard(hz, false)
	gs.apply_damage(10, lvl.player.global_position)
	_check(bool(hz["triggered"]) and gs.get_equipped_weapon().mag_current == mag2 - 1,
		"R-33/BC-015: flinch hazard shot that beats reduced accuracy spends 1 round and detonates once")

	gs.load_balance_config()


func _test_r34_bc018_burst_per_bullet_accuracy(gs: Node, lvl: Node) -> void:
	gs.reset_run()
	gs.is_dialogue_open = false
	gs.is_menu_open = false
	gs.equip_weapon(3) # mp5a5 (4-round burst)
	gs.weapon_cooldown = 0.0
	lvl.collision_img = null
	lvl.impact_effects.clear()
	lvl.pending_burst_shots.clear()
	lvl.player.action_anim = ""
	lvl.player.dash_timer = 0.0

	var enemy_scene: PackedScene = load("res://src/entities/enemies/deformed_common.tscn") as PackedScene
	var en: Node = enemy_scene.instantiate()
	lvl.add_child(en)
	en.global_position = lvl.player.global_position + Vector2(60, 0)
	var hp0: int = en.hp

	# With 0% hit chance (and no focus/laser bonus), bullet 0 misses into floor/wall AND remaining 3 burst bullets STILL queue & roll independently
	gs.focus_charge = 0.0
	gs.laser_crit_ready = false
	gs.balance_config["accuracy"]["in_range_smg"] = 0.0
	var mag0: int = gs.get_equipped_weapon().mag_current
	lvl.execute_weapon_attack_on(en, false)
	lvl.player._physics_process(0.15) # crosses MP5 muzzle frame 3 -> bullet 0 fires & queues remaining 3
	_check(lvl.pending_burst_shots.size() == 3 and gs.get_equipped_weapon().mag_current == mag0 - 1,
		"R-34/BC-018: missed 1st bullet in SMG burst still queues remaining 3 rounds for per-bullet rolls")
	# Advance time in small steps (0.24s total < 0.42s VFX ttl) so all 3 remaining rounds fire before impact 0 fades
	for _step in range(3):
		lvl._process(0.08)
	_check(lvl.pending_burst_shots.is_empty() and gs.get_equipped_weapon().mag_current == mag0 - 4 and en.hp == hp0 and lvl.impact_effects.size() == 4,
		"R-34/BC-018: all 4 burst rounds rolled independently (pending=%d, spent=%d, dmg=%d, impacts=%d)" % [lvl.pending_burst_shots.size(), mag0 - gs.get_equipped_weapon().mag_current, hp0 - en.hp, lvl.impact_effects.size()])

	gs.load_balance_config()
	en.queue_free()
	await process_frame


func _test_r30_executiva_faro_atlas_and_states(gs: Node, lvl: Node) -> void:
	# 1. Verify merged executiva atlas has all 20 Faro animations + exact 8-dir flip_h mapping
	var atlas_cls: Script = load("res://src/utils/character_atlas.gd") as Script
	var exec_atlas: RefCounted = atlas_cls.call("get_atlas", "executiva")
	_check(exec_atlas != null, "R-30: executiva atlas loaded")
	var all_20_ok: bool = true
	for act in ["reload_sense", "reload_charge", "reload_recovery", "reload_miss"]:
		for d8 in range(8):
			var r: Dictionary = exec_atlas.call("resolve_8dir", act, d8)
			var an: String = str(r.get("anim", ""))
			var expected_flip: bool = (d8 == 3 or d8 == 5 or d8 == 7)
			if an == "" or bool(r.get("flip_h", false)) != expected_flip or float(exec_atlas.call("get_clip_duration", an)) <= 0.0:
				all_20_ok = false
	_check(all_20_ok, "R-30: all 4 Faro actions x 8 dirs resolve with exact flip_h and positive duration")

	# 2. Verify EnemyBase state machine with Cora's proposed timings (0.30 / 0.70 / 0.45 / 0.65 / 1.10s)
	gs.reset_run()
	gs.is_dialogue_open = false
	gs.is_menu_open = false
	var enemy_scene: PackedScene = load("res://src/entities/enemies/deformed_common.tscn") as PackedScene
	var en: Node = enemy_scene.instantiate()
	lvl.add_child(en)
	en.reload_reflex_cooldown = 0.0
	gs.is_reloading = true

	# Standard Executiva (135px) at 200px (visible on screen) must NOT sense reload
	en.global_position = lvl.player.global_position + Vector2(200.0, 0.0)
	en.state = 1 # CHASE
	en.reload_sensory_profile = "standard"
	en._physics_process(0.05)
	_check(en.state == 1, "R-30: standard Executiva at 200px (visible, outside 135px) does NOT trigger reload reflex")

	# Keen-sense Deformado (270px) at 200px DOES sense reload
	en.reload_sensory_profile = "keen"
	en._physics_process(0.05)
	_check(en.state == 5, "R-30: keen-sense Deformado at 200px triggers RELOAD_PERCEIVE")

	# None-sense Deformado (0px) even at 90px does NOT sense reload
	en.state = 1
	en.reload_sensory_profile = "none"
	en.global_position = lvl.player.global_position + Vector2(90.0, 0.0)
	en._physics_process(0.05)
	_check(en.state == 1, "R-30: none-sense Deformado at 90px does NOT trigger reload reflex")

	# Back to standard Executiva inside 135px (110px) -> full Faro cycle
	en.reload_sensory_profile = "standard"
	en.global_position = lvl.player.global_position + Vector2(110.0, 0.0)
	en.state = 1 # CHASE
	en._physics_process(0.05)
	_check(en.state == 5, "R-30: standard Executiva at 110px (inside 135px) triggers RELOAD_PERCEIVE")
	en._physics_process(0.35) # crosses 0.30s perception -> RELOAD_TELEGRAPH
	_check(en.state == 6 and en.anim_elapsed > 0.30, "R-30: RELOAD_PERCEIVE -> RELOAD_TELEGRAPH keeps reload_sense elapsed continuous")
	en._physics_process(0.75) # crosses 0.70s telegraph -> RELOAD_LUNGE
	_check(en.state == 7 and is_zero_approx(en.anim_elapsed), "R-30: RELOAD_TELEGRAPH -> RELOAD_LUNGE resets anim_elapsed for reload_charge")

	# Path A: confirmed hit -> RELOAD_RECOVERY (state=8)
	en.global_position = lvl.player.global_position + Vector2(12.0, 0.0)
	lvl.player.dash_timer = 0.0
	lvl.player.auto_walk_active = false
	lvl.player.action_anim = ""
	en._physics_process(0.02)
	_check(en.state == 8, "R-30: confirmed lunge hit enters RELOAD_RECOVERY (not generic COOLDOWN)")
	en._physics_process(0.70) # crosses 0.65s recovery -> CHASE
	_check(en.state == 1, "R-30: RELOAD_RECOVERY finishes back into CHASE")

	# Path B: dodged/invulnerable contact -> RELOAD_MISS (state=9)
	en.state = 7 # RELOAD_LUNGE
	en.state_timer = 0.40
	en.lunge_dir = Vector2.LEFT
	en.global_position = lvl.player.global_position + Vector2(12.0, 0.0)
	lvl.player.dash_timer = 0.25 # invulnerable dodge
	en._physics_process(0.02)
	_check(en.state == 9, "R-30: dodged lunge enters RELOAD_MISS")
	en._physics_process(1.15) # crosses 1.10s miss_recovery -> CHASE
	_check(en.state == 1, "R-30: RELOAD_MISS finishes back into CHASE")

	# Path C: lunge timeout without contact -> RELOAD_MISS (state=9)
	en.state = 7
	en.state_timer = 0.01
	en.global_position = lvl.player.global_position + Vector2(200.0, 0.0)
	lvl.player.dash_timer = 0.0
	en._physics_process(0.05)
	_check(en.state == 9, "R-30: whiffed lunge timeout enters RELOAD_MISS")

	gs.is_reloading = false
	en.queue_free()
	await process_frame


func _test_r35_m870_atlas_and_top_door(gs: Node, lvl: Node) -> void:
	# 1. Verify M870 compact atlas loads all 6 actions x 8 dirs with side_faces_right=true & shoot events
	var atlas_cls: Script = load("res://src/utils/character_atlas.gd") as Script
	var m870_atlas: RefCounted = atlas_cls.call("get_atlas", "elisabeth_m870")
	_check(m870_atlas != null and bool(m870_atlas.side_faces_right), "R-35: elisabeth_m870 atlas loaded with side_faces_right=true")
	var all_30_ok: bool = true
	var events_ok: bool = true
	if m870_atlas != null:
		for act in ["idle", "walk", "run", "draw", "shoot", "reload"]:
			for d8 in range(8):
				var r: Dictionary = m870_atlas.call("resolve_8dir", act, d8)
				var an: String = str(r.get("anim", ""))
				var expected_flip: bool = (d8 == 2 or d8 == 4 or d8 == 6)
				if an == "" or not an.begins_with(act + "_") or bool(r.get("flip_h", false)) != expected_flip or float(m870_atlas.call("get_clip_duration", an)) <= 0.0:
					all_30_ok = false
				if act == "shoot":
					if int(m870_atlas.call("get_clip_event_frame", an, "muzzle", -1)) != 6 or int(m870_atlas.call("get_clip_event_frame", an, "cancel", -1)) != 18:
						events_ok = false
	_check(all_30_ok, "R-35: M870 resolves all 6 actions x 8 dirs with exact flip_h and positive duration")
	_check(events_ok, "R-35: M870 shoot clips expose muzzle=6 and cancel=18 events")

	# 2. Verify M870 draw, shoot muzzle-frame timing (frame 6 @ 22fps = 0.273s), and standing reload pose
	gs.reset_run()
	gs.is_dialogue_open = false
	gs.is_menu_open = false
	lvl.load_room("gala_hall", "padrao")
	await process_frame
	gs.is_dialogue_open = false
	lvl.collision_img = null
	var player: Node = lvl.player
	player.action_anim = ""
	player.auto_walk_active = false
	player.dash_timer = 0.0

	gs.equip_weapon(0) # knife first so switching to m870 triggers draw
	player.action_anim = ""
	gs.equip_weapon(2) # m870
	_check(player.has_ranged_anim_for("m870") and player.action_anim == "draw", "R-35: equipping M870 triggers draw animation")

	# Shoot enemy with M870 -> windup before frame 6, fires on frame 6
	gs.weapon_cooldown = 0.0
	player.action_anim = ""
	gs.balance_config["accuracy"]["in_range_shotgun"] = 1.0
	var enemy_scene: PackedScene = load("res://src/entities/enemies/deformed_common.tscn") as PackedScene
	var en: Node = enemy_scene.instantiate()
	lvl.add_child(en)
	en.global_position = player.global_position + Vector2(60.0, 0.0)
	var hp0: int = en.hp
	var mag0: int = gs.get_equipped_weapon().mag_current
	lvl.execute_weapon_attack_on(en, false)
	_check(player.action_anim == "shoot" and not player.ranged_shot_fired and gs.get_equipped_weapon().mag_current == mag0,
		"R-35: M870 enters pre-contact shoot windup without spending ammo immediately")
	player._physics_process(0.15) # frame 3 < muzzle(6)
	_check(not player.ranged_shot_fired and gs.get_equipped_weapon().mag_current == mag0,
		"R-35: M870 holds shot before muzzle frame 6")
	player._physics_process(0.20) # total 0.35s >= 6/22s -> fires!
	_check(player.ranged_shot_fired and gs.get_equipped_weapon().mag_current == mag0 - 1 and en.hp < hp0,
		"R-35: M870 fires on muzzle frame 6, spends 1 shell, and damages target")

	# Standing reload with M870 renders reload pose cleanly
	player.action_anim = ""
	gs.weapon_cooldown = 0.0
	gs.ammo_by_type["12g_buck"] = 12
	_check(gs.reload_equipped_weapon(false) and gs.is_reloading, "R-35: M870 reload starts")
	player._physics_process(0.10)
	_check(player.sprite.texture != null, "R-35: M870 standing reload renders valid AtlasTexture")
	gs.is_reloading = false
	gs.reload_timer = 0.0
	gs.load_balance_config()
	en.queue_free()
	await process_frame

	# 3. Verify Gala Hall top door (gala_to_corridor) ALWAYS plays UP (dir8=1) even from far-left edge approach
	var top_door: Dictionary = {}
	for d in lvl.active_doors:
		if str((d as Dictionary).get("id", "")) == "gala_to_corridor":
			top_door = d as Dictionary
			break
	_check(not top_door.is_empty(), "R-35: found gala_to_corridor door in gala_hall")
	player.action_anim = ""
	player.global_position = Vector2(340.0, 165.0) # far-left edge of [338,148,431,178] where old code chose RIGHT!
	lvl.nearby_interactable = {"type": "door", "data": top_door, "label": "Corredor"}
	lvl.trigger_interact()
	_check(player.action_anim == "open_door" and player.dir8 == 1,
		"R-35: gala_to_corridor approached from left edge still opens UP (dir8=1, open_door_cima)")
	player.action_anim = ""
	player.pending_door_payload = {}


func _test_r36_mp5_atlas_and_burst_sync(gs: Node, lvl: Node) -> void:
	# 1. Verify MP5 compact atlas loads all 5 actions x 8 dirs with side_faces_right=true & shoot events
	var atlas_cls: Script = load("res://src/utils/character_atlas.gd") as Script
	var mp5_atlas: RefCounted = atlas_cls.call("get_atlas", "elisabeth_mp5")
	_check(mp5_atlas != null and bool(mp5_atlas.side_faces_right), "R-36: elisabeth_mp5 atlas loaded with side_faces_right=true")
	var all_25_ok: bool = true
	var events_ok: bool = true
	if mp5_atlas != null:
		for act in ["idle", "walk", "run", "draw", "shoot"]:
			for d8 in range(8):
				var r: Dictionary = mp5_atlas.call("resolve_8dir", act, d8)
				var an: String = str(r.get("anim", ""))
				var expected_flip: bool = (d8 == 2 or d8 == 4 or d8 == 6)
				if an == "" or not an.begins_with(act + "_") or bool(r.get("flip_h", false)) != expected_flip or float(mp5_atlas.call("get_clip_duration", an)) <= 0.0:
					all_25_ok = false
				if act == "shoot":
					if int(mp5_atlas.call("get_clip_event_frame", an, "muzzle", -1)) != 3 or int(mp5_atlas.call("get_clip_event_frame", an, "cancel", -1)) != 15:
						events_ok = false
	_check(all_25_ok, "R-36: MP5 resolves all 5 actions x 8 dirs with exact flip_h and positive duration")
	_check(events_ok, "R-36: MP5 shoot clips expose muzzle=3 and cancel=15 events")

	# 2. Verify MP5 draw anim, pre-muzzle hold, and muzzle-frame 4-round burst launch
	gs.reset_run()
	gs.is_dialogue_open = false
	gs.is_menu_open = false
	lvl.collision_img = null
	lvl.pending_burst_shots.clear()
	var player: Node = lvl.player
	player.action_anim = ""
	player.auto_walk_active = false
	player.dash_timer = 0.0

	gs.equip_weapon(0) # knife first so switching to mp5a5 triggers draw
	player.action_anim = ""
	gs.equip_weapon(3) # mp5a5
	_check(player.has_ranged_anim_for("mp5a5") and player.action_anim == "draw", "R-36: equipping MP5 triggers draw animation")

	gs.weapon_cooldown = 0.0
	player.action_anim = ""
	gs.balance_config["accuracy"]["in_range_smg"] = 1.0
	var enemy_scene: PackedScene = load("res://src/entities/enemies/deformed_common.tscn") as PackedScene
	var en: Node = enemy_scene.instantiate()
	lvl.add_child(en)
	en.max_hp = 500
	en.hp = 500
	en.global_position = player.global_position + Vector2(60.0, 0.0)
	var mag0: int = gs.get_equipped_weapon().mag_current
	lvl.execute_weapon_attack_on(en, false)
	_check(player.action_anim == "shoot" and not player.ranged_shot_fired and gs.get_equipped_weapon().mag_current == mag0,
		"R-36: MP5 enters pre-contact shoot windup without spending ammo immediately")
	player._physics_process(0.06) # frame 1 < muzzle(3)
	_check(not player.ranged_shot_fired and gs.get_equipped_weapon().mag_current == mag0,
		"R-36: MP5 holds burst before muzzle frame 3")
	player._physics_process(0.08) # total 0.14s >= 3/28s -> fires bullet 0 & queues 3 burst rounds!
	_check(player.ranged_shot_fired and gs.get_equipped_weapon().mag_current == mag0 - 1 and lvl.pending_burst_shots.size() == 3 and en.hp < 500,
		"R-36: MP5 fires bullet 0 on muzzle frame 3 and queues 3 burst rounds")

	lvl.pending_burst_shots.clear()
	gs.load_balance_config()
	en.queue_free()
	await process_frame


func _test_r37_physical_interception_pierce_falloff_and_hazards(gs: Node, lvl: Node) -> void:
	gs.reset_run()
	gs.is_dialogue_open = false
	gs.is_menu_open = false
	lvl.collision_img = null
	lvl.active_hazards.clear()
	lvl.pending_burst_shots.clear()
	for old_en in lvl.get_tree().get_nodes_in_group("enemies"):
		old_en.queue_free()
	await process_frame
	var player: Node = lvl.player
	player.global_position = Vector2(100.0, 100.0)
	player.action_anim = ""
	player.dash_timer = 0.0
	player.auto_walk_active = false

	var enemy_scene: PackedScene = load("res://src/entities/enemies/deformed_common.tscn") as PackedScene
	var e0: Node = enemy_scene.instantiate() # front interceptor at 140
	var e1: Node = enemy_scene.instantiate() # intended target at 180
	var e2: Node = enemy_scene.instantiate() # behind target at 220
	var e3: Node = enemy_scene.instantiate() # farthest at 260
	for e in [e0, e1, e2, e3]:
		lvl.add_child(e)
		e.set_physics_process(false)
		e.max_hp = 400
		e.hp = 400
	e0.global_position = Vector2(140.0, 100.0)
	e1.global_position = Vector2(180.0, 100.0)
	e2.global_position = Vector2(220.0, 100.0)
	e3.global_position = Vector2(260.0, 100.0)

	# 1. Without Pierce: enemy walking in front (e0) intercepts shot meant for e1; e1 takes 0 dmg!
	lvl._execute_single_queued_bullet({
		"target": e1, "damage": 40, "is_crit": false, "hit_part": "body",
		"perks": PackedStringArray([]), "weapon_id": "mp5a5", "in_range": true,
		"force_stagger": false, "pierce_line": false, "pierce_max_extra": 0,
		"max_r": 240.0, "room_gen": lvl._room_generation,
	})
	_check(e0.hp == 360 and e1.hp == 400 and e2.hp == 400,
		"R-37: non-piercing shot aimed at e1 is physically intercepted by e0 in front (e0=%d, e1=%d)" % [e0.hp, e1.hp])

	# 2. With Pierce (max_extra=3): pierces e0 -> e1 -> e2 -> e3 with strictly decreasing progressive damage!
	for e in [e0, e1, e2, e3]:
		e.hp = 400
	lvl._execute_single_queued_bullet({
		"target": e1, "damage": 40, "is_crit": false, "hit_part": "body",
		"perks": PackedStringArray(["overpen"]), "weapon_id": "m4a1", "in_range": true,
		"force_stagger": false, "pierce_line": true, "pierce_max_extra": 3,
		"max_r": 260.0, "room_gen": lvl._room_generation,
	})
	var d0: int = 400 - e0.hp
	var d1: int = 400 - e1.hp
	var d2: int = 400 - e2.hp
	var d3: int = 400 - e3.hp
	_check(d0 == 40 and d1 < d0 and d2 < d1 and d3 < d2 and d3 > 0,
		"R-37: pierce deals 100%% to 1st hit and strictly decreasing progressive dmg (%d > %d > %d > %d)" % [d0, d1, d2, d3])

	# 3. Environmental hazard (gas cylinder / extinguisher) behind e0:
	#    - Non-piercing shot stops in e0 -> hazard NOT triggered
	#    - Piercing shot passes through e0 and detonates hazard -> hurts Elisabeth/enemies in blast!
	e1.queue_free(); e2.queue_free(); e3.queue_free()
	await process_frame
	player.global_position = Vector2(100.0, 100.0)
	e0.global_position = Vector2(140.0, 100.0)
	e0.hp = 400
	var test_hz: Dictionary = {
		"id": "r37_extinguisher",
		"kind": "gas_cylinder",
		"label": "EXTINTOR DE TESTE",
		"pos": Vector2(195.0, 100.0),
		"radius": 115.0,
		"enemy_dmg": 120,
		"player_dmg": 80,
		"triggered": false,
	}
	lvl.active_hazards.clear()
	lvl.active_hazards.append(test_hz)
	gs.hp = gs.max_hp
	lvl._execute_single_queued_bullet({
		"target": e0, "damage": 30, "is_crit": false, "hit_part": "body",
		"perks": PackedStringArray([]), "weapon_id": "mp5a5", "in_range": true,
		"force_stagger": false, "pierce_line": false, "pierce_max_extra": 0,
		"max_r": 240.0, "room_gen": lvl._room_generation,
	})
	_check(not bool(test_hz["triggered"]) and e0.hp == 370,
		"R-37: non-piercing bullet stopped by e0 does NOT detonate hazard behind")

	# Wall between e0(140) and hazard(195) blocks pierce into hazard
	var wimg := Image.create(300, 200, false, Image.FORMAT_RGBA8)
	wimg.fill(Color(0, 0, 0, 0))
	for x in range(165, 171):
		for y in range(0, 200):
			wimg.set_pixel(x, y, Color(1, 1, 1, 1))
	lvl.collision_img = wimg
	lvl._execute_single_queued_bullet({
		"target": e0, "damage": 30, "is_crit": false, "hit_part": "body",
		"perks": PackedStringArray(["overpen"]), "weapon_id": "m4a1", "in_range": true,
		"force_stagger": false, "pierce_line": true, "pierce_max_extra": 2,
		"max_r": 240.0, "room_gen": lvl._room_generation,
	})
	_check(not bool(test_hz["triggered"]),
		"R-37: wall behind e0 stops piercing bullet from detonating occluded hazard")

	# Clear LOS + Pierce -> passes through e0 and detonates hazard behind (hurting both e0 & Elisabeth in blast radius!)
	lvl.collision_img = null
	player.global_position = Vector2(100.0, 100.0)
	e0.global_position = Vector2(140.0, 100.0)
	var hp_pl_before: int = gs.hp
	var hp_e0_before: int = e0.hp
	lvl._execute_single_queued_bullet({
		"target": e0, "damage": 30, "is_crit": false, "hit_part": "body",
		"perks": PackedStringArray(["overpen"]), "weapon_id": "m4a1", "in_range": true,
		"force_stagger": false, "pierce_line": true, "pierce_max_extra": 2,
		"max_r": 240.0, "room_gen": lvl._room_generation,
	})
	_check(bool(test_hz["triggered"]) and e0.hp <= hp_e0_before - 150 and gs.hp < hp_pl_before,
		"R-37: piercing bullet through e0 detonates hazard behind (trig=%s, e0_dmg=%d, pl_dmg=%d)" % [str(test_hz["triggered"]), hp_e0_before - e0.hp, hp_pl_before - gs.hp])

	# 4. Direct shoot_hazard intercepted by front enemy when weapon has no pierce
	var test_hz2: Dictionary = {
		"id": "r37_extinguisher_2",
		"kind": "gas_cylinder",
		"label": "EXTINTOR 2",
		"pos": Vector2(195.0, 100.0),
		"radius": 115.0,
		"enemy_dmg": 120,
		"player_dmg": 80,
		"triggered": false,
	}
	lvl.active_hazards.clear()
	lvl.active_hazards.append(test_hz2)
	gs.equip_weapon(3) # mp5a5 (no pierce)
	gs.weapon_cooldown = 0.0
	player.action_anim = ""
	player.global_position = Vector2(100.0, 100.0)
	e0.global_position = Vector2(140.0, 100.0)
	gs.balance_config["accuracy"]["in_range_smg"] = 1.0
	e0.hp = 400
	lvl.shoot_hazard(test_hz2, true)
	_check(not bool(test_hz2["triggered"]) and e0.hp < 400,
		"R-37: direct shoot_hazard without pierce intercepted by e0 in front (trig=%s, e0_hp=%d)" % [str(test_hz2["triggered"]), e0.hp])

	# With overpen installed on MP5: shoot_hazard pierces e0 AND detonates test_hz2 behind!
	gs.get_equipped_weapon().perks.append("overpen")
	gs.weapon_cooldown = 0.0
	lvl.shoot_hazard(test_hz2, true)
	_check(bool(test_hz2["triggered"]),
		"R-37: direct shoot_hazard WITH overpen pierces e0 in front and detonates hazard behind")

	# 5. Shotgun spread first-blocker: without pierce front enemy blocks aligned enemy behind; with overpen hits both
	var e_back: Node = enemy_scene.instantiate()
	lvl.add_child(e_back)
	e_back.set_physics_process(false)
	e0.hp = 400
	e_back.max_hp = 400
	e_back.hp = 400
	e0.global_position = Vector2(145.0, 100.0)
	e_back.global_position = Vector2(200.0, 100.0)
	lvl.active_hazards.clear()
	var cr_cls: Script = load("res://src/combat/combat_resolver.gd") as Script
	var sg_no_pierce: Dictionary = cr_cls.call("resolve_shotgun_spread", null, Vector2(100, 100), e_back, Vector2.RIGHT, 0.8, 165.0, 100.0, true, 0.0, Color.YELLOW, [e0, e_back], [], false, 0)
	var eh_no: Dictionary = sg_no_pierce["enemies_hit"] as Dictionary
	var sg_pierce: Dictionary = cr_cls.call("resolve_shotgun_spread", null, Vector2(100, 100), e_back, Vector2.RIGHT, 0.8, 165.0, 100.0, true, 0.0, Color.YELLOW, [e0, e_back], [], true, 2)
	var eh_yes: Dictionary = sg_pierce["enemies_hit"] as Dictionary
	_check(eh_no.has(e0) and not eh_no.has(e_back), "R-37: shotgun spread without pierce stops in front enemy shielding aligned enemy behind")
	_check(eh_yes.has(e0) and eh_yes.has(e_back) and float(eh_yes[e_back]) < float(eh_yes[e0]),
		"R-37: shotgun spread WITH overpen penetrates to enemy behind with progressive damage reduction")

	gs.load_balance_config()
	e0.queue_free()
	e_back.queue_free()
	lvl.active_hazards.clear()
	await process_frame


func _test_r38_bloco1_hygiene_memory_and_ballistics(gs: Node, lvl: Node) -> void:
	# 1. C4-M02 (Ed's decision #1): CRIO-AUTO contains Manna down to 5% residual floor; full 0% purge requires Purge Station + Cartridge
	gs.reset_run()
	gs.is_dialogue_open = false
	gs.is_menu_open = false
	gs.infection = 14.0
	gs.battery = 100.0
	gs.battery_heat = 0.0
	lvl.cast_cryo_self()
	_check(is_equal_approx(gs.infection, 5.0) and gs.infection_pause_timer >= 20.0,
		"R-38/C4-M02: CRIO-AUTO stops at 5%% residual floor (got %.2f%%) and pauses proliferation" % gs.infection)
	gs.battery = 100.0
	gs.battery_heat = 0.0
	lvl.cast_cryo_self()
	_check(is_equal_approx(gs.infection, 5.0),
		"R-38/C4-M02: repeated CRIO-AUTO never zeroes Manna without Purge Station (got %.2f%%)" % gs.infection)
	gs.hp = 200
	gs.in_safe_room = true
	gs.active_purge_station_id = "gala_purge_station"
	gs.purge_cartridges = 1
	var purged_ok: bool = gs.use_purge_station()
	_check(purged_ok and is_zero_approx(gs.infection) and gs.hp == 200,
		"R-38/C4-M02: Purge Station + Cartridge purges Manna to 0%% without healing HP")

	# 2. C4-A01 / T4-04: On-demand weapon atlas loading keeps <= 2 Elisabeth weapon atlases cached (active + 1 warm)
	var atlas_cls: Script = load("res://src/utils/character_atlas.gd") as Script
	atlas_cls.call("clear_cache")
	var player: Node = lvl.player
	gs.equip_weapon(0)
	player.apply_active_character()
	for widx in [0, 1, 2, 3, 1, 2]:
		gs.equip_weapon(widx)
	var cached: Array = atlas_cls.call("get_cached_ids") as Array
	var elis_weapon_count: int = 0
	for cid in cached:
		var s: String = str(cid)
		if s.begins_with("elisabeth_"):
			elis_weapon_count += 1
	var est_mb: float = float(atlas_cls.call("get_estimated_vram_bytes")) / (1024.0 * 1024.0)
	_check(elis_weapon_count <= 2 and est_mb < 105.0,
		"R-38/C4-A01: on-demand weapon cache keeps <=2 weapon atlases (%d cached, est %.1f MiB)" % [elis_weapon_count, est_mb])

	# 3. C4-B09 / C4-B06: Supercover DDA blocks 1px vertical AND 1px 45-degree diagonal walls consistently
	var cr_cls: Script = load("res://src/combat/combat_resolver.gd") as Script
	var img_1px := Image.create(120, 120, false, Image.FORMAT_RGBA8)
	img_1px.fill(Color(0, 0, 0, 0))
	for y in range(0, 120):
		img_1px.set_pixel(60, y, Color(1, 1, 1, 1))
	var los_1px: bool = bool(cr_cls.call("has_line_of_sight", img_1px, Vector2(20, 60), Vector2(100, 60)))
	var ray_1px: Dictionary = cr_cls.call("raycast_wall_impact", img_1px, Vector2(20, 60), Vector2.RIGHT, 80.0)
	_check((not los_1px) and bool(ray_1px["hit_wall"]), "R-38/C4-B09: supercover DDA catches 1px vertical wall in both LOS & raycast")

	var img_diag := Image.create(120, 120, false, Image.FORMAT_RGBA8)
	img_diag.fill(Color(0, 0, 0, 0))
	# 1px anti-diagonal wall: x + y == 100 (blocks ray from (20,20) to (80,80) along +45 deg!)
	for i in range(1, 100):
		img_diag.set_pixel(i, 100 - i, Color(1, 1, 1, 1))
	var los_diag: bool = bool(cr_cls.call("has_line_of_sight", img_diag, Vector2(20, 20), Vector2(80, 80)))
	var ray_diag: Dictionary = cr_cls.call("raycast_wall_impact", img_diag, Vector2(20, 20), Vector2(1, 1).normalized(), 90.0)
	_check((not los_diag) and bool(ray_diag["hit_wall"]), "R-38/C4-B09: supercover DDA catches 1px diagonal wall without corner tunneling")

	# 4. C4-B05 (Ed's decision #3): mid-burst target death keeps original shot_dir (never auto-redirects to side enemy!)
	lvl.collision_img = null
	lvl.active_hazards.clear()
	lvl.impact_effects.clear()
	for old_en in lvl.get_tree().get_nodes_in_group("enemies"):
		old_en.queue_free()
	await process_frame
	player.global_position = Vector2(300.0, 420.0)
	player.velocity = Vector2.ZERO
	player.recoil_velocity = Vector2.ZERO
	player.action_anim = ""
	var enemy_scene: PackedScene = load("res://src/entities/enemies/deformed_common.tscn") as PackedScene
	var e_dead: Node = enemy_scene.instantiate()
	var e_side: Node = enemy_scene.instantiate()
	lvl.add_child(e_dead); lvl.add_child(e_side)
	e_dead.set_physics_process(false); e_side.set_physics_process(false)
	e_dead.global_position = Vector2(360.0, 420.0)
	e_dead.hp = 0 # died mid-burst!
	e_side.global_position = Vector2(300.0, 495.0) # perpendicular DOWN, off the RIGHT ray
	e_side.max_hp = 300; e_side.hp = 300
	var imp_before: int = lvl.impact_effects.size()
	lvl._execute_single_queued_bullet({
		"target": e_dead, "shot_dir": Vector2.RIGHT, "damage": 30, "is_crit": false, "hit_part": "body",
		"perks": PackedStringArray([]), "weapon_id": "mp5a5", "in_range": true,
		"force_stagger": false, "pierce_line": false, "pierce_max_extra": 0, "max_r": 215.0, "room_gen": lvl._room_generation,
	})
	_check(e_side.hp == 300 and lvl.impact_effects.size() > imp_before,
		"R-38/C4-B05: mid-burst target death keeps shot_dir (side enemy untouched, round hits wall/floor)")

	# 5. C4-B02 & C4-B03: per-body back-attack/flinch calculation on actual interceptor (no inherited target bonus)
	e_dead.queue_free(); e_side.queue_free()
	await process_frame
	player.global_position = Vector2(300.0, 420.0)
	player.velocity = Vector2.ZERO
	player.recoil_velocity = Vector2.ZERO
	var e_front: Node = enemy_scene.instantiate()
	var e_far: Node = enemy_scene.instantiate()
	lvl.add_child(e_front); lvl.add_child(e_far)
	e_front.set_physics_process(false); e_far.set_physics_process(false)
	e_front.max_hp = 400; e_front.hp = 400
	e_far.max_hp = 400; e_far.hp = 400
	e_front.global_position = Vector2(350.0, 420.0)
	e_front.dir8 = 2 # LEFT: facing Elisabeth (NOT back-attack!)
	e_far.global_position = Vector2(410.0, 420.0)
	e_far.dir8 = 3 # RIGHT: turned away (back-attack on e_far only)
	# Normal bullet aimed at e_far intercepted by e_front (using projectile_base):
	lvl._execute_single_queued_bullet({
		"target": e_far, "shot_dir": Vector2.RIGHT, "damage": 99, "projectile_base": 20.0,
		"crit_base": 0.0, "focus_ready": false, "armor_pierce": false, "is_crit": false,
		"hit_part": "head", "perks": PackedStringArray([]), "weapon_id": "tactical_9mm",
		"in_range": true, "force_stagger": false, "pierce_line": false, "pierce_max_extra": 0,
		"max_r": 230.0, "room_gen": lvl._room_generation,
	})
	# Point-blank (50px <= 68px) attenuation = 1.25, NOT back-attack (1.0): 20 * 1.25 = 25 (NOT 99 and NOT 25*1.35=34!)
	var front_dmg: int = 400 - e_front.hp
	_check(front_dmg == 25 and e_far.hp == 400,
		"R-38/C4-B03: intercepted e_front computes its own distance/facing damage (%d, expected 25, e_far=%d)" % [front_dmg, e_far.hp])

	# C4-B02: shoot_hazard intercepted by e_front applies flinch 0.70 dmg_mult and resets focus_charge
	var hz_b02: Dictionary = {"id": "r38_hz", "kind": "gas_cylinder", "label": "Gás", "pos": Vector2(410.0, 420.0), "radius": 115.0, "enemy_dmg": 120, "player_dmg": 80, "triggered": false}
	lvl.active_hazards.clear()
	lvl.active_hazards.append(hz_b02)
	gs.equip_weapon(1) # tactical_9mm
	gs.weapon_cooldown = 0.0
	player.action_anim = ""
	gs.focus_charge = 100.0
	gs.balance_config["accuracy"]["in_range_pistol"] = 1.0
	e_front.hp = 400
	lvl.shoot_hazard(hz_b02, true, false)
	var dmg_normal_hz: int = 400 - e_front.hp
	var focus_after_hz: float = gs.focus_charge
	e_front.hp = 400
	gs.weapon_cooldown = 0.0
	gs.balance_config["flinch_shot"]["hit_chance_mult"] = 10.0
	lvl.shoot_hazard(hz_b02, true, true)
	var dmg_flinch_hz: int = 400 - e_front.hp
	_check(dmg_flinch_hz > 0 and dmg_flinch_hz < dmg_normal_hz and focus_after_hz < 50.0,
		"R-38/C4-B02/T4-10: flinch hazard-intercept applies 0.70 mult (%d < %d) and resets focus (%.0f)" % [dmg_flinch_hz, dmg_normal_hz, focus_after_hz])

	# 6. T4-03 (A-02) & REV 1.1 (TS-02): Automated scan confirms zero banned legacy UI strings in UI scripts/scenes/room JSONs
	var banned: Array[String] = ["S-TUNE", "ARMOR TUNE", "STATUS / TUNE", "SuperTool", "PE Light", "ATB READY", "ATB PRONTO", "45 BP", "MEMORY CARD", "Memory Card"]
	var scan_paths: Array[String] = [
		"res://src/ui/inventory_menu.gd",
		"res://src/ui/inventory_menu.tscn",
		"res://src/ui/hud.gd",
		"res://src/ui/hud.tscn",
		"res://src/autoload/game_state.gd",
		"res://assets/rooms/dados/main_hall.json",
	]
	var legacy_hits: Array[String] = []
	for sp in scan_paths:
		var fa := FileAccess.open(sp, FileAccess.READ)
		if fa != null:
			var txt: String = fa.get_as_text()
			fa.close()
			for term in banned:
				if txt.find(term) >= 0:
					legacy_hits.append("%s:%s" % [sp, term])
	_check(legacy_hits.is_empty(), "R-38/T4-03: zero legacy UI strings remain (%s)" % str(legacy_hits))

	# 7. T4-06 & §4.1: All doors in all 3 rooms declare explicit 'dir'; invalid room_id rejected cleanly
	var rdb_cls: Script = load("res://src/data/room_database.gd") as Script
	var all_dirs_explicit: bool = true
	var valid_dirs: Array[String] = ["up", "down", "left", "right"]
	for rid in ["gala_hall", "corridor", "main_hall"]:
		var rdata: Dictionary = rdb_cls.call("get_room", rid) as Dictionary
		for dr_v in (rdata.get("portas", []) as Array):
			var dr: Dictionary = dr_v as Dictionary
			if not valid_dirs.has(str(dr.get("dir", ""))):
				all_dirs_explicit = false
	_check(all_dirs_explicit, "R-38/T4-06: all doors across gala_hall/corridor/main_hall declare explicit 'dir'")
	var prev_rid: String = gs.current_room_id
	_check(not bool(rdb_cls.call("has_room", "invalid_xyz")), "R-38/§4.1: RoomDatabase.has_room rejects unknown room_id")
	lvl.load_room("invalid_xyz")
	_check(gs.current_room_id == prev_rid, "R-38/§4.1: load_room refuses invalid room_id without mutating GameState.current_room_id")

	# 8. C4-B10 / T4-07: M870 shoot movement-cancel stays locked before frame 18 and cancels at/after frame 18
	gs.equip_weapon(2) # m870
	player.action_anim = "shoot"
	player.action_anim_elapsed = 0.0
	player.action_anim_speed = 1.0
	player.ranged_shot_fired = true
	player.pending_ranged_payload = {}
	gs.virtual_move_vector = Vector2.RIGHT
	player._physics_process(0.50) # frame 11 < cancel(18)
	var locked_before_cancel: bool = (player.action_anim == "shoot")
	player._physics_process(0.36) # total 0.86s -> frame 18 >= cancel(18) -> cancels!
	var cancelled_at_18: bool = (player.action_anim == "")
	gs.virtual_move_vector = Vector2.ZERO
	_check(locked_before_cancel and cancelled_at_18, "R-38/C4-B10: M870 locks move before cancel frame 18 and cancels at frame 18")

	gs.load_balance_config()
	e_front.queue_free(); e_far.queue_free()
	lvl.active_hazards.clear()
	await process_frame


func _test_r39_bloco2_world_state_persistence_and_save_v4(gs: Node, lvl: Node) -> void:
	# --- C4-P01: Wound enemy, leave room, return -> same stable ID and exact HP preserved ---
	gs.reset_run()
	gs.is_dialogue_open = false
	gs.is_menu_open = false
	lvl.load_room("gala_hall", "padrao", Vector2(-1, -1), true)
	await process_frame
	var gala_e1: Node = null
	var gala_e2: Node = null
	for n in get_nodes_in_group("enemies"):
		if str(n.get("enemy_key")) == "cf_gala_exec_01":
			gala_e1 = n
		elif str(n.get("enemy_key")) == "cf_gala_exec_02":
			gala_e2 = n
	_check(gala_e1 != null and gala_e2 != null, "R-39/C4-P01: gala_hall spawns stable IDs cf_gala_exec_01 & cf_gala_exec_02")
	var orig_max: int = int(gala_e1.max_hp)
	gala_e1.take_damage(37, false, "body", false, false, "", true)
	var wounded_hp: int = int(gala_e1.hp)
	lvl.load_room("corridor", "vindo_do_salao")
	await process_frame
	lvl.load_room("gala_hall", "vindo_do_corredor")
	await process_frame
	var gala_e1_ret: Node = null
	for n in get_nodes_in_group("enemies"):
		if str(n.get("enemy_key")) == "cf_gala_exec_01":
			gala_e1_ret = n
	_check(gala_e1_ret != null and int(gala_e1_ret.hp) == wounded_hp and int(gala_e1_ret.hp) < orig_max,
		"R-39/C4-P01: returning to gala_hall preserves cf_gala_exec_01 wounded HP (%d/%d)" % [int(gala_e1_ret.hp) if gala_e1_ret != null else -1, orig_max])

	# --- C4-P03: Reordering room JSON inimigos array never changes identity or wounded state ---
	var reordered_room: Dictionary = RoomDatabase.get_room("gala_hall").duplicate(true)
	var arr_rev: Array = (reordered_room.get("inimigos", []) as Array).duplicate(true)
	arr_rev.reverse()
	reordered_room["inimigos"] = arr_rev
	gs.world_state.seed_room_from_data("gala_hall", reordered_room)
	var rec_e1_after_rev: Dictionary = gs.world_state.get_enemy("cf_gala_exec_01")
	_check(int(rec_e1_after_rev.get("hp", -1)) == wounded_hp and str(rec_e1_after_rev.get("id", "")) == "cf_gala_exec_01",
		"R-39/C4-P03: reordering room enemy array preserves cf_gala_exec_01 identity and HP (%d)" % int(rec_e1_after_rev.get("hp", -1)))

	# --- C4-P02: Kill enemy, revisit, advance milestone, save v4/load -> never respawns, unique reward ---
	var gala_e2_now: Node = null
	for n in get_nodes_in_group("enemies"):
		if str(n.get("enemy_key")) == "cf_gala_exec_02":
			gala_e2_now = n
	gala_e2_now.take_damage(999, false, "body", false, false, "", true)
	await process_frame
	var second_grant: bool = gs.mark_enemy_defeated("cf_gala_exec_02")
	gs.set_story_flag("corridor_keycard_obtained")
	_check(gs.save_game(lvl.player.global_position), "R-39/C4-P02: Save v4 succeeds after kill + wound")
	gs.reset_run()
	_check(gs.load_game(), "R-39/C4-P02: Load v4 succeeds")
	lvl.load_room("gala_hall", "padrao", Vector2(-1, -1), true)
	await process_frame
	var found_dead_e2: bool = false
	var found_wounded_e1_after_save: int = -1
	for n in get_nodes_in_group("enemies"):
		if str(n.get("enemy_key")) == "cf_gala_exec_02":
			found_dead_e2 = true
		elif str(n.get("enemy_key")) == "cf_gala_exec_01":
			found_wounded_e1_after_save = int(n.hp)
	_check(not found_dead_e2 and not second_grant and found_wounded_e1_after_save == wounded_hp,
		"R-39/C4-P02: dead cf_gala_exec_02 never respawns/double-rewards & wounded cf_gala_exec_01 persists across Save v4 (hp=%d)" % found_wounded_e1_after_save)

	# --- C4-P07 & Ed #4: Eligible world clock frozen in menus, dialogues, game_over, and Safe Rooms ---
	gs.reset_run()
	gs.current_room_id = "gala_hall"
	gs.is_menu_open = true; gs.tick_realtime(10.0, false); gs.is_menu_open = false
	gs.is_dialogue_open = true; gs.tick_realtime(10.0, false); gs.is_dialogue_open = false
	gs.in_safe_room = true; gs.tick_realtime(25.0, false); gs.in_safe_room = false
	var clk_frozen: float = gs.world_state.world_eligible_sec
	gs.tick_realtime(15.0, false)
	var clk_active: float = gs.world_state.world_eligible_sec
	var corr_e1_elig: float = float(gs.world_state.get_enemy("cf_corridor_exec_01").get("eligible_elapsed_sec", 0.0))
	_check(is_equal_approx(clk_frozen, 0.0) and is_equal_approx(clk_active, 15.0) and is_equal_approx(corr_e1_elig, 15.0),
		"R-39/C4-P07/Ed#4: world_eligible_sec frozen in menu/dialogue/SafeRoom (%.1f) and ticks outside (%.1f)" % [clk_frozen, clk_active])

	# --- C4-P04: Milestone WITHOUT sufficient eligible time -> NO evolution ---
	gs.set_story_flag("corridor_keycard_obtained")
	var evo_no_time: Array[String] = gs.world_state.evaluate_evolutions("gala_hall")
	_check(evo_no_time.is_empty() and str(gs.world_state.get_enemy("cf_corridor_exec_01").get("grade", "")) == "D-01",
		"R-39/C4-P04: milestone without enough eligible time (15s < 60s) does NOT evolve cf_corridor_exec_01")

	# --- C4-P05: Sufficient eligible time WITHOUT milestone -> NO evolution ---
	gs.reset_run()
	gs.current_room_id = "gala_hall"
	gs.in_safe_room = false
	gs.tick_realtime(80.0, false)
	var evo_no_flag: Array[String] = gs.world_state.evaluate_evolutions("gala_hall")
	_check(evo_no_flag.is_empty() and str(gs.world_state.get_enemy("cf_corridor_exec_01").get("grade", "")) == "D-01",
		"R-39/C4-P05: sufficient eligible time (80s) without narrative milestone does NOT evolve cf_corridor_exec_01")

	# --- C4-P06: Milestone + time + eligible off-screen -> evolves ONCE, preserves HP ratio, zero pop-in, persists in Save v4 ---
	gs.world_state.enemies["cf_corridor_exec_01"]["hp"] = 50 # 50 / 95 wounded before evolution
	gs.set_story_flag("corridor_keycard_obtained")
	# While player is IN corridor -> ZERO pop-in!
	var evo_in_room: Array[String] = gs.world_state.evaluate_evolutions("corridor")
	_check(evo_in_room.is_empty() and str(gs.world_state.get_enemy("cf_corridor_exec_01").get("grade", "")) == "D-01",
		"R-39/C4-P06: evolution NEVER pops in while player is inside enemy's active room")
	# Transition from gala_hall -> corridor triggers off-screen evolution cleanly!
	lvl.load_room("gala_hall", "padrao", Vector2(-1, -1), true)
	await process_frame
	lvl.load_room("corridor", "vindo_do_salao")
	await process_frame
	var corr_d02: Node = null
	for n in get_nodes_in_group("enemies"):
		if str(n.get("enemy_key")) == "cf_corridor_exec_01":
			corr_d02 = n
	var expected_d02_max: int = int(round(95.0 * 1.45)) # 138
	var expected_d02_hp: int = int(round(float(expected_d02_max) * (50.0 / 95.0))) # 73
	var evo_repeat: Array[String] = gs.world_state.evaluate_evolutions("gala_hall")
	_check(corr_d02 != null and str(corr_d02.bio_grade) == "D-02" and bool(corr_d02.is_visual_placeholder) and str(corr_d02.reload_sensory_profile) == "keen" and int(corr_d02.max_hp) == expected_d02_max and int(corr_d02.hp) == expected_d02_hp and evo_repeat.is_empty(),
		"R-39/C4-P06: cf_corridor_exec_01 evolves once to D-02 proto with preserved HP ratio (%d/%d, keen)" % [int(corr_d02.hp) if corr_d02 != null else -1, int(corr_d02.max_hp) if corr_d02 != null else -1])
	# Save v4 and reload preserves D-02 evolution!
	gs.save_game(lvl.player.global_position)
	gs.reset_run()
	gs.load_game()
	var d02_after_load: Dictionary = gs.world_state.get_enemy("cf_corridor_exec_01")
	_check(str(d02_after_load.get("grade", "")) == "D-02" and int(d02_after_load.get("hp", -1)) == expected_d02_hp,
		"R-39/C4-P06: Save v4 round-trip preserves evolved D-02 grade & HP")

	# --- C4-P08: Off-screen migration moves single entity without duplicating ---
	gs.reset_run()
	var mig_blocked_active: bool = gs.world_state.migrate_enemy_to_room("cf_gala_exec_03", "corridor", Vector2(200, 300), "gala_hall", "mig_01")
	var mig_ok: bool = gs.world_state.migrate_enemy_to_room("cf_gala_exec_03", "corridor", Vector2(200, 300), "main_hall", "mig_01")
	var mig_dup_event: bool = gs.world_state.migrate_enemy_to_room("cf_gala_exec_03", "gala_hall", Vector2(200, 300), "main_hall", "mig_01")
	var count_e3: int = 0
	for rid_m in RoomDatabase.ROOM_META.keys():
		for r_m in gs.world_state.get_alive_enemies_for_room(str(rid_m)):
			if str(r_m.get("id", "")) == "cf_gala_exec_03":
				count_e3 += 1
	_check(not mig_blocked_active and mig_ok and not mig_dup_event and count_e3 == 1 and str(gs.world_state.get_enemy("cf_gala_exec_03").get("room_id", "")) == "corridor",
		"R-39/C4-P08: off-screen migration moves cf_gala_exec_03 uniquely (count=%d, room=corridor, idempotent)" % count_e3)

	# --- C4-P09: Legacy v3 save migration & strict malformed v4 rejection BEFORE reset_run ---
	var paths: Dictionary = gs.get_save_paths()
	var pri: String = str(paths["primary"])
	_cleanup_test_saves(gs)
	var v3_save: Dictionary = {
		"version": 3,
		"room_id": "corridor",
		"player_x": 237.5,
		"player_y": 500.0,
		"level": 2,
		"exp": 5,
		"exp_to_next": 8,
		"hp": 310,
		"max_hp": 445,
		"battery": 75.0,
		"max_battery": 100.0,
		"base_attack": 25,
		"bp": 88,
		"play_time_seconds": 120.0,
		"has_keycard": true,
		"defeated_enemy_keys": {"gala_hall_e_0": true, "main_hall_boss": true},
		"seen_dialogues": {"note_stranger": true},
	}
	var f_v3 := FileAccess.open(pri, FileAccess.WRITE)
	f_v3.store_string(JSON.stringify(v3_save))
	f_v3.close()
	var v3_ok: bool = gs.load_game()
	_check(v3_ok and gs.is_enemy_defeated("cf_gala_exec_01") and gs.is_enemy_defeated("cf_main_hall_alpha_01") and not gs.is_enemy_defeated("cf_gala_exec_02") and gs.has_story_flag("corridor_keycard_obtained") and gs.has_document("note_stranger"),
		"R-39/C4-P09: v3 save migrates cleanly to v4 mapping legacy enemy IDs, keycard flag & documents")

	gs.bp = 9876
	var bad_v4_cases: Array[Dictionary] = [
		{"label": "negative world_eligible_sec", "ws": {"world_eligible_sec": -5.0}},
		{"label": "invalid enemy room_id", "ws": {"enemies": {"cf_gala_exec_01": {"id": "cf_gala_exec_01", "alive": true, "room_id": "void_room", "grade": "D-01", "hp": 50, "max_hp": 95}}}},
		{"label": "invalid bio grade", "ws": {"enemies": {"cf_gala_exec_01": {"id": "cf_gala_exec_01", "alive": true, "room_id": "gala_hall", "grade": "OMEGA_99", "hp": 50, "max_hp": 95}}}},
		{"label": "alive enemy with hp=0", "ws": {"enemies": {"cf_gala_exec_01": {"id": "cf_gala_exec_01", "alive": true, "room_id": "gala_hall", "grade": "D-01", "hp": 0, "max_hp": 95}}}},
		{"label": "mismatched key/id", "ws": {"enemies": {"cf_gala_exec_01": {"id": "cf_gala_exec_99", "alive": true, "room_id": "gala_hall", "grade": "D-01", "hp": 50, "max_hp": 95}}}},
	]
	for bc in bad_v4_cases:
		_cleanup_test_saves(gs)
		var bad_p: Dictionary = v3_save.duplicate(true)
		bad_p["version"] = 4
		bad_p["world_state"] = bc["ws"]
		var fb := FileAccess.open(pri, FileAccess.WRITE)
		fb.store_string(JSON.stringify(bad_p))
		fb.close()
		var ok_b: bool = gs.load_game()
		_check(not ok_b and gs.bp == 9876, "R-39/C4-P09: malformed v4 save (%s) rejected without wiping run" % str(bc["label"]))
	_cleanup_test_saves(gs)

	# --- C4-P13: Safe Room AI barrier keeps enemies & projectiles out and pauses Manna ---
	gs.reset_run()
	gs.seen_dialogues["intro_gala"] = true
	lvl.load_room("gala_hall", "padrao", Vector2(-1, -1), true)
	await process_frame
	gs.is_dialogue_open = false
	gs.is_menu_open = false
	var sr: Rect2 = lvl.safe_room_rect
	lvl.player.global_position = sr.get_center()
	gs.in_safe_room = true
	gs.infection = 25.0
	var hp_before_sr: int = gs.hp
	var sr_enemy: Node = null
	for n in get_nodes_in_group("enemies"):
		if n is Node2D and n.has_method("take_damage"):
			sr_enemy = n
			break
	sr_enemy.global_position = sr.get_center() # force enemy inside safe room to test barrier
	sr_enemy.state = sr_enemy.AIState.CHASE
	sr_enemy._physics_process(0.05)
	gs.tick_realtime(5.0, false)
	# Also fire an enemy projectile from outside toward the Safe Room
	lvl.enemy_projectiles.clear()
	lvl._on_enemy_projectile_spawned(Vector2(sr.end.x + 25.0, sr.get_center().y), Vector2.LEFT, 25, "poison")
	for _p in range(15):
		lvl._process(0.05)
	_check(not sr.has_point(sr_enemy.global_position) and int(sr_enemy.state) == int(sr_enemy.AIState.IDLE) and gs.hp == hp_before_sr and is_equal_approx(gs.infection, 25.0) and lvl.enemy_projectiles.is_empty(),
		"R-39/C4-P13: Safe Room AI barrier ejects enemy to IDLE, dissipates projectiles, protects HP & pauses Manna")


func _test_r40_bloco3_ma_rooms_and_survivor_npcs(gs: Node, lvl: Node) -> void:
	# --- C4-P10: Ma room with allow_auto_spawn=false stays strictly empty across migration & revisits ---
	gs.reset_run()
	gs.seen_dialogues["intro_gala"] = true
	gs.seen_dialogues["enter_corridor"] = true
	gs.world_state.register_room_ma_policy("corridor", "anticipatory", false)
	var ma_mig_blocked: bool = gs.world_state.migrate_enemy_to_room("cf_gala_exec_03", "corridor", Vector2(200, 300), "main_hall", "ma_block_test")
	lvl.load_room("corridor", "vindo_do_salao", Vector2(-1, -1), true)
	await process_frame
	gs.is_dialogue_open = false
	gs.is_menu_open = false
	var ma_enemies_1: int = get_nodes_in_group("enemies").size()
	gs.set_story_flag("corridor_keycard_obtained")
	gs.tick_realtime(120.0, false)
	lvl.load_room("gala_hall", "padrao")
	await process_frame
	lvl.load_room("corridor", "vindo_do_salao")
	await process_frame
	var ma_enemies_2: int = get_nodes_in_group("enemies").size()
	_check(not ma_mig_blocked and ma_enemies_1 == 0 and ma_enemies_2 == 0 and gs.world_state.get_room_ma_mode("corridor") == "anticipatory",
		"R-40/C4-P10: Ma room refuses off-screen migration & stays strictly empty across revisits (e1=%d, e2=%d)" % [ma_enemies_1, ma_enemies_2])

	# --- C4-P11 + Ed #1: Physical friendly fire (non-pierce stops on NPC; pierce penetrates with falloff; hazard hurts NPC) ---
	gs.reset_run()
	gs.seen_dialogues["intro_gala"] = true
	lvl.load_room("gala_hall", "padrao", Vector2(-1, -1), true)
	await process_frame
	gs.is_dialogue_open = false
	gs.is_menu_open = false
	for old_e in get_nodes_in_group("enemies"):
		old_e.remove_from_group("enemies")
		old_e.queue_free()
	await process_frame

	var player: Node = lvl.player
	player.global_position = Vector2(240, 460)
	player.velocity = Vector2.ZERO
	player.recoil_velocity = Vector2.ZERO

	gs.world_state.register_npc({
		"id": "cf_survivor_proto_01",
		"display_name": "Sobrevivente Proto",
		"atlas_id": "felix",
		"room_id": "gala_hall",
		"pos": [320.0, 460.0],
		"max_hp": 140,
		"hp": 140,
	})
	var npc_rec: Dictionary = gs.world_state.get_npc("cf_survivor_proto_01")
	var npc_node: Node = lvl._spawn_npc_from_record(npc_rec)
	npc_node.set_physics_process(false)
	npc_node.global_position = Vector2(320, 460)

	var en_back: Node = lvl.ENEMY_SCENE.instantiate()
	en_back.global_position = Vector2(400, 460)
	en_back.max_hp = 400
	en_back.hp = 400
	en_back.set_physics_process(false)
	lvl.entities_root.add_child(en_back)
	await process_frame
	en_back.hp = 400
	player.global_position = Vector2(240, 460)
	npc_node.global_position = Vector2(320, 460)

	# Non-piercing shot aimed at en_back -> physically intercepted by npc_node (friendly fire!)
	lvl._execute_single_queued_bullet({
		"target": en_back,
		"shot_dir": Vector2.RIGHT,
		"damage": 30,
		"is_crit": false,
		"hit_part": "body",
		"perks": PackedStringArray(),
		"weapon_id": "tactical_9mm",
		"consume_ammo": false,
		"color": Color.YELLOW,
		"width": 2.4,
		"jitter": 0.0,
		"recoil_push": 0.0,
		"recoil_rec": 0.0,
		"apply_perks": false,
		"force_stagger": false,
		"in_range": true,
		"bonus_tag": "",
		"burn": false,
		"pierce_line": false,
		"pierce_max_extra": 0,
		"hit_chance": 1.0,
		"flinch_shot": false,
		"max_r": 260.0,
		"room_gen": lvl._room_generation,
		"push_back": 0.0,
	})
	var npc_hp_after_ff: int = int(npc_node.hp)
	var en_hp_after_ff: int = int(en_back.hp)
	_check(npc_hp_after_ff == 110 and en_hp_after_ff == 400 and str(npc_node.mission_state) == "injured",
		"R-40/Ed#1: non-piercing shot aimed at enemy hits blocking NPC (friendly fire: npc=%d, en=%d, state=%s)" % [npc_hp_after_ff, en_hp_after_ff, str(npc_node.mission_state)])

	# Piercing shot hits NPC (100% = 30) AND penetrates to enemy behind (72% = 22)!
	lvl._execute_single_queued_bullet({
		"target": en_back,
		"shot_dir": Vector2.RIGHT,
		"damage": 30,
		"is_crit": false,
		"hit_part": "body",
		"perks": PackedStringArray(["overpen"]),
		"weapon_id": "m4a1",
		"consume_ammo": false,
		"color": Color.CYAN,
		"width": 2.4,
		"jitter": 0.0,
		"recoil_push": 0.0,
		"recoil_rec": 0.0,
		"apply_perks": false,
		"force_stagger": false,
		"in_range": true,
		"bonus_tag": "",
		"burn": false,
		"pierce_line": true,
		"pierce_max_extra": 2,
		"hit_chance": 1.0,
		"flinch_shot": false,
		"max_r": 300.0,
		"room_gen": lvl._room_generation,
		"push_back": 0.0,
	})
	_check(int(npc_node.hp) == 80 and int(en_back.hp) == 378,
		"R-40/Ed#1: piercing shot hits NPC (100%%) & pierces to enemy behind with falloff (npc=%d, en=%d)" % [int(npc_node.hp), int(en_back.hp)])

	# Environmental hazard blast damages nearby NPC
	var hz_npc: Dictionary = {"id": "test_npc_hz", "kind": "gas_cylinder", "pos": Vector2(335, 460), "radius": 90.0, "enemy_dmg": 100, "player_dmg": 40, "triggered": false}
	lvl._detonate_hazard(hz_npc, "tactical_9mm", false, false)
	_check(int(npc_node.hp) == 46, "R-40/Ed#1: environmental hazard blast damages nearby SurvivorNPC (hp=%d)" % int(npc_node.hp))

	# --- C4-P11 + Ed #2: D-00 contamination + Veggie Extract stabilization + Medkit heal ---
	npc_node.take_friendly_or_hostile_damage(10, "enemy", 20.0)
	_check(str(npc_node.bio_grade) == "D-00" and str(npc_node.mission_state) == "contaminated" and not bool(npc_node.stabilized),
		"R-40/C4-P11: enemy Manna hit contaminates NPC to D-00 (grade=%s, state=%s)" % [str(npc_node.bio_grade), str(npc_node.mission_state)])

	var veg_before: int = gs.veggie_extracts
	var stab_ok: bool = gs.use_veggie_extract_on_npc("cf_survivor_proto_01", npc_node.global_position)
	npc_node.sync_from_world_state()
	_check(stab_ok and gs.veggie_extracts == veg_before - 1 and bool(npc_node.stabilized) and str(npc_node.bio_grade) == "D-00",
		"R-40/Ed#2: Veggie Extract stabilizes D-00 NPC while preserving bio_grade=D-00 (hp=%d)" % int(npc_node.hp))

	var med_before: int = gs.medkits
	var med_ok: bool = gs.use_medkit_on_npc("cf_survivor_proto_01", npc_node.global_position, "m")
	npc_node.sync_from_world_state()
	_check(med_ok and gs.medkits == med_before - 1 and int(npc_node.hp) == 140,
		"R-40/Ed#2: Medkit heals wounded SurvivorNPC to full HP (%d/140)" % int(npc_node.hp))

	# Stabilized D-00 NPC NEVER turns into D-01 even after 120s off-screen!
	gs.world_state.npcs["cf_survivor_proto_01"]["room_id"] = "corridor"
	gs.tick_realtime(120.0, false)
	var turned_stab: Array[String] = gs.world_state.evaluate_npc_progressions("gala_hall")
	_check(turned_stab.is_empty() and str(gs.world_state.get_npc("cf_survivor_proto_01").get("mission_state", "")) != "turned_d01",
		"R-40/Ed#2: stabilized D-00 NPC does NOT turn into D-01 after 120s off-screen")

	# --- C4-P11: Unstabilized D-00 turns into persistent D-01 off-screen & NPC death NEVER causes Elisabeth Game Over ---
	gs.world_state.register_npc({
		"id": "cf_survivor_proto_02",
		"display_name": "Bêbado Proto",
		"atlas_id": "felix",
		"room_id": "corridor",
		"pos": [220.0, 420.0],
		"max_hp": 120,
		"hp": 90,
		"mission_state": "contaminated",
		"bio_grade": "D-00",
		"infection": 35.0,
		"stabilized": false,
	})
	gs.current_room_id = "gala_hall"
	gs.in_safe_room = false
	gs.tick_realtime(100.0, false)
	var turned_ids: Array[String] = gs.world_state.evaluate_npc_progressions("gala_hall")
	var turned_repeat: Array[String] = gs.world_state.evaluate_npc_progressions("gala_hall")
	var rec_02: Dictionary = gs.world_state.get_npc("cf_survivor_proto_02")
	_check(turned_ids.size() == 1 and turned_repeat.is_empty() and str(rec_02.get("mission_state", "")) == "turned_d01" and str(rec_02.get("bio_grade", "")) == "D-01" and gs.world_state.has_enemy("turned_cf_survivor_proto_02") and not gs.is_game_over,
		"R-40/C4-P11: unstabilized D-00 turns once off-screen into D-01 enemy without Elisabeth Game Over")

	# Killing a SurvivorNPC marks permanent dead state & NEVER triggers Elisabeth's Game Over!
	npc_node.take_friendly_or_hostile_damage(999, "friendly_fire", 0.0)
	_check(int(npc_node.hp) == 0 and str(gs.world_state.get_npc("cf_survivor_proto_01").get("mission_state", "")) == "dead" and not gs.is_game_over,
		"R-40/C4-P11: NPC death persists permanently as 'dead' and NEVER triggers Elisabeth Game Over")

	# --- C4-P11: Survival flee reflex & Safe Room shelter ---
	gs.world_state.register_npc({
		"id": "cf_survivor_proto_03",
		"display_name": "Agatha Proto",
		"atlas_id": "agatha",
		"room_id": "gala_hall",
		"pos": [340.0, 460.0],
		"max_hp": 140,
		"hp": 140,
	})
	var npc_flee: Node = lvl._spawn_npc_from_record(gs.world_state.get_npc("cf_survivor_proto_03"))
	npc_flee.global_position = Vector2(340, 460)
	en_back.global_position = Vector2(400, 460) # 60px to the right -> NPC should flee left/south
	var x_before_flee: float = npc_flee.global_position.x
	for _f in range(5):
		npc_flee._physics_process(0.05)
	var fled_ok: bool = bool(npc_flee.in_danger) and int(npc_flee.behavior) == int(npc_flee.NPCBehavior.FLEE_THREAT) and npc_flee.global_position.x < x_before_flee
	npc_flee.global_position = lvl.safe_room_rect.get_center()
	npc_flee._physics_process(0.05)
	var sheltered_ok: bool = bool(npc_flee.escorted_to_safe) and int(npc_flee.behavior) == int(npc_flee.NPCBehavior.SAFE_SHELTER)
	_check(fled_ok and sheltered_ok, "R-40/C4-P11: SurvivorNPC flees nearby enemy threat and enters SAFE_SHELTER in Safe Room")

	# --- Save v4 Round-Trip & Strict Validation for NPCs & Ma Policies ---
	_check(gs.save_game(player.global_position), "R-40/Save v4: save with NPCs & Ma policies succeeds")
	gs.reset_run()
	_check(gs.load_game(), "R-40/Save v4: load restores NPCs & Ma policies")
	var loaded_01: Dictionary = gs.world_state.get_npc("cf_survivor_proto_01")
	var loaded_02: Dictionary = gs.world_state.get_npc("cf_survivor_proto_02")
	var loaded_03: Dictionary = gs.world_state.get_npc("cf_survivor_proto_03")
	_check(str(loaded_01.get("mission_state", "")) == "dead" and str(loaded_02.get("mission_state", "")) == "turned_d01" and bool(loaded_03.get("escorted_to_safe", false)),
		"R-40/Save v4: NPC outcomes (dead / turned_d01 / sheltered) persist cleanly across Save v4 reload")

	# Malformed NPC & Ma policy v4 payloads rejected BEFORE reset_run
	var paths4: Dictionary = gs.get_save_paths()
	var pri4: String = str(paths4["primary"])
	gs.bp = 7654
	var bad_b3_cases: Array[Dictionary] = [
		{"label": "invalid npc mission_state", "ws": {"npcs": {"n1": {"id": "n1", "room_id": "gala_hall", "mission_state": "flying", "bio_grade": "none", "hp": 100, "max_hp": 140}}}},
		{"label": "invalid npc bio_grade", "ws": {"npcs": {"n1": {"id": "n1", "room_id": "gala_hall", "mission_state": "safe", "bio_grade": "D-99", "hp": 100, "max_hp": 140}}}},
		{"label": "dead npc with hp > 0", "ws": {"npcs": {"n1": {"id": "n1", "room_id": "gala_hall", "mission_state": "dead", "bio_grade": "none", "hp": 50, "max_hp": 140}}}},
		{"label": "invalid ma_mode", "ws": {"ma_policies": {"gala_hall": {"ma_mode": "chaos_mode", "allow_auto_spawn": false}}}},
	]
	for bc3 in bad_b3_cases:
		_cleanup_test_saves(gs)
		var bad3: Dictionary = {
			"version": 4,
			"room_id": "gala_hall",
			"hp": 300,
			"max_hp": 445,
			"level": 1,
			"world_state": bc3["ws"],
		}
		var fb3 := FileAccess.open(pri4, FileAccess.WRITE)
		fb3.store_string(JSON.stringify(bad3))
		fb3.close()
		_check(not gs.load_game() and gs.bp == 7654, "R-40/C4-P09: malformed Bloco 3 save (%s) rejected before reset_run" % str(bc3["label"]))
	_cleanup_test_saves(gs)

	en_back.queue_free()
	npc_node.queue_free()
	npc_flee.queue_free()
	await process_frame


func _test_r41_bloco4_rev11_services_medkits_autosave_and_gates(gs: Node, eb: Node, lvl: Node) -> void:
	_cleanup_test_saves(gs)
	var player: Node = lvl.player

	# --- A09: Safe Room hp_regen_per_sec fallback is strictly 0.0 even when balance_config is empty ---
	gs.reset_run(true)
	gs.balance_config = {}
	gs.hp = 200
	gs.max_hp = 445
	gs.in_safe_room = true
	gs.tick_realtime(5.0, false)
	_check(gs.hp == 200, "R-41/A09: Safe Room fallback hp_regen_per_sec is 0.0 even with missing balance_config (hp=%d)" % gs.hp)
	gs.load_balance_config()

	# --- TS-01 & A06-A08: Campaign starts with 0 Medkits; S/M/L heal 30%/60%/100%, zero Manna reduction, no random drops ---
	gs.reset_run(true)
	_check(gs.campaign_mode and gs.medkits_s == 0 and gs.medkits_m == 0 and gs.medkits_l == 0 and gs.medkits == 0,
		"R-41/TS-01: campaign_mode starts with 0 Medkits (S/M/L = 0)")
	gs.add_medkit_tier("s", 1)
	gs.add_medkit_tier("m", 1)
	gs.add_medkit_tier("l", 1)
	gs.max_hp = 500
	gs.hp = 100
	gs.infection = 42.0
	var s_ok: bool = gs.use_medkit_tier("s") # +150 -> 250
	var hp_after_s: int = gs.hp
	var m_ok: bool = gs.use_medkit_tier("m") # +300 -> 500 (clamped)
	var hp_after_m: int = gs.hp
	gs.hp = 50
	var l_ok: bool = gs.use_medkit_tier("l") # +500 -> 500
	var hp_after_l: int = gs.hp
	_check(s_ok and hp_after_s == 250 and m_ok and hp_after_m == 500 and l_ok and hp_after_l == 500 and is_equal_approx(gs.infection, 42.0) and gs.medkits == 0,
		"R-41/A06-A08: Medkits S/M/L heal 30%%/60%%/100%% (%d/%d/%d) without reducing Manna (%.1f%%)" % [hp_after_s, hp_after_m, hp_after_l, gs.infection])
	# Verify random Medkit drops disabled in campaign mode
	var drop_flag_camp: bool = gs.get_balance_bool("medkits", "campaign_random_drops_enabled", true)
	_check(not drop_flag_camp, "R-41/TS-01: campaign_random_drops_enabled is false in combat_balance.json")

	# Authorial Medkit S/M/L pickup collected once & persisted across Save v4
	gs.seen_dialogues["intro_gala"] = true
	lvl.load_room("gala_hall", "padrao", Vector2(-1, -1), true)
	await process_frame
	gs.is_dialogue_open = false
	gs.is_menu_open = false
	player.auto_walk_active = false
	player.global_position = Vector2(360.0, 560.0)
	lvl.active_pickups.append({
		"id": "r41_medkit_m_pickup", "pos": [360.0, 560.0], "raio": 40.0,
		"kind": "supply", "label": "Pegar Medkit M", "medkits_m": 1,
	})
	lvl._update_nearby_interactable()
	lvl.trigger_interact()
	_check(gs.medkits_m == 1 and gs.medkits == 1 and gs.collected_pickups.has("r41_medkit_m_pickup"),
		"R-41/A06: authorial Medkit M pickup adds exact tier and marks collected_pickups")

	# --- A01-A04: Standalone Save Point (Relógio de Ponto) danger guard vs distant/wall-blocked enemy & write failure ---
	gs.reset_run(true)
	gs.seen_dialogues["intro_gala"] = true
	lvl.load_room("gala_hall", "padrao", Vector2(-1, -1), true)
	await process_frame
	gs.is_dialogue_open = false
	gs.is_menu_open = false
	player.auto_walk_active = false
	for en_old in get_nodes_in_group("enemies"):
		en_old.queue_free()
	await process_frame
	player.global_position = Vector2(380.0, 560.0)
	gs.in_safe_room = false
	gs.infection = 20.0
	gs.play_time_seconds = 30.0
	gs.last_damage_taken_sec = 0.0
	# A01: Save Point outside Safe Room does NOT pause Manna or grant in_safe_room
	lvl.active_pickups.append({
		"id": "r41_relogio_ponto", "pos": [380.0, 560.0], "raio": 40.0,
		"kind": "save_point", "label": "Relógio de Ponto",
	})
	lvl._update_nearby_interactable()
	gs.tick_realtime(1.0, false)
	var sp_no_safe: bool = (not gs.in_safe_room) and gs.infection > 20.0 and gs.active_save_terminal_id == "r41_relogio_ponto"
	_check(sp_no_safe, "R-41/A01: standalone Relógio de Ponto does NOT grant Safe Room status or pause Manna")

	# A02: Recent damage (<3s) blocks manual save at Relógio de Ponto
	_cleanup_test_saves(gs)
	gs.apply_damage(10, player.global_position)
	var res_recent_dmg: Dictionary = gs.save_game_at_terminal("r41_relogio_ponto", player.global_position, self, lvl.collision_img)
	_check(not bool(res_recent_dmg.get("ok", true)) and str(res_recent_dmg.get("reason", "")) == "recent_damage" and not gs.has_save_file(),
		"R-41/A02: recent damage blocks Relógio de Ponto manual save without writing file")

	# A02: Nearby hostile enemy with clear LOS blocks manual save
	gs.play_time_seconds += 10.0
	var en_threat: Node = lvl.ENEMY_SCENE.instantiate()
	en_threat.global_position = Vector2(450.0, 560.0) # 70px away, clear LOS
	en_threat.enemy_key = "r41_threat"
	en_threat.max_hp = 100
	en_threat.restored_hp = 100
	lvl.entities_root.add_child(en_threat)
	await process_frame
	en_threat.state = 1 # CHASE (hostile)
	var res_threat: Dictionary = gs.save_game_at_terminal("r41_relogio_ponto", player.global_position, self, lvl.collision_img)
	_check(not bool(res_threat.get("ok", true)) and str(res_threat.get("reason", "")) == "immediate_danger" and not gs.has_save_file(),
		"R-41/A02: nearby chasing enemy with clear LOS blocks Relógio de Ponto manual save")

	# A03: Enemy far away (>220px) OR IDLE allows manual save cleanly
	en_threat.global_position = Vector2(380.0, 260.0) # 300px away (> 220px)
	var res_far: Dictionary = gs.save_game_at_terminal("r41_relogio_ponto", player.global_position, self, lvl.collision_img)
	_check(bool(res_far.get("ok", false)) and gs.has_save_file(),
		"R-41/A03: distant enemy (>220px) allows manual save at Relógio de Ponto")
	en_threat.global_position = Vector2(450.0, 560.0)
	en_threat.state = 0 # IDLE (unaware)
	var res_idle: Dictionary = gs.save_game_at_terminal("r41_relogio_ponto", player.global_position, self, lvl.collision_img)
	_check(bool(res_idle.get("ok", false)), "R-41/A03: unaware IDLE enemy does not block manual save")
	en_threat.queue_free()
	await process_frame

	# A04: Failed save write NEVER emits success confirmation
	var toast_log: Array[String] = []
	var toast_cb: Callable = func(msg: String, _col: Color) -> void: toast_log.append(msg)
	eb.toast_message.connect(toast_cb)
	var prev_override: String = gs.save_path_override
	gs.save_path_override = "user://nonexistent_dir_r41/cannot_write_save.json"
	var res_fail_io: Dictionary = gs.save_game_at_terminal("r41_relogio_ponto", player.global_position, self, lvl.collision_img)
	gs.save_path_override = prev_override
	eb.toast_message.disconnect(toast_cb)
	var emitted_false_ok: bool = false
	for t_s in toast_log:
		if t_s.find("Registro efetuado") >= 0:
			emitted_false_ok = true
	_check(not bool(res_fail_io.get("ok", true)) and not emitted_false_ok,
		"R-41/A04: failed atomic save write returns ok=false and NEVER emits success confirmation")

	# --- A05 & A05b: Independent Autosave on settled Safe Room entry only (never overwrites manual, latches per stay) ---
	_cleanup_test_saves(gs)
	gs.bp = 111
	var man_ok: bool = gs.save_game(Vector2(380.0, 560.0))
	gs.bp = 222
	var sr_center: Vector2 = lvl.safe_room_rect.get_center()
	player.global_position = sr_center
	lvl._process(0.016)
	var auto_sum_1: Dictionary = gs.get_autosave_summary()
	var man_sum_1: Dictionary = gs.get_save_summary()
	_check(man_ok and not auto_sum_1.is_empty() and int(auto_sum_1.get("bp", -1)) == 222 and int(man_sum_1.get("bp", -1)) == 111 and str(auto_sum_1.get("save_kind", "")) == "autosave",
		"R-41/A05: settled Safe Room entry writes independent autosave (bp=222) without overwriting manual save (bp=111)")
	# Staying inside Safe Room must NOT re-trigger autosave (A05b)
	gs.bp = 333
	lvl._process(0.016)
	var auto_sum_stay: Dictionary = gs.get_autosave_summary()
	_check(int(auto_sum_stay.get("bp", -1)) == 222,
		"R-41/A05b: remaining inside Safe Room does NOT re-trigger autosave (stays bp=222)")
	# Exiting and re-entering re-arms latch cleanly
	player.global_position = Vector2(380.0, 560.0)
	lvl._process(0.016)
	player.global_position = sr_center
	lvl._process(0.016)
	var auto_sum_reenter: Dictionary = gs.get_autosave_summary()
	_check(int(auto_sum_reenter.get("bp", -1)) == 333,
		"R-41/A05b: exiting and re-entering Safe Room re-arms autosave latch cleanly (bp=333)")

	# --- A11: Purge Station gated per-room/station (Safe Room WITHOUT station refuses purge!) ---
	gs.infection = 55.0
	gs.purge_cartridges = 2
	gs.in_safe_room = true
	gs.active_purge_station_id = ""
	var purge_no_station: bool = gs.use_purge_station()
	_check(not purge_no_station and is_equal_approx(gs.infection, 55.0) and gs.purge_cartridges == 2,
		"R-41/A11: Safe Room without active Purge Station refuses purge and preserves cartridge")
	gs.active_purge_station_id = "gala_purge_station"
	var purge_with_station: bool = gs.use_purge_station()
	_check(purge_with_station and is_zero_approx(gs.infection) and gs.purge_cartridges == 1,
		"R-41/A11: enabled Purge Station + cartridge purges Manna to 0%% and consumes 1 cartridge")

	# --- TS-03, A15-A17, SR-07, A27: T08 Workbench domain gate (Alpha NEVER unlocks it!) ---
	gs.reset_run(true)
	gs.bp = 200
	gs.tools = 2
	gs.super_tools = 2
	var atk_before_lock: int = gs.get_equipped_weapon().attack_bonus
	var def_before_lock: int = gs.get_equipped_armor().defense_bonus
	var w_cnt_before: int = gs.weapons.size()
	var a_cnt_before: int = gs.armors.size()
	gs.spend_bp_upgrade("gun_atk")
	gs.tune_weapon(1, 0, false)
	gs.tune_armor(0, 1, false)
	_check(gs.bp == 200 and gs.tools == 2 and gs.get_equipped_weapon().attack_bonus == atk_before_lock and gs.get_equipped_armor().defense_bonus == def_before_lock and gs.weapons.size() == w_cnt_before and gs.armors.size() == a_cnt_before,
		"R-41/A15-A17: campaign mode blocks spend_bp_upgrade/tune_weapon/tune_armor at domain level with zero state mutation")
	# SR-07 / A16 / A27: Alpha Mutant at Children First MUST NEVER satisfy first_boss_resolved
	var alpha_rejected: bool = (not gs.mark_first_boss_resolved("cf_main_hall_alpha_01")) and (not gs.mark_first_boss_resolved("main_hall_boss")) and (not gs.has_story_flag("first_boss_resolved"))
	_check(alpha_rejected and not gs.is_t08_unlocked(),
		"R-41/SR-07/A16/A27: Alpha Mutant (cf_main_hall_alpha_01) NEVER satisfies first_boss_resolved or unlocks T08")
	# Set all 3 T08 prerequisites: still blocked away from workbench!
	gs.set_story_flag("shotgun_acquired")
	var real_boss_ok: bool = gs.mark_first_boss_resolved("boss_civic_01")
	gs.set_story_flag("t08_access_event_completed")
	var blocked_remotely: bool = gs.is_t08_unlocked() and (not gs.is_workbench_available())
	gs.active_workbench_station_id = "t08_workbench"
	var avail_at_t08: bool = gs.is_workbench_available()
	gs.spend_bp_upgrade("gun_atk")
	_check(real_boss_ok and blocked_remotely and avail_at_t08 and gs.get_equipped_weapon().attack_bonus == atk_before_lock + 3 and gs.bp == 188,
		"R-41/A15-A17: T08 unlocks only after Shotgun + real First Boss + T08 access AND requires physical workbench presence")

	# --- TM-01, A19, A20: Generic unlock_flag door (s03_unlocked) blocks, unlocks & persists ---
	var test_door: Dictionary = {"id": "door_s03_gate", "locked": true, "unlock_flag": "s03_unlocked"}
	var locked_pre: bool = bool(lvl._is_door_locked(test_door))
	gs.set_story_flag("s03_unlocked")
	var locked_post: bool = bool(lvl._is_door_locked(test_door))
	gs.save_game(Vector2(300.0, 500.0))
	gs.reset_run(true)
	gs.load_game(true)
	var locked_after_reload: bool = bool(lvl._is_door_locked(test_door))
	_check(locked_pre and not locked_post and not locked_after_reload,
		"R-41/A19-A20: generic unlock_flag door (s03_unlocked) locks, unlocks via story_flag, and persists across Save v4")

	# --- A23-A26 & TS-06: Legacy char index migration, NPC active save rejection, campaign switcher block, & isolated Felix state ---
	# A23: v3 save with active_character_index = 2 migrates to active_character_id = "felix"
	var pri_p: String = str(gs.get_save_paths()["primary"])
	_cleanup_test_saves(gs)
	var v3_felix: Dictionary = {
		"version": 3, "room_id": "gala_hall", "player_x": 300.0, "player_y": 500.0,
		"active_character_index": 2, "level": 1, "exp": 0, "exp_to_next": 3,
		"hp": 350, "max_hp": 400, "battery": 100.0, "max_battery": 100.0, "base_attack": 22, "bp": 10,
	}
	var ff := FileAccess.open(pri_p, FileAccess.WRITE)
	ff.store_string(JSON.stringify(v3_felix))
	ff.close()
	var mig_felix_ok: bool = gs.load_game(true)
	_check(mig_felix_ok and gs.active_character_id == "felix" and gs.active_character_index == 2,
		"R-41/A23: legacy v3 active_character_index=2 migrates explicitly to active_character_id='felix'")

	# A24: Campaign mode rejects NPC active character save (index=1 -> agatha) BEFORE reset_run
	gs.bp = 4321
	var v3_agatha: Dictionary = v3_felix.duplicate(true)
	v3_agatha["active_character_index"] = 1
	var fa2 := FileAccess.open(pri_p, FileAccess.WRITE)
	fa2.store_string(JSON.stringify(v3_agatha))
	fa2.close()
	var agatha_camp_load: bool = gs.load_game(true)
	_check(not agatha_camp_load and gs.bp == 4321 and gs.active_character_id == "felix",
		"R-41/A24: campaign load rejects legacy NPC active save (agatha) BEFORE reset_run")

	# A25: Debug character switcher disabled in campaign mode
	gs.reset_run(true)
	var before_cycle_id: String = gs.active_character_id
	gs.cycle_playable_character()
	_check(gs.active_character_id == before_cycle_id and gs.active_character_id == "elisabeth",
		"R-41/A25: cycle_playable_character is strictly blocked in campaign_mode")

	# A26: Isolated Elisabeth vs Felix profiles (no shared weapon/HP/ammo refs; shared world_state; NPC switch refused)
	gs.hp = 310
	gs.infection = 25.0
	gs.add_medkit_tier("s", 2)
	gs.get_equipped_weapon().attack_bonus = 77
	gs.set_story_flag("shared_world_event_01")
	var npc_switch_refused: bool = not gs.switch_protagonist("agatha")
	var to_felix_ok: bool = gs.switch_protagonist("felix", Vector2(310.0, 510.0))
	var felix_isolated: bool = gs.active_character_id == "felix" and gs.hp == 400 and is_zero_approx(gs.infection) and gs.medkits == 0 and gs.get_equipped_weapon().attack_bonus != 77 and gs.has_story_flag("shared_world_event_01")
	# Mutate Felix's state and verify Elisabeth's snapshot stays untouched + survives Save v4 round-trip
	gs.hp = 180
	gs.infection = 12.0
	gs.get_equipped_weapon().attack_bonus = 33
	gs.active_workbench_station_id = "t08_workbench"
	gs.set_story_flag("shotgun_acquired"); gs.mark_first_boss_resolved("boss_civic_01"); gs.set_story_flag("t08_access_event_completed")
	var felix_no_t08: bool = not gs.is_workbench_available()
	_check(gs.save_game(Vector2(320.0, 520.0)), "R-41/A26: Save v4 with Elisabeth & Felix character_profiles succeeds")
	gs.reset_run(true)
	_check(gs.load_game(true) and gs.active_character_id == "felix" and gs.hp == 180 and gs.get_equipped_weapon().attack_bonus == 33,
		"R-41/A26: Save v4 reload restores active Felix profile cleanly")
	var back_elis_ok: bool = gs.switch_protagonist("elisabeth", Vector2(320.0, 520.0))
	_check(npc_switch_refused and to_felix_ok and felix_isolated and felix_no_t08 and back_elis_ok and gs.hp == 310 and is_equal_approx(gs.infection, 25.0) and gs.medkits_s == 2 and gs.get_equipped_weapon().attack_bonus == 77,
		"R-41/A26: Elisabeth and Felix maintain isolated HP/Manna/inventory/weapons across switch & Save v4 while sharing world_state")

	# D-A5: Debug mode keeps starter Medkits and workbench override intact
	gs.reset_run(false)
	_check(not gs.campaign_mode and gs.medkits == 3 and gs.debug_workbench_override and gs.is_workbench_available(),
		"R-41/D-A5: debug/prototype mode retains starter Medkits and workbench override")

	_cleanup_test_saves(gs)
	await process_frame


func _test_r42_j09_01_contracts_nomenclature_portals_services_and_save_v4(gs: Node, lvl: Node) -> void:
	# --- J09-T01: Active lore/docs/code strictly use "Wanley & Partners" (zero "Weldon" typo) ---
	var scan_paths: Array[String] = [
		"res://src/data/bio_database.gd",
		"res://src/data/room_database.gd",
		"res://docs/BIBLIA_OFICIAL_BIO_CRISIS.md",
		"res://docs/REGISTRO_DE_DECISOES.md",
	]
	var bad_wp_hits: Array[String] = []
	var has_wanley: bool = false
	for sp in scan_paths:
		if FileAccess.file_exists(sp):
			var sf := FileAccess.open(sp, FileAccess.READ)
			if sf != null:
				var txt: String = sf.get_as_text()
				sf.close()
				if txt.to_lower().find("weldon") != -1:
					bad_wp_hits.append(sp)
				if txt.find("Wanley & Partners") != -1:
					has_wanley = true
	_check(bad_wp_hits.is_empty() and has_wanley,
		"R-42/J09-T01: zero 'Weldon' variants in active lore/docs/code and 'Wanley & Partners' present (%s)" % str(bad_wp_hits))

	# --- J09-T02 & Adendo §5: Planta v6.6 aliases, P13 on 3rd Floor, A08 reserved, EL01 T/P/A-only, X06 single sector ---
	var p13_info: Dictionary = RoomDatabase.get_plan_code_info("P13")
	var x06_info: Dictionary = RoomDatabase.get_plan_code_info("X06")
	var an01_info: Dictionary = RoomDatabase.get_plan_code_info("AN01")
	_check(str(p13_info.get("floor", "")) == "3rd Floor" and bool(p13_info.get("legacy_code", false))
		and not RoomDatabase.is_valid_plan_room("A08") and RoomDatabase.is_reserved_plan_code("A08")
		and RoomDatabase.get_plan_code_for_room("gala_hall") == "T02"
		and RoomDatabase.get_plan_code_for_room("corridor") == "T04"
		and RoomDatabase.get_plan_code_for_room("main_hall") == "T03",
		"R-42/J09-T02: P13 preserved on 3rd Floor, A08 reserved (non-room), and active room aliases coherent")
	_check(RoomDatabase.can_el01_stop_at("1st Floor") and RoomDatabase.can_el01_stop_at("2nd Floor")
		and RoomDatabase.can_el01_stop_at("3rd Floor")
		and not RoomDatabase.can_el01_stop_at("Basement") and not RoomDatabase.can_el01_stop_at("Rooftop")
		and bool(x06_info.get("single_logical_sector", false)) and str(an01_info.get("side", "")) == "west",
		"R-42/Adendo§5: EL01 stops strictly at 1st/2nd/3rd Floor (no B/R), X06 single logical sector, Annex west")

	# --- J09-T03 / CF09-11: power_extended restores A04/T08 without releasing EL01, T14, A06, or the 5 external exits ---
	gs.reset_run(true)
	var pre_boss_power: bool = gs.activate_power_extended()
	var a04_pre: bool = gs.can_pass_portal("a04_key_cabinet")
	gs.set_story_flag("generator_boss_defeated")
	var post_boss_power: bool = gs.activate_power_extended()
	var a04_post: bool = gs.can_pass_portal("a04_key_cabinet")
	var el01_after_power_only: bool = gs.can_pass_portal("el01_lift")
	var t14_after_power_only: bool = gs.can_pass_portal("t14_workshop")
	var exits_still_sealed: bool = (
		not gs.can_pass_portal("t02_x03") and not gs.can_pass_portal("t01_east")
		and not gs.can_pass_portal("t03_north") and not gs.can_pass_portal("t09_x06")
		and not gs.can_pass_portal("t16_x06") and not gs.can_pass_portal("a06_entry")
	)
	_check(not pre_boss_power and not a04_pre and post_boss_power and a04_post and not el01_after_power_only and not t14_after_power_only and exits_still_sealed,
		"R-42/J09-T03: power_extended requires 2nd boss, unlocks A04, keeps EL01/T14/A06 & all 5 external exits sealed")
	gs.set_story_flag("t08_t14_release_command")
	var t14_unlocked_via_t08: bool = bool(gs.attempt_unlock_portal("t14_workshop").get("allowed", false))
	_check(t14_unlocked_via_t08 and gs.can_pass_portal("t14_workshop"),
		"R-42/J09-T03: T14 unlocks only via T08 terminal command under extended power")

	# --- J09-T04 & Adendo §3: A02 locked from inside until Lis unlocks & enters P13; Agatha exits once ---
	var a02_locked_init: bool = not gs.can_pass_portal("a02_a09") and str(gs.evaluate_portal_access("a02_a09").get("reason", "")) == "locked_from_inside"
	var agatha_too_early: bool = gs.resolve_agatha_arrival_in_p13()
	var p13_no_key: bool = not gs.can_pass_portal("p13_entry")
	gs.grant_key_item("meeting_room_key", "elisabeth")
	var p13_unlock_ok: bool = bool(gs.attempt_unlock_portal("p13_entry").get("allowed", false))
	var agatha_before_enter: bool = gs.resolve_agatha_arrival_in_p13()
	gs.set_story_flag("elisabeth_entered_p13")
	var agatha_arrived: bool = gs.resolve_agatha_arrival_in_p13()
	var agatha_idempotent: bool = not gs.resolve_agatha_arrival_in_p13()
	var a02_open_after: bool = gs.can_pass_portal("a02_a09")
	_check(a02_locked_init and not agatha_too_early and p13_no_key and p13_unlock_ok and not agatha_before_enter and agatha_arrived and agatha_idempotent and a02_open_after,
		"R-42/J09-T04/Adendo§3: A02 stays locked from inside until Lis unlocks & enters P13; Agatha exits once idempotently")

	# --- J09-T05 & V6-05: Administrative Access Card unlocks A01/A03/EL01 (not A06/lockdown); physical unlock persists without transferring card ---
	gs.grant_credential("administrative_access_card", "elisabeth")
	var el01_ok: bool = bool(gs.attempt_unlock_portal("el01_lift").get("allowed", false))
	var a01_ok: bool = bool(gs.attempt_unlock_portal("a01_entry").get("allowed", false))
	var a03_ok: bool = bool(gs.attempt_unlock_portal("a03_entry").get("allowed", false))
	var a06_still_closed: bool = not gs.can_pass_portal("a06_entry")
	var x06_still_closed_admin: bool = not gs.can_pass_portal("t09_x06") and not gs.can_pass_portal("t16_x06")
	_check(el01_ok and a01_ok and a03_ok and a06_still_closed and x06_still_closed_admin,
		"R-42/J09-T05: Administrative Access Card unlocks EL01 (with power), A01, and A03; A06 and X06 remain sealed")

	# Switch to Felix: Felix does NOT inherit Elisabeth's card, CAN pass physically unlocked A03,
	# and unlocking S01 with Felix's operational_id does NOT transfer operational_id to Elisabeth!
	gs.switch_protagonist("felix", Vector2(200.0, 200.0))
	var felix_no_admin_card: bool = not gs.has_credential("administrative_access_card")
	var felix_can_enter_open_a03: bool = gs.can_pass_portal("a03_entry")
	gs.grant_credential("operational_id", "felix")
	var felix_opens_s01: bool = bool(gs.attempt_unlock_portal("s01_entry").get("allowed", false))
	# Adendo §1: Equipment Manifest visible & collectible ONLY by Felix (never Elisabeth)
	var manifest_vis_felix: bool = gs.is_item_visible_to_character("equipment_manifest", "felix")
	var manifest_vis_elis: bool = gs.is_item_visible_to_character("equipment_manifest", "elisabeth")
	var manifest_elis_refused: bool = not gs.grant_key_item("equipment_manifest", "elisabeth")
	var manifest_felix_ok: bool = gs.grant_key_item("equipment_manifest", "felix")
	_check(felix_no_admin_card and felix_can_enter_open_a03 and felix_opens_s01 and manifest_vis_felix and not manifest_vis_elis and manifest_elis_refused and manifest_felix_ok,
		"R-42/V6-05/Adendo§1: Credentials isolated per character, open A03/S01 persist physically, Equipment Manifest Felix-only")

	gs.switch_protagonist("elisabeth", Vector2(200.0, 200.0))
	_check(not gs.has_credential("operational_id") and gs.can_pass_portal("s01_entry") and not gs.has_key_item("equipment_manifest"),
		"R-42/V6-05: Elisabeth passes Felix-unlocked S01 without receiving operational_id or Equipment Manifest")

	# --- J09-T08 / V6-02 / CF09-10: Local Safe Room services never leak across rooms; S02 Purge independent of Agatha route ---
	gs.set_safe_room_service("s01_sensory", "recharge", true)
	var recharge_local_only: bool = gs.has_safe_room_service("s01_sensory", "recharge") and not gs.has_safe_room_service("s02_sensory", "recharge") and not gs.has_safe_room_service("s03_guardhouse", "recharge")
	gs.in_safe_room = true
	gs.active_safe_room_id = "s01_sensory"
	gs.active_purge_station_id = "s01_purge"
	gs.infection = 40.0
	gs.purge_cartridges = 2
	var s01_purge_blocked: bool = not gs.use_purge_station()
	# Enable S02 Purge by administrative milestone (Agatha went to S01, NOT S02)
	gs.set_story_flag("agatha_destination_s01")
	gs.set_story_flag("s02_purge_milestone_reached")
	gs.active_safe_room_id = "s02_sensory"
	gs.active_purge_station_id = "s02_purge"
	var s02_purge_ok: bool = gs.is_s02_purge_available() and gs.use_purge_station() and is_zero_approx(gs.infection) and gs.purge_cartridges == 1
	gs.in_safe_room = false
	gs.active_safe_room_id = ""
	gs.active_purge_station_id = ""
	_check(recharge_local_only and s01_purge_blocked and s02_purge_ok,
		"R-42/V6-02/J09-T08: Safe Room services stay strictly local (S01 recharge != S02/S03) and S02 Purge works independently of Agatha's destination")

	# --- Adendo §4 / J09-T12 / J09-T13: Service Access Card strict post-Boss-3 + departure gate & X06->AN01 (no 2nd credential) ---
	var card_felix_refused: bool = not gs.grant_credential("service_access_card", "felix")
	var card_pre_boss3: bool = gs.is_service_access_card_available() or gs.is_item_visible_to_character("service_access_card", "elisabeth")
	gs.set_story_flag("third_boss_defeated")
	var card_before_dialogue: bool = gs.is_service_access_card_available()
	gs.set_story_flag("boss3_post_dialogue_seen")
	var card_before_departure: bool = gs.is_service_access_card_available()
	gs.set_story_flag("felix_departed_after_boss3")
	var card_now_avail: bool = gs.is_service_access_card_available() and gs.is_item_visible_to_character("service_access_card", "elisabeth")
	var card_collect_1: bool = gs.collect_service_access_card("elisabeth")
	var card_collect_2: bool = gs.collect_service_access_card("elisabeth")
	_check(card_felix_refused and not card_pre_boss3 and not card_before_dialogue and not card_before_departure and card_now_avail and card_collect_1 and not card_collect_2,
		"R-42/Adendo§4/J09-T12: Service Access Card never on Felix, invisible until Boss 3 death + dialogue + Felix departure, unique pickup")

	var x06_an01_before: bool = gs.can_pass_portal("x06_an01")
	var t09_x06_ok: bool = bool(gs.attempt_unlock_portal("t09_x06").get("allowed", false))
	var t16_x06_ok: bool = bool(gs.attempt_unlock_portal("t16_x06").get("allowed", false))
	var x06_an01_after: bool = gs.can_pass_portal("x06_an01")
	var social_exits_still_sealed: bool = (
		not gs.can_pass_portal("t02_x03") and not gs.can_pass_portal("t01_east")
		and not gs.can_pass_portal("t03_north") and not gs.can_pass_portal("a06_entry")
	)
	var portal_door_check_open: bool = not bool(lvl._is_door_locked({"id": "door_t09_x06", "portal_id": "t09_x06"}))
	var portal_door_check_sealed: bool = bool(lvl._is_door_locked({"id": "door_t02_x03", "portal_id": "t02_x03"}))
	_check(not x06_an01_before and t09_x06_ok and t16_x06_ok and x06_an01_after and social_exits_still_sealed and portal_door_check_open and portal_door_check_sealed,
		"R-42/J09-T13/Adendo§5: Service Access Card opens ONLY T09/T16->X06 + lateral X06->AN01 (no 2nd card); T02/T01/T03/A06 stay sealed")

	# --- J09-T14: Optional T09 Arsenal (3 independent items in any order; Meeting Room Key != Security Cabinet Key; independent of T09->X06) ---
	gs.reset_run(true)
	gs.grant_key_item("meeting_room_key", "elisabeth")
	gs.grant_key_item("emergency_crank", "elisabeth")
	gs.grant_key_item("mechanical_adapter", "elisabeth")
	var arsenal_missing_3rd: bool = not gs.can_open_t09_arsenal("elisabeth")
	gs.grant_key_item("security_cabinet_key", "elisabeth")
	var arsenal_opened: bool = bool(gs.attempt_open_t09_arsenal("elisabeth").get("allowed", false))
	var t09_exit_still_locked: bool = not gs.can_pass_portal("t09_x06")
	_check(arsenal_missing_3rd and arsenal_opened and t09_exit_still_locked,
		"R-42/J09-T14: T09 Arsenal requires all 3 distinct items (crank+adapter+cabinet key) and stays independent of T09->X06")

	# --- Save v4 additive persistence, legacy keycard non-escalation & tamper rejection before reset_run() ---
	gs.set_safe_room_service("s01_sensory", "recharge", true)
	gs.grant_credential("administrative_access_card", "elisabeth")
	gs.grant_credential("operational_id", "felix")
	gs.grant_key_item("equipment_manifest", "felix")
	gs.set_story_flag("generator_boss_defeated")
	gs.activate_power_extended()
	gs.attempt_unlock_portal("a03_entry")
	_cleanup_test_saves(gs)
	_check(gs.save_game(Vector2(250.0, 450.0)), "R-42/Save v4: save with portals, local services & per-character credentials succeeds")
	gs.reset_run(true)
	_check(gs.load_game(true) and gs.has_safe_room_service("s01_sensory", "recharge") and not gs.has_safe_room_service("s02_sensory", "recharge")
		and gs.has_credential("administrative_access_card", "elisabeth") and not gs.has_credential("operational_id", "elisabeth")
		and gs.has_credential("operational_id", "felix") and gs.has_key_item("equipment_manifest", "felix")
		and bool(gs.world_state.get_portal_state("a03_entry").get("unlocked_physical", false))
		and bool(gs.world_state.get_portal_state("t09_arsenal_cabinet").get("unlocked_physical", false)),
		"R-42/Save v4: reload restores local services, decoupled portal unlocks & isolated character credentials/key_items")

	# Legacy v3 has_keycard=true migrates strictly to legacy_evac_keycard (never unlocks v0.9 portals)
	var pri_p: String = str(gs.get_save_paths()["primary"])
	_cleanup_test_saves(gs)
	var v3_leg_kc: Dictionary = {
		"version": 3, "room_id": "corridor", "player_x": 150.0, "player_y": 200.0,
		"active_character_index": 0, "level": 1, "exp": 0, "exp_to_next": 3,
		"hp": 300, "max_hp": 445, "battery": 100.0, "max_battery": 100.0, "base_attack": 25, "bp": 5,
		"has_keycard": true,
	}
	var fl := FileAccess.open(pri_p, FileAccess.WRITE)
	fl.store_string(JSON.stringify(v3_leg_kc))
	fl.close()
	var leg_ok: bool = gs.load_game(true)
	_check(leg_ok and gs.has_credential("legacy_evac_keycard", "elisabeth") and not gs.can_pass_portal("a01_entry") and not gs.can_pass_portal("t09_x06"),
		"R-42/Save v4: legacy v3 has_keycard migrates strictly to legacy_evac_keycard without escalating to v0.9 portals")

	# Tampered Save v4 payloads rejected BEFORE reset_run() (sentinel bp=7777 untouched)
	gs.bp = 7777
	var base_v4: Dictionary = gs._build_save_payload(Vector2(150.0, 200.0), "manual")
	var tamper_cases: Array[Dictionary] = []
	var t1_a06: Dictionary = base_v4.duplicate(true)
	(t1_a06["world_state"]["door_states"]["a06_entry"] as Dictionary)["unlocked_physical"] = true
	tamper_cases.append(t1_a06)
	var t2_felix_card: Dictionary = base_v4.duplicate(true)
	t2_felix_card["character_profiles"]["felix"] = {"hp": 400, "max_hp": 400, "credentials": {"service_access_card": true}}
	tamper_cases.append(t2_felix_card)
	var t3_elis_manifest: Dictionary = base_v4.duplicate(true)
	t3_elis_manifest["character_profiles"]["elisabeth"]["key_items"] = {"equipment_manifest": true}
	tamper_cases.append(t3_elis_manifest)
	var t4_bad_svc: Dictionary = base_v4.duplicate(true)
	(t4_bad_svc["world_state"]["installed_services"]["s01_sensory"] as Dictionary)["free_hp_hack"] = true
	tamper_cases.append(t4_bad_svc)
	var all_rejected: bool = true
	for tc in tamper_cases:
		var ft := FileAccess.open(pri_p, FileAccess.WRITE)
		ft.store_string(JSON.stringify(tc))
		ft.close()
		if gs.load_game(true):
			all_rejected = false
	_check(all_rejected and gs.bp == 7777,
		"R-42/Save v4: tampered v4 saves (sealed A06 unlock, Felix service_access_card, Lis equipment_manifest, bad service) rejected BEFORE reset_run")

	_cleanup_test_saves(gs)
	await process_frame


func _test_r43_j09_02_greybox_power_t08_a04_t14_and_arsenal(gs: Node, lvl: Node) -> void:
	gs.reset_run(true)
	gs.is_dialogue_open = false
	gs.is_menu_open = false

	# --- 1. All 10 J09-02 greybox rooms load cleanly with synthesized collision masks & explicit door 'dir' ---
	var j09_02_rooms: Dictionary = {
		"b01_corridor": "B01",
		"b02_servers": "B02",
		"b03_electrical": "B03",
		"b04_generators": "B04",
		"b05_laundry": "B05",
		"b06_storage": "B06",
		"t08_security": "T08",
		"a04_communications": "A04",
		"t14_workshop": "T14",
		"t09_receiving": "T09",
	}
	var all_loaded_ok: bool = true
	var all_doors_have_dir: bool = true
	var all_masks_valid: bool = true
	for rid in j09_02_rooms.keys():
		lvl.load_room(rid, "padrao", Vector2(-1, -1), true)
		await process_frame
		if gs.current_room_id != rid or RoomDatabase.get_plan_code_for_room(rid) != str(j09_02_rooms[rid]):
			all_loaded_ok = false
		if lvl.collision_img == null:
			all_masks_valid = false
		else:
			# Outer corner (5,5) must be solid wall; player spawn must be walkable
			var wall_blocked: bool = bool(lvl._is_point_blocked_by_mask(Vector2(5.0, 5.0)))
			var spawn_free: bool = not bool(lvl._is_point_blocked_by_mask(lvl.player.global_position))
			if not wall_blocked or not spawn_free:
				all_masks_valid = false
		for d_v in lvl.active_doors:
			var dd: Dictionary = d_v as Dictionary
			var ddir: String = str(dd.get("dir", "")).to_lower()
			if not ["up", "down", "left", "right"].has(ddir):
				all_doors_have_dir = false
	_check(all_loaded_ok and all_doors_have_dir and all_masks_valid,
		"R-43/J09-02: all 10 greybox rooms (B01-B06, T08, A04, T14, T09) load with valid aliases, procedural collision masks & explicit door dirs")

	# --- 2. B04 2nd Boss [B] & generator reactivation -> power_extended (without releasing EL01/T14/5 exits) ---
	gs.reset_run(true)
	lvl.load_room("b04_generators", "padrao", Vector2(-1, -1), true)
	await process_frame
	var gen_boss_rec: Dictionary = gs.world_state.get_enemy("cf_b04_gen_boss_01")
	var boss2_spawned: bool = bool(gen_boss_rec.get("is_boss", false)) and bool(gen_boss_rec.get("alive", false)) and int(gen_boss_rec.get("max_hp", 0)) == 360
	var power_before_boss: bool = gs.activate_power_extended()
	var cam_offline: bool = not bool(gs.inspect_t08_b01_camera_feed().get("online", false))
	var t14_cmd_offline: bool = not bool(gs.issue_t08_t14_release_command().get("ok", false))
	# Defeat 2nd Boss (must set generator_boss_defeated, NEVER first_boss_resolved)
	gs.mark_enemy_defeated("cf_b04_gen_boss_01")
	var boss2_flag_ok: bool = gs.has_story_flag("generator_boss_defeated") and not gs.has_story_flag("first_boss_resolved")
	var power_after_boss: bool = gs.activate_power_extended()
	_check(boss2_spawned and not power_before_boss and cam_offline and t14_cmd_offline and boss2_flag_ok and power_after_boss and gs.is_power_extended(),
		"R-43/J09-T03: B04 2nd boss spawns, sets generator_boss_defeated (not first_boss_resolved), and enables power_extended")

	# --- 3. A04 Key Cabinet works immediately after power_extended WITHOUT visiting T08 first (unique Meeting Room Key) ---
	var no_t08_visit_yet: bool = not gs.has_story_flag("t08_cameras_inspected") and not gs.has_story_flag("t08_t14_release_command")
	var a04_claim_1: Dictionary = gs.claim_a04_meeting_room_key("elisabeth")
	var a04_claim_2: Dictionary = gs.claim_a04_meeting_room_key("elisabeth")
	_check(no_t08_visit_yet and bool(a04_claim_1.get("ok", false)) and not bool(a04_claim_2.get("ok", false)) and gs.has_key_item("meeting_room_key", "elisabeth") and gs.has_story_flag("meeting_key_acquired"),
		"R-43/J09-T03: A04 Key Cabinet grants unique Meeting Room Key under power_extended WITHOUT requiring T08 visit")

	# --- 4. T08 live B01 camera feed respects real enemy deaths & external_network_online == false (J09-T11) ---
	var feed_alive: Dictionary = gs.inspect_t08_b01_camera_feed()
	var alive_ok: bool = bool(feed_alive.get("online", false)) and int(feed_alive.get("alive_count", -1)) == 1 and not bool(feed_alive.get("external_network_online", true))
	gs.mark_enemy_defeated("cf_b01_patrol_01")
	var feed_dead: Dictionary = gs.inspect_t08_b01_camera_feed()
	var dead_ok: bool = int(feed_dead.get("alive_count", -1)) == 0 and (feed_dead.get("dead_enemy_ids", []) as Array).has("cf_b01_patrol_01")
	_check(alive_ok and dead_ok,
		"R-43/J09-T11: T08 B01 camera feed comes online under power_extended, reports external network offline, and reflects live B01 deaths")

	# --- 5. T14 locked before T08 command (and in Felix branch), unlocks via T08 terminal; Piercing independent & non-duplicating ---
	lvl.load_room("t08_security", "padrao", Vector2(-1, -1), true)
	await process_frame
	var t14_door: Dictionary = {}
	for d_v in lvl.active_doors:
		if str((d_v as Dictionary).get("id", "")) == "t08_to_t14":
			t14_door = d_v as Dictionary
			break
	var t14_locked_pre: bool = (not t14_door.is_empty()) and bool(lvl._is_door_locked(t14_door))
	var piercing_pre_t14: bool = bool(gs.unlock_piercing_after_t14("elisabeth").get("ok", false))
	gs.switch_protagonist("felix", Vector2(200.0, 200.0))
	var felix_t14_blocked: bool = not gs.can_pass_portal("t14_workshop")
	gs.switch_protagonist("elisabeth", Vector2(200.0, 200.0))
	var t08_cmd_ok: bool = bool(gs.issue_t08_t14_release_command("elisabeth").get("ok", false))
	var t14_unlocked_post: bool = not bool(lvl._is_door_locked(t14_door))
	var el01_still_locked: bool = not gs.can_pass_portal("el01_lift")
	var exits_still_locked: bool = not gs.can_pass_portal("t09_x06") and not gs.can_pass_portal("t16_x06") and not gs.can_pass_portal("t02_x03") and not gs.can_pass_portal("t01_east") and not gs.can_pass_portal("t03_north")
	var spartan_before: int = gs.get_ammo_for_type("9mm_spartan")
	var piercing_1: bool = bool(gs.unlock_piercing_after_t14("elisabeth").get("ok", false))
	var piercing_2: bool = bool(gs.unlock_piercing_after_t14("elisabeth").get("ok", false))
	var spartan_after: int = gs.get_ammo_for_type("9mm_spartan")
	_check(t14_locked_pre and not piercing_pre_t14 and felix_t14_blocked and t08_cmd_ok and t14_unlocked_post and el01_still_locked and exits_still_locked and piercing_1 and not piercing_2 and spartan_after == spartan_before + 12 and not gs.has_story_flag("t09_arsenal_claimed"),
		"R-43/J09-T03/T14: T14 opens strictly via powered T08 command (not EL01/exits), and Piercing unlocks once independently of T09 Arsenal")

	# --- 6. Optional T09 Arsenal: all 6 collection orders succeed once without premature consumption or opening T09->X06 ---
	var perms: Array[Array] = [
		["emergency_crank", "mechanical_adapter", "security_cabinet_key"],
		["emergency_crank", "security_cabinet_key", "mechanical_adapter"],
		["mechanical_adapter", "emergency_crank", "security_cabinet_key"],
		["mechanical_adapter", "security_cabinet_key", "emergency_crank"],
		["security_cabinet_key", "emergency_crank", "mechanical_adapter"],
		["security_cabinet_key", "mechanical_adapter", "emergency_crank"],
	]
	var all_6_orders_ok: bool = true
	for perm in perms:
		gs.reset_run(true)
		gs.grant_key_item(str(perm[0]), "elisabeth")
		if bool(gs.claim_t09_arsenal_reward("elisabeth").get("ok", false)):
			all_6_orders_ok = false
		gs.grant_key_item(str(perm[1]), "elisabeth")
		if bool(gs.claim_t09_arsenal_reward("elisabeth").get("ok", false)):
			all_6_orders_ok = false
		# Must NOT consume items prematurely when incomplete
		if not gs.has_key_item(str(perm[0]), "elisabeth") or not gs.has_key_item(str(perm[1]), "elisabeth"):
			all_6_orders_ok = false
		gs.grant_key_item(str(perm[2]), "elisabeth")
		var c1: Dictionary = gs.claim_t09_arsenal_reward("elisabeth")
		var c2: Dictionary = gs.claim_t09_arsenal_reward("elisabeth")
		if not bool(c1.get("ok", false)) or bool(c2.get("ok", false)):
			all_6_orders_ok = false
		if not gs.has_weapon_id("secondary_pistol_proto") or gs.can_pass_portal("t09_x06"):
			all_6_orders_ok = false
	_check(all_6_orders_ok,
		"R-43/J09-T14: T09 optional arsenal opens in all 6 item collection orders, never consumes prematurely, grants secondary_pistol_proto once & keeps T09->X06 sealed")

	# --- 7. Save v4 round-trip in greybox room t09_receiving with J09-02 progression & secondary_pistol_proto ---
	gs.mark_enemy_defeated("cf_b04_gen_boss_01")
	gs.mark_enemy_defeated("cf_b01_patrol_01")
	gs.activate_power_extended()
	gs.claim_a04_meeting_room_key("elisabeth")
	gs.issue_t08_t14_release_command("elisabeth")
	gs.unlock_piercing_after_t14("elisabeth")
	lvl.load_room("t09_receiving", "padrao", Vector2(-1, -1), true)
	await process_frame
	_cleanup_test_saves(gs)
	_check(gs.save_game(Vector2(310.0, 220.0)), "R-43/Save v4: save inside greybox room t09_receiving with secondary_pistol_proto succeeds")
	gs.reset_run(true)
	_check(gs.load_game(true) and gs.current_room_id == "t09_receiving" and gs.is_power_extended()
		and gs.has_weapon_id("secondary_pistol_proto") and gs.has_story_flag("piercing_unlocked")
		and gs.has_key_item("meeting_room_key", "elisabeth") and gs.can_pass_portal("t14_workshop")
		and gs.is_enemy_defeated("cf_b04_gen_boss_01") and gs.is_enemy_defeated("cf_b01_patrol_01")
		and not gs.can_pass_portal("t09_x06"),
		"R-43/Save v4: reload cleanly restores t09_receiving greybox state, power_extended, T14 unlock, Piercing, secondary_pistol_proto & boss/B01 deaths")

	_cleanup_test_saves(gs)
	lvl.load_room("gala_hall", "padrao", Vector2(-1, -1), true)
	await process_frame


func _test_r44_j09_03_laura_emilly_agatha_a01_a03_el01_and_s01_s02(gs: Node, lvl: Node) -> void:
	gs.reset_run(true)
	gs.is_dialogue_open = false
	gs.is_menu_open = false

	# --- 1. All 7 J09-03 greybox rooms load cleanly with valid aliases, collision masks & explicit door dirs ---
	var j09_03_rooms: Dictionary = {
		"a09_admin_hall": "A09",
		"a02_secretariat": "A02",
		"p13_meeting": "P13",
		"a01_executive": "A01",
		"a03_finance": "A03",
		"s01_sensory": "S01",
		"s02_sensory": "S02",
	}
	var all_loaded: bool = true
	var all_dirs: bool = true
	var all_masks: bool = true
	for rid in j09_03_rooms.keys():
		lvl.load_room(rid, "padrao", Vector2(-1, -1), true)
		await process_frame
		if gs.current_room_id != rid or RoomDatabase.get_plan_code_for_room(rid) != str(j09_03_rooms[rid]):
			all_loaded = false
		if lvl.collision_img == null or not bool(lvl._is_point_blocked_by_mask(Vector2(5.0, 5.0))) or bool(lvl._is_point_blocked_by_mask(lvl.player.global_position)):
			all_masks = false
		for d_v in lvl.active_doors:
			if not ["up", "down", "left", "right"].has(str((d_v as Dictionary).get("dir", "")).to_lower()):
				all_dirs = false
	_check(all_loaded and all_dirs and all_masks,
		"R-44/J09-03: all 7 greybox rooms (A09, A02, P13, A01, A03, S01, S02) load with valid aliases, procedural masks & explicit door dirs")

	# --- 2. Laura & Emilly arrive safely in S01 without prior Lis visit, zero duplication, zero Emilly-Felix contact (J09-T07) ---
	gs.reset_run(true)
	var le1: Dictionary = gs.resolve_laura_emilly_arrival_s01()
	var le2: Dictionary = gs.resolve_laura_emilly_arrival_s01()
	var s01_npcs: Array[Dictionary] = gs.world_state.get_active_npcs_for_room("s01_sensory")
	_check(bool(le1.get("ok", false)) and not bool(le1.get("already_arrived", true)) and bool(le2.get("already_arrived", false))
		and not bool(le1.get("emilly_identified_felix", true)) and s01_npcs.size() == 2
		and gs.has_story_flag("laura_s01") and gs.has_story_flag("emilly_s01") and gs.has_story_flag("emilly_escaped_unseen"),
		"R-44/J09-T07: Laura & Emilly arrive uniquely in S01 without prior visit by Lis and zero Emilly-Felix identification")

	# --- 3. Agatha starts in A02 (locked from inside), NOT P13; unlocking & entering P13 moves her once without T08 visit (J09-T04, Adendo §3) ---
	var ag_init_room: String = str(gs.world_state.get_npc("npc_agatha").get("room_id", ""))
	var p13_npcs_pre: Array[Dictionary] = gs.world_state.get_active_npcs_for_room("p13_meeting")
	var a02_locked_pre: bool = not gs.can_pass_portal("a02_a09")
	gs.set_story_flag("generator_boss_defeated")
	gs.activate_power_extended()
	gs.claim_a04_meeting_room_key("elisabeth")
	gs.attempt_unlock_portal("p13_entry", "elisabeth")
	lvl.load_room("p13_meeting", "padrao", Vector2(-1, -1), true)
	await process_frame
	gs.is_dialogue_open = false
	var ag_room_after_p13: String = str(gs.world_state.get_npc("npc_agatha").get("room_id", ""))
	var a02_npcs_post: Array[Dictionary] = gs.world_state.get_active_npcs_for_room("a02_secretariat")
	var p13_npcs_post: Array[Dictionary] = gs.world_state.get_active_npcs_for_room("p13_meeting")
	var a02_unlocked_post: bool = gs.can_pass_portal("a02_a09")
	var direct_dlg_seen: bool = gs.seen_dialogues.has("agatha_p13_meeting_direct")
	var card_ok: bool = gs.has_credential("administrative_access_card", "elisabeth") and gs.has_story_flag("administrative_card_acquired")
	_check(ag_init_room == "a02_secretariat" and p13_npcs_pre.is_empty() and a02_locked_pre
		and ag_room_after_p13 == "p13_meeting" and a02_npcs_post.is_empty() and p13_npcs_post.size() == 1
		and a02_unlocked_post and direct_dlg_seen and card_ok,
		"R-44/J09-T04/Adendo§3: Agatha starts in A02 (locked from inside, not P13), moves uniquely to P13 upon Lis entry, unlocks A02 & grants Admin Card without T08")

	# --- 4. Adendo §1 real room test in A01: Equipment Manifest emits ZERO prompt for Elisabeth, visible ONLY for Felix ---
	gs.attempt_unlock_portal("a01_entry", "elisabeth")
	lvl.load_room("a01_executive", "padrao", Vector2(425.0, 205.0), true)
	await process_frame
	lvl._update_nearby_interactable()
	var lis_manifest_prompt_empty: bool = lvl.nearby_interactable.is_empty()
	gs.switch_protagonist("felix", Vector2(425.0, 205.0))
	lvl._update_nearby_interactable()
	var felix_sees_manifest: bool = str(lvl.nearby_interactable.get("data", {}).get("id", "")) == "pickup_equipment_manifest"
	gs.switch_protagonist("elisabeth", Vector2(425.0, 205.0))
	_check(lis_manifest_prompt_empty and felix_sees_manifest,
		"R-44/Adendo§1: physical Equipment Manifest in A01 emits zero prompt/highlight for Elisabeth and is interactable ONLY by Felix")

	# --- 5. Route A (S01): intended choice != arrival (no teleport), EL01 rejects B/R, inaugural S01 opens A03 without reading, A06 sealed, Felix climbs E01 (J09-T05, J09-T06) ---
	var intend_s01: Dictionary = gs.set_agatha_intended_destination("s01_sensory")
	var no_teleport_yet: bool = gs.get_agatha_intended_destination() == "s01_sensory" and gs.get_agatha_arrived_destination() == "" and str(gs.world_state.get_npc("npc_agatha").get("room_id", "")) == "p13_meeting"
	var el01_reject_b: bool = not bool(gs.execute_el01_trip("Basement").get("ok", false))
	var el01_reject_r: bool = not bool(gs.execute_el01_trip("Rooftop").get("ok", false))
	var trip_s01: Dictionary = gs.execute_el01_trip("1st Floor")
	var s01_total_npcs: Array[Dictionary] = gs.world_state.get_active_npcs_for_room("s01_sensory")
	var a03_open_no_read: bool = bool(gs.world_state.get_portal_state("a03_entry").get("unlocked_physical", false)) and not gs.has_document("doc_a03_finance")
	var a06_still_sealed: bool = not gs.can_pass_portal("a06_entry", "elisabeth")
	_check(bool(intend_s01.get("ok", false)) and no_teleport_yet and el01_reject_b and el01_reject_r
		and bool(trip_s01.get("ok", false)) and bool(trip_s01.get("inaugural", false))
		and str(trip_s01.get("target_room", "")) == "s01_sensory"
		and str(trip_s01.get("arrival_dialogue_id", "")) == "agatha_arrived_s01"
		and gs.get_agatha_arrived_destination() == "s01_sensory"
		and s01_total_npcs.size() == 3 and gs.has_story_flag("felix_ascended_e01_during_el01")
		and bool(trip_s01.get("administrative_card_valid", false)) and a03_open_no_read and a06_still_sealed,
		"R-44/J09-T05/T06: S01 choice/arrival distinct, EL01 rejects B/R, inaugural S01 puts Agatha+Laura+Emilly (3) in S01, opens A03 without reading, keeps A06 sealed & card valid")

	# --- 6. Route B (S02) + T08-visited conditional Agatha dialogue + EL01 shuttle back to 3rd Floor + Save v4 round-trip ---
	gs.reset_run(true)
	gs.resolve_laura_emilly_arrival_s01()
	gs.set_story_flag("generator_boss_defeated")
	gs.activate_power_extended()
	gs.inspect_t08_b01_camera_feed() # T08 visited BEFORE P13 -> conditional dialogue adapts!
	gs.claim_a04_meeting_room_key("elisabeth")
	gs.attempt_unlock_portal("p13_entry", "elisabeth")
	lvl.load_room("p13_meeting", "padrao", Vector2(-1, -1), true)
	await process_frame
	gs.is_dialogue_open = false
	var t08_dlg_seen: bool = gs.seen_dialogues.has("agatha_p13_meeting_t08")
	gs.set_agatha_intended_destination("s02_sensory")
	var trip_s02: Dictionary = gs.execute_el01_trip("2nd Floor")
	var shuttle_back: Dictionary = gs.execute_el01_trip("3rd Floor")
	var s02_npcs_b: Array[Dictionary] = gs.world_state.get_active_npcs_for_room("s02_sensory")
	var s01_npcs_b: Array[Dictionary] = gs.world_state.get_active_npcs_for_room("s01_sensory")
	_check(t08_dlg_seen and bool(trip_s02.get("ok", false)) and bool(trip_s02.get("inaugural", false))
		and str(trip_s02.get("arrival_dialogue_id", "")) == "agatha_arrived_s02"
		and gs.get_agatha_arrived_destination() == "s02_sensory"
		and s02_npcs_b.size() == 3 and s01_npcs_b.size() == 2
		and str(gs.world_state.get_npc("npc_agatha").get("room_id", "")) == "s02_sensory"
		and bool(shuttle_back.get("ok", false)) and not bool(shuttle_back.get("inaugural", true))
		and str(shuttle_back.get("target_room", "")) == "a09_admin_hall"
		and bool(trip_s02.get("administrative_card_valid", false)),
		"R-44/J09-T06: Route S02 + T08-adapted Agatha dialogue + EL01 shuttle to 3rd Floor persist cleanly without duplicating NPCs")

	# Save v4 round-trip in s02_sensory
	lvl.load_room("s02_sensory", "vindo_de_el01", Vector2(-1, -1), true)
	await process_frame
	_cleanup_test_saves(gs)
	_check(gs.save_game(Vector2(280.0, 295.0)), "R-44/Save v4: save in s02_sensory after J09-03 progression succeeds")
	gs.reset_run(true)
	_check(gs.load_game(true) and gs.current_room_id == "s02_sensory"
		and gs.get_agatha_arrived_destination() == "s02_sensory"
		and gs.world_state.get_active_npcs_for_room("s02_sensory").size() == 3
		and gs.world_state.get_active_npcs_for_room("s01_sensory").size() == 2
		and str(gs.world_state.get_npc("npc_agatha").get("room_id", "")) == "s02_sensory"
		and gs.has_credential("administrative_access_card", "elisabeth")
		and bool(gs.world_state.get_portal_state("a03_entry").get("unlocked_physical", false))
		and not gs.can_pass_portal("a06_entry", "elisabeth"),
		"R-44/Save v4: reload preserves Agatha+Anthony+Oscar in S02, Laura+Emilly in S01, Admin Card, open A03 & sealed A06 with zero duplication")

	_cleanup_test_saves(gs)
	lvl.load_room("gala_hall", "padrao", Vector2(-1, -1), true)
	await process_frame


func _test_r45_j09_04_celestial_order_s02_purge_and_lis_micro_lines(gs: Node, lvl: Node) -> void:
	gs.reset_run(true)
	gs.is_dialogue_open = false
	gs.is_menu_open = false

	# --- 1. The Celestial Order (A01): solvable without reading clues, unlimited retries, zero resource penalty, never unlocks A06/lockdown (J09-T05) ---
	lvl.load_room("a01_executive", "padrao", Vector2(-1, -1), true)
	await process_frame
	gs.hp = 310
	gs.battery = 68.0
	gs.purge_cartridges = 2
	var ammo_pre: int = gs.get_ammo_for_type("9mm_pb")
	var no_clues_read: bool = not gs.has_document("doc_a01_orbital_clues")
	# Wrong attempts via real CelestialOrderPanel UI must NOT consume resources or lock retries
	lvl.celestial_panel.open_panel()
	var panel_opened_menu: bool = gs.is_menu_open and lvl.celestial_panel.visible
	lvl.celestial_panel.press_planet("saturn")
	lvl.celestial_panel.press_planet("mars")
	lvl.celestial_panel.press_planet("venus")
	var wrong_res: Dictionary = lvl.celestial_panel.press_planet("mercury")
	var zero_penalty: bool = (not bool(wrong_res.get("ok", true))) and gs.hp == 310 and is_equal_approx(gs.battery, 68.0) and gs.purge_cartridges == 2 and gs.get_ammo_for_type("9mm_pb") == ammo_pre and not gs.is_celestial_order_solved()
	# Solve with canonical orbital order: Mercury -> Venus -> Mars -> Saturn
	lvl.celestial_panel.press_planet("mercury")
	lvl.celestial_panel.press_planet("venus")
	lvl.celestial_panel.press_planet("mars")
	var solve_res: Dictionary = lvl.celestial_panel.press_planet("saturn")
	var panel_closed_ok: bool = not gs.is_menu_open and not lvl.celestial_panel.visible
	var lockdown_intact: bool = not gs.can_pass_portal("a06_entry", "elisabeth") and not gs.can_pass_portal("t02_x03", "elisabeth") and not gs.can_pass_portal("t09_x06", "elisabeth")
	# Persists open into Felix's segment without repeating puzzle
	gs.switch_protagonist("felix", Vector2(210.0, 188.0))
	var felix_sees_solved: bool = gs.is_celestial_order_solved() and gs.has_story_flag("a01_compartment_open")
	var repeat_no_reset: Dictionary = gs.submit_celestial_order_sequence(["saturn", "mars", "venus", "mercury"])
	gs.switch_protagonist("elisabeth", Vector2(210.0, 188.0))
	_check(no_clues_read and panel_opened_menu and zero_penalty and bool(solve_res.get("ok", false))
		and gs.is_celestial_order_solved() and panel_closed_ok and lockdown_intact and felix_sees_solved
		and bool(repeat_no_reset.get("already_solved", false)),
		"R-45/J09-T05: The Celestial Order solves via UI without reading clues, zero resource penalty on wrong order, keeps A06/lockdown sealed & stays open for Felix")

	# --- 2. S02 Local Purge (works even when Agatha is in S01!), zero-load tutorial, contaminated purge (0%, no free HP) & Anthony Scene 82 verbatim (J09-T08, Adendo §6) ---
	gs.set_story_flag("agatha_arrived_s01") # Agatha is NOT in S02!
	var s02_ready_agatha_s01: bool = gs.is_s02_purge_available() and gs.has_safe_room_service("s02_sensory", "purge") and not gs.has_safe_room_service("s01_sensory", "purge")
	# Zero-load tutorial (infection == 0.0 -> does NOT waste cartridge, does NOT heal HP)
	gs.infection = 0.0
	gs.hp = 200
	gs.purge_cartridges = 2
	var tut_res: Dictionary = gs.interact_s02_purge_station(Vector2(408.0, 168.0))
	var tut_ok: bool = bool(tut_res.get("ok", false)) and str(tut_res.get("mode", "")) == "zero_load_tutorial" and not bool(tut_res.get("cartridge_consumed", true)) and gs.purge_cartridges == 2 and gs.hp == 200 and gs.has_story_flag("s02_purge_tutorial_seen")
	# Contaminated purge (infection == 48.0 -> consumes 1 cartridge, drops to 0.0%, zero free HP!)
	gs.infection = 48.0
	var purge_res: Dictionary = gs.interact_s02_purge_station(Vector2(408.0, 168.0))
	var purge_ok: bool = bool(purge_res.get("ok", false)) and str(purge_res.get("mode", "")) == "purged" and bool(purge_res.get("cartridge_consumed", false)) and is_zero_approx(gs.infection) and gs.purge_cartridges == 1 and gs.hp == 200
	# Anthony remains alive, D-00 stabilized, untreated until post-Annex, with verbatim Adendo §6 Scene 82 reply
	var anth_rec: Dictionary = gs.world_state.get_npc("npc_anthony")
	var anth_ok: bool = str(anth_rec.get("mission_state", "")) == "safe" and str(anth_rec.get("bio_grade", "")) == "D-00" and gs.has_story_flag("anthony_purge_postponed_post_annex")
	var sc82: Array[Dictionary] = RoomDatabase.get_dialogue("s02_anthony_scene82")
	var verbatim_sc82: bool = false
	for ln in sc82:
		if str(ln.get("text", "")) == "— Espero que sim. Mas precisamos ter certeza de que funcionará no meu caso.":
			verbatim_sc82 = true
	_check(s02_ready_agatha_s01 and tut_ok and purge_ok and anth_ok and verbatim_sc82,
		"R-45/J09-T08/Adendo§6: S02 Purge works independently of Agatha route, handles 0% tutorial without wasting cartridge, purges to 0% with no free HP & preserves Anthony verbatim Scene 82")

	# --- 3. Elisabeth micro-lines: conditioned on real state, suppressed in combat, non-blocking, fired once, Elisabeth-only, never fixes friend fates (J09-T18) ---
	var pre_cond: Dictionary = gs.try_trigger_lis_micro_line("power_restored", false)
	gs.set_story_flag("generator_boss_defeated")
	gs.activate_power_extended()
	var blocked_combat: Dictionary = gs.try_trigger_lis_micro_line("power_restored", true)
	gs.switch_protagonist("felix", Vector2(200.0, 200.0))
	var blocked_felix: Dictionary = gs.try_trigger_lis_micro_line("power_restored", false)
	gs.switch_protagonist("elisabeth", Vector2(200.0, 200.0))
	var fired_once: Dictionary = gs.try_trigger_lis_micro_line("power_restored", false)
	var fired_twice: Dictionary = gs.try_trigger_lis_micro_line("power_restored", false)
	gs.set_story_flag("el01_inaugural_trip_completed")
	var friends_line: Dictionary = gs.try_trigger_lis_micro_line("friends_wonder", false)
	var no_trio_fixed: bool = not gs.has_story_flag("trio_dylan_dead") and not gs.has_story_flag("trio_tommy_dead") and not gs.has_story_flag("trio_marco_dead")
	_check(not bool(pre_cond.get("triggered", true)) and not bool(blocked_combat.get("triggered", true))
		and not bool(blocked_felix.get("triggered", true)) and bool(fired_once.get("triggered", false))
		and not bool(fired_once.get("blocking_dialogue", true)) and not gs.is_dialogue_open
		and not bool(fired_twice.get("triggered", true)) and bool(friends_line.get("triggered", false)) and no_trio_fixed,
		"R-45/J09-T18: Lis micro-lines require real state, never fire in combat or as Felix, stay non-blocking, fire once & never fix friend outcomes")

	# --- 4. Save v4 round-trip preserves Celestial Order solved, S02 Purge service & Lis micro-line flags ---
	_cleanup_test_saves(gs)
	_check(gs.save_game(Vector2(210.0, 188.0)), "R-45/Save v4: save after Celestial Order, S02 Purge & micro-lines succeeds")
	gs.reset_run(true)
	_check(gs.load_game(true) and gs.is_celestial_order_solved() and gs.is_s02_purge_available()
		and gs.has_safe_room_service("s02_sensory", "purge") and gs.has_story_flag("anthony_purge_postponed_post_annex")
		and not bool(gs.try_trigger_lis_micro_line("power_restored", false).get("triggered", true)),
		"R-45/Save v4: reload restores Celestial Order solved, S02 Purge local service, Anthony postponement & one-shot micro-lines")

	_cleanup_test_saves(gs)
	lvl.load_room("gala_hall", "padrao", Vector2(-1, -1), true)
	await process_frame


func _test_r46_j09_05_felix_segment2_manifest_pursuer_and_gameover(gs: Node, eb: Node, lvl: Node) -> void:
	# J09-05: Felix 2nd segment, Equipment Manifest [B] (Adendo §1), Pursuer chase, obstacles [A],
	# Capture = standard Game Over [A] separated from Prototype [B] volatile session rollback (Adendo §2).
	_cleanup_test_saves(gs)
	gs.reset_run(true)
	gs.is_dialogue_open = false
	gs.is_menu_open = false
	var hud: Node = lvl.get_node("HUD")
	var dlg_box: Node = lvl.get_node_or_null("DialogueBox")
	var close_dlg: Callable = func() -> void:
		gs.is_dialogue_open = false
		if dlg_box != null and dlg_box.has_method("_close"):
			dlg_box.call("_close")

	# Prepare world preconditions after J09-03/J09-04: A01 & A03 physically open, Celestial Order solved, EL01 inaugural done
	gs.set_story_flag("generator_boss_defeated")
	gs.activate_power_extended()
	gs.grant_credential("administrative_access_card", "elisabeth")
	gs.complete_agatha_a03_escort_unlock()
	gs.submit_celestial_order_sequence(["mercury", "venus", "mars", "saturn"])
	gs.set_story_flag("el01_inaugural_trip_completed")

	# Persist a pre-chase manual save to prove chase & abandonment NEVER create/modify disk saves (J09-T10)
	gs.save_game(Vector2(210.0, 188.0))
	var pre_save_raw: String = FileAccess.get_file_as_string(TEST_SAVE_PATH)

	# --- 1. Elisabeth sees ZERO prompt for Felix's A03 shipment ref & A01 manifest (Adendo §1) ---
	lvl.load_room("a03_finance", "padrao", Vector2(380.0, 210.0), true)
	await process_frame
	lvl._update_nearby_interactable()
	var lis_a03_ref_hidden: bool = lvl.nearby_interactable.is_empty()
	var lis_a03_ref_blocked: bool = not bool(gs.inspect_felix_a03_shipment_reference().get("ok", true))
	var lis_manifest_blocked: bool = not bool(gs.collect_felix_equipment_manifest().get("ok", true))

	# --- 2. Start Felix Segment 2: no firearms, no Cryo Belt HUD, zero secret leak, A03 -> A01 order (J09-T09) ---
	var start_res: Dictionary = gs.start_felix_segment_2("a01_executive", Vector2(425.0, 205.0))
	lvl.player.apply_active_character()
	lvl.load_room("a01_executive", "padrao", Vector2(425.0, 205.0), true)
	await process_frame
	hud._refresh_hud()
	var felix_no_cryo: bool = not gs.has_cryo_belt_equipped() and not gs.can_use_tech_module(10.0) and not hud.pe_bar.visible and not hud.btn_tactical.visible
	var felix_no_guns: bool = not gs.can_use_firearms() and not hud.btn_reload.visible and not hud.btn_rt_fire.visible
	var prev_eq_idx: int = gs.equipped_weapon_index
	gs.cycle_weapon()
	var cycle_refused: bool = gs.equipped_weapon_index == prev_eq_idx
	var hud_txt_all: String = (str(hud.level_label.text) + " " + str(hud.weapon_label.text) + " " + str(hud.ammo_label.text) + " " + str(hud.status_badge.text)).to_lower()
	var no_secret_leak: bool = (not hud_txt_all.contains("aurelia") and not hud_txt_all.contains("partner")
		and not hud_txt_all.contains("executivo") and not hud_txt_all.contains("imune")
		and not hud_txt_all.contains("service record") and not hud_txt_all.contains("microcâmera")
		and not gs.has_credential("service_access_card", "felix"))

	# Attempt A01 manifest BEFORE A03 shipment ref -> refused, Pursuer NOT armed
	var pre_ref_collect: Dictionary = gs.collect_felix_equipment_manifest()
	var pre_ref_denied: bool = not bool(pre_ref_collect.get("ok", true)) and str(pre_ref_collect.get("reason", "")) == "missing_a03_ref" and not gs.is_felix_pursuer_intro_pending()

	# Inspect A03 shipment reference as Felix -> succeeds
	lvl.load_room("a03_finance", "padrao", Vector2(380.0, 210.0), true)
	await process_frame
	lvl._update_nearby_interactable()
	var felix_sees_a03_ref: bool = str(lvl.nearby_interactable.get("data", {}).get("id", "")) == "a03_shipment_ref"
	var ref_res: Dictionary = gs.inspect_felix_a03_shipment_reference()
	var ref_ok: bool = bool(ref_res.get("ok", false)) and str(ref_res.get("ref_code", "")) == "EM-17"

	# Collect Equipment Manifest in A01 ONCE -> arms intro_pending, NOT spawned on collect/reload/menu open
	lvl.load_room("a01_executive", "padrao", Vector2(425.0, 205.0), true)
	await process_frame
	var col1: Dictionary = gs.collect_felix_equipment_manifest()
	var col2: Dictionary = gs.collect_felix_equipment_manifest()
	gs.set_menu_open(true)
	gs.set_menu_open(false)
	lvl.load_room("a01_executive", "padrao", Vector2(425.0, 205.0), true)
	await process_frame
	var manifest_isolated_once: bool = (bool(col1.get("ok", false)) and not bool(col2.get("ok", true))
		and gs.has_key_item("equipment_manifest", "felix") and not gs.has_key_item("equipment_manifest", "elisabeth")
		and gs.is_felix_pursuer_intro_pending() and not gs.is_felix_chase_active()
		and get_nodes_in_group("enemies").is_empty())
	_check(lis_a03_ref_hidden and lis_a03_ref_blocked and lis_manifest_blocked and bool(start_res.get("ok", false))
		and felix_no_cryo and felix_no_guns and cycle_refused and no_secret_leak
		and pre_ref_denied and felix_sees_a03_ref and ref_ok and manifest_isolated_once,
		"R-46/J09-T09/Adendo§1: Felix has no firearms/Cryo HUD, zero secret leak, A03 ref -> A01 Equipment Manifest collects once & arms trigger without early spawn")

	# --- 3. Exit A01 -> A09 triggers single Pursuer ONCE; re-entry doesn't duplicate; obstacles delay & never kill ---
	lvl.load_room("a09_admin_hall", "vindo_de_a01", Vector2(110.0, 224.0), false)
	await process_frame
	close_dlg.call()
	var pursuer_count_1: int = 0
	for n in get_nodes_in_group("enemies"):
		if str(n.get("enemy_key")) == gs.PURSUER_ENEMY_ID:
			pursuer_count_1 += 1
	# Re-enter A09 & toggle inventory -> MUST NOT re-trigger intro or duplicate Pursuer
	gs.set_menu_open(true)
	gs.set_menu_open(false)
	lvl.load_room("a09_admin_hall", "vindo_de_a01", Vector2(110.0, 224.0), false)
	await process_frame
	var pursuer_count_2: int = 0
	for n in get_nodes_in_group("enemies"):
		if str(n.get("enemy_key")) == gs.PURSUER_ENEMY_ID:
			pursuer_count_2 += 1
	var obs1: Dictionary = gs.trigger_chase_obstacle("obs_a09_cart", 3.5)
	var obs2: Dictionary = gs.trigger_chase_obstacle("obs_a09_cart", 3.5)
	var pursuer_alive_post_obs: bool = bool(gs.world_state.get_enemy(gs.PURSUER_ENEMY_ID).get("alive", false)) and gs.pursuer_delay_timer >= 3.0
	_check(gs.is_felix_chase_active() and not gs.is_felix_pursuer_intro_pending()
		and pursuer_count_1 == 1 and pursuer_count_2 == 1
		and bool(obs1.get("ok", false)) and not bool(obs2.get("ok", true)) and pursuer_alive_post_obs,
		"R-46/J09-T09/A01->A09: crossing A01->A09 triggers single Pursuer once without duplication on re-entry; obstacles delay without killing")

	# --- 4. J09-T10 [A] (Adendo §2): Capture of playable Felix = standard Game Over even with [B] checkpoints OFF; zero persistent save ---
	var manual_blocked_chase: bool = not bool(gs.can_manual_save_now(self, Vector2(110.0, 224.0), null).get("allowed", true))
	var prev_in_sr: bool = gs.in_safe_room
	gs.in_safe_room = true
	var auto_blocked_chase: bool = not gs.autosave_safe_room("s01_sensory", Vector2(110.0, 224.0))
	gs.in_safe_room = prev_in_sr
	var go_hits: Array[int] = [0]
	var go_cb: Callable = func() -> void: go_hits[0] += 1
	eb.game_over_triggered.connect(go_cb)
	gs.chase_session_checkpoints_enabled = false
	var cap_a: Dictionary = gs.trigger_felix_pursuer_capture(Vector2(110.0, 224.0))
	var go_a_ok: bool = (bool(cap_a.get("triggered", false)) and go_hits[0] == 1
		and gs.is_game_over and gs.last_end_reason == "felix_captured"
		and hud.end_overlay.visible and not hud.btn_retry_checkpoint.visible)
	var no_autosave_written: bool = not FileAccess.file_exists(TEST_AUTOSAVE_PATH)
	var pre_save_untouched: bool = FileAccess.get_file_as_string(TEST_SAVE_PATH) == pre_save_raw
	_check(manual_blocked_chase and auto_blocked_chase and go_a_ok and no_autosave_written and pre_save_untouched,
		"R-46/J09-T10[A]/Adendo§2: playable Felix capture triggers standard Game Over with [B] disabled & writes zero persistent saves/autosaves")

	# --- 5. J09-T10 [B] (Adendo §2): Isolated Prototype [B] session checkpoint rollback restores consistent snapshot without duplication ---
	gs.chase_session_checkpoints_enabled = true
	# Simulate failed-attempt pickup/hazard before rollback
	gs.collected_pickups["temp_failed_attempt_item"] = true
	gs.is_game_over = false
	gs.last_end_reason = ""
	gs.hp = gs.max_hp
	var cap_b: Dictionary = gs.trigger_felix_pursuer_capture(Vector2(110.0, 224.0))
	var retry_btn_shown: bool = bool(cap_b.get("triggered", false)) and hud.btn_retry_checkpoint.visible
	var roll_res: Dictionary = lvl.restore_chase_checkpoint_in_level()
	await process_frame
	hud.end_overlay.visible = false
	var pursuer_count_post_roll: int = 0
	for n in get_nodes_in_group("enemies"):
		if str(n.get("enemy_key")) == gs.PURSUER_ENEMY_ID:
			pursuer_count_post_roll += 1
	var roll_clean: bool = (bool(roll_res.get("ok", false)) and not gs.is_game_over and gs.active_character_id == "felix"
		and gs.is_felix_chase_active() and not gs.triggered_hazards.has("obs_a09_cart")
		and not gs.collected_pickups.has("temp_failed_attempt_item")
		and gs.has_key_item("equipment_manifest", "felix") and pursuer_count_post_roll == 1
		and not FileAccess.file_exists(TEST_AUTOSAVE_PATH) and FileAccess.get_file_as_string(TEST_SAVE_PATH) == pre_save_raw)
	eb.game_over_triggered.disconnect(go_cb)
	_check(retry_btn_shown and roll_clean,
		"R-46/J09-T10[B]/Adendo§2: Prototype [B] session checkpoint restores clean snapshot (obstacles/temp items reverted, single Pursuer, zero disk writes)")

	# --- 6. Escape route A09 -> A04 -> T08 (mid-checkpoint) -> B01 (trapped, handback to Elisabeth) & Save v4 round-trip ---
	lvl.load_room("a04_communications", "vindo_de_a09", Vector2(260.0, 120.0), false)
	await process_frame
	lvl.load_room("t08_security", "vindo_de_a04", Vector2(180.0, 110.0), false)
	await process_frame
	var mid_cp_ok: bool = gs.get_latest_chase_checkpoint_label() == "chase_1st_floor"
	lvl.load_room("b01_corridor", "vindo_de_e01", Vector2(360.0, 120.0), false)
	await process_frame
	close_dlg.call()
	hud._refresh_hud()
	var b01_handback_ok: bool = (gs.is_felix_trapped_in_b01() and gs.has_story_flag("felix_rescue_active")
		and not gs.is_felix_chase_active() and not gs.has_chase_session_checkpoint()
		and gs.active_character_id == "elisabeth" and gs.has_cryo_belt_equipped() and hud.pe_bar.visible
		and gs.has_key_item("equipment_manifest", "felix") and not gs.has_key_item("equipment_manifest", "elisabeth")
		and str(gs.world_state.get_enemy(gs.PURSUER_ENEMY_ID).get("room_id", "")) == "b01_corridor")

	_cleanup_test_saves(gs)
	var save_post_ok: bool = gs.save_game(Vector2(360.0, 120.0))
	gs.reset_run(true)
	var load_post_ok: bool = (gs.load_game(true) and gs.active_character_id == "elisabeth"
		and gs.is_felix_trapped_in_b01() and gs.has_story_flag("felix_rescue_active")
		and gs.has_key_item("equipment_manifest", "felix") and not gs.has_key_item("equipment_manifest", "elisabeth")
		and bool(gs.world_state.get_enemy(gs.PURSUER_ENEMY_ID).get("alive", false)))
	_check(mid_cp_ok and b01_handback_ok and save_post_ok and load_post_ok,
		"R-46/J09-05/B01: escape reaches B01, arms rescue_active, hands back to Elisabeth with Cryo HUD restored & survives Save v4 round-trip")

	_cleanup_test_saves(gs)
	lvl.load_room("gala_hall", "padrao", Vector2(-1, -1), true)
	await process_frame


func _test_r47_j09_06_t08_rescue_boss3_felix_departure_and_service_card(gs: Node, lvl: Node) -> void:
	# J09-06: T08 rescue (late first visit + B01 camera coherence + Save Felix + zero invisible timer),
	# 3rd Boss [B] winnable with mandatory gear, verbatim dialogue, Felix departure & accidental Service Access Card (Adendo §4).
	_cleanup_test_saves(gs)
	gs.reset_run(true)
	gs.is_dialogue_open = false
	gs.is_menu_open = false
	var dlg_box: Node = lvl.get_node_or_null("DialogueBox")
	var close_dlg: Callable = func() -> void:
		gs.is_dialogue_open = false
		if dlg_box != null and dlg_box.has_method("_close"):
			dlg_box.call("_close")

	# Preconditions: power_extended ON, NEVER visited T08 before, NO T14/Piercing/S02 Purge/T09 pistol;
	# cf_b01_patrol_01 killed earlier, and Felix finished chase trapped in B01.
	gs.set_story_flag("generator_boss_defeated")
	gs.activate_power_extended()
	lvl.load_room("b01_corridor", "padrao", Vector2(360.0, 120.0), true)
	await process_frame
	gs.mark_enemy_defeated("cf_b01_patrol_01")
	gs.start_felix_segment_2("a01_executive", Vector2(425.0, 205.0))
	gs.inspect_felix_a03_shipment_reference()
	gs.collect_felix_equipment_manifest()
	gs.on_felix_exit_a01_to_a09(Vector2(110.0, 224.0))
	gs.complete_felix_chase_trapped_in_b01(Vector2(360.0, 120.0))

	# --- 1. J09-T11: Late first visit to T08 displays functionality + Save Felix in SAME visit; zero invisible death timer ---
	var no_optional_gates: bool = (not gs.has_story_flag("t08_t14_release_command") and not gs.has_story_flag("piercing_unlocked")
		and not gs.is_s02_purge_available() and not gs.has_weapon_id("secondary_pistol_proto"))
	var feed: Dictionary = gs.inspect_t08_b01_camera_feed()
	var t08_feed_ok: bool = (bool(feed.get("online", false)) and bool(feed.get("first_visit_post_power", false))
		and bool(feed.get("rescue_event_triggered", false)) and str(feed.get("objective", "")) == "Save Felix"
		and gs.get_active_objective_label() == "Save Felix"
		and bool(feed.get("felix_present", false)) and bool(feed.get("pursuer_active_in_b01", false))
		and (feed.get("dead_enemy_ids", []) as Array).has("cf_b01_patrol_01")
		and (feed.get("alive_enemy_ids", []) as Array).has(gs.PURSUER_ENEMY_ID))

	# Advance world_eligible_sec by 900s (15 min) off-screen -> Felix MUST NOT die from any hidden timer!
	gs.world_state.tick_eligible_clock(900.0, "t08_security")
	gs.world_state.evaluate_evolutions("t08_security")
	gs.world_state.evaluate_npc_progressions("t08_security")
	var felix_still_alive: bool = gs.world_state.npcs.has("npc_felix") and int((gs.world_state.get_npc("npc_felix")).get("hp", 0)) > 0
	_check(no_optional_gates and t08_feed_ok and felix_still_alive,
		"R-47/J09-T11: T08 first late visit shows coherent B01 feed & arms Save Felix without T14/Piercing/Purge/T09; zero invisible death timer")

	# --- 2. J09-T12 (Boss 3 [B]): Elisabeth enters B01 with mandatory gear, card hidden pre-defeat, Boss 3 winnable & dies permanently ---
	lvl.load_room("b01_corridor", "vindo_de_e01", Vector2(455.0, 240.0), true)
	await process_frame
	lvl._update_nearby_interactable()
	var card_hidden_pre_death: bool = lvl.nearby_interactable.is_empty() and not gs.is_service_access_card_available()
	var boss3_node: Node = null
	for n in get_nodes_in_group("enemies"):
		if str(n.get("enemy_key")) == gs.PURSUER_ENEMY_ID:
			boss3_node = n
			break
	var boss3_winnable_stats: bool = boss3_node != null and int(boss3_node.get("max_hp")) == gs.THIRD_BOSS_PROTO_B_HP and int(boss3_node.get("max_hp")) <= 400
	# Defeat Boss 3 permanently (mandatory equipment damage simulation)
	boss3_node.call("take_damage", 500, false, "body")
	await process_frame
	var post_boss3_armed: bool = lvl.pending_boss3_felix_departure
	# Pause auto-departure so step 3 explicitly tests each intermediate gate (Death -> Dialogue -> Departure -> Card)
	lvl.pending_boss3_felix_departure = false
	close_dlg.call()
	var boss3_dead_perm: bool = post_boss3_armed and gs.is_enemy_defeated(gs.PURSUER_ENEMY_ID) and gs.has_story_flag("third_boss_defeated") and gs.get_active_objective_label() == ""
	# Reload B01 -> Boss 3 MUST NOT respawn!
	lvl.load_room("b01_corridor", "vindo_de_e01", Vector2(455.0, 240.0), true)
	await process_frame
	var boss3_respawned: bool = false
	for n in get_nodes_in_group("enemies"):
		if str(n.get("enemy_key")) == gs.PURSUER_ENEMY_ID:
			boss3_respawned = true
	_check(card_hidden_pre_death and boss3_winnable_stats and boss3_dead_perm and not boss3_respawned,
		"R-47/J09-T12/Boss3: 3rd Boss [B] is winnable with mandatory gear, dies permanently & never respawns")

	# --- 3. J09-T12 / Adendo §4: Strict order Death -> Verbatim Dialogue -> Felix Departure -> Accidental Card (never attributed to Deformed or shown falling) ---
	lvl._update_nearby_interactable()
	var hidden_before_dialogue: bool = not gs.is_service_access_card_available() and lvl.nearby_interactable.is_empty()
	var dlg_lines: Array[Dictionary] = RoomDatabase.get_dialogue("boss3_felix_rescue_dialogue")
	var has_verbatim_q: bool = false
	var dlg_no_card_leak: bool = true
	for dl in dlg_lines:
		var dt: String = str(dl.get("text", ""))
		if dt == "Aquele equipamento ainda está funcionando bem?":
			has_verbatim_q = true
		var dl_low: String = dt.to_lower()
		if dl_low.contains("cartão") or dl_low.contains("card") or dl_low.contains("aurelia") or dl_low.contains("partner"):
			dlg_no_card_leak = false
	var step2: Dictionary = gs.complete_boss3_post_dialogue()
	lvl._update_nearby_interactable()
	var hidden_before_departure: bool = bool(step2.get("ok", false)) and not bool(step2.get("card_available", true)) and not gs.is_service_access_card_available() and lvl.nearby_interactable.is_empty()
	var step3: Dictionary = gs.complete_felix_departure_after_boss3()
	lvl._update_nearby_interactable()
	var card_now_visible: bool = (bool(step3.get("ok", false)) and bool(step3.get("card_available", false))
		and gs.is_service_access_card_available() and not gs.world_state.npcs.has("npc_felix")
		and str(lvl.nearby_interactable.get("data", {}).get("id", "")) == "pickup_service_access_card")
	# Check neutral description (does NOT attribute ownership to Deformed or say Felix dropped it)
	var card_doc_lines: Array[Dictionary] = RoomDatabase.get_dialogue("doc_service_access_card_pickup")
	var card_desc_txt: String = str(card_doc_lines[0].get("text", "")).to_lower() if not card_doc_lines.is_empty() else ""
	var card_desc_neutral: bool = (card_desc_txt.contains("t09–x06") and card_desc_txt.contains("t16–x06")
		and not card_desc_txt.contains("felix") and not card_desc_txt.contains("pertencia ao deformado")
		and not card_desc_txt.contains("proprietário"))
	# Collect uniquely via real trigger_interact()
	var t09_blocked_pre: bool = not gs.can_pass_portal("t09_x06", "elisabeth")
	var t16_blocked_pre: bool = not gs.can_pass_portal("t16_x06", "elisabeth")
	lvl.trigger_interact()
	close_dlg.call()
	var card_collected_once: bool = (gs.has_credential("service_access_card", "elisabeth")
		and not gs.has_credential("service_access_card", "felix")
		and not gs.collect_service_access_card("elisabeth")
		and not gs.is_service_access_card_available())
	_check(hidden_before_dialogue and has_verbatim_q and dlg_no_card_leak and hidden_before_departure
		and card_now_visible and card_desc_neutral and t09_blocked_pre and t16_blocked_pre and card_collected_once,
		"R-47/J09-T12/Adendo§4: strict Death->Verbatim Dialogue->Felix Departure->Accidental Card order, neutral description & unique pickup")

	# --- 4. J09-T13: Service Access Card opens ONLY T09-X06 & T16-X06 bidirectionally; global lockdown & 3 social exits stay sealed; Save v4 round-trip ---
	var t09_unlock: Dictionary = gs.attempt_unlock_portal("t09_x06", "elisabeth")
	var t16_unlock: Dictionary = gs.attempt_unlock_portal("t16_x06", "elisabeth")
	var both_service_open: bool = (bool(t09_unlock.get("allowed", false)) and bool(t16_unlock.get("allowed", false))
		and bool(gs.world_state.get_portal_state("t09_x06").get("unlocked_physical", false))
		and bool(gs.world_state.get_portal_state("t16_x06").get("unlocked_physical", false))
		and gs.can_pass_portal("t09_x06", "elisabeth") and gs.can_pass_portal("t16_x06", "elisabeth"))
	var social_and_lockdown_sealed: bool = (not bool(gs.attempt_unlock_portal("t02_x03", "elisabeth").get("allowed", true))
		and not bool(gs.attempt_unlock_portal("t01_east", "elisabeth").get("allowed", true))
		and not bool(gs.attempt_unlock_portal("t03_north", "elisabeth").get("allowed", true))
		and not bool(gs.attempt_unlock_portal("a06_entry", "elisabeth").get("allowed", true))
		and not bool(gs.attempt_unlock_portal("s03_entry", "elisabeth").get("allowed", true)))

	_cleanup_test_saves(gs)
	var save_ok: bool = gs.save_game(Vector2(455.0, 240.0))
	gs.reset_run(true)
	var load_ok: bool = (gs.load_game(true) and gs.has_story_flag("third_boss_defeated")
		and gs.has_story_flag("boss3_post_dialogue_seen") and gs.has_story_flag("felix_departed_after_boss3")
		and gs.has_credential("service_access_card", "elisabeth") and not gs.has_credential("service_access_card", "felix")
		and gs.can_pass_portal("t09_x06", "elisabeth") and gs.can_pass_portal("t16_x06", "elisabeth")
		and not gs.can_pass_portal("t02_x03", "elisabeth") and not gs.can_pass_portal("a06_entry", "elisabeth"))
	_check(both_service_open and social_and_lockdown_sealed and save_ok and load_ok,
		"R-47/J09-T13/Adendo§4: Service Access Card opens ONLY T09-X06 & T16-X06 bidirectionally, keeps global lockdown/3 social exits/A06 sealed & survives Save v4")

	_cleanup_test_saves(gs)
	lvl.load_room("gala_hall", "padrao", Vector2(-1, -1), true)
	await process_frame


func _test_r48_j09_07_x06_west_annex_biofilm_latents_mutation_and_scene93(gs: Node, lvl: Node) -> void:
	# J09-07: X06 single logical sector (T09/T16) -> West Professional Annex (AN01-AN06) without 2nd credential,
	# configurable biofilm layers, discernible Latents vs inert masses, anomalous mutation [B] (never resurrects dead) & Scene 93 cutoff.
	_cleanup_test_saves(gs)
	gs.reset_run(true)
	gs.is_dialogue_open = false
	gs.is_menu_open = false
	var dlg_box: Node = lvl.get_node_or_null("DialogueBox")
	var close_dlg: Callable = func() -> void:
		gs.is_dialogue_open = false
		if dlg_box != null and dlg_box.has_method("_close"):
			dlg_box.call("_close")

	# --- 1. J09-T15 (Biofilm layers): Early traces only after Felix 2, Safe Rooms ALWAYS 0.0, zero auto-damage/contagion ---
	var pre_felix_a09_bf: float = gs.get_room_biofilm_intensity("a09_admin_hall")
	gs.set_story_flag("felix_segment2_started")
	var post_felix_a09_bf: float = gs.get_room_biofilm_intensity("a09_admin_hall")
	var x06_bf: float = gs.get_room_biofilm_intensity("x06_service_exterior")
	var an03_bf: float = gs.get_room_biofilm_intensity("an03_workshop")
	var safe_rooms_zero_bf: bool = (is_zero_approx(gs.get_room_biofilm_intensity("s01_sensory"))
		and is_zero_approx(gs.get_room_biofilm_intensity("s02_sensory"))
		and is_zero_approx(gs.get_room_biofilm_intensity("s03_guardhouse")))
	_check(is_zero_approx(pre_felix_a09_bf) and post_felix_a09_bf > 0.0 and x06_bf > post_felix_a09_bf and an03_bf > x06_bf and safe_rooms_zero_bf,
		"R-48/J09-T15/Biofilm: early traces appear in Felix 2, escalate in X06 & Annex, while Safe Rooms stay strictly 0.0")

	# --- 2. J09-T16 / Adendo §5: T09 & T16 both enter single logical sector X06 -> West AN01..AN06 without 2nd credential; Scene 93 cutoff ---
	gs.set_story_flag("third_boss_defeated")
	gs.set_story_flag("boss3_post_dialogue_seen")
	gs.set_story_flag("felix_departed_after_boss3")
	gs.collect_service_access_card("elisabeth")
	gs.attempt_unlock_portal("t09_x06", "elisabeth")
	gs.attempt_unlock_portal("t16_x06", "elisabeth")

	var t09_data: Dictionary = RoomDatabase.get_room("t09_receiving")
	var t16_data: Dictionary = RoomDatabase.get_room("t16_service_access")
	var x06_data: Dictionary = RoomDatabase.get_room("x06_service_exterior")
	var t09_links_x06: bool = false
	for d in (t09_data.get("portas", []) as Array):
		if str((d as Dictionary).get("target_room", "")) == "x06_service_exterior":
			t09_links_x06 = true
	var t16_links_x06: bool = false
	for d in (t16_data.get("portas", []) as Array):
		if str((d as Dictionary).get("target_room", "")) == "x06_service_exterior":
			t16_links_x06 = true
	var x06_links_west_an01: bool = false
	for d in (x06_data.get("portas", []) as Array):
		var dd: Dictionary = d as Dictionary
		if str(dd.get("target_room", "")) == "an01_reception" and str(dd.get("dir", "")) == "left":
			x06_links_west_an01 = true
	var x06_an01_no_2nd_cred: bool = gs.can_pass_portal("x06_an01", "elisabeth")

	# Visit all 6 West Annex rooms in non-linear order (verifies greybox topology + side == "west" + no forced linear gate)
	var annex_visit_order: Array[String] = ["an01_reception", "an04_alumni_it", "an06_storage", "an03_workshop", "an05_assessments", "an02_training"]
	var all_annex_west_ok: bool = true
	for rid in annex_visit_order:
		lvl.load_room(rid, "padrao", Vector2(-1, -1), true)
		await process_frame
		if str(lvl.current_room.get("side", "")) != "west" or not RoomDatabase.get_plan_code_for_room(rid).begins_with("AN"):
			all_annex_west_ok = false

	# Trigger Scene 93 cutoff in AN06 -> strictly stops at v0.9 scope (NO A06 key, NO SMG, NO Trio/Alfa/ending, X03/X05/S03/A06 sealed)
	lvl.load_room("an06_storage", "padrao", Vector2(280.0, 210.0), true)
	await process_frame
	lvl._update_nearby_interactable()
	lvl.trigger_interact()
	close_dlg.call()
	var cutoff_ok: bool = (gs.has_story_flag("v09_cutoff_scene93_reached")
		and not gs.can_pass_portal("a06_entry", "elisabeth")
		and not gs.can_pass_portal("t02_x03", "elisabeth")
		and not gs.can_pass_portal("s03_entry", "elisabeth")
		and not gs.has_weapon_id("smg_mp5") and not gs.is_victory)
	_check(t09_links_x06 and t16_links_x06 and x06_links_west_an01 and x06_an01_no_2nd_cred and all_annex_west_ok and cutoff_ok,
		"R-48/J09-T16/Adendo§5: T09/T16 enter single X06 -> West AN01-AN06 without 2nd credential; X03/X05/S03/A06 sealed & Scene 93 cutoff clean")

	# --- 3. J09-T15: Biofilm inert mass (0 damage/0 Manna), discernible Latent, living anomalous mutation with fallback (dead NEVER reanimates) ---
	lvl.load_room("an03_workshop", "padrao", Vector2(500.0, 190.0), true)
	await process_frame
	var hp_pre_bf: int = gs.hp
	var inf_pre_bf: float = gs.infection
	lvl._update_nearby_interactable()
	var inert_prompt_ok: bool = str(lvl.nearby_interactable.get("data", {}).get("id", "")) == "an03_inert_biofilm_mass"
	lvl.trigger_interact()
	var no_auto_biofilm_harm: bool = gs.hp == hp_pre_bf and is_equal_approx(gs.infection, inf_pre_bf)

	# Kill primary candidate cf_an03_subject_01 BEFORE mutation -> dead is terminal (NEVER resurrects!)
	gs.mark_enemy_defeated("cf_an03_subject_01")
	var dead_mut_refused: Dictionary = gs.world_state.apply_anomalous_biofilm_mutation("cf_an03_subject_01")
	var primary_stays_dead: bool = not bool(dead_mut_refused.get("ok", true)) and str(dead_mut_refused.get("reason", "")) == "dead_is_terminal" and not bool(gs.world_state.get_enemy("cf_an03_subject_01").get("alive", true))

	# Trigger AN03 mutation event -> coherently falls back to living cf_an03_subject_02 on SAME ID, keeping grade/archetype/anomaly separate & non-universal!
	var mut_ev: Dictionary = gs.trigger_an03_biofilm_mutation_event()
	var s2_rec: Dictionary = gs.world_state.get_enemy("cf_an03_subject_02")
	var lat_rec_pre: Dictionary = gs.world_state.get_enemy("cf_an03_latent_01")
	var fallback_mut_ok: bool = (bool(mut_ev.get("triggered", false)) and bool(mut_ev.get("used_fallback", false))
		and str(mut_ev.get("entity_id", "")) == "cf_an03_subject_02"
		and str(s2_rec.get("grade", "")) == "D-02" and str(s2_rec.get("archetype_id", "")) == "garcom_d02"
		and str(s2_rec.get("anomaly_state", "")) == "biofilm_anomalous"
		and str(lat_rec_pre.get("anomaly_state", "none")) == "none"
		and str(lat_rec_pre.get("latent_state", "")) == "dormant")

	# Awaken living dormant Latent -> awakened on same ID; once dead, refuses re-awakening
	var lat_awaken: Dictionary = gs.awaken_latent_enemy("cf_an03_latent_01")
	gs.mark_enemy_defeated("cf_an03_latent_01")
	var dead_lat_refused: Dictionary = gs.awaken_latent_enemy("cf_an03_latent_01")
	var latent_lifecycle_ok: bool = (bool(lat_awaken.get("ok", false)) and str(lat_awaken.get("latent_state", "")) == "awakened"
		and not bool(dead_lat_refused.get("ok", true)) and str(dead_lat_refused.get("reason", "")) == "dead_is_terminal")
	_check(inert_prompt_ok and no_auto_biofilm_harm and primary_stays_dead and fallback_mut_ok and latent_lifecycle_ok,
		"R-48/J09-T15: dead never reanimates (coherent fallback to living subject), mutation keeps same ID & separates grade/archetype/anomaly, Latents discernible")

	# --- 4. Save v4 persistence & tamper validation for anomaly_state / latent_state / Scene 93 cutoff ---
	_cleanup_test_saves(gs)
	var save_ok: bool = gs.save_game(Vector2(280.0, 210.0))
	var valid_raw: String = FileAccess.get_file_as_string(TEST_SAVE_PATH)
	var valid_dict: Dictionary = JSON.parse_string(valid_raw) as Dictionary
	var bad_dict: Dictionary = valid_dict.duplicate(true)
	bad_dict["world_state"]["enemies"]["cf_an03_subject_02"]["anomaly_state"] = "hacked_super_mutant"
	var tamper_rejected: bool = SaveService.validate(bad_dict, RoomDatabase.ROOM_META, BioDatabase.get_weapon_catalog_by_id(), BioDatabase.get_armor_catalog_by_id(), true).is_empty()

	gs.reset_run(true)
	var load_ok: bool = (gs.load_game(true) and gs.has_story_flag("v09_cutoff_scene93_reached")
		and gs.is_enemy_defeated("cf_an03_subject_01") and gs.is_enemy_defeated("cf_an03_latent_01")
		and bool(gs.world_state.get_enemy("cf_an03_subject_02").get("alive", false))
		and str(gs.world_state.get_enemy("cf_an03_subject_02").get("anomaly_state", "")) == "biofilm_anomalous")
	_check(save_ok and tamper_rejected and load_ok,
		"R-48/Save v4: preserves Annex anomalous mutation, permanent deaths & Scene 93 cutoff while rejecting tampered anomaly_state")

	_cleanup_test_saves(gs)
	lvl.load_room("gala_hall", "padrao", Vector2(-1, -1), true)
	await process_frame


func _test_bc009_r23_multitouch_focus_and_canceled(gs: Node, lvl: Node) -> void:
	gs.reset_run()
	gs.is_dialogue_open = false
	gs.is_menu_open = false
	await process_frame
	var hud: Node = lvl.get_node("HUD")
	var joy: Control = hud.get_node("VirtualJoystick")
	var bt: Button = hud.btn_tactical

	var jc: Vector2 = joy.get_global_transform_with_canvas() * (joy.size * 0.5)
	var t0 := InputEventScreenTouch.new(); t0.index = 0; t0.pressed = true; t0.position = jc
	joy._input(t0); hud._input(t0)
	var d0 := InputEventScreenDrag.new(); d0.index = 0; d0.position = jc + Vector2(40, 0)
	joy._input(d0); hud._input(d0)
	var bc: Vector2 = bt.get_global_transform_with_canvas() * (bt.size * 0.5)
	var t1 := InputEventScreenTouch.new(); t1.index = 1; t1.pressed = true; t1.position = bc
	hud._input(t1)
	_check(hud.tactical_panel.visible and joy.active_touch_index == 0, "BC-009: 2nd finger opens belt while joystick held")

	# R-23: InputEventScreenTouch.canceled == true clears joystick and HUD touch index
	var tc0 := InputEventScreenTouch.new(); tc0.index = 0; tc0.pressed = true; tc0.canceled = true; tc0.position = jc
	joy._input(tc0); hud._input(tc0)
	var tc1 := InputEventScreenTouch.new(); tc1.index = 1; tc1.pressed = true; tc1.canceled = true; tc1.position = bc
	hud._input(tc1)
	_check(joy.active_touch_index == -1 and gs.virtual_move_vector == Vector2.ZERO, "R-23: touch.canceled resets joystick & move vector")
	_check(hud._active_touches.is_empty(), "R-23: touch.canceled clears HUD active touches")

	# Focus out clears joystick and HUD
	joy._input(t0); hud._input(t0); joy._input(d0)
	joy.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	hud.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	_check(joy.active_touch_index == -1 and gs.virtual_move_vector == Vector2.ZERO and hud._active_touches.is_empty(), "BC-009: focus-out resets joystick & HUD")
	hud.tactical_panel.visible = false


func _test_bc006_r22_end_run_idempotent(gs: Node, eb: Node, lvl: Node) -> void:
	var go_count: Array[int] = [0]
	var cb: Callable = func() -> void: go_count[0] += 1
	eb.game_over_triggered.connect(cb)

	# MANNA growth 100% with HP > 0
	gs.reset_run()
	gs.is_dialogue_open = false
	gs.is_menu_open = false
	lvl.player.action_anim = ""
	gs.hp = 300
	gs.infection = 99.9
	gs.in_safe_room = false
	gs.tick_realtime(2.0, false)
	_check(gs.is_game_over and gs.hp > 0 and lvl.player.action_anim == "death" and go_count[0] == 1 and gs.last_end_reason == "manna",
		"BC-006: MANNA growth death syncs anim & emits game_over once")

	# R-22: simultaneous HP=0 + MANNA=100% + reload active -> emits once, preserves first cause, cancels reload
	go_count[0] = 0
	gs.reset_run()
	gs.is_dialogue_open = false
	gs.is_menu_open = false
	lvl.player.action_anim = "open_door"
	gs.is_reloading = true
	gs.hp = 5
	gs.apply_damage(500, lvl.player.global_position) # triggers end_run("hp")
	gs.add_infection(100.0, lvl.player.global_position) # must NOT re-emit or overwrite reason
	_check(go_count[0] == 1 and gs.last_end_reason == "hp" and not gs.is_reloading and lvl.player.action_anim == "death",
		"R-22: combined HP+MANNA death during open_door/reload emits once & preserves first cause")

	eb.game_over_triggered.disconnect(cb)


func _test_r49_j09_08_cross_audit_and_scope_boundaries(gs: Node, _lvl: Node) -> void:
	# 1. J09-T01 & Adendo §1: zero banned W&P variants or legacy "Service Record" in active dialogues, ROOM_META, and room JSONs
	var banned_terms: Array[String] = [
		"walney",
		"wandley",
		"wanly",
		"wenley",
		"wanley and partners",
		"service record",
	]
	var banned_hits: Array[String] = []
	var has_official_wp: bool = false

	var rdb_file := FileAccess.open("res://src/data/room_database.gd", FileAccess.READ)
	if rdb_file != null:
		var line_num: int = 0
		while not rdb_file.eof_reached():
			line_num += 1
			var line_txt: String = rdb_file.get_line()
			var stripped: String = line_txt.strip_edges()
			if stripped.begins_with("#"):
				continue
			if line_txt.find("Wanley & Partners") != -1:
				has_official_wp = true
			var line_lower: String = line_txt.to_lower()
			for term in banned_terms:
				if line_lower.find(term) != -1:
					banned_hits.append("room_database.gd:%d:%s" % [line_num, term])
		rdb_file.close()

	for rid in RoomDatabase.ROOM_META.keys():
		var meta_blob: String = JSON.stringify(RoomDatabase.ROOM_META[rid])
		var meta_lower: String = meta_blob.to_lower()
		for term in banned_terms:
			if meta_lower.find(term) != -1:
				banned_hits.append("ROOM_META[%s]:%s" % [str(rid), term])

	var dir := DirAccess.open("res://assets/rooms/dados")
	var json_checked: int = 0
	if dir != null:
		dir.list_dir_begin()
		var fname: String = dir.get_next()
		while fname != "":
			if not dir.current_is_dir() and fname.ends_with(".json"):
				var f := FileAccess.open("res://assets/rooms/dados/%s" % fname, FileAccess.READ)
				if f != null:
					var raw_txt: String = f.get_as_text()
					f.close()
					json_checked += 1
					var raw_lower: String = raw_txt.to_lower()
					if raw_txt.find("Wanley & Partners") != -1:
						has_official_wp = true
					for term in banned_terms:
						if raw_lower.find(term) != -1:
							banned_hits.append("%s:%s" % [fname, term])
			fname = dir.get_next()
		dir.list_dir_end()

	_check(banned_hits.is_empty() and has_official_wp and json_checked >= 20,
		"R-49/J09-T01: zero banned W&P spellings or legacy 'Service Record' across dialogues, ROOM_META & %d room JSONs (hits=%s)" % [json_checked, str(banned_hits)])

	# 2. J09-T02 & Topology Integrity: P13 on 3rd Floor, A08 absent, EL01 strictly 1st/2nd/3rd, and every room/door/spawn link valid
	var p13_entry: Dictionary = RoomDatabase.PLAN_CODE_REGISTRY.get("P13", {}) as Dictionary
	var el01_ok: bool = (
		RoomDatabase.can_el01_stop_at("1st Floor")
		and RoomDatabase.can_el01_stop_at("2nd Floor")
		and RoomDatabase.can_el01_stop_at("3rd Floor")
		and not RoomDatabase.can_el01_stop_at("Basement")
		and not RoomDatabase.can_el01_stop_at("Rooftop")
	)
	var broken_links: Array[String] = []
	var room_cache: Dictionary = {}
	for rid in RoomDatabase.ROOM_META.keys():
		var rid_str: String = str(rid)
		var rdata: Dictionary = RoomDatabase.get_room(rid_str)
		if rdata.is_empty():
			broken_links.append("empty:%s" % rid_str)
			continue
		room_cache[rid_str] = rdata
	for rid_str in room_cache.keys():
		var rdata: Dictionary = room_cache[rid_str] as Dictionary
		var portas: Array = rdata.get("portas", []) as Array
		for p in portas:
			if not (p is Dictionary):
				continue
			var pd: Dictionary = p as Dictionary
			var raw_target: Variant = pd.get("target_room", null)
			if raw_target == null:
				continue
			var target_room: String = str(raw_target)
			var raw_spawn: Variant = pd.get("target_spawn", null)
			var target_spawn: String = "" if raw_spawn == null else str(raw_spawn)
			if target_room == "":
				continue
			if not room_cache.has(target_room):
				broken_links.append("%s->missing_room:%s" % [rid_str, target_room])
				continue
			if target_spawn != "":
				var tdata: Dictionary = room_cache[target_room] as Dictionary
				var tspawns: Dictionary = tdata.get("spawns", {}) as Dictionary
				if not tspawns.has(target_spawn):
					broken_links.append("%s->%s:missing_spawn:%s" % [rid_str, target_room, target_spawn])

	_check(
		str(p13_entry.get("floor", "")) == "3rd Floor"
		and not RoomDatabase.PLAN_CODE_REGISTRY.has("A08")
		and el01_ok
		and broken_links.is_empty(),
		"R-49/J09-T02: P13=3rd Floor, A08 absent, EL01 strictly 1st/2nd/3rd & all %d room door/spawn links valid (broken=%s)" % [room_cache.size(), str(broken_links)]
	)

	# 3. Scope Boundaries (CF09-16 & D-A5): A06 sealed/unbuilt, D-A5 prototype loadout intact
	var a06_entry: Dictionary = RoomDatabase.PLAN_CODE_REGISTRY.get("A06", {}) as Dictionary
	var a06_sealed: bool = bool(a06_entry.get("closed_in_v09", false)) and not RoomDatabase.ROOM_META.has("a06_archive")
	var prev_campaign: bool = gs.campaign_mode
	gs.campaign_mode = false
	gs.reset_run()
	var da5_ok: bool = gs.weapons.size() == 4
	gs.campaign_mode = prev_campaign
	_check(a06_sealed and da5_ok,
		"R-49/CF09-16/D-A5: A06 remains closed & unbuilt in v0.9 and D-A5 prototype 4-weapon loadout preserved")

	# 4. J09-T17: Save v3 -> v4 migration preserves conservative defaults for all v0.9 states
	_cleanup_test_saves(gs)
	gs.campaign_mode = true
	gs.reset_run()
	var save_p: String = str(gs.get_save_paths()["primary"])
	var f_v3 := FileAccess.open(save_p, FileAccess.WRITE)
	f_v3.store_string(JSON.stringify({
		"version": 3,
		"room_id": "gala_hall",
		"hp": 320,
		"max_hp": 445,
		"level": 2,
		"battery": 72.0,
		"max_battery": 100.0,
	}))
	f_v3.close()
	var loaded_v3: bool = gs.load_game()
	var v09_defaults_ok: bool = (
		loaded_v3
		and gs.hp == 320
		and not gs.has_story_flag("power_extended")
		and not gs.has_story_flag("celestial_order_solved")
		and not gs.has_story_flag("felix_segment_2_active")
		and not gs.has_story_flag("third_boss_defeated")
		and not gs.has_story_flag("v09_scene93_cutoff_reached")
		and not gs.has_credential("service_access_card", "elisabeth")
	)
	_check(v09_defaults_ok,
		"R-49/J09-T17: legacy Save v3 migrates to v4 with conservative defaults across all v0.9 flags & credentials")
	_cleanup_test_saves(gs)

