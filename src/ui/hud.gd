extends CanvasLayer

@onready var hp_bar: ProgressBar = %HpBar
@onready var hp_label: Label = %HpLabel
@onready var pe_bar: ProgressBar = %PeBar
@onready var pe_label: Label = %PeLabel
@onready var atb_bar: ProgressBar = %AtbBar
@onready var atb_label: Label = %AtbLabel
@onready var level_label: Label = %LevelLabel
@onready var status_badge: Label = %StatusBadge
@onready var weapon_icon: TextureRect = %WeaponIcon
@onready var weapon_label: Label = %WeaponLabel
@onready var ammo_label: Label = %AmmoLabel
@onready var enemies_label: Label = %EnemiesLabel
@onready var toast_label: Label = %ToastLabel

@onready var tactical_panel: PanelContainer = %TacticalPanel
@onready var btn_tactical: Button = %BtnTactical
@onready var btn_fire: Button = %BtnFire
@onready var btn_energy: Button = %BtnEnergy
@onready var btn_heal: Button = %BtnHeal
@onready var btn_haste: Button = %BtnHaste
@onready var btn_cancel: Button = %BtnCancel
@onready var btn_switch_weapon: Button = %BtnSwitchWeapon
@onready var btn_mute: Button = %BtnMute
@onready var btn_fullscreen: Button = %BtnFullscreen
@onready var btn_menu: Button = %BtnMenu
@onready var inventory_menu: InventoryMenu = %InventoryMenu
@onready var boss_bar_panel: PanelContainer = %BossBarPanel
@onready var boss_name_label: Label = %BossNameLabel
@onready var boss_hp_bar: ProgressBar = %BossHpBar
@onready var btn_interact: Button = %BtnInteract
@onready var btn_dash: Button = %BtnDash
@onready var btn_reload: Button = %BtnReload
@onready var btn_boss_part: Button = %BtnBossPart
@onready var btn_detox: Button = %BtnDetox

@onready var end_overlay: ColorRect = %EndOverlay
@onready var end_title: Label = %EndTitle
@onready var end_subtitle: Label = %EndSubtitle
@onready var btn_restart: Button = %BtnRestart

var toast_timer: float = 0.0
var _fs_sync_timer: float = 0.0
var btn_rt_fire: Button = null
var btn_attachment: Button = null
var btn_ammo_cycle: Button = null
var btn_retry_checkpoint: Button = null
var heat_track: ColorRect = null
var heat_fill: ColorRect = null
var _last_icon_path: String = ""
var _touch_actions: Array[Dictionary] = []
var _active_touches: Dictionary = {}
var _last_touch_event_ms: int = -100000


