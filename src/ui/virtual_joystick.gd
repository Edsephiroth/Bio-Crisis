class_name VirtualJoystick
extends Control

## True multi-touch virtual joystick (tracks its own finger index via _input so the player
## can walk/run with the left thumb and tap DASH / RELOAD / TACTICAL simultaneously on mobile).

@export var max_radius: float = 52.0

var active_touch_index: int = -1
var knob_offset: Vector2 = Vector2.ZERO
var _last_touch_ms: int = 0


func _input(event: InputEvent) -> void:
	var inv: Transform2D = get_global_transform_with_canvas().affine_inverse()
	if event is InputEventScreenTouch:
		var touch: InputEventScreenTouch = event as InputEventScreenTouch
		var local_pos: Vector2 = inv * touch.position
		if touch.canceled:
			if touch.index == active_touch_index:
				_reset_knob()
		elif touch.pressed and active_touch_index == -1:
			if Rect2(Vector2(-16, -16), size + Vector2(32, 32)).has_point(local_pos):
				active_touch_index = touch.index
				_last_touch_ms = Time.get_ticks_msec()
				_update_knob(local_pos)
		elif not touch.pressed and touch.index == active_touch_index:
			_reset_knob()
	elif event is InputEventScreenDrag:
		var drag: InputEventScreenDrag = event as InputEventScreenDrag
		if drag.index == active_touch_index:
			_last_touch_ms = Time.get_ticks_msec()
			var local_pos: Vector2 = inv * drag.position
			_update_knob(local_pos)


func _gui_input(event: InputEvent) -> void:
	# Never let synthesized browser mouse events hijack an active finger hold (even after >2s still)
	if (active_touch_index >= 0 and active_touch_index != 999) or (Time.get_ticks_msec() - _last_touch_ms < 600):
		return
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				active_touch_index = 999
				_update_knob(mb.position)
				accept_event()
			elif active_touch_index == 999:
				_reset_knob()
				accept_event()
	elif event is InputEventMouseMotion and active_touch_index == 999:
		var mm: InputEventMouseMotion = event as InputEventMouseMotion
		_update_knob(mm.position)
		accept_event()


func _update_knob(local_pos: Vector2) -> void:
	var center: Vector2 = size * 0.5
	var delta: Vector2 = local_pos - center
	if delta.length() > max_radius:
		delta = delta.normalized() * max_radius
	knob_offset = delta
	GameState.virtual_move_vector = knob_offset / max_radius
	queue_redraw()


func _reset_knob() -> void:
	active_touch_index = -1
	knob_offset = Vector2.ZERO
	GameState.virtual_move_vector = Vector2.ZERO
	queue_redraw()


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_WM_WINDOW_FOCUS_OUT or what == NOTIFICATION_APPLICATION_PAUSED:
		_reset_knob()
	elif what == NOTIFICATION_VISIBILITY_CHANGED and not is_visible_in_tree():
		_reset_knob()


func _draw() -> void:
	var center: Vector2 = size * 0.5
	draw_circle(center, max_radius, Color(0.06, 0.12, 0.18, 0.45))
	draw_arc(center, max_radius * 0.72, 0.0, TAU, 32, Color(0.25, 0.85, 0.95, 0.22), 1.2, true)
	draw_arc(center, max_radius, 0.0, TAU, 40, Color(0.25, 0.85, 0.95, 0.55), 2.0, true)
	draw_circle(center + knob_offset, 22.0, Color(0.25, 0.9, 1.0, 0.72))
	draw_arc(center + knob_offset, 22.0, 0.0, TAU, 24, Color(0.85, 0.98, 1.0, 0.9), 2.0, true)
