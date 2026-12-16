class_name CelestialOrderPanel
extends CanvasLayer

## J09-04 [B]: Platform-agnostic interactive overlay for "The Celestial Order" puzzle in A01.
## Supports mouse click, touch tap, keyboard (1-4 / Backspace / Esc), and gamepad UI focus.
## Unlimited attempts, zero resource consumption on error, solvable without reading room clues.

signal puzzle_solved
signal panel_closed

const PLANET_ENTRIES: Array[Dictionary] = [
	{"id": "saturn", "label": "SATURN", "key_hint": "[1]"},
	{"id": "mars", "label": "MARS", "key_hint": "[2]"},
	{"id": "mercury", "label": "MERCURY", "key_hint": "[3]"},
	{"id": "venus", "label": "VENUS", "key_hint": "[4]"},
]

var _root_panel: PanelContainer = null
var _seq_label: Label = null
var _status_label: Label = null
var _planet_buttons: Dictionary = {}
var _selected: Array[String] = []
var _is_open: bool = false


func _ready() -> void:
	layer = 30
	visible = false
	_build_ui()


func _build_ui() -> void:
	var backdrop := ColorRect.new()
	backdrop.set_anchors_preset(Control.PRESET_FULL_RECT)
	backdrop.color = Color(0.02, 0.03, 0.06, 0.78)
	add_child(backdrop)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	_root_panel = PanelContainer.new()
	_root_panel.custom_minimum_size = Vector2(520.0, 320.0)
	center.add_child(_root_panel)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 20)
	margin.add_theme_constant_override("margin_right", 20)
	margin.add_theme_constant_override("margin_top", 18)
	margin.add_theme_constant_override("margin_bottom", 18)
	_root_panel.add_child(margin)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 12)
	margin.add_child(vbox)

	var title := Label.new()
	title.text = "THE CELESTIAL ORDER — COMPARTIMENTO A01"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(title)

	var subtitle := Label.new()
	subtitle.text = "Selecione os quatro corpos celestes em ordem crescente de período orbital."
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vbox.add_child(subtitle)

	_seq_label = Label.new()
	_seq_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(_seq_label)

	var grid := HBoxContainer.new()
	grid.alignment = BoxContainer.ALIGNMENT_CENTER
	grid.add_theme_constant_override("separation", 10)
	vbox.add_child(grid)

	for entry in PLANET_ENTRIES:
		var pid: String = str(entry["id"])
		var btn := Button.new()
		btn.text = "%s\n%s" % [str(entry["label"]), str(entry["key_hint"])]
		btn.custom_minimum_size = Vector2(108.0, 56.0)
		btn.focus_mode = Control.FOCUS_ALL
		btn.pressed.connect(func() -> void: press_planet(pid))
		grid.add_child(btn)
		_planet_buttons[pid] = btn

	_status_label = Label.new()
	_status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vbox.add_child(_status_label)

	var actions := HBoxContainer.new()
	actions.alignment = BoxContainer.ALIGNMENT_CENTER
	actions.add_theme_constant_override("separation", 14)
	vbox.add_child(actions)

	var btn_clear := Button.new()
	btn_clear.text = "Limpar [Backspace]"
	btn_clear.custom_minimum_size = Vector2(150.0, 38.0)
	btn_clear.focus_mode = Control.FOCUS_ALL
	btn_clear.pressed.connect(clear_sequence)
	actions.add_child(btn_clear)

	var btn_close := Button.new()
	btn_close.text = "Fechar [Esc]"
	btn_close.custom_minimum_size = Vector2(130.0, 38.0)
	btn_close.focus_mode = Control.FOCUS_ALL
	btn_close.pressed.connect(close_panel)
	actions.add_child(btn_close)

	_refresh_labels()


func open_panel() -> void:
	if GameState.is_celestial_order_solved():
		EventBus.toast_message.emit("Compartimento A01 já está aberto (The Celestial Order resolvido).", Color(0.45, 0.92, 1.0))
		return
	_selected.clear()
	_is_open = true
	visible = true
	GameState.is_menu_open = true
	_status_label.text = "Tentativas livres (erros não consomem recursos)."
	_refresh_labels()
	if _planet_buttons.has("saturn"):
		(_planet_buttons["saturn"] as Button).grab_focus()


func close_panel() -> void:
	if not _is_open:
		return
	_is_open = false
	visible = false
	GameState.is_menu_open = false
	panel_closed.emit()


func clear_sequence() -> void:
	_selected.clear()
	_status_label.text = "Sequência reiniciada."
	_refresh_labels()


func press_planet(planet_id: String) -> Dictionary:
	if GameState.is_celestial_order_solved():
		return {"ok": true, "already_solved": true}
	var pid: String = planet_id.strip_edges().to_lower()
	if _selected.has(pid):
		_status_label.text = "%s já está selecionado. Use Limpar para tentar outra ordem." % pid.to_upper()
		return {"ok": false, "reason": "duplicate_selection"}
	_selected.append(pid)
	_refresh_labels()
	if _selected.size() < 4:
		return {"ok": false, "reason": "incomplete"}
	var res: Dictionary = GameState.submit_celestial_order_sequence(_selected)
	if bool(res.get("ok", false)):
		_status_label.text = "Mecanismo destravado! Compartimento A01 aberto."
		AudioManager.play_sfx("level_up", -2.0, 0.0)
		EventBus.toast_message.emit("The Celestial Order resolvido! Compartimento A01 aberto e marco administrativo de purga (S02) liberado.", Color(0.4, 1.0, 0.72))
		puzzle_solved.emit()
		close_panel()
		GameState.try_trigger_lis_micro_line("celestial_solved", false)
		return res
	AudioManager.play_sfx("player_hurt", -6.0, 0.1)
	_status_label.text = "Ordem incorreta — nenhum recurso consumido. Tente novamente."
	_selected.clear()
	_refresh_labels()
	return res


func _refresh_labels() -> void:
	var slots: PackedStringArray = PackedStringArray()
	for i in range(4):
		if i < _selected.size():
			slots.append(_selected[i].to_upper())
		else:
			slots.append("___")
	_seq_label.text = "Sequência:  %s  →  %s  →  %s  →  %s" % [slots[0], slots[1], slots[2], slots[3]]


func _unhandled_input(event: InputEvent) -> void:
	if not _is_open:
		return
	if event is InputEventKey:
		var kev: InputEventKey = event as InputEventKey
		if kev.pressed and not kev.echo:
			match kev.keycode:
				KEY_ESCAPE:
					close_panel()
					get_viewport().set_input_as_handled()
				KEY_BACKSPACE:
					clear_sequence()
					get_viewport().set_input_as_handled()
				KEY_1:
					press_planet("saturn")
					get_viewport().set_input_as_handled()
				KEY_2:
					press_planet("mars")
					get_viewport().set_input_as_handled()
				KEY_3:
					press_planet("mercury")
					get_viewport().set_input_as_handled()
				KEY_4:
					press_planet("venus")
					get_viewport().set_input_as_handled()