func _ready() -> void:
	EventBus.player_stats_changed.connect(_refresh_hud)
	EventBus.toast_message.connect(_on_toast)
	EventBus.enemy_defeated.connect(_on_enemy_defeated)
	EventBus.interaction_prompt_changed.connect(_on_interaction_prompt_changed)
	EventBus.boss_status_changed.connect(_on_boss_status_changed)
	EventBus.game_over_triggered.connect(_on_game_over)
	EventBus.victory_triggered.connect(_on_victory)

	btn_fire.pressed.connect(_on_btn_fire_pressed)
	btn_energy.pressed.connect(_on_btn_veggie_pressed)
	btn_mute.pressed.connect(_on_btn_mute_pressed)
	btn_fullscreen.pressed.connect(_on_btn_fullscreen_pressed)
	btn_menu.pressed.connect(func() -> void: inventory_menu.open_menu())
	btn_restart.pressed.connect(_on_restart_pressed)

	# J09-05 [B]: Reversible session-only checkpoint retry button (hidden unless Felix chase capture + enabled)
	if btn_restart != null and btn_restart.get_parent() != null:
		btn_retry_checkpoint = Button.new()
		btn_retry_checkpoint.name = "BtnRetryChaseCheckpoint"
		btn_retry_checkpoint.text = "RETOMAR CHECKPOINT [PROTO B]"
		btn_retry_checkpoint.visible = false
		btn_retry_checkpoint.pressed.connect(_on_retry_checkpoint_pressed)
		btn_restart.get_parent().add_child(btn_retry_checkpoint)

	_create_unified_bat_heat_strip()
	_create_realtime_action_buttons()

	# Multi-touch safe action buttons: work with a SECOND finger while the left thumb holds the joystick.
	# (Godot only emulates mouse clicks from the first finger, so plain Button.pressed fails while moving.)
	# Belt panel buttons are registered first so they win if they overlap other buttons.
	_bind_action_button(btn_heal, _on_btn_cryo_shock_pressed)
	_bind_action_button(btn_detox, _on_btn_cryo_self_pressed)
	_bind_action_button(btn_haste, _on_btn_veggie_pressed)
	_bind_action_button(btn_cancel, _on_btn_cancel_pressed)
	_bind_action_button(btn_boss_part, _on_btn_boss_part_pressed)
	_bind_action_button(btn_tactical, _on_btn_tactical_pressed)
	_bind_action_button(btn_rt_fire, _on_btn_fire_pressed)
	_bind_action_button(btn_attachment, _on_btn_attachment_pressed)
	_bind_action_button(btn_dash, _on_btn_dash_pressed)
	_bind_action_button(btn_reload, func() -> void: GameState.reload_equipped_weapon(false))
	_bind_action_button(btn_interact, _on_btn_interact_pressed)
	_bind_action_button(btn_switch_weapon, func() -> void: GameState.cycle_weapon())
	_bind_action_button(btn_ammo_cycle, func() -> void: GameState.cycle_equipped_ammo_type())

	for b in [btn_tactical, btn_fire, btn_energy, btn_heal, btn_haste, btn_cancel, btn_switch_weapon, btn_mute, btn_fullscreen, btn_menu, btn_interact, btn_dash, btn_reload, btn_boss_part, btn_detox, btn_rt_fire, btn_attachment, btn_ammo_cycle]:
		if b != null:
			(b as Control).focus_mode = Control.FOCUS_NONE

	# Keep belt quick panel clean (only Bio Crisis native belt/survival actions)
	btn_fire.visible = false
	btn_energy.visible = false
	tactical_panel.visible = false
	end_overlay.visible = false
	boss_bar_panel.visible = false
	btn_interact.visible = false
	_sync_fullscreen_btn()
	_refresh_hud()


func _create_unified_bat_heat_strip() -> void:
	# Cora's M3 Proposal: Unified BAT (medium/long-term) + HEAT (immediate burst) in 1 compact HUD component
	heat_track = ColorRect.new()
	heat_track.name = "HeatTrack"
	heat_track.color = Color(0.10, 0.12, 0.14, 0.85)
	heat_track.anchor_left = 0.0
	heat_track.anchor_right = 1.0
	heat_track.anchor_top = 1.0
	heat_track.anchor_bottom = 1.0
	heat_track.offset_top = -4.0
	heat_track.offset_bottom = 0.0
	heat_track.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pe_bar.add_child(heat_track)

	heat_fill = ColorRect.new()
	heat_fill.name = "HeatFill"
	heat_fill.color = Color(0.92, 0.52, 0.22, 0.96)
	heat_fill.anchor_left = 0.0
	heat_fill.anchor_right = 0.0
	heat_fill.anchor_top = 0.0
	heat_fill.anchor_bottom = 1.0
	heat_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	heat_track.add_child(heat_fill)


