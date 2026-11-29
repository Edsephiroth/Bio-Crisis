class_name TacticalMapView
extends Control

## Live tactical map canvas rendered inside the ModernMenu MAP tab using logical pixel room data.

var level_ref: ChildrenFirstHall = null


func set_level(lvl: ChildrenFirstHall) -> void:
	level_ref = lvl
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.02, 0.03, 0.05, 0.92))
	if level_ref == null or level_ref.room_size.x <= 0.0 or level_ref.room_size.y <= 0.0:
		return

	var pad: float = 20.0
	var s: float = minf((size.x - pad * 2.0) / level_ref.room_size.x, (size.y - pad * 2.0) / level_ref.room_size.y)
	var map_w: float = level_ref.room_size.x * s
	var map_h: float = level_ref.room_size.y * s
	var origin: Vector2 = Vector2((size.x - map_w) * 0.5, (size.y - map_h) * 0.5)

	# Blueprint-tinted miniature of the actual painted room
	if level_ref.bg_tex != null:
		draw_texture_rect(level_ref.bg_tex, Rect2(origin, Vector2(map_w, map_h)), false, Color(0.35, 0.55, 0.72, 0.65))
	else:
		draw_rect(Rect2(origin, Vector2(map_w, map_h)), Color(0.06, 0.07, 0.09, 1.0))
	draw_rect(Rect2(origin, Vector2(map_w, map_h)), Color(0.18, 0.65, 0.85, 0.7), false, 1.5)

	# Safe room overlay
	if level_ref.safe_room_rect.size.x > 0.0:
		var sr: Rect2 = Rect2(origin + level_ref.safe_room_rect.position * s, level_ref.safe_room_rect.size * s)
		draw_rect(sr, Color(0.08, 0.55, 0.35, 0.45))
		draw_rect(sr, Color(0.15, 0.95, 0.58, 0.9), false, 1.2)

	# Doors
	for door in level_ref.active_doors:
		var dd: Dictionary = door as Dictionary
		var dr: Rect2 = level_ref._arr_to_rect2(dd.get("rect", []) as Array)
		var mapped := Rect2(origin + dr.position * s, Vector2(maxf(8.0, dr.size.x * s), maxf(6.0, dr.size.y * s)))
		var is_locked: bool = (bool(dd.get("requires_keycard", false)) and not GameState.has_keycard) or (bool(dd.get("locked", false)) and not GameState.gala_south_door_unlocked) or bool(dd.get("sealed", false))
		var col: Color = Color(1.0, 0.32, 0.32) if is_locked else Color(0.2, 0.92, 1.0)
		draw_rect(mapped, col)

	# Pickups / supplies
	for p_item in level_ref.active_pickups:
		var pd: Dictionary = p_item as Dictionary
		if bool(pd.get("pendente", false)):
			continue
		var pos: Vector2 = level_ref._arr_to_vec2(pd.get("pos", [0, 0]) as Array)
		var pp: Vector2 = origin + pos * s
		draw_rect(Rect2(pp - Vector2(3.5, 3.5), Vector2(7, 7)), Color(1.0, 0.78, 0.18))

	# Player position
	if level_ref.player != null:
		var pl_pos: Vector2 = origin + level_ref.player.global_position * s
		draw_circle(pl_pos, 7.0, Color(0.1, 0.85, 0.95, 0.35))
		draw_circle(pl_pos, 4.5, Color(0.2, 0.95, 1.0, 1.0))
		draw_arc(pl_pos, 6.0, 0.0, TAU, 24, Color(0.8, 0.98, 1.0, 0.9), 1.5, true)
