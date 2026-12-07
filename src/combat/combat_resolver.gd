class_name CombatResolver
extends RefCounted

## BC-011 Module #2: Pure combat geometry, LOS, attenuation, melee cleave, shotgun spread,
## line-pierce selection, and physical wall/floor miss impact builder.
## No autoloads, no HUD coupling, no animation mutation.


static func is_point_blocked(collision_img: Image, pos: Vector2) -> bool:
	if collision_img == null:
		return false
	var ix: int = int(floor(pos.x))
	var iy: int = int(floor(pos.y))
	if ix < 0 or iy < 0 or ix >= collision_img.get_width() or iy >= collision_img.get_height():
		return true
	return collision_img.get_pixel(ix, iy).a >= 0.5


static func _is_cell_blocked(collision_img: Image, ix: int, iy: int) -> bool:
	if ix < 0 or iy < 0 or ix >= collision_img.get_width() or iy >= collision_img.get_height():
		return true
	return collision_img.get_pixel(ix, iy).a >= 0.5


## Exact supercover 2D DDA traversal (Amanatides-Woo) between start_pos and end_pos.
## Visits every integer pixel cell touched by the segment, including both corner-adjacent cells
## on exact diagonal crossings, so even 1px axis-aligned or diagonal walls cannot leak.
static func _dda_first_blocked(collision_img: Image, start_pos: Vector2, end_pos: Vector2) -> Dictionary:
	if collision_img == null:
		return {"hit": false, "pos": end_pos}
	var ix: int = int(floor(start_pos.x))
	var iy: int = int(floor(start_pos.y))
	var end_x: int = int(floor(end_pos.x))
	var end_y: int = int(floor(end_pos.y))
	if _is_cell_blocked(collision_img, ix, iy):
		return {"hit": true, "pos": Vector2(float(ix) + 0.5, float(iy) + 0.5)}
	if ix == end_x and iy == end_y:
		return {"hit": false, "pos": end_pos}

	var dx: float = end_pos.x - start_pos.x
	var dy: float = end_pos.y - start_pos.y
	var step_x: int = 1 if dx > 0.0 else (-1 if dx < 0.0 else 0)
	var step_y: int = 1 if dy > 0.0 else (-1 if dy < 0.0 else 0)
	var t_delta_x: float = absf(1.0 / dx) if absf(dx) > 1e-6 else INF
	var t_delta_y: float = absf(1.0 / dy) if absf(dy) > 1e-6 else INF
	var next_bx: float = float(ix + 1) if step_x > 0 else float(ix)
	var next_by: float = float(iy + 1) if step_y > 0 else float(iy)
	var t_max_x: float = ((next_bx - start_pos.x) / dx) if step_x != 0 else INF
	var t_max_y: float = ((next_by - start_pos.y) / dy) if step_y != 0 else INF

	var max_steps: int = absi(end_x - ix) + absi(end_y - iy) + 4
	for _s in range(max_steps):
		if ix == end_x and iy == end_y:
			break
		if absf(t_max_x - t_max_y) <= 1e-6:
			# Supercover corner crossing: check both adjacent orthogonal cells before diagonal step
			if _is_cell_blocked(collision_img, ix + step_x, iy):
				return {"hit": true, "pos": Vector2(float(ix + step_x) + 0.5, float(iy) + 0.5)}
			if _is_cell_blocked(collision_img, ix, iy + step_y):
				return {"hit": true, "pos": Vector2(float(ix) + 0.5, float(iy + step_y) + 0.5)}
			ix += step_x
			iy += step_y
			t_max_x += t_delta_x
			t_max_y += t_delta_y
		elif t_max_x < t_max_y:
			ix += step_x
			t_max_x += t_delta_x
		else:
			iy += step_y
			t_max_y += t_delta_y
		if _is_cell_blocked(collision_img, ix, iy):
			return {"hit": true, "pos": Vector2(float(ix) + 0.5, float(iy) + 0.5)}
	return {"hit": false, "pos": end_pos}