func _create_realtime_action_buttons() -> void:
	# 1. Special Ammo Cycle Button inside TopRightPanel BottomRow
	var bottom_row: Node = btn_switch_weapon.get_parent()
	if bottom_row != null:
		btn_ammo_cycle = Button.new()
		btn_ammo_cycle.name = "BtnAmmoCycle"
		btn_ammo_cycle.add_theme_font_size_override("font_size", 11)
		btn_ammo_cycle.text = "Mun: P.B."
		btn_ammo_cycle.tooltip_text = "Trocar Munição Especial (Tecla V)"
		bottom_row.add_child(btn_ammo_cycle)
		bottom_row.move_child(btn_ammo_cycle, btn_switch_weapon.get_index() + 1)

	# 2. Real-Time Primary Fire Button (touch & desktop)
	btn_rt_fire = Button.new()
	btn_rt_fire.name = "BtnRealTimeFire"
	btn_rt_fire.anchors_preset = Control.PRESET_BOTTOM_RIGHT
	btn_rt_fire.anchor_left = 1.0
	btn_rt_fire.anchor_top = 1.0
	btn_rt_fire.anchor_right = 1.0
	btn_rt_fire.anchor_bottom = 1.0
	btn_rt_fire.offset_left = -152.0
	btn_rt_fire.offset_top = -124.0
	btn_rt_fire.offset_right = -20.0
	btn_rt_fire.offset_bottom = -24.0
	btn_rt_fire.add_theme_font_size_override("font_size", 14)
	btn_rt_fire.text = "ATIRAR"
	add_child(btn_rt_fire)
	move_child(btn_rt_fire, btn_tactical.get_index())

	# Reposition BtnTactical (Quick Cryo Belt Panel — real-time, no pause!)
	btn_tactical.offset_left = -260.0
	btn_tactical.offset_top = -124.0
	btn_tactical.offset_right = -162.0
	btn_tactical.offset_bottom = -76.0
	btn_tactical.add_theme_font_size_override("font_size", 11)

	# 3. Physical Attachment Secondary Fire Button (Flash / Bayonet / Laser / Taser)
	btn_attachment = Button.new()
	btn_attachment.name = "BtnAttachment"
	btn_attachment.anchors_preset = Control.PRESET_BOTTOM_RIGHT
	btn_attachment.anchor_left = 1.0
	btn_attachment.anchor_top = 1.0
	btn_attachment.anchor_right = 1.0
	btn_attachment.anchor_bottom = 1.0
	btn_attachment.offset_left = -260.0
	btn_attachment.offset_top = -70.0
	btn_attachment.offset_right = -162.0
	btn_attachment.offset_bottom = -24.0
	btn_attachment.add_theme_font_size_override("font_size", 11)
	btn_attachment.text = "SLOT: FLASH"
	btn_attachment.tooltip_text = "Disparo Secundário do Acessório Físico (Tecla F)"
	add_child(btn_attachment)
	move_child(btn_attachment, btn_tactical.get_index() + 1)

	# Adjust BtnInteract so it doesn't overlap the attachment button
	btn_interact.offset_left = -435.0
	btn_interact.offset_top = -96.0
	btn_interact.offset_right = -270.0
	btn_interact.offset_bottom = -30.0


func _process(delta: float) -> void:
	if toast_timer > 0.0:
		toast_timer -= delta
		if toast_timer <= 0.0:
			toast_label.text = ""
	_fs_sync_timer += delta
	if _fs_sync_timer >= 0.4:
		_fs_sync_timer = 0.0
		_sync_fullscreen_btn()
	var controls_visible: bool = not GameState.is_dialogue_open and not GameState.is_menu_open and not GameState.is_game_over and not GameState.is_victory
	var has_cryo: bool = GameState.has_cryo_belt_equipped()
	var has_guns: bool = GameState.can_use_firearms()
	if btn_rt_fire != null:
		btn_rt_fire.visible = controls_visible and has_guns
	if btn_attachment != null:
		btn_attachment.visible = controls_visible and has_guns
	btn_dash.visible = controls_visible
	btn_reload.visible = controls_visible and has_guns
	btn_tactical.visible = controls_visible and has_cryo
	if (not controls_visible or not has_cryo) and tactical_panel.visible:
		tactical_panel.visible = false

	var lvl: ChildrenFirstHall = _get_level()
	if lvl != null and lvl.player != null:
		var cd: float = lvl.player.dash_cooldown
		btn_dash.disabled = cd > 0.0 or GameState.is_world_paused()
		btn_dash.text = "DASH (%.1fs)" % cd if cd > 0.0 else "DASH (ESQUIVA)"
	if GameState.is_reloading or GameState.attachment_cooldown > 0.0 or GameState.battery_overheat_timer > 0.0 or GameState.battery_heat > 0.0 or GameState.weapon_cooldown > 0.0:
		_refresh_hud()


func _get_level() -> ChildrenFirstHall:
	return get_parent() as ChildrenFirstHall


