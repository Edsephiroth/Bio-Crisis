class_name CharacterAtlas
extends RefCounted

## Loads and caches Bio Crisis character texture atlases (<char>_atlas.json + <char>_atlas_N.png).
## Reconstructs exact Godot 4 AtlasTexture frames with region + margin and foot anchor metadata,
## avoiding mirrored duplicate rows (uses flip_h) to minimize VRAM footprint.

static var _cache: Dictionary = {}
static var _last_used: Dictionary = {}
static var _lru_tick: int = 0

var character_id: String = ""
var side_faces_right: bool = false
var pages: Array[Texture2D] = []
var page_sizes: Array[Vector2i] = []
## anim_name -> { fps: float, tipo: String, anchor: Vector2, frames: Array[AtlasTexture], events: Dictionary }
var animations: Dictionary = {}


static func get_atlas(char_id: String) -> CharacterAtlas:
	_lru_tick += 1
	if _cache.has(char_id):
		_last_used[char_id] = _lru_tick
		return _cache[char_id] as CharacterAtlas
	var atlas := CharacterAtlas.new()
	if atlas.load_from_folder("res://assets/atlases/%s" % char_id, char_id):
		_cache[char_id] = atlas
		_last_used[char_id] = _lru_tick
		return atlas
	return null


static func clear_cache() -> void:
	_cache.clear()
	_last_used.clear()
	_lru_tick = 0


static func evict_atlas(char_id: String) -> bool:
	_last_used.erase(char_id)
	return _cache.erase(char_id)


## Evicts cached atlases whose ID starts with prefix and is not in keep_ids.
static func evict_matching_except(prefix: String, keep_ids: Array[String]) -> int:
	var to_remove: Array[String] = []
	for k_var in _cache.keys():
		var k: String = str(k_var)
		if k.begins_with(prefix) and not keep_ids.has(k):
			to_remove.append(k)
	for k in to_remove:
		_cache.erase(k)
		_last_used.erase(k)
	return to_remove.size()


## Evicts least-recently-used atlases not in keep_ids until cache size <= max_cached.
static func evict_unused(keep_ids: Array[String], max_cached: int = 4) -> int:
	if _cache.size() <= max_cached:
		return 0
	var candidates: Array[String] = []
	for k_var in _cache.keys():
		var k: String = str(k_var)
		if not keep_ids.has(k):
			candidates.append(k)
	candidates.sort_custom(func(a: String, b: String) -> bool:
		return int(_last_used.get(a, 0)) < int(_last_used.get(b, 0))
	)
	var removed: int = 0
	for k in candidates:
		if _cache.size() <= max_cached:
			break
		_cache.erase(k)
		_last_used.erase(k)
		removed += 1
	return removed


static func get_cached_ids() -> Array[String]:
	var out: Array[String] = []
	for k_var in _cache.keys():
		out.append(str(k_var))
	out.sort()
	return out


## Estimates uncompressed RGBA8 VRAM bytes for all currently cached atlases.
static func get_estimated_vram_bytes() -> int:
	var total: int = 0
	for a_var in _cache.values():
		var a: CharacterAtlas = a_var as CharacterAtlas
		if a == null:
			continue
		for sz in a.page_sizes:
			total += sz.x * sz.y * 4
	return total