## C4-B06 / BC-007 / BC-019: exact supercover DDA visibility check.
## Skips a small 4px margin at each endpoint so characters hugging a wall aren't self-occluded.
static func has_line_of_sight(collision_img: Image, from_pos: Vector2, to_pos: Vector2) -> bool:
	if collision_img == null:
		return true
	var delta_v: Vector2 = to_pos - from_pos
	var total_dist: float = delta_v.length()
	if total_dist <= 8.0:
		return true
	var dir_v: Vector2 = delta_v / total_dist
	var p0: Vector2 = from_pos + dir_v * 4.0
	var p1: Vector2 = to_pos - dir_v * 4.0
	return not bool(_dda_first_blocked(collision_img, p0, p1)["hit"])


static func raycast_wall_impact(collision_img: Image, from_pos: Vector2, dir: Vector2, max_dist: float) -> Dictionary:
	var n_dir: Vector2 = dir.normalized() if dir.length_squared() > 0.001 else Vector2.RIGHT
	var end_p: Vector2 = from_pos + n_dir * max_dist
	if collision_img == null or max_dist <= 6.0:
		return {"hit_wall": false, "pos": end_p}
	var res: Dictionary = _dda_first_blocked(collision_img, from_pos + n_dir * 6.0, end_p)
	return {"hit_wall": bool(res["hit"]), "pos": res["pos"] as Vector2}


static func perspective_distance(a: Vector2, b: Vector2, y_scale: float = 0.8) -> float:
	var ys: float = maxf(0.1, y_scale)
	return Vector2(a.x - b.x, (a.y - b.y) / ys).length()


static func compute_pe2_attenuation(dist: float, max_r: float) -> float:
	# PE2 5-band attenuation + Point-Blank bonus (<= 68 px)
	if dist <= 68.0:
		return 1.25
	elif dist <= max_r * 0.65:
		return 1.05
	elif dist <= max_r:
		return 1.0
	elif dist <= max_r * 1.25:
		return 0.82
	elif dist <= max_r * 1.55:
		return 0.64
	else:
		return 0.45


static func find_nearest_enemy(collision_img: Image, player_pos: Vector2, y_scale: float, enemies: Array, require_los: bool = true) -> EnemyBase:
	var best: EnemyBase = null
	var best_dist: float = 99999.0
	for node in enemies:
		var en: EnemyBase = node as EnemyBase
		if en == null or not is_instance_valid(en) or en.hp <= 0:
			continue
		if require_los and not has_line_of_sight(collision_img, player_pos, en.global_position):
			continue
		var d: float = perspective_distance(player_pos, en.global_position, y_scale)
		if d < best_dist:
			best_dist = d
			best = en
	return best


