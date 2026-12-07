class_name GameRules
extends RefCounted

## Pure tactical FPS math & rules ported 1:1 from src/game/rules.ts

static func calculate_ballistic_damage(
	weapon_id: String,
	region: GameTypes.HitRegion,
	distance: float,
	target_armor: float,
	target_has_helmet: bool,
	penetrated_walls: int
) -> Dictionary:
	var spec: Dictionary = GameTypes.WEAPONS[weapon_id]
	var base: float = float(spec["damage"])

	if region == GameTypes.HitRegion.HEAD:
		base *= float(spec["headshot_multiplier"])
	elif region == GameTypes.HitRegion.LIMB:
		base *= 0.75

	var cat: GameTypes.WeaponCategory = spec["category"]
	var falloff_rate: float = 0.0035
	if cat == GameTypes.WeaponCategory.SHOTGUN:
		falloff_rate = 0.032
	elif cat == GameTypes.WeaponCategory.SMG:
		falloff_rate = 0.011
	elif cat == GameTypes.WeaponCategory.SNIPER:
		falloff_rate = 0.001

	var dist_factor: float = maxf(0.25, 1.0 - maxf(0.0, distance - 8.0) * falloff_rate)
	base *= dist_factor

	for _i in range(penetrated_walls):
		base *= float(spec["wall_penetration"])

	var is_headshot: bool = (region == GameTypes.HitRegion.HEAD)
	var protected_by_armor: bool = (
		target_armor > 0.0 and (target_has_helmet if is_headshot else region == GameTypes.HitRegion.CHEST)
	)

	if not protected_by_armor:
		return {
			"hp_damage": maxi(1, int(round(base))),
			"armor_damage": 0,
			"is_headshot": is_headshot,
		}

	var hp_damage: int = maxi(1, int(round(base * float(spec["armor_penetration"]))))
	var absorbed: float = maxf(0.0, base - float(hp_damage))
	var armor_damage: int = mini(int(target_armor), maxi(1, int(round(absorbed * 0.55))))

	return {
		"hp_damage": hp_damage,
		"armor_damage": armor_damage,
		"is_headshot": is_headshot,
	}

## Returns Vector2(yaw_deg, pitch_deg) for the nth consecutive shot in a burst.
static func get_recoil_for_shot(weapon_id: String, shot_index: int) -> Vector2:
	var pattern: Array = GameTypes.WEAPONS[weapon_id]["recoil_pattern"]
	if pattern.is_empty():
		return Vector2.ZERO
	var idx: int = mini(shot_index, pattern.size() - 1)
	return pattern[idx]

static func compute_dynamic_spread(
	weapon_id: String,
	horizontal_speed: float,
	is_grounded: bool,
	is_crouching: bool,
	is_scoped: bool,
	recoil_bloom: float
) -> float:
	var spec: Dictionary = GameTypes.WEAPONS[weapon_id]
	var spread: float = float(spec["base_spread"])

	if bool(spec["can_scope"]):
		if not is_scoped:
			spread += 0.042
		elif is_grounded and horizontal_speed < 0.35:
			# Precision sniper optics while stationary/crouched: pinpoint first-shot accuracy
			return spread * (0.65 if is_crouching else 1.0)

	spread += horizontal_speed * float(spec["move_spread_factor"])
	if not is_grounded:
		spread += 0.055
	if is_crouching:
		spread *= 0.72
	spread += recoil_bloom * 0.015
	return spread

static func evaluate_purchase(
	item: String,
	cash: int,
	current_armor: float,
	has_helmet: bool,
	he_count: int,
	flash_count: int,
	current_primary_id: String,
	current_pistol_id: String,
	smoke_count: int = 0
) -> Dictionary:
	if item == "kevlar_helmet":
		var cost: int = 0 if (current_armor >= 100.0 and has_helmet) else (350 if current_armor > 0.0 else 1000)
		if cost == 0:
			return {"ok": false, "cost": 0, "reason": "Armor full"}
		if cash < cost:
			return {"ok": false, "cost": cost, "reason": "Insufficient funds"}
		return {"ok": true, "cost": cost, "reason": ""}

	if not GameTypes.WEAPONS.has(item):
		return {"ok": false, "cost": 0, "reason": "Unknown item"}

	var spec: Dictionary = GameTypes.WEAPONS[item]
	var price: int = int(spec["price"])
	if item == "he_grenade" and he_count >= 2:
		return {"ok": false, "cost": price, "reason": "Max HE grenades"}
	if item == "flashbang" and flash_count >= 1:
		return {"ok": false, "cost": price, "reason": "Max flash bubbles"}
	if item == "smoke_grenade" and smoke_count >= 1:
		return {"ok": false, "cost": price, "reason": "Max smoke bubbles"}
	if int(spec["slot"]) == 1 and current_primary_id == item:
		return {"ok": false, "cost": price, "reason": "Already equipped"}
	if int(spec["slot"]) == 2 and current_pistol_id == item:
		return {"ok": false, "cost": price, "reason": "Already equipped"}
	if cash < price:
		return {"ok": false, "cost": price, "reason": "Insufficient funds"}
	return {"ok": true, "cost": price, "reason": ""}

