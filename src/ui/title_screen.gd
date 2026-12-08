extends Control

@onready var btn_continue: Button = %BtnContinue
@onready var btn_start: Button = %BtnStart
@onready var btn_fullscreen: Button = %BtnFullscreen
@onready var save_info_label: Label = %SaveInfoLabel


var _continue_slot: String = "manual"

func _ready() -> void:
	btn_start.pressed.connect(_on_start_pressed)
	btn_continue.pressed.connect(_on_continue_pressed)
	btn_fullscreen.pressed.connect(_on_fullscreen_pressed)
	_sync_fullscreen_label()

	var latest_slot: String = GameState.get_latest_save_slot()
	if latest_slot != "":
		_continue_slot = latest_slot
		var summary: Dictionary = GameState.get_autosave_summary() if latest_slot == "autosave" else GameState.get_save_summary()
		btn_continue.visible = true
		var lvl: int = int(summary.get("level", 1))
		var room_title: String = str(summary.get("room_title", "ONG Children First"))
		var ts: String = str(summary.get("timestamp", ""))
		var tag: String = "AUTOSAVE" if latest_slot == "autosave" else "RELÓGIO"
		btn_continue.text = "CONTINUAR (LV.%d)" % lvl
		save_info_label.text = "Último Registro (%s): %s  •  %s" % [tag, room_title, ts]
		save_info_label.visible = true
	else:
		btn_continue.visible = false
		save_info_label.visible = false


var _fs_sync_timer: float = 0.0


func _process(delta: float) -> void:
	_fs_sync_timer += delta
	if _fs_sync_timer >= 0.4:
		_fs_sync_timer = 0.0
		_sync_fullscreen_label()


func _sync_fullscreen_label() -> void:
	btn_fullscreen.text = "SAIR TELA CHEIA" if GameState.is_fullscreen() else "[ ] TELA CHEIA"


func _on_fullscreen_pressed() -> void:
	GameState.toggle_fullscreen()
	_fs_sync_timer = 0.0
	_sync_fullscreen_label()


func _on_continue_pressed() -> void:
	GameState.pending_load_slot = _continue_slot
	GameState.pending_load_from_save = true
	get_tree().change_scene_to_file("res://src/levels/children_first_hall.tscn")


func _on_start_pressed() -> void:
	GameState.pending_load_slot = "manual"
	GameState.pending_load_from_save = false
	get_tree().change_scene_to_file("res://src/levels/children_first_hall.tscn")