static func build_miss_impact(
	collision_img: Image,
	player_pos: Vector2,
	shot_dir: Vector2,
	target_pos: Vector2,
	max_dist: float,
	tracer_col: Color,
	is_flinch: bool,
	deflect_spread_rad: float
) -> Dictionary:
	var base_dir: Vector2 = shot_dir.normalized() if shot_dir.length_squared() > 0.001 else Vector2.RIGHT
	var sign_f: float = -1.0 if randf() < 0.5 else 1.0
	var base_spread: float = deflect_spread_rad if is_flinch else 0.22
	var deflect_ang: float = sign_f * randf_range(base_spread * 0.65, base_spread * 1.25)
	var stray_dir: Vector2 = base_dir.rotated(deflect_ang)
	var dist_to_target: float = player_pos.distance_to(target_pos)
	var ray_len: float = clampf(dist_to_target + randf_range(18.0, 88.0), 56.0, maxf(120.0, max_dist))
	var ray: Dictionary = raycast_wall_impact(collision_img, player_pos, stray_dir, ray_len)
	var hit_wall: bool = bool(ray["hit_wall"])
	var hit_pos: Vector2 = ray["pos"] as Vector2
	var visual_end: Vector2 = hit_pos + Vector2(0, -18 if hit_wall else -2)
	var tracer: Dictionary = {
		"from": player_pos + Vector2(0, -24),
		"to": visual_end,
		"color": Color(tracer_col.r, tracer_col.g, tracer_col.b, 0.78),
		"width": 1.9,
		"ttl": 0.11,
	}
	var chips: Array[Vector2] = []
	var back_dir: Vector2 = -stray_dir
	for _c in range(5 if hit_wall else 4):
		var c_ang: float = randf_range(-1.15, 1.15)
		chips.append(back_dir.rotated(c_ang) * randf_range(10.0, 24.0 if hit_wall else 16.0))
	var impact: Dictionary = {
		"surface": "wall" if hit_wall else "floor",
		"pos": visual_end,
		"ttl": 0.42 if hit_wall else 0.52,
		"max_ttl": 0.42 if hit_wall else 0.52,
		"chips": chips,
		"flinch": is_flinch,
	}
	return {"tracer": tracer, "impact": impact, "hit_wall": hit_wall}


static func resolve_melee_cleave(
	ctx: AttackContext,
	player_pos: Vector2,
	player_facing: Vector2,
	y_scale: float,
	collision_img: Image,
	enemies: Array,
	total_attack: int,
	selected_boss_part: String
) -> Dictionary:
	var max_r: float = ctx.max_r
	var sweep_r: float = max_r + 28.0
	var aim_dir: Vector2 = ctx.shot_dir if ctx.shot_dir.length_squared() > 0.01 else player_facing
	if ctx.target != null and is_instance_valid(ctx.target) and ctx.target.hp > 0:
		var tdir: Vector2 = (ctx.target.global_position - player_pos).normalized()
		if tdir.length_squared() > 0.01:
			aim_dir = tdir
	if aim_dir.length_squared() < 0.01:
		aim_dir = player_facing if player_facing.length_squared() > 0.01 else Vector2.DOWN

	var tracers: Array[Dictionary] = []
	var arc_pts: Array[Vector2] = []
	for a_step in [-0.90, -0.45, 0.0, 0.45, 0.90]:
		arc_pts.append(player_pos + Vector2(0, -24) + aim_dir.rotated(a_step) * (max_r * 0.85))
	for i in range(arc_pts.size() - 1):
		tracers.append({
			"from": arc_pts[i],
			"to": arc_pts[i + 1],
			"color": Color(0.92, 0.95, 1.0, 0.72),
			"width": 2.6,
			"ttl": 0.11,
		})

	var base_melee: float = float(total_attack) * 0.92
	var hit_count: int = 0
	for node in enemies:
		var en: EnemyBase = node as EnemyBase
		if en == null or not is_instance_valid(en) or en.hp <= 0:
			continue
		var dist: float = perspective_distance(player_pos, en.global_position, y_scale)
		if dist > sweep_r:
			continue
		if not has_line_of_sight(collision_img, player_pos, en.global_position):
			continue
		var rel: Vector2 = en.global_position - player_pos
		var in_arc: bool = (dist <= 46.0) or (rel.length_squared() > 0.01 and absf(aim_dir.angle_to(rel.normalized())) <= 1.15)
		if not in_arc:
			continue
		var hit_dir: Vector2 = rel.normalized() if rel.length_squared() > 0.01 else aim_dir
		var dmg: float = base_melee
		var tags: String = ""
		var is_back: bool = hit_dir.dot(en.get_facing_vector()) > 0.38
		if is_back:
			dmg *= 1.35
			tags += " [COSTAS +35%]"
		var is_cryo_vuln: bool = en.is_chilled() or en.state == EnemyBase.AIState.SHOCK
		if is_cryo_vuln:
			dmg *= 1.40
			tags += " [CRIO +40%]"
		var had_poise: bool = en.stagger_immunity_timer > 0.0
		en.take_damage(int(round(dmg)), is_back or is_cryo_vuln, selected_boss_part, false, false, tags, true)
		en.knockback_vel += hit_dir * (22.0 if had_poise else 78.0)
		hit_count += 1

	return {"hit_count": hit_count, "tracers": tracers}