func load_from_folder(folder_path: String, char_id: String) -> bool:
	character_id = char_id
	var json_path: String = "%s/%s_atlas.json" % [folder_path, char_id]
	if not FileAccess.file_exists(json_path):
		push_warning("CharacterAtlas: JSON not found at %s" % json_path)
		return false

	var file := FileAccess.open(json_path, FileAccess.READ)
	if file == null:
		return false
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if not (parsed is Dictionary):
		return false
	var data: Dictionary = parsed as Dictionary
	side_faces_right = bool(data.get("side_faces_right", false))

	# Load PNG pages referenced by the JSON
	pages.clear()
	page_sizes.clear()
	var paginas_raw: Array = data.get("paginas", []) as Array
	for p_entry in paginas_raw:
		var filename: String = ""
		var sz_v := Vector2i.ZERO
		if p_entry is Dictionary:
			var pd: Dictionary = p_entry as Dictionary
			filename = str(pd.get("arquivo", ""))
			var tam: Array = pd.get("tamanho", []) as Array
			if tam.size() >= 2:
				sz_v = Vector2i(int(tam[0]), int(tam[1]))
		elif p_entry is String:
			filename = str(p_entry)
		if filename == "":
			continue
		var tex_path: String = "%s/%s" % [folder_path, filename]
		var tex: Texture2D = load(tex_path) as Texture2D
		if sz_v == Vector2i.ZERO and tex != null:
			sz_v = Vector2i(tex.get_width(), tex.get_height())
		pages.append(tex)
		page_sizes.append(sz_v)

	# Build AtlasTexture arrays per animation
	animations.clear()
	var anims_raw: Dictionary = data.get("animacoes", {}) as Dictionary
	for anim_name_var in anims_raw.keys():
		var anim_name: String = str(anim_name_var)
		var ad: Dictionary = anims_raw[anim_name_var] as Dictionary
		var fps: float = float(ad.get("fps_sugerido", ad.get("fps_original", 24.0)))
		var tipo: String = str(ad.get("tipo", "loop"))
		var anc_arr: Array = ad.get("ancora", [64.0, 180.0]) as Array
		var anchor := Vector2(float(anc_arr[0]), float(anc_arr[1])) if anc_arr.size() >= 2 else Vector2(64.0, 180.0)

		var tex_frames: Array[AtlasTexture] = []
		var raw_frames: Array = ad.get("frames", []) as Array
		for fr_var in raw_frames:
			if not (fr_var is Dictionary):
				continue
			var fr: Dictionary = fr_var as Dictionary
			var page_idx: int = int(fr.get("pagina", 0))
			if page_idx < 0 or page_idx >= pages.size() or pages[page_idx] == null:
				continue
			var reg: Array = fr.get("regiao", [0, 0, 1, 1]) as Array
			var orig: Array = fr.get("tamanho_original", [reg[2], reg[3]]) as Array
			var mx: float = float(fr.get("margem_x", 0.0))
			var my: float = float(fr.get("margem_y", 0.0))
			var rw: float = float(reg[2])
			var rh: float = float(reg[3])
			var ow: float = float(orig[0])
			var oh: float = float(orig[1])

			var at := AtlasTexture.new()
			at.atlas = pages[page_idx]
			at.region = Rect2(float(reg[0]), float(reg[1]), rw, rh)
			at.margin = Rect2(mx, my, maxf(0.0, ow - rw), maxf(0.0, oh - rh))
			at.filter_clip = true
			tex_frames.append(at)

		if not tex_frames.is_empty():
			var ev_raw: Variant = ad.get("events", {})
			var ev_dict: Dictionary = (ev_raw as Dictionary) if (ev_raw is Dictionary) else {}
			animations[anim_name] = {
				"fps": fps,
				"tipo": tipo,
				"anchor": anchor,
				"frames": tex_frames,
				"events": ev_dict,
			}

	return not animations.is_empty()


func get_clip_event_frame(anim_name: String, event_name: String, fallback: int) -> int:
	if not animations.has(anim_name):
		return fallback
	var evs: Dictionary = (animations[anim_name] as Dictionary).get("events", {}) as Dictionary
	if evs.has(event_name):
		return int(evs[event_name])
	return fallback


func has_anim(anim_name: String) -> bool:
	return animations.has(anim_name)


func get_anim_fps(anim_name: String) -> float:
	if not animations.has(anim_name):
		return 12.0
	return float((animations[anim_name] as Dictionary).get("fps", 12.0))


func get_frame_count(anim_name: String) -> int:
	if not animations.has(anim_name):
		return 0
	return ((animations[anim_name] as Dictionary)["frames"] as Array).size()


func get_frame_index(anim_name: String, elapsed_sec: float, speed_mult: float = 1.0) -> int:
	if not animations.has(anim_name):
		return 0
	var ad: Dictionary = animations[anim_name] as Dictionary
	var n: int = (ad["frames"] as Array).size()
	if n <= 1:
		return 0
	var fps: float = float(ad["fps"]) * speed_mult
	var tipo: String = str(ad["tipo"])
	var raw_idx: int = int(floor(maxf(0.0, elapsed_sec) * fps))
	match tipo:
		"one_shot":
			return mini(raw_idx, n - 1)
		"ping_pong":
			var period: int = (n - 1) * 2
			var step: int = raw_idx % period
			return step if step < n else (period - step)
		_:
			return raw_idx % n