static func resolve_horizontal_collision(
	pos: Vector3,
	radius: float,
	player_height: float,
	colliders: Array
) -> Vector3:
	var x: float = pos.x
	var z: float = pos.z

	for box in colliders:
		if pos.y + player_height <= float(box["min_y"]) + 0.05 or pos.y >= float(box["max_y"]) - 0.05:
			continue

		var min_x: float = float(box["min_x"])
		var max_x: float = float(box["max_x"])
		var min_z: float = float(box["min_z"])
		var max_z: float = float(box["max_z"])

		var closest_x: float = clampf(x, min_x, max_x)
		var closest_z: float = clampf(z, min_z, max_z)

		var dx: float = x - closest_x
		var dz: float = z - closest_z
		var dist_sq: float = dx * dx + dz * dz

		if dist_sq < radius * radius:
			var dist: float = sqrt(dist_sq)
			if dist > 0.0001:
				var push: float = radius - dist
				x += (dx / dist) * push
				z += (dz / dist) * push
			else:
				var pen_left: float = absf(x - min_x)
				var pen_right: float = absf(max_x - x)
				var pen_front: float = absf(z - min_z)
				var pen_back: float = absf(max_z - z)
				var min_pen: float = minf(minf(pen_left, pen_right), minf(pen_front, pen_back))
				if min_pen == pen_left:
					x = min_x - radius
				elif min_pen == pen_right:
					x = max_x + radius
				elif min_pen == pen_front:
					z = min_z - radius
				else:
					z = max_z + radius

	return Vector3(x, pos.y, z)

static func get_support_floor_y(
	x: float,
	z: float,
	feet_y: float,
	radius: float,
	colliders: Array,
	step_height: float = 0.55
) -> float:
	var floor_y: float = 0.0
	for box in colliders:
		if (
			x + radius * 0.7 > float(box["min_x"])
			and x - radius * 0.7 < float(box["max_x"])
			and z + radius * 0.7 > float(box["min_z"])
			and z - radius * 0.7 < float(box["max_z"])
		):
			var box_top: float = float(box["max_y"])
			if box_top <= feet_y + step_height and box_top > floor_y:
				floor_y = box_top
	return floor_y

static func evaluate_bot_next_state(
	hp: float,
	max_hp: float,
	ammo_in_mag: int,
	blind_timer: float,
	can_see_player: bool,
	distance_to_player: float,
	time_since_heard_player: float,
	has_cover_nearby: bool,
	archetype: GameTypes.BotArchetype,
	difficulty: GameTypes.BotDifficulty
) -> GameTypes.BotAIState:
	if hp <= 0.0:
		return GameTypes.BotAIState.KO
	if blind_timer > 0.0:
		return GameTypes.BotAIState.BLINDED
	if ammo_in_mag <= 0:
		return GameTypes.BotAIState.RELOAD

	var low_hp_threshold: float = 0.2
	if difficulty == GameTypes.BotDifficulty.ELITE:
		low_hp_threshold = 0.35
	elif difficulty == GameTypes.BotDifficulty.TACTICAL:
		low_hp_threshold = 0.28

	if (
		hp / maxf(max_hp, 1.0) <= low_hp_threshold
		and has_cover_nearby
		and can_see_player
		and archetype != GameTypes.BotArchetype.ENTRY
	):
		return GameTypes.BotAIState.TAKE_COVER

	if can_see_player:
		if archetype == GameTypes.BotArchetype.SNIPER and distance_to_player < 9.0 and has_cover_nearby:
			return GameTypes.BotAIState.FLANK
		return GameTypes.BotAIState.ENGAGE

	var memory_window: float = 2.5
	if difficulty == GameTypes.BotDifficulty.ELITE:
		memory_window = 6.0
	elif difficulty == GameTypes.BotDifficulty.TACTICAL:
		memory_window = 4.2

	if time_since_heard_player <= memory_window:
		if archetype == GameTypes.BotArchetype.ENTRY and distance_to_player > 14.0:
			return GameTypes.BotAIState.FLANK
		return GameTypes.BotAIState.INVESTIGATE

	return GameTypes.BotAIState.PATROL