static func resolve_shotgun_spread(
	collision_img: Image,
	player_pos: Vector2,
	target: EnemyBase,
	shot_dir: Vector2,
	y_scale: float,
	max_r: float,
	dist: float,
	in_range: bool,
	fam: float,
	ammo_color: Color,
	enemies: Array,
	hazards: Array = [],
	pierce_line: bool = false,
	pierce_max_extra: int = 0,
	pierce_falloff_first: float = 0.72,
	pierce_falloff_step: float = 0.85,
	pierce_falloff_min: float = 0.25,
	allies: Array = []
) -> Dictionary:
	var spread_scale: float = lerpf(1.25, 0.75, fam)
	var angles: Array[float] = [-0.28 * spread_scale, -0.14 * spread_scale, 0.0, 0.14 * spread_scale, 0.28 * spread_scale]
	var tracer_len: float = maxf(max_r + 18.0, minf(dist + 12.0, max_r * 1.85))
	var tracers: Array[Dictionary] = []
	var enemies_hit: Dictionary = {}
	var allies_hit: Dictionary = {}
	var hazards_hit: Array[Dictionary] = []
	var max_hits_per_pellet: int = (1 + maxi(1, pierce_max_extra)) if pierce_line else 1

	for ang in angles:
		var pdir: Vector2 = shot_dir.rotated(ang)
		var ray_candidates: Array[Dictionary] = []
		for node in enemies:
			var en: EnemyBase = node as EnemyBase
			if en == null or not is_instance_valid(en) or en.hp <= 0:
				continue
			var rel: Vector2 = en.global_position - player_pos
			var proj: float = rel.dot(pdir)
			if proj <= 4.0:
				continue
			var pdist: float = perspective_distance(player_pos, en.global_position, y_scale)
			if pdist <= max_r + 36.0 and absf(pdir.angle_to(rel.normalized())) <= 0.20 and has_line_of_sight(collision_img, player_pos, en.global_position):
				ray_candidates.append({"kind": "enemy", "enemy": en, "proj": proj, "pos": en.global_position})
		for anode in allies:
			if anode == null or not is_instance_valid(anode) or not (anode is Node2D):
				continue
			if int(anode.get("hp")) <= 0:
				continue
			var apos: Vector2 = (anode as Node2D).global_position
			var arel: Vector2 = apos - player_pos
			var aproj: float = arel.dot(pdir)
			if aproj <= 4.0:
				continue
			var apdist: float = perspective_distance(player_pos, apos, y_scale)
			if apdist <= max_r + 36.0 and absf(pdir.angle_to(arel.normalized())) <= 0.18 and has_line_of_sight(collision_img, player_pos, apos):
				ray_candidates.append({"kind": "ally", "ally": anode, "proj": aproj, "pos": apos})
		for hz_v in hazards:
			if not (hz_v is Dictionary):
				continue
			var hz: Dictionary = hz_v as Dictionary
			if bool(hz.get("triggered", false)) or str(hz.get("kind", "")) == "chandelier":
				continue
			var hpos: Vector2 = hz.get("pos", Vector2.ZERO) as Vector2
			var hrel: Vector2 = hpos - player_pos
			var hproj: float = hrel.dot(pdir)
			if hproj <= 4.0:
				continue
			var hpdist: float = perspective_distance(player_pos, hpos, y_scale)
			if hpdist <= max_r + 36.0 and absf(pdir.angle_to(hrel.normalized())) <= 0.16 and has_line_of_sight(collision_img, player_pos, hpos):
				ray_candidates.append({"kind": "hazard", "hazard": hz, "proj": hproj, "pos": hpos})

		ray_candidates.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["proj"]) < float(b["proj"]))

		var ray_end: Vector2 = player_pos + pdir * tracer_len
		var hit_idx: int = 0
		var prev_pos: Vector2 = player_pos
		for rc in ray_candidates:
			if hit_idx >= max_hits_per_pellet:
				break
			var cpos: Vector2 = rc["pos"] as Vector2
			if hit_idx > 0 and not has_line_of_sight(collision_img, prev_pos, cpos):
				break
			var weight: float = 1.0 if hit_idx == 0 else maxf(pierce_falloff_min, pierce_falloff_first * pow(pierce_falloff_step, float(hit_idx - 1)))
			var rkind: String = str(rc["kind"])
			if rkind == "enemy":
				var hit_en: EnemyBase = rc["enemy"] as EnemyBase
				enemies_hit[hit_en] = float(enemies_hit.get(hit_en, 0.0)) + weight
			elif rkind == "ally":
				var hit_al: Node = rc["ally"] as Node
				allies_hit[hit_al] = float(allies_hit.get(hit_al, 0.0)) + weight
			else:
				var hit_hz: Dictionary = rc["hazard"] as Dictionary
				if not hazards_hit.has(hit_hz):
					hazards_hit.append(hit_hz)
			ray_end = cpos
			prev_pos = cpos
			hit_idx += 1

		tracers.append({
			"from": player_pos + Vector2(0, -24),
			"to": ray_end + Vector2(0, -24),
			"color": ammo_color,
			"width": 2.8,
			"ttl": 0.18,
		})

	if enemies_hit.is_empty() and allies_hit.is_empty() and hazards_hit.is_empty() and target != null and is_instance_valid(target) and has_line_of_sight(collision_img, player_pos, target.global_position):
		enemies_hit[target] = 3.0 if in_range else 2.0
	return {"tracers": tracers, "enemies_hit": enemies_hit, "allies_hit": allies_hit, "hazards_hit": hazards_hit}