func is_one_shot_finished(anim_name: String, elapsed_sec: float, speed_mult: float = 1.0) -> bool:
	if not animations.has(anim_name):
		return true
	var ad: Dictionary = animations[anim_name] as Dictionary
	var n: int = (ad["frames"] as Array).size()
	var fps: float = float(ad["fps"]) * speed_mult
	return elapsed_sec * fps >= float(n)


func apply_to_sprite(sprite: Sprite2D, anim_name: String, frame_idx: int, flip_h: bool) -> bool:
	if not animations.has(anim_name):
		return false
	var ad: Dictionary = animations[anim_name] as Dictionary
	var frames: Array = ad["frames"] as Array
	if frames.is_empty():
		return false
	var safe_idx: int = clampi(frame_idx, 0, frames.size() - 1)
	var anchor: Vector2 = ad["anchor"] as Vector2
	sprite.hframes = 1
	sprite.vframes = 1
	sprite.frame = 0
	sprite.centered = false
	sprite.offset = Vector2(-anchor.x, -anchor.y)
	sprite.flip_h = flip_h
	sprite.texture = frames[safe_idx] as AtlasTexture
	return true


func _pick_first_existing(candidates: Array) -> String:
	for c in candidates:
		var s: String = str(c)
		if animations.has(s):
			return s
	return ""