static func get_difficulty_tuning(difficulty: GameTypes.BotDifficulty) -> Dictionary:
	match difficulty:
		GameTypes.BotDifficulty.RECRUIT:
			return {
				"reaction_delay": 0.58,
				"aim_error_rad": 0.085,
				"burst_length": 3,
				"strafe_frequency": 0.7,
				"move_speed": 3.9,
				"bot_hp": 90.0,
				"headshot_chance": 0.08,
				"dodge_on_hit": 0.30,
				"dodge_per_sec": 0.10,
			}
		GameTypes.BotDifficulty.TACTICAL:
			return {
				"reaction_delay": 0.34,
				"aim_error_rad": 0.045,
				"burst_length": 4,
				"strafe_frequency": 1.4,
				"move_speed": 4.5,
				"bot_hp": 100.0,
				"headshot_chance": 0.18,
				"dodge_on_hit": 0.55,
				"dodge_per_sec": 0.25,
			}
		GameTypes.BotDifficulty.ELITE:
			return {
				"reaction_delay": 0.19,
				"aim_error_rad": 0.022,
				"burst_length": 5,
				"strafe_frequency": 2.1,
				"move_speed": 5.0,
				"bot_hp": 110.0,
				"headshot_chance": 0.34,
				"dodge_on_hit": 0.80,
				"dodge_per_sec": 0.45,
			}
	return get_difficulty_tuning(GameTypes.BotDifficulty.TACTICAL)

## Checks if a segment (p1 -> p2) intersects an AABB (zero-allocation slab method).
## Returns normalized t in [0, 1] or -1.0 if no intersection.
static func intersect_segment_aabb(p1: Vector3, p2: Vector3, box: Dictionary) -> float:
	var dx: float = p2.x - p1.x
	var dy: float = p2.y - p1.y
	var dz: float = p2.z - p1.z
	var tmin: float = 0.0
	var tmax: float = 1.0

	# X slab
	var bmin_x: float = float(box["min_x"])
	var bmax_x: float = float(box["max_x"])
	if absf(dx) < 1e-8:
		if p1.x < bmin_x or p1.x > bmax_x:
			return -1.0
	else:
		var inv_x: float = 1.0 / dx
		var tx1: float = (bmin_x - p1.x) * inv_x
		var tx2: float = (bmax_x - p1.x) * inv_x
		if tx1 > tx2:
			var tmp_x: float = tx1
			tx1 = tx2
			tx2 = tmp_x
		if tx1 > tmin:
			tmin = tx1
		if tx2 < tmax:
			tmax = tx2
		if tmin > tmax:
			return -1.0

	# Y slab
	var bmin_y: float = float(box["min_y"])
	var bmax_y: float = float(box["max_y"])
	if absf(dy) < 1e-8:
		if p1.y < bmin_y or p1.y > bmax_y:
			return -1.0
	else:
		var inv_y: float = 1.0 / dy
		var ty1: float = (bmin_y - p1.y) * inv_y
		var ty2: float = (bmax_y - p1.y) * inv_y
		if ty1 > ty2:
			var tmp_y: float = ty1
			ty1 = ty2
			ty2 = tmp_y
		if ty1 > tmin:
			tmin = ty1
		if ty2 < tmax:
			tmax = ty2
		if tmin > tmax:
			return -1.0

	# Z slab
	var bmin_z: float = float(box["min_z"])
	var bmax_z: float = float(box["max_z"])
	if absf(dz) < 1e-8:
		if p1.z < bmin_z or p1.z > bmax_z:
			return -1.0
	else:
		var inv_z: float = 1.0 / dz
		var tz1: float = (bmin_z - p1.z) * inv_z
		var tz2: float = (bmax_z - p1.z) * inv_z
		if tz1 > tz2:
			var tmp_z: float = tz1
			tz1 = tz2
			tz2 = tmp_z
		if tz1 > tmin:
			tmin = tz1
		if tz2 < tmax:
			tmax = tz2
		if tmin > tmax:
			return -1.0

	return tmin