func _refresh_hud() -> void:
	var has_cryo: bool = GameState.has_cryo_belt_equipped()
	var has_guns: bool = GameState.can_use_firearms()
	hp_bar.max_value = GameState.max_hp
	hp_bar.value = GameState.hp
	hp_label.text = "HP %d / %d" % [GameState.hp, GameState.max_hp]

	# Unified BAT + HEAT component (Cora's M3 design) — hidden when active character has no Cryo Belt (Felix, J09-05 §5)
	pe_bar.visible = has_cryo
	pe_label.visible = has_cryo
	if has_cryo:
		pe_bar.max_value = GameState.max_battery
		pe_bar.value = GameState.battery
		if heat_fill != null:
			var heat_ratio: float = clampf(GameState.battery_heat / 100.0, 0.0, 1.0)
			heat_fill.anchor_right = heat_ratio
			if GameState.battery_overheat_timer > 0.0 or heat_ratio >= 0.75:
				heat_fill.color = Color(1.0, 0.25, 0.2, 1.0)
			else:
				heat_fill.color = Color(0.92, 0.56, 0.22, 0.95)
		if GameState.battery_overheat_timer > 0.0:
			pe_bar.modulate = Color(1.0, 0.32, 0.2)
			pe_label.text = "OVERHEAT! (%.1fs)" % GameState.battery_overheat_timer
		elif GameState.battery_heat >= 45.0:
			pe_bar.modulate = Color(0.95, 0.70, 0.32)
			pe_label.text = "BAT %d%%  |  CALOR %d%%" % [int(GameState.battery), int(GameState.battery_heat)]
		else:
			pe_bar.modulate = Color(0.25, 0.85, 1.0)
			pe_label.text = "BAT %d%%" % int(GameState.battery)

	var eq_weapon: WeaponData = GameState.get_equipped_weapon()
	var eq_cls: String = GameState.get_weapon_class_key(eq_weapon)
	atb_bar.visible = has_guns
	atb_label.visible = has_guns
	if has_guns:
		if GameState.is_reloading and GameState.reload_duration > 0.01:
			atb_bar.max_value = 100.0
			atb_bar.value = clampf((1.0 - GameState.reload_timer / GameState.reload_duration) * 100.0, 0.0, 100.0)
			atb_bar.modulate = Color(0.35, 0.92, 1.0)
			atb_label.text = "RECARGA %.1fs (CUIDADO!)" % GameState.reload_timer
		elif not eq_weapon.is_melee and GameState.weapon_cooldown > 0.12 and GameState.weapon_cooldown_max > 0.35:
			atb_bar.max_value = 100.0
			atb_bar.value = clampf((1.0 - GameState.weapon_cooldown / GameState.weapon_cooldown_max) * 100.0, 0.0, 100.0)
			atb_bar.modulate = Color(0.96, 0.68, 0.28)
			if eq_cls == "shotgun":
				atb_label.text = "PUMP / RECUO %.1fs" % GameState.weapon_cooldown
			elif eq_cls == "rifle":
				atb_label.text = "RECUO PESADO %.1fs" % GameState.weapon_cooldown
			else:
				atb_label.text = "CADÊNCIA %.1fs" % GameState.weapon_cooldown
		else:
			atb_bar.max_value = 100.0
			atb_bar.value = GameState.focus_charge
			var crit_ready: bool = GameState.focus_charge >= 85.0 or GameState.laser_crit_ready
			atb_bar.modulate = Color(1.0, 0.88, 0.25) if crit_ready else Color(0.2, 0.92, 1.0)
			atb_label.text = "FOCO CRÍTICO PRONTO!" if crit_ready else "FOCO MIRA %d%%" % int(GameState.focus_charge)

	var ch_name: String = str(GameState.get_active_character().get("short_name", "ELISABETH"))
	level_label.text = "%s" % ch_name if not has_cryo else "%s  LV.%d  |  CRÉD %d" % [ch_name, GameState.level, GameState.bp]

	var badges: PackedStringArray = PackedStringArray()
	if has_cryo:
		if GameState.infection > 0.0:
			var inf_tag: String = "MANNA %d%%" % int(ceil(GameState.infection))
			if GameState.infection_pause_timer > 0.0:
				inf_tag += " [CRIO %ds]" % int(ceil(GameState.infection_pause_timer))
			elif GameState.veggie_slow_timer > 0.0:
				inf_tag += " [VEG %ds]" % int(ceil(GameState.veggie_slow_timer))
			badges.append(inf_tag)
		elif GameState.veggie_slow_timer > 0.0:
			badges.append("VEGETAL %ds" % int(ceil(GameState.veggie_slow_timer)))
		if GameState.battery_overheat_timer > 0.0:
			badges.append("OVERHEAT %ds" % int(ceil(GameState.battery_overheat_timer)))
	if GameState.in_safe_room:
		badges.append("SAFE ROOM")
	if has_cryo and GameState.has_keycard:
		badges.append("KEYCARD")
	if GameState.poison_timer > 0.0:
		badges.append("POISON %ds" % int(ceil(GameState.poison_timer)))
	if GameState.darkness_timer > 0.0:
		badges.append("DARKNESS %ds" % int(ceil(GameState.darkness_timer)))
	if GameState.stiff_timer > 0.0:
		badges.append("STIFF %ds" % int(ceil(GameState.stiff_timer)))
	status_badge.text = "  •  ".join(badges)
	if has_cryo and GameState.infection >= 70.0:
		status_badge.modulate = Color(1.0, 0.25, 0.3)
	elif has_cryo and GameState.infection > 0.0 and GameState.infection_pause_timer <= 0.0:
		status_badge.modulate = Color(1.0, 0.58, 0.32)
	else:
		status_badge.modulate = Color(0.4, 1.0, 0.75)

	var weapon: WeaponData = GameState.get_equipped_weapon()
	var ammo_info: Dictionary = BioDatabase.get_ammo_info(weapon.loaded_ammo_type) if not weapon.is_melee else {}
	var att_info: Dictionary = BioDatabase.get_attachment_info(weapon.attachment_id) if (weapon.supports_attachment and weapon.attachment_id != "") else {}
	var ammo_short: String = "FACA" if weapon.is_melee else str(ammo_info.get("short_name", weapon.caliber))
	var att_short: String = str(att_info.get("short_name", "SLOT")) if weapon.supports_attachment else "SEM TRILHO"

	btn_switch_weapon.visible = has_guns
	if btn_ammo_cycle != null:
		btn_ammo_cycle.visible = has_guns
	if not has_guns:
		weapon_label.text = "Sem Arma de Fogo"
		ammo_label.text = "Fuga / Exploração" if GameState.is_felix_chase_active() else "Exploração"
	else:
		weapon_label.text = "%s [%s]" % [weapon.display_name, ammo_short]
		if weapon.is_melee:
			ammo_label.text = "Corpo a Corpo (Sem Munição)"
		else:
			ammo_label.text = "Pente: %d/%d  |  Res %s: %d" % [weapon.mag_current, weapon.capacity, ammo_short, GameState.get_current_ammo()]
	if btn_ammo_cycle != null:
		btn_ammo_cycle.disabled = (not has_guns) or weapon.is_melee
		btn_ammo_cycle.text = "Corpo a Corpo" if weapon.is_melee else "Mun: %s" % ammo_short

	btn_reload.disabled = (not has_guns) or weapon.is_melee or GameState.is_reloading or weapon.mag_current >= weapon.capacity
	btn_reload.text = "SEM RECARGA" if weapon.is_melee else ("RECARG..." if GameState.is_reloading else "RECARREGAR")

	if btn_rt_fire != null:
		var w_cd: float = GameState.weapon_cooldown
		btn_rt_fire.disabled = (not has_guns) or GameState.is_reloading or (not weapon.is_melee and w_cd > 0.06)
		if weapon.is_melee:
			btn_rt_fire.text = "GOLPEAR\n[FACA]"
		elif GameState.is_reloading:
			btn_rt_fire.text = "RECARG...\n%.1fs" % GameState.reload_timer
		elif w_cd > 0.06:
			var cd_prefix: String = "PUMP..." if eq_cls == "shotgun" else "RECUO..."
			btn_rt_fire.text = "%s\n%.1fs" % [cd_prefix, w_cd]
		else:
			var crit_tag: String = " [CRIT!]" if (GameState.focus_charge >= 85.0 or GameState.laser_crit_ready) else ""
			btn_rt_fire.text = "ATIRAR%s\n[%s %d/%d]" % [crit_tag, ammo_short, weapon.mag_current, weapon.capacity]

	if btn_attachment != null:
		var acd: float = GameState.attachment_cooldown
		if not has_guns or not weapon.supports_attachment or weapon.attachment_id == "":
			btn_attachment.disabled = true
			btn_attachment.text = "SLOT\nSEM TRILHO"
		else:
			btn_attachment.disabled = acd > 0.01 or GameState.is_world_paused()
			btn_attachment.text = "%s\n(%.1fs)" % [att_short, acd] if acd > 0.01 else "SLOT (F)\n%s" % att_short

	btn_boss_part.visible = boss_bar_panel.visible and has_guns
	var part_names: Dictionary = {"body": "CORPO", "arms": "BRAÇOS", "core": "NÚCLEO"}
	btn_boss_part.text = "ALVO: %s" % str(part_names.get(GameState.selected_boss_part, "CORPO"))
	if weapon.icon_path != _last_icon_path:
		_last_icon_path = weapon.icon_path
		if ResourceLoader.exists(weapon.icon_path):
			weapon_icon.texture = load(weapon.icon_path) as Texture2D

	var remaining: int = get_tree().get_nodes_in_group("enemies").size()
	enemies_label.text = "Ameaças: %d" % remaining

	btn_tactical.disabled = not has_cryo
	btn_tactical.text = "FECHAR\nCINTO" if tactical_panel.visible else "CINTO\nCRIO"
	var shock_cost: int = int(round(GameState.get_balance("cryo_belt", "cryo_shock_battery_cost", 30.0)))
	var self_cost: int = int(round(GameState.get_balance("cryo_belt", "cryo_self_battery_cost", 35.0)))
	btn_heal.text = "CRIO-SHOCK (%d%%)" % shock_cost
	btn_detox.text = "CRIO-AUTO (%d%%)" % self_cost
	btn_haste.text = "EXTRATO VEG (%d)" % GameState.veggie_extracts