## Resolves 8-direction index (0=D, 1=U, 2=L, 3=R, 4=DL, 5=DR, 6=UL, 7=UR) to {anim, flip_h}.
## Respects side_faces_right from JSON (true for new Elisabeth packs where Side/Diagonal face RIGHT; false for legacy packs facing LEFT).
func resolve_8dir(action: String, dir8: int) -> Dictionary:
	var anim: String = ""
	var flip_h: bool = false
	var left_flip: bool = side_faces_right
	var right_flip: bool = not side_faces_right

	match action:
		"walk":
			match dir8:
				0: anim = _pick_first_existing(["walk_baixo", "caminhada_baixo"])
				1: anim = _pick_first_existing(["walk_cima", "caminhada_cima"])
				2:
					anim = _pick_first_existing(["walk_lateral", "caminhada_lateral"])
					flip_h = left_flip
				3:
					anim = _pick_first_existing(["walk_lateral", "caminhada_lateral"])
					flip_h = right_flip
				4:
					anim = _pick_first_existing(["walk_diagonal_baixo", "walk_diag_baixo", "caminhada_diagonal_walk_diag_baixo"])
					flip_h = left_flip
				5:
					anim = _pick_first_existing(["walk_diagonal_baixo", "walk_diag_baixo", "caminhada_diagonal_walk_diag_baixo"])
					flip_h = right_flip
				6:
					anim = _pick_first_existing(["walk_diagonal_cima", "walk_diag_cima", "caminhada_diagonal_walk_diag_cima"])
					flip_h = left_flip
				7:
					anim = _pick_first_existing(["walk_diagonal_cima", "walk_diag_cima", "caminhada_diagonal_walk_diag_cima"])
					flip_h = right_flip
		"run":
			match dir8:
				0: anim = _pick_first_existing(["run_baixo", "walk_baixo", "caminhada_baixo"])
				1: anim = _pick_first_existing(["run_cima", "run_cima_PLACEHOLDER", "walk_cima", "caminhada_cima"])
				2:
					anim = _pick_first_existing(["run_lateral", "run_lateral_PLACEHOLDER", "walk_lateral", "caminhada_lateral"])
					flip_h = true if (anim == "run_lateral_PLACEHOLDER") else left_flip
				3:
					anim = _pick_first_existing(["run_lateral", "run_lateral_PLACEHOLDER", "walk_lateral", "caminhada_lateral"])
					flip_h = false if (anim == "run_lateral_PLACEHOLDER") else right_flip
				4:
					anim = _pick_first_existing(["run_diagonal_baixo", "run_diag_baixo", "walk_diagonal_baixo", "walk_diag_baixo"])
					flip_h = left_flip
				5:
					anim = _pick_first_existing(["run_diagonal_baixo", "run_diag_baixo", "walk_diagonal_baixo", "walk_diag_baixo"])
					flip_h = right_flip
				6:
					anim = _pick_first_existing(["run_diagonal_cima", "run_diag_cima", "walk_diagonal_cima", "walk_diag_cima"])
					flip_h = left_flip
				7:
					anim = _pick_first_existing(["run_diagonal_cima", "run_diag_cima", "walk_diagonal_cima", "walk_diag_cima"])
					flip_h = right_flip
		"attack":
			match dir8:
				0: anim = _pick_first_existing(["ataque_baixo"])
				1: anim = _pick_first_existing(["ataque_cima"])
				2:
					anim = _pick_first_existing(["ataque_lateral"])
					flip_h = left_flip
				3:
					anim = _pick_first_existing(["ataque_lateral"])
					flip_h = right_flip
				4:
					anim = _pick_first_existing(["ataque_diagonal_atk_diag_baixo", "ataque_baixo", "ataque_lateral"])
					flip_h = left_flip if anim != "ataque_baixo" else false
				5:
					anim = _pick_first_existing(["ataque_diagonal_atk_diag_baixo", "ataque_baixo", "ataque_lateral"])
					flip_h = right_flip if anim != "ataque_baixo" else false
				6:
					anim = _pick_first_existing(["ataque_diagonal_atk_diag_cima", "ataque_cima", "ataque_lateral"])
					flip_h = left_flip if anim != "ataque_cima" else false
				7:
					anim = _pick_first_existing(["ataque_diagonal_atk_diag_cima", "ataque_cima", "ataque_lateral"])
					flip_h = right_flip if anim != "ataque_cima" else false
		"shoot":
			match dir8:
				0: anim = _pick_first_existing(["shoot_baixo"])
				1: anim = _pick_first_existing(["shoot_cima"])
				2:
					anim = _pick_first_existing(["shoot_lateral"])
					flip_h = left_flip
				3:
					anim = _pick_first_existing(["shoot_lateral"])
					flip_h = right_flip
				4:
					anim = _pick_first_existing(["shoot_diagonal_baixo", "shoot_lateral", "shoot_baixo"])
					flip_h = left_flip if anim != "shoot_baixo" else false
				5:
					anim = _pick_first_existing(["shoot_diagonal_baixo", "shoot_lateral", "shoot_baixo"])
					flip_h = right_flip if anim != "shoot_baixo" else false
				6:
					anim = _pick_first_existing(["shoot_diagonal_cima", "shoot_lateral", "shoot_cima"])
					flip_h = left_flip if anim != "shoot_cima" else false
				7:
					anim = _pick_first_existing(["shoot_diagonal_cima", "shoot_lateral", "shoot_cima"])
					flip_h = right_flip if anim != "shoot_cima" else false
		"draw":
			match dir8:
				0: anim = _pick_first_existing(["draw_baixo"])
				1: anim = _pick_first_existing(["draw_cima"])
				2:
					anim = _pick_first_existing(["draw_lateral"])
					flip_h = left_flip
				3:
					anim = _pick_first_existing(["draw_lateral"])
					flip_h = right_flip
				4:
					anim = _pick_first_existing(["draw_diagonal_baixo", "draw_lateral", "draw_baixo"])
					flip_h = left_flip if anim != "draw_baixo" else false
				5:
					anim = _pick_first_existing(["draw_diagonal_baixo", "draw_lateral", "draw_baixo"])
					flip_h = right_flip if anim != "draw_baixo" else false
				6:
					anim = _pick_first_existing(["draw_diagonal_cima", "draw_lateral", "draw_cima"])
					flip_h = left_flip if anim != "draw_cima" else false
				7:
					anim = _pick_first_existing(["draw_diagonal_cima", "draw_lateral", "draw_cima"])
					flip_h = right_flip if anim != "draw_cima" else false
		"reload":
			match dir8:
				0: anim = _pick_first_existing(["reload_baixo", "reload_lateral"])
				1: anim = _pick_first_existing(["reload_cima", "reload_lateral"])
				2:
					anim = _pick_first_existing(["reload_lateral", "reload_baixo"])
					flip_h = left_flip if anim == "reload_lateral" else false
				3:
					anim = _pick_first_existing(["reload_lateral", "reload_baixo"])
					flip_h = right_flip if anim == "reload_lateral" else false
				4:
					anim = _pick_first_existing(["reload_diagonal_baixo", "reload_lateral", "reload_baixo"])
					flip_h = left_flip if anim != "reload_baixo" else false
				5:
					anim = _pick_first_existing(["reload_diagonal_baixo", "reload_lateral", "reload_baixo"])
					flip_h = right_flip if anim != "reload_baixo" else false
				6:
					anim = _pick_first_existing(["reload_diagonal_cima", "reload_lateral", "reload_cima"])
					flip_h = left_flip if anim != "reload_cima" else false
				7:
					anim = _pick_first_existing(["reload_diagonal_cima", "reload_lateral", "reload_cima"])
					flip_h = right_flip if anim != "reload_cima" else false
		"idle":
			match dir8:
				0: anim = _pick_first_existing(["idle_baixo", "idle_idle_baixo"])
				1: anim = _pick_first_existing(["idle_cima", "idle_idle_cima"])
				2:
					anim = _pick_first_existing(["idle_lateral", "idle_baixo", "idle_idle_baixo"])
					flip_h = left_flip if anim == "idle_lateral" else false
				3:
					anim = _pick_first_existing(["idle_lateral", "idle_baixo", "idle_idle_baixo"])
					flip_h = right_flip if anim == "idle_lateral" else false
				4:
					anim = _pick_first_existing(["idle_diagonal_baixo", "idle_lateral", "idle_baixo", "idle_idle_baixo"])
					flip_h = left_flip if (anim == "idle_diagonal_baixo" or anim == "idle_lateral") else false
				5:
					anim = _pick_first_existing(["idle_diagonal_baixo", "idle_lateral", "idle_baixo", "idle_idle_baixo"])
					flip_h = right_flip if (anim == "idle_diagonal_baixo" or anim == "idle_lateral") else false
				6:
					anim = _pick_first_existing(["idle_diagonal_cima", "idle_cima", "idle_lateral", "idle_idle_cima"])
					flip_h = left_flip if (anim == "idle_diagonal_cima" or anim == "idle_lateral") else false
				7:
					anim = _pick_first_existing(["idle_diagonal_cima", "idle_cima", "idle_lateral", "idle_idle_cima"])
					flip_h = right_flip if (anim == "idle_diagonal_cima" or anim == "idle_lateral") else false
		"damage", "collect", "open_door", "scare":
			match dir8:
				0: anim = _pick_first_existing(["%s_baixo" % action])
				1: anim = _pick_first_existing(["%s_cima" % action])
				2, 4, 6:
					anim = _pick_first_existing(["%s_lateral" % action, "%s_baixo" % action])
					flip_h = left_flip if anim.ends_with("_lateral") else false
				3, 5, 7:
					anim = _pick_first_existing(["%s_lateral" % action, "%s_baixo" % action])
					flip_h = right_flip if anim.ends_with("_lateral") else false
		"death", "death_heavy":
			match dir8:
				0: anim = _pick_first_existing(["death_heavy_baixo", "death_light_baixo"])
				1: anim = _pick_first_existing(["death_heavy_cima", "death_light_cima"])
				2, 4, 6:
					anim = _pick_first_existing(["death_heavy_lateral", "death_heavy_baixo"])
					flip_h = left_flip if anim.ends_with("_lateral") else false
				3, 5, 7:
					anim = _pick_first_existing(["death_heavy_lateral", "death_heavy_baixo"])
					flip_h = right_flip if anim.ends_with("_lateral") else false
		"death_light":
			var up_dir: bool = (dir8 == 1 or dir8 == 6 or dir8 == 7)
			anim = _pick_first_existing(["death_light_cima", "death_heavy_cima"] if up_dir else ["death_light_baixo", "death_heavy_baixo"])
		"reload_sense", "reload_charge", "reload_recovery", "reload_miss":
			match dir8:
				0: anim = _pick_first_existing(["%s_baixo" % action])
				1: anim = _pick_first_existing(["%s_cima" % action])
				2, 3:
					anim = _pick_first_existing(["%s_lateral" % action])
					flip_h = dir8 == 3
				4, 5:
					anim = _pick_first_existing(["%s_diagonal_baixo" % action])
					flip_h = dir8 == 5
				6, 7:
					anim = _pick_first_existing(["%s_diagonal_cima" % action])
					flip_h = dir8 == 7

	return {"anim": anim, "flip_h": flip_h}


func get_clip_duration(anim_name: String) -> float:
	if not animations.has(anim_name):
		return 0.0
	var ad: Dictionary = animations[anim_name] as Dictionary
	var n: int = (ad["frames"] as Array).size()
	var fps: float = float(ad.get("fps", 12.0))
	if n <= 0 or fps <= 0.0:
		return 0.0
	return float(n) / fps