# ===== Bot: tìm đường, tầm nhìn, độ lệch đạn =====

## Lưới tìm đường phủ mặt đất (y = 0). Ô 0.5m, nở hộp va chạm theo bán kính bot.
const NAV_CELL: float = 0.5
const NAV_AGENT_RADIUS: float = 0.42
const NAV_BODY_HEIGHT: float = 1.8
const NAV_STEP_HEIGHT: float = 0.3

static func nav_world_to_cell(p: Vector3, half_size: float, cell: float, n: int) -> Vector2i:
	return Vector2i(
		clampi(int(floor((p.x + half_size) / cell)), 0, n - 1),
		clampi(int(floor((p.z + half_size) / cell)), 0, n - 1)
	)

static func nav_cell_to_world(c: Vector2i, half_size: float, cell: float) -> Vector3:
	return Vector3((float(c.x) + 0.5) * cell - half_size, 0.0, (float(c.y) + 0.5) * cell - half_size)

static func build_nav_grid(colliders: Array, half_size: float, cell: float = NAV_CELL) -> AStarGrid2D:
	var n: int = int(ceil(half_size * 2.0 / cell))
	var grid := AStarGrid2D.new()
	grid.region = Rect2i(0, 0, n, n)
	grid.cell_size = Vector2(cell, cell)
	grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.default_compute_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	grid.default_estimate_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	grid.update()
	var r: float = NAV_AGENT_RADIUS
	for box in colliders:
		# Bỏ qua vật thấp bước qua được và vật treo trên đầu (vd. xà ngang cổng vòm)
		if float(box["max_y"]) <= NAV_STEP_HEIGHT or float(box["min_y"]) >= NAV_BODY_HEIGHT:
			continue
		var min_x: float = float(box["min_x"]) - r
		var max_x: float = float(box["max_x"]) + r
		var min_z: float = float(box["min_z"]) - r
		var max_z: float = float(box["max_z"]) + r
		var c0: Vector2i = nav_world_to_cell(Vector3(min_x, 0.0, min_z), half_size, cell, n)
		var c1: Vector2i = nav_world_to_cell(Vector3(max_x, 0.0, max_z), half_size, cell, n)
		for cx in range(c0.x, c1.x + 1):
			for cz in range(c0.y, c1.y + 1):
				var w: Vector3 = nav_cell_to_world(Vector2i(cx, cz), half_size, cell)
				if w.x >= min_x and w.x <= max_x and w.z >= min_z and w.z <= max_z:
					grid.set_point_solid(Vector2i(cx, cz), true)
	return grid

## Ô trống gần nhất (tìm theo vòng). Trả về (-1, -1) nếu không có.
static func nav_nearest_free(grid: AStarGrid2D, c: Vector2i, max_ring: int = 6) -> Vector2i:
	if grid.is_in_boundsv(c) and not grid.is_point_solid(c):
		return c
	for ring in range(1, max_ring + 1):
		for dx in range(-ring, ring + 1):
			for dz in range(-ring, ring + 1):
				if absi(dx) != ring and absi(dz) != ring:
					continue
				var p := Vector2i(c.x + dx, c.y + dz)
				if grid.is_in_boundsv(p) and not grid.is_point_solid(p):
					return p
	return Vector2i(-1, -1)

## Đoạn thẳng giữa hai ô có đi thẳng được không (không cắt ô đặc).
static func nav_line_clear(grid: AStarGrid2D, a: Vector2i, b: Vector2i) -> bool:
	var dx: float = float(b.x - a.x)
	var dz: float = float(b.y - a.y)
	var steps: int = int(ceil(maxf(absf(dx), absf(dz)) * 2.0))
	if steps <= 0:
		return true
	for i in range(1, steps + 1):
		var t: float = float(i) / float(steps)
		var p := Vector2i(int(round(float(a.x) + dx * t)), int(round(float(a.y) + dz * t)))
		if not grid.is_in_boundsv(p) or grid.is_point_solid(p):
			return false
	return true