func _on_enemy_defeated(_n: String, _e: int, _b: int, _p: Vector2) -> void:
	call_deferred("_refresh_hud")


func _on_toast(text: String, color: Color) -> void:
	toast_label.text = text
	toast_label.modulate = color
	toast_timer = 3.2


func _on_btn_tactical_pressed() -> void:
	tactical_panel.visible = not tactical_panel.visible
	_refresh_hud()


func _on_btn_fire_pressed() -> void:
	var lvl: ChildrenFirstHall = _get_level()
	if lvl != null:
		lvl.execute_quick_tactical_fire()


func _on_btn_attachment_pressed() -> void:
	var lvl: ChildrenFirstHall = _get_level()
	if lvl != null:
		lvl.execute_attachment_action()


func _on_btn_cryo_shock_pressed() -> void:
	var lvl: ChildrenFirstHall = _get_level()
	if lvl != null:
		lvl.cast_cryo_shock()
	tactical_panel.visible = false
	_refresh_hud()


func _on_btn_cryo_self_pressed() -> void:
	var lvl: ChildrenFirstHall = _get_level()
	if lvl != null:
		lvl.cast_cryo_self()
	tactical_panel.visible = false
	_refresh_hud()


func _on_btn_veggie_pressed() -> void:
	var lvl: ChildrenFirstHall = _get_level()
	var pos: Vector2 = lvl.player.global_position if (lvl != null and lvl.player != null) else Vector2.ZERO
	GameState.use_veggie_extract(pos)
	tactical_panel.visible = false
	_refresh_hud()