## Physical bullet raycast along sdir from player_pos:
## - Respects laws of physics: any live enemy, allied NPC (friendly fire), or ground-level untriggered
##   hazard standing physically in the line of fire intercepts the shot first (100% normal damage).
## - Without pierce: stops at the first physical impact (enemy, ally, or hazard).
## - With pierce (AP ammo or 'overpen' perk): penetrates up to 1 + pierce_max_extra bodies/hazards
##   along the ray, reducing damage progressively on each subsequent hit (1.0 -> 0.72 -> 0.612 -> ...),
##   and halting if a wall blocks LOS between consecutive impacts.
static func trace_bullet_line(
	collision_img: Image,
	player_pos: Vector2,
	sdir: Vector2,
	max_dist: float,
	enemies: Array,
	hazards: Array,
	pierce_line: bool,
	pierce_max_extra: int,
	pierce_falloff_first: float = 0.72,
	pierce_falloff_step: float = 0.85,
	pierce_falloff_min: float = 0.25,
	body_radius: float = 22.0,
	hazard_radius: float = 22.0,
	intended_target: EnemyBase = null,
	allies: Array = []
) -> Array[Dictionary]:
	var n_dir: Vector2 = sdir.normalized() if sdir.length_squared() > 0.001 else Vector2.RIGHT
	var candidates: Array[Dictionary] = []

	for node in enemies:
		var en: EnemyBase = node as EnemyBase
		if en == null or not is_instance_valid(en) or en.hp <= 0:
			continue
		var rel: Vector2 = en.global_position - player_pos
		var proj: float = rel.dot(n_dir)
		if proj <= 4.0 or proj > max_dist:
			continue
		var erad: float = body_radius * (1.35 if en.is_boss else 1.0)
		var perp: float = absf(rel.cross(n_dir))
		if perp <= erad or (en == intended_target and perp <= erad + 10.0):
			if has_line_of_sight(collision_img, player_pos, en.global_position):
				candidates.append({
					"kind": "enemy",
					"enemy": en,
					"proj": proj,
					"pos": en.global_position,
				})

	for anode in allies:
		if anode == null or not is_instance_valid(anode) or not (anode is Node2D):
			continue
		if int(anode.get("hp")) <= 0:
			continue
		var apos: Vector2 = (anode as Node2D).global_position
		var arel: Vector2 = apos - player_pos
		var aproj: float = arel.dot(n_dir)
		if aproj <= 4.0 or aproj > max_dist:
			continue
		if absf(arel.cross(n_dir)) <= body_radius:
			if has_line_of_sight(collision_img, player_pos, apos):
				candidates.append({
					"kind": "ally",
					"ally": anode,
					"proj": aproj,
					"pos": apos,
				})

	for hz_v in hazards:
		if not (hz_v is Dictionary):
			continue
		var hz: Dictionary = hz_v as Dictionary
		if bool(hz.get("triggered", false)):
			continue
		# Ceiling-mounted chandeliers sit above horizontal line of fire unless explicitly targeted
		if str(hz.get("kind", "")) == "chandelier":
			continue
		var hpos: Vector2 = hz.get("pos", Vector2.ZERO) as Vector2
		var hrel: Vector2 = hpos - player_pos
		var hproj: float = hrel.dot(n_dir)
		if hproj <= 4.0 or hproj > max_dist:
			continue
		if absf(hrel.cross(n_dir)) <= hazard_radius:
			if has_line_of_sight(collision_img, player_pos, hpos):
				candidates.append({
					"kind": "hazard",
					"hazard": hz,
					"proj": hproj,
					"pos": hpos,
				})

	candidates.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["proj"]) < float(b["proj"]))

	var max_hits: int = (1 + maxi(1, pierce_max_extra)) if pierce_line else 1
	var hits: Array[Dictionary] = []
	var prev_pos: Vector2 = player_pos
	for c in candidates:
		if hits.size() >= max_hits:
			break
		var cpos: Vector2 = c["pos"] as Vector2
		if hits.size() > 0 and not has_line_of_sight(collision_img, prev_pos, cpos):
			break
		var h_idx: int = hits.size()
		var mult: float = 1.0 if h_idx == 0 else maxf(pierce_falloff_min, pierce_falloff_first * pow(pierce_falloff_step, float(h_idx - 1)))
		var entry: Dictionary = c.duplicate()
		entry["hit_index"] = h_idx
		entry["dmg_mult"] = mult
		hits.append(entry)
		prev_pos = cpos
	return hits


## Legacy wrapper kept for direct callers: selects pierce targets strictly behind primary in line of fire.
static func select_pierce_targets(
	collision_img: Image,
	player_pos: Vector2,
	primary: EnemyBase,
	primary_pos: Vector2,
	sdir: Vector2,
	cur_r: float,
	max_extra: int,
	enemies: Array
) -> Array[Dictionary]:
	var primary_proj: float = (primary_pos - player_pos).dot(sdir)
	var candidates: Array[Dictionary] = []
	for node in enemies:
		var other: EnemyBase = node as EnemyBase
		if other == null or not is_instance_valid(other) or other == primary or other.hp <= 0:
			continue
		var rel: Vector2 = other.global_position - player_pos
		var proj: float = rel.dot(sdir)
		if proj > primary_proj + 12.0 and proj <= cur_r + 60.0 and absf(rel.cross(sdir)) <= 32.0:
			if has_line_of_sight(collision_img, primary_pos, other.global_position):
				candidates.append({"enemy": other, "proj": proj})
	candidates.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["proj"]) < float(b["proj"]))
	var cap: int = maxi(1, max_extra)
	if candidates.size() > cap:
		candidates.resize(cap)
	return candidates