## Đường đi trên mặt đất từ `from` tới `to`, đã kéo thẳng (bỏ điểm thừa). Rỗng nếu không tìm được.
static func find_nav_path(grid: AStarGrid2D, from: Vector3, to: Vector3, half_size: float, cell: float = NAV_CELL) -> Array[Vector3]:
	var result: Array[Vector3] = []
	var n: int = grid.region.size.x
	var goal_raw: Vector2i = nav_world_to_cell(to, half_size, cell, n)
	var s: Vector2i = nav_nearest_free(grid, nav_world_to_cell(from, half_size, cell, n))
	var g: Vector2i = nav_nearest_free(grid, goal_raw)
	if s.x < 0 or g.x < 0:
		return result
	var ids: Array[Vector2i] = grid.get_id_path(s, g, true)
	if ids.is_empty():
		return result
	# Kéo thẳng: từ mỗi mốc, nhảy tới ô xa nhất còn nhìn thẳng thấy được
	var anchor: int = 0
	while anchor < ids.size() - 1:
		var next: int = anchor + 1
		for j in range(ids.size() - 1, anchor + 1, -1):
			if nav_line_clear(grid, ids[anchor], ids[j]):
				next = j
				break
		result.append(nav_cell_to_world(ids[next], half_size, cell))
		anchor = next
	if result.is_empty():
		result.append(nav_cell_to_world(ids[ids.size() - 1], half_size, cell))
	if g == goal_raw and ids[ids.size() - 1] == g:
		result[result.size() - 1] = Vector3(to.x, 0.0, to.z)
	return result

## Bot chỉ thấy mục tiêu trong góc nhìn phía trước, hoặc khi mục tiêu sát bên.
static func is_in_view_cone(yaw: float, from: Vector3, to: Vector3, half_fov_rad: float, near_radius: float) -> bool:
	var dx: float = to.x - from.x
	var dz: float = to.z - from.z
	if dx * dx + dz * dz <= near_radius * near_radius:
		return true
	return absf(angle_difference(yaw, atan2(dx, dz))) <= half_fov_rad

## Độ lệch đạn của bot: mục tiêu chạy càng nhanh càng khó trúng, mấy phát đầu dễ hụt, ở xa lệch thêm (trừ bắn tỉa).
static func compute_bot_aim_error(base_err: float, dist: float, target_speed: float, shots_on_target: int, is_sniper: bool) -> float:
	var speed_mul: float = 1.0 + clampf(target_speed / 5.0, 0.0, 1.4) * 0.9
	var warm_mul: float = 1.0 + 0.8 * float(maxi(0, 3 - shots_on_target)) / 3.0
	var dist_mul: float = 1.0
	if not is_sniper:
		dist_mul = 1.0 + clampf((dist - 20.0) / 30.0, 0.0, 0.6)
	return base_err * speed_mul * warm_mul * dist_mul

static func _flat_dir(from: Vector3, to: Vector3) -> Vector3:
	var d := Vector3(to.x - from.x, 0.0, to.z - from.z)
	if d.length_squared() < 0.0001:
		return Vector3(0.0, 0.0, 1.0)
	return d.normalized()

## Điểm đánh vòng: lệch sang hông mục tiêu (side = ±1), hơi lùi về phía bot.
static func compute_flank_point(bot_pos: Vector3, threat_pos: Vector3, side: float, offset: float) -> Vector3:
	var dir: Vector3 = _flat_dir(bot_pos, threat_pos)
	var perp := Vector3(-dir.z, 0.0, dir.x) * side
	return threat_pos + perp * offset - dir * 2.0

## Bắn tỉa bị áp sát: lùi ra xa và né sang ngang.
static func compute_sniper_fallback_point(bot_pos: Vector3, threat_pos: Vector3, side: float) -> Vector3:
	var dir: Vector3 = _flat_dir(bot_pos, threat_pos)
	var perp := Vector3(-dir.z, 0.0, dir.x) * side
	return bot_pos - dir * 8.0 + perp * 3.0

static func has_cover_within(spots: Array, pos: Vector3, radius: float) -> bool:
	for c in spots:
		var cv: Vector3 = c
		if Vector2(cv.x - pos.x, cv.z - pos.z).length() <= radius:
			return true
	return false