func _on_btn_cancel_pressed() -> void:
	tactical_panel.visible = false
	_refresh_hud()


func _on_game_over() -> void:
	end_overlay.visible = true
	end_title.text = "SINAL VITAL PERDIDO"
	end_title.modulate = Color(1.0, 0.3, 0.35)
	if GameState.last_end_reason == "manna":
		end_subtitle.text = "A contaminação MANNA tomou o corpo de Elisabeth. Deformação irreversível."
	elif GameState.last_end_reason == "felix_captured":
		end_subtitle.text = "Felix foi alcançado pelo Perseguidor durante a fuga."
	else:
		end_subtitle.text = "Elisabeth caiu no Salão de Gala da ONG Children First."
	if btn_retry_checkpoint != null:
		btn_retry_checkpoint.visible = (
			GameState.last_end_reason == "felix_captured"
			and GameState.chase_session_checkpoints_enabled
			and GameState.has_chase_session_checkpoint()
		)


func _on_victory() -> void:
	end_overlay.visible = true
	if btn_retry_checkpoint != null:
		btn_retry_checkpoint.visible = false
	end_title.text = "PRÓLOGO CONCLUÍDO!"
	end_title.modulate = Color(0.35, 1.0, 0.65)
	end_subtitle.text = "Elisabeth escapou da ONG Children First! LV.%d | %d Créditos acumulados." % [GameState.level, GameState.bp]


func _on_interaction_prompt_changed(is_visible: bool, label: String) -> void:
	btn_interact.visible = is_visible
	if is_visible:
		btn_interact.text = label


func _on_boss_status_changed(active: bool, b_name: String, b_hp: int, b_max_hp: int, phase: int) -> void:
	boss_bar_panel.visible = active
	if active:
		var phase_tag: String = "  [FASE 2 — FÚRIA]" if phase >= 2 else ""
		boss_name_label.text = "%s%s  (%d / %d)" % [b_name, phase_tag, b_hp, b_max_hp]
		boss_hp_bar.max_value = b_max_hp
		boss_hp_bar.value = b_hp
		boss_hp_bar.modulate = Color(1.0, 0.15, 0.45) if phase >= 2 else Color(0.95, 0.2, 0.28)


func _on_btn_interact_pressed() -> void:
	var lvl: ChildrenFirstHall = _get_level()
	if lvl != null:
		lvl.trigger_interact()


func _on_btn_dash_pressed() -> void:
	var lvl: ChildrenFirstHall = _get_level()
	if lvl != null and lvl.player != null:
		lvl.player.trigger_dash()


func _on_btn_boss_part_pressed() -> void:
	var order: Array[String] = ["body", "arms", "core"]
	var idx: int = order.find(GameState.selected_boss_part)
	GameState.selected_boss_part = order[(idx + 1) % order.size()]
	_refresh_hud()


func _on_btn_mute_pressed() -> void:
	var muted: bool = AudioManager.toggle_mute()
	btn_mute.text = "Som: OFF" if muted else "Som: ON"


func _sync_fullscreen_btn() -> void:
	btn_fullscreen.text = "[X]" if GameState.is_fullscreen() else "[ ]"


func _on_btn_fullscreen_pressed() -> void:
	GameState.toggle_fullscreen()
	_sync_fullscreen_btn()


func _on_restart_pressed() -> void:
	get_tree().reload_current_scene()


func _on_retry_checkpoint_pressed() -> void:
	var lvl: ChildrenFirstHall = _get_level()
	if lvl == null:
		return
	var res: Dictionary = lvl.restore_chase_checkpoint_in_level()
	if bool(res.get("ok", false)):
		end_overlay.visible = false
		if btn_retry_checkpoint != null:
			btn_retry_checkpoint.visible = false
		_refresh_hud()



# --- Multi-touch HUD router ---------------------------------------------------
# Godot só emula clique de mouse a partir do PRIMEIRO dedo. Com o polegar no
# joystick virtual, um segundo dedo nunca acionava os Buttons (CINTO, ATIRAR...).
# Aqui os toques são roteados diretamente pelo índice de cada dedo.
func _bind_action_button(btn: Button, cb: Callable) -> void:
	if btn == null:
		return
	_touch_actions.append({"btn": btn, "cb": cb})
	btn.pressed.connect(func() -> void:
		if _mouse_press_allowed():
			cb.call())


## Clique de mouse/teclado só vale quando não há toque recente (evita disparo
## duplo do clique emulado depois que o toque já acionou o botão).
func _mouse_press_allowed() -> bool:
	var now: int = Time.get_ticks_msec()
	if not _active_touches.is_empty() and now - _last_touch_event_ms > 8000:
		_active_touches.clear()
	return _active_touches.is_empty() and (now - _last_touch_event_ms) > 700


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var st: InputEventScreenTouch = event as InputEventScreenTouch
		_last_touch_event_ms = Time.get_ticks_msec()
		if st.pressed and not st.canceled:
			_active_touches[st.index] = true
			if _try_touch_action(st.position):
				get_viewport().set_input_as_handled()
		else:
			_active_touches.erase(st.index)
	elif event is InputEventScreenDrag:
		_last_touch_event_ms = Time.get_ticks_msec()


func _try_touch_action(pos: Vector2) -> bool:
	if GameState.is_menu_open or GameState.is_dialogue_open or GameState.is_game_over or GameState.is_victory:
		return false
	for entry: Dictionary in _touch_actions:
		var btn: Button = entry["btn"] as Button
		if btn == null or not is_instance_valid(btn) or not btn.is_visible_in_tree() or btn.disabled:
			continue
		var local: Vector2 = btn.get_global_transform_with_canvas().affine_inverse() * pos
		if Rect2(Vector2.ZERO, btn.size).grow(4.0).has_point(local):
			(entry["cb"] as Callable).call()
			return true
	return false


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_WM_WINDOW_FOCUS_OUT or what == NOTIFICATION_APPLICATION_PAUSED:
		_active_touches.clear()
