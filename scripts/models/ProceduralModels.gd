class_name ProceduralModels
extends RefCounted

## Smooth, sculpted procedural 3D weapon viewmodels (with full 2-hand 5-finger rigs)
## and anthropomorphic Dog (CT Police) vs Cat (T Robber) tactical character rigs.

static var _mats: Dictionary = {}
static var _rbox_cache: Dictionary = {}
static var _cyl_cache: Dictionary = {}
static var _cap_cache: Dictionary = {}
static var _sph_cache: Dictionary = {}
static var _tor_cache: Dictionary = {}
static var _organic_cache: Dictionary = {}

static func _get_mats() -> Dictionary:
	if not _mats.is_empty():
		return _mats
	_mats["gunmetal_dark"] = _make_mat(Color("#242930"), 0.36, 0.78)
	_mats["gunmetal_steel"] = _make_mat(Color("#5d6670"), 0.28, 0.84)
	_mats["chrome_slide"] = _make_mat(Color("#bfc8d1"), 0.20, 0.90)
	_mats["polymer_black"] = _make_mat(Color("#1b1e23"), 0.74, 0.12)
	_mats["wood_walnut"] = _make_mat(Color("#7a4625"), 0.64, 0.05)
	_mats["awp_olive"] = _make_mat(Color("#475c38"), 0.66, 0.12)
	var scope_mat := _make_mat(Color("#2299cc"), 0.10, 0.85)
	scope_mat.emission_enabled = true
	scope_mat.emission = Color("#0c4a6e")
	scope_mat.emission_energy_multiplier = 0.55
	_mats["scope_glass"] = scope_mat
	_mats["glove"] = _make_mat(Color("#252a32"), 0.82, 0.08)
	_mats["glove_knuckle"] = _make_mat(Color("#15181d"), 0.68, 0.22)
	_mats["sleeve"] = _make_mat(Color("#1e334d"), 0.88, 0.03)
	_mats["skin_shadow"] = _make_mat(Color("#20242a"), 0.90, 0.02)

	# Dynamic First-Person ViewModel team materials (swapped live via apply_viewmodel_team_theme)
	_mats["fp_sleeve"] = _make_mat(Color("#1e3552"), 0.86, 0.04)
	_mats["fp_cuff"] = _make_mat(Color("#132032"), 0.78, 0.12)
	_mats["fp_fur"] = _make_mat(Color("#b68b5d"), 0.88, 0.02)
	_mats["fp_glove"] = _make_mat(Color("#222831"), 0.80, 0.08)
	_mats["fp_finger_tip"] = _make_mat(Color("#b68b5d"), 0.86, 0.02)

	# CT Police Dog materials
	_mats["dog_fur"] = _make_mat(Color("#b68b5d"), 0.88, 0.02)
	_mats["dog_fur_dark"] = _make_mat(Color("#3a2f28"), 0.88, 0.03)
	_mats["dog_fur_light"] = _make_mat(Color("#d9be9c"), 0.88, 0.02)
	_mats["dog_ear_inner"] = _make_mat(Color("#946958"), 0.86, 0.02)
	_mats["dog_nose"] = _make_mat(Color("#121316"), 0.26, 0.14)
	_mats["ct_badge"] = _make_mat(Color("#facc15"), 0.25, 0.82)
	_mats["ct_shoe_upper"] = _make_mat(Color("#1b2430"), 0.74, 0.12)
	_mats["ct_shoe_sole"] = _make_mat(Color("#cbd5e1"), 0.88, 0.04)
	_mats["ct_shoe_accent"] = _make_mat(Color("#38bdf8"), 0.50, 0.22)

	# T Robber Cat materials
	_mats["cat_fur"] = _make_mat(Color("#5e5854"), 0.86, 0.02)
	_mats["cat_fur_dark"] = _make_mat(Color("#272423"), 0.88, 0.03)
	_mats["cat_fur_light"] = _make_mat(Color("#ebe0d2"), 0.86, 0.02)
	_mats["cat_ear_inner"] = _make_mat(Color("#d97e8c"), 0.84, 0.02)
	_mats["cat_nose"] = _make_mat(Color("#e07b8b"), 0.34, 0.08)
	_mats["cat_whisker"] = _make_mat(Color("#f1f5f9"), 0.60, 0.05)
	_mats["t_bandana"] = _make_mat(Color("#7f1d1d"), 0.86, 0.04)
	_mats["t_shoe_upper"] = _make_mat(Color("#292524"), 0.78, 0.08)
	_mats["t_shoe_sole"] = _make_mat(Color("#f5f5f4"), 0.88, 0.03)
	_mats["t_shoe_accent"] = _make_mat(Color("#ef4444"), 0.55, 0.16)

	_mats["he_body"] = _make_mat(Color("#415239"), 0.58, 0.26)
	_mats["flash_body"] = _make_mat(Color("#9aa4ae"), 0.36, 0.72)
	_mats["grenade_band"] = _make_mat(Color("#d97706"), 0.42, 0.38)
	var he_band_unshaded := StandardMaterial3D.new()
	he_band_unshaded.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	he_band_unshaded.albedo_color = Color("#f59e0b")
	_mats["he_band_glow"] = he_band_unshaded
	var flash_band_unshaded := StandardMaterial3D.new()
	flash_band_unshaded.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	flash_band_unshaded.albedo_color = Color("#38bdf8")
	_mats["flash_band_glow"] = flash_band_unshaded

	# Water Cat Dog: bình nước trong, nước, xương, khô cá, bong bóng, bọt, bình tưới
	_mats["wg_tank"] = _make_clear(Color("#b3e5fc"), 0.42)
	_mats["wg_water"] = _make_clear(Color("#0288d1"), 0.82)
	_mats["wg_dark"] = _make_mat(Color("#1f2937"), 0.5, 0.1)
	_mats["balloon_water"] = _make_clear(Color("#29b6f6"), 0.78)
	_mats["balloon_knot"] = _make_mat(Color("#0277bd"), 0.4, 0.0)
	var shine := StandardMaterial3D.new()
	shine.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	shine.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	shine.albedo_color = Color(1, 1, 1, 0.75)
	_mats["bubble_shine"] = shine
	_mats["bubble_stun"] = _make_clear(Color("#f8bbd0"), 0.45, Color("#f48fb1"), 0.35)
	var stun_core := StandardMaterial3D.new()
	stun_core.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	stun_core.albedo_color = Color("#fff59d")
	_mats["bubble_stun_core"] = stun_core
	_mats["foam"] = _make_mat(Color("#f1f5f9"), 0.95, 0.0)
	_mats["foam_shade"] = _make_mat(Color("#dbe7f0"), 0.95, 0.0)
	_mats["can_body"] = _make_plastic(Color("#43a047"))
	_mats["can_accent"] = _make_plastic(Color("#ffca28"))
	_mats["he_body"] = _mats["balloon_water"]
	_mats["flash_body"] = _mats["bubble_stun"]

	# Shared static bot materials
	_mats["bot_pants_ct"] = _make_mat(Color("#1f2c3d"), 0.84, 0.05)
	_mats["bot_pants_t"] = _make_mat(Color("#36312d"), 0.86, 0.04)
	_mats["bot_pants"] = _make_mat(Color("#2d3239"), 0.84, 0.05)
	_mats["bot_boot"] = _make_mat(Color("#191b1f"), 0.88, 0.08)
	_mats["bot_helmet"] = _make_mat(Color("#23282e"), 0.46, 0.42)
	var shadow_mat := StandardMaterial3D.new()
	shadow_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	shadow_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	shadow_mat.albedo_color = Color(0.04, 0.035, 0.03, 0.40)
	_mats["bot_shadow"] = shadow_mat
	var pickup_ring_mat := StandardMaterial3D.new()
	pickup_ring_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	pickup_ring_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	pickup_ring_mat.albedo_color = Color(0.98, 0.75, 0.14, 0.55)
	_mats["pickup_ring"] = pickup_ring_mat
	return _mats

static func apply_viewmodel_team_theme(team: GameTypes.Team) -> void:
	var mats := _get_mats()
	var sleeve: StandardMaterial3D = mats["fp_sleeve"]
	var cuff: StandardMaterial3D = mats["fp_cuff"]
	var fur: StandardMaterial3D = mats["fp_fur"]
	var glove: StandardMaterial3D = mats["fp_glove"]
	var ftip: StandardMaterial3D = mats["fp_finger_tip"]
	var wg: Dictionary = water_gun_mats("fp")
	var pal: Dictionary = WATER_GUN_PALETTES[_palette_key_for_team(team)]
	(wg["body"] as StandardMaterial3D).albedo_color = pal["body"]
	(wg["accent"] as StandardMaterial3D).albedo_color = pal["accent"]
	(wg["tip"] as StandardMaterial3D).albedo_color = pal["tip"]
	if team == GameTypes.Team.CT:
		# Police Dog: SWAT navy sleeve + black tactical fingerless glove + tan K9 fur fingers
		sleeve.albedo_color = Color("#1e3552")
		cuff.albedo_color = Color("#122133")
		fur.albedo_color = Color("#b68b5d")
		glove.albedo_color = Color("#202630")
		ftip.albedo_color = Color("#c59a6c")
	else:
		# Robber Cat: Street charcoal-crimson sleeve + dark leather glove + cream/silver cat paws
		sleeve.albedo_color = Color("#4a2222")
		cuff.albedo_color = Color("#241919")
		fur.albedo_color = Color("#6a635e")
		glove.albedo_color = Color("#2b2320")
		ftip.albedo_color = Color("#e3d6c6")

static func _make_mat(col: Color, rough: float, metal: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = rough
	m.metallic = metal
	return m

static func _make_rounded_box_mesh(w: float, h: float, d: float, radius_frac: float = 0.32) -> ArrayMesh:
	var key := "%.4f_%.4f_%.4f_%.2f" % [w, h, d, radius_frac]
	if _rbox_cache.has(key):
		return _rbox_cache[key]

	var box := BoxMesh.new()
	box.size = Vector3(w, h, d)
	box.subdivide_width = 5
	box.subdivide_height = 5
	box.subdivide_depth = 5
	var arrays: Array = box.get_mesh_arrays()
	var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var norms: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]

	var hx: float = w * 0.5
	var hy: float = h * 0.5
	var hz: float = d * 0.5
	var r: float = minf(minf(hx, hy), hz) * clampf(radius_frac, 0.10, 0.48)
	var cx: float = maxf(0.0, hx - r)
	var cy: float = maxf(0.0, hy - r)
	var cz: float = maxf(0.0, hz - r)

	for i in range(verts.size()):
		var p: Vector3 = verts[i]
		var nx: float = p.x / maxf(hx, 0.0001)
		var ny: float = p.y / maxf(hy, 0.0001)
		var nz: float = p.z / maxf(hz, 0.0001)
		var bx: float = signf(nx) * (1.0 - pow(1.0 - minf(1.0, absf(nx)), 1.65)) * hx
		var by: float = signf(ny) * (1.0 - pow(1.0 - minf(1.0, absf(ny)), 1.65)) * hy
		var bz: float = signf(nz) * (1.0 - pow(1.0 - minf(1.0, absf(nz)), 1.65)) * hz
		var bp := Vector3(bx, by, bz)
		var q := Vector3(
			clampf(bp.x, -cx, cx),
			clampf(bp.y, -cy, cy),
			clampf(bp.z, -cz, cz)
		)
		var delta: Vector3 = bp - q
		var dlen: float = delta.length()
		var dir: Vector3 = (delta / dlen) if dlen > 0.00001 else norms[i].normalized()
		verts[i] = q + dir * r
		norms[i] = dir

	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = norms
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	_rbox_cache[key] = mesh
	return mesh

static func _add_rbox(
	parent: Node3D,
	w: float,
	h: float,
	d: float,
	pos: Vector3,
	mat: Material,
	rot: Vector3 = Vector3.ZERO,
	radius_frac: float = 0.34
) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = _make_rounded_box_mesh(w, h, d, radius_frac)
	mi.material_override = mat
	mi.position = pos
	mi.rotation = rot
	parent.add_child(mi)
	return mi

static func _get_cyl_mesh(rt: float, rb: float, h: float, seg: int) -> CylinderMesh:
	var key := "%.4f_%.4f_%.4f_%d" % [rt, rb, h, seg]
	if _cyl_cache.has(key):
		return _cyl_cache[key]
	var mesh := CylinderMesh.new()
	mesh.top_radius = rt
	mesh.bottom_radius = rb
	mesh.height = h
	mesh.radial_segments = seg
	_cyl_cache[key] = mesh
	return mesh

static func _get_capsule_mesh(radius: float, height: float, radial_seg: int, rings: int) -> CapsuleMesh:
	var h: float = maxf(height, radius * 2.0 + 0.002)
	var key := "%.4f_%.4f_%d_%d" % [radius, h, radial_seg, rings]
	if _cap_cache.has(key):
		return _cap_cache[key]
	var mesh := CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = h
	mesh.radial_segments = radial_seg
	mesh.rings = rings
	_cap_cache[key] = mesh
	return mesh

static func _get_sphere_mesh(radius: float, radial_seg: int, rings: int) -> SphereMesh:
	var key := "%.4f_%d_%d" % [radius, radial_seg, rings]
	if _sph_cache.has(key):
		return _sph_cache[key]
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	mesh.radial_segments = radial_seg
	mesh.rings = rings
	_sph_cache[key] = mesh
	return mesh

static func _get_torus_mesh(inner_r: float, outer_r: float, rings: int, ring_seg: int) -> TorusMesh:
	var key := "%.4f_%.4f_%d_%d" % [inner_r, outer_r, rings, ring_seg]
	if _tor_cache.has(key):
		return _tor_cache[key]
	var mesh := TorusMesh.new()
	mesh.inner_radius = inner_r
	mesh.outer_radius = outer_r
	mesh.rings = rings
	mesh.ring_segments = ring_seg
	_tor_cache[key] = mesh
	return mesh

static func _add_cyl(
	parent: Node3D,
	rt: float,
	rb: float,
	h: float,
	pos: Vector3,
	mat: Material,
	rx: float = PI * 0.5,
	seg: int = 16
) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = _get_cyl_mesh(rt, rb, h, seg)
	mi.material_override = mat
	mi.position = pos
	mi.rotation.x = rx
	parent.add_child(mi)
	return mi

static func _add_capsule(
	parent: Node3D,
	radius: float,
	height: float,
	pos: Vector3,
	mat: Material,
	rot: Vector3 = Vector3.ZERO,
	radial_seg: int = 14,
	rings: int = 5
) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = _get_capsule_mesh(radius, height, radial_seg, rings)
	mi.material_override = mat
	mi.position = pos
	mi.rotation = rot
	parent.add_child(mi)
	return mi

static func _add_sphere(
	parent: Node3D,
	radius: float,
	pos: Vector3,
	mat: Material,
	scl: Vector3 = Vector3.ONE,
	radial_seg: int = 14,
	rings: int = 8
) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = _get_sphere_mesh(radius, radial_seg, rings)
	mi.material_override = mat
	mi.position = pos
	mi.scale = scl
	parent.add_child(mi)
	return mi

## Nửa cầu trên (mũ/nón): vành dưới nằm ngang ở `pos`, phồng lên theo +Y.
static func _add_dome(parent: Node3D, radius: float, pos: Vector3, mat: Material, scl: Vector3 = Vector3.ONE) -> MeshInstance3D:
	var key := "dome_%.4f" % radius
	if not _sph_cache.has(key):
		var m := SphereMesh.new()
		m.radius = radius
		m.height = radius
		m.is_hemisphere = true
		m.radial_segments = 32
		m.rings = 12
		_sph_cache[key] = m
	var mi := MeshInstance3D.new()
	mi.mesh = _sph_cache[key]
	mi.material_override = mat
	mi.position = pos
	mi.scale = scl
	parent.add_child(mi)
	return mi

static func _add_torus(
	parent: Node3D,
	inner_r: float,
	outer_r: float,
	pos: Vector3,
	mat: Material,
	rot: Vector3 = Vector3.ZERO,
	rings: int = 16,
	ring_seg: int = 8
) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = _get_torus_mesh(inner_r, outer_r, rings, ring_seg)
	mi.material_override = mat
	mi.position = pos
	mi.rotation = rot
	parent.add_child(mi)
	return mi

static func _catmull_rom(p0: Vector3, p1: Vector3, p2: Vector3, p3: Vector3, t: float) -> Vector3:
	var t2: float = t * t
	var t3: float = t2 * t
	return 0.5 * (
		(2.0 * p1)
		+ (-p0 + p2) * t
		+ (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * t2
		+ (-p0 + 3.0 * p1 - 3.0 * p2 + p3) * t3
	)

## Generates a single continuous, seamless spline-swept organic tube mesh (with smooth domes & normals)
## so arms, tails, whiskers, and curved anatomical parts have ZERO ball-joint seams.
static func _make_spline_tube_mesh(
	cache_key: String,
	ctrl_pts: Array[Vector3],
	ctrl_radii: Array[float],
	radial_seg: int = 20,
	sub_per_seg: int = 6,
	cap_rings: int = 4
) -> ArrayMesh:
	if not cache_key.is_empty() and _organic_cache.has(cache_key):
		return _organic_cache[cache_key]

	var n_ctrl: int = ctrl_pts.size()
	var sample_pts: Array[Vector3] = []
	var sample_r: Array[float] = []
	for seg in range(n_ctrl - 1):
		var p0: Vector3 = ctrl_pts[maxi(0, seg - 1)]
		var p1: Vector3 = ctrl_pts[seg]
		var p2: Vector3 = ctrl_pts[seg + 1]
		var p3: Vector3 = ctrl_pts[mini(n_ctrl - 1, seg + 2)]
		var r1: float = ctrl_radii[seg]
		var r2: float = ctrl_radii[seg + 1]
		var steps: int = sub_per_seg if seg < n_ctrl - 2 else sub_per_seg + 1
		for s in range(steps):
			var t: float = float(s) / float(sub_per_seg)
			sample_pts.append(_catmull_rom(p0, p1, p2, p3, t))
			var sm_t: float = t * t * (3.0 - 2.0 * t)
			sample_r.append(lerpf(r1, r2, sm_t))

	var m: int = sample_pts.size()
	var tangents: Array[Vector3] = []
	for i in range(m):
		var prev_p: Vector3 = sample_pts[maxi(0, i - 1)]
		var next_p: Vector3 = sample_pts[mini(m - 1, i + 1)]
		var tg: Vector3 = (next_p - prev_p)
		tangents.append(tg.normalized() if tg.length_squared() > 1e-8 else Vector3.UP)

	# Parallel-transport frame along the spline to avoid twisting through bends
	var frames_u: Array[Vector3] = []
	var frames_v: Array[Vector3] = []
	var t0: Vector3 = tangents[0]
	var ref_up: Vector3 = Vector3.UP if absf(t0.dot(Vector3.UP)) < 0.92 else Vector3.RIGHT
	var u0: Vector3 = ref_up.cross(t0).normalized()
	var v0: Vector3 = t0.cross(u0).normalized()
	frames_u.append(u0)
	frames_v.append(v0)
	for i in range(1, m):
		var prev_t: Vector3 = tangents[i - 1]
		var cur_t: Vector3 = tangents[i]
		var u_prev: Vector3 = frames_u[i - 1]
		var axis: Vector3 = prev_t.cross(cur_t)
		var u_cur: Vector3 = u_prev
		if axis.length_squared() > 1e-10:
			var ang: float = acos(clampf(prev_t.dot(cur_t), -1.0, 1.0))
			u_cur = u_prev.rotated(axis.normalized(), ang)
		u_cur = (u_cur - cur_t * u_cur.dot(cur_t)).normalized()
		var v_cur: Vector3 = cur_t.cross(u_cur).normalized()
		frames_u.append(u_cur)
		frames_v.append(v_cur)

	# Expand ring list with smooth hemispherical end-caps
	var ring_centers: Array[Vector3] = []
	var ring_u: Array[Vector3] = []
	var ring_v: Array[Vector3] = []
	var ring_rad: Array[float] = []
	var ring_cap_n: Array[Vector3] = []
	var ring_cap_blend: Array[float] = []

	var start_t: Vector3 = tangents[0]
	var start_r: float = sample_r[0]
	for ci in range(cap_rings, 0, -1):
		var frac: float = float(ci) / float(cap_rings)
		var theta: float = frac * (PI * 0.5)
		ring_centers.append(sample_pts[0] - start_t * (sin(theta) * start_r))
		ring_u.append(frames_u[0])
		ring_v.append(frames_v[0])
		ring_rad.append(maxf(0.0005, cos(theta) * start_r))
		ring_cap_n.append(-start_t)
		ring_cap_blend.append(sin(theta))

	for i in range(m):
		ring_centers.append(sample_pts[i])
		ring_u.append(frames_u[i])
		ring_v.append(frames_v[i])
		ring_rad.append(sample_r[i])
		ring_cap_n.append(Vector3.ZERO)
		ring_cap_blend.append(0.0)

	var end_t: Vector3 = tangents[m - 1]
	var end_r: float = sample_r[m - 1]
	for ci in range(1, cap_rings + 1):
		var frac: float = float(ci) / float(cap_rings)
		var theta: float = frac * (PI * 0.5)
		ring_centers.append(sample_pts[m - 1] + end_t * (sin(theta) * end_r))
		ring_u.append(frames_u[m - 1])
		ring_v.append(frames_v[m - 1])
		ring_rad.append(maxf(0.0005, cos(theta) * end_r))
		ring_cap_n.append(end_t)
		ring_cap_blend.append(sin(theta))

	var n_rings: int = ring_centers.size()
	var verts := PackedVector3Array()
	var norms := PackedVector3Array()
	var indices := PackedInt32Array()
	var stride: int = radial_seg + 1

	for ri in range(n_rings):
		var c: Vector3 = ring_centers[ri]
		var ru: Vector3 = ring_u[ri]
		var rv: Vector3 = ring_v[ri]
		var rad: float = ring_rad[ri]
		var cap_n: Vector3 = ring_cap_n[ri]
		var cb: float = ring_cap_blend[ri]
		for si in range(stride):
			var phi: float = (float(si) / float(radial_seg)) * TAU
			var radial_dir: Vector3 = ru * cos(phi) + rv * sin(phi)
			verts.append(c + radial_dir * rad)
			var nrm: Vector3 = (radial_dir * (1.0 - cb) + cap_n * cb).normalized()
			norms.append(nrm)

	for ri in range(n_rings - 1):
		var row0: int = ri * stride
		var row1: int = (ri + 1) * stride
		for si in range(radial_seg):
			var a: int = row0 + si
			var b: int = row0 + si + 1
			var c_idx: int = row1 + si
			var d: int = row1 + si + 1
			indices.append(a)
			indices.append(c_idx)
			indices.append(b)
			indices.append(b)
			indices.append(c_idx)
			indices.append(d)

	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = norms
	arrays[Mesh.ARRAY_INDEX] = indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	if not cache_key.is_empty():
		_organic_cache[cache_key] = mesh
	return mesh

static func _add_spline_tube(
	parent: Node3D,
	cache_key: String,
	ctrl_pts: Array[Vector3],
	ctrl_radii: Array[float],
	mat: Material,
	radial_seg: int = 20,
	sub_per_seg: int = 6
) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = _make_spline_tube_mesh(cache_key, ctrl_pts, ctrl_radii, radial_seg, sub_per_seg)
	mi.material_override = mat
	parent.add_child(mi)
	return mi

## Generates a smooth elliptical lofted organic solid (e.g., seamless torso+pelvis+neck, sculpted snout, curved ears, tapered limbs).
## Each entry in `slices` is [center: Vector3, rx: float, rz: float] stacked along the loft axis (default Y; set `along_z = true` for snouts).
static func _make_organic_loft_mesh(
	cache_key: String,
	slices: Array,
	radial_seg: int = 24,
	along_z: bool = false,
	cap_bottom: bool = true,
	cap_top: bool = true
) -> ArrayMesh:
	if not cache_key.is_empty() and _organic_cache.has(cache_key):
		return _organic_cache[cache_key]

	var expanded: Array = []
	var n_in: int = slices.size()
	if cap_bottom and n_in >= 2:
		var s0: Array = slices[0]
		var p0: Vector3 = s0[0]
		var rx0: float = float(s0[1])
		var rz0: float = float(s0[2])
		var step_dir: Vector3 = (slices[1][0] - p0).normalized()
		var cap_d: float = minf(rx0, rz0) * 0.45
		expanded.append([p0 - step_dir * cap_d, 0.001, 0.001])
		expanded.append([p0 - step_dir * (cap_d * 0.48), rx0 * 0.72, rz0 * 0.72])
	for s in slices:
		expanded.append(s)
	if cap_top and n_in >= 2:
		var sn: Array = slices[n_in - 1]
		var pn: Vector3 = sn[0]
		var rxn: float = float(sn[1])
		var rzn: float = float(sn[2])
		var step_dir_t: Vector3 = (pn - slices[n_in - 2][0]).normalized()
		var cap_dt: float = minf(rxn, rzn) * 0.45
		expanded.append([pn + step_dir_t * (cap_dt * 0.48), rxn * 0.72, rzn * 0.72])
		expanded.append([pn + step_dir_t * cap_dt, 0.001, 0.001])

	var n_rings: int = expanded.size()
	var flip_winding: bool = false
	if n_rings >= 2:
		var span_vec: Vector3 = expanded[n_rings - 1][0] - expanded[0][0]
		if along_z:
			flip_winding = (span_vec.z < 0.0)
		else:
			flip_winding = (span_vec.y < 0.0)
	var stride: int = radial_seg + 1
	var verts := PackedVector3Array()
	verts.resize(n_rings * stride)
	var norms := PackedVector3Array()
	norms.resize(n_rings * stride)

	for ri in range(n_rings):
		var sl: Array = expanded[ri]
		var center: Vector3 = sl[0]
		var rx: float = float(sl[1])
		var rz: float = float(sl[2])
		for si in range(stride):
			var phi: float = (float(si) / float(radial_seg)) * TAU
			var cp: float = cos(phi)
			var sp: float = sin(phi)
			var offset: Vector3
			if along_z:
				offset = Vector3(cp * rx, sp * rz, 0.0)
			else:
				offset = Vector3(cp * rx, 0.0, sp * rz)
			verts[ri * stride + si] = center + offset
			norms[ri * stride + si] = Vector3.ZERO

	var use_acb: bool = (along_z and not flip_winding) or ((not along_z) and flip_winding)
	var indices := PackedInt32Array()
	for ri in range(n_rings - 1):
		var row0: int = ri * stride
		var row1: int = (ri + 1) * stride
		for si in range(radial_seg):
			var a: int = row0 + si
			var b: int = row0 + si + 1
			var c_idx: int = row1 + si
			var d: int = row1 + si + 1
			var p_a: Vector3 = verts[a]
			var p_b: Vector3 = verts[b]
			var p_c: Vector3 = verts[c_idx]
			var p_d: Vector3 = verts[d]
			if use_acb:
				indices.append(a)
				indices.append(c_idx)
				indices.append(b)
				indices.append(b)
				indices.append(c_idx)
				indices.append(d)
				var fn1: Vector3 = (p_b - p_a).cross(p_c - p_a)
				norms[a] += fn1
				norms[c_idx] += fn1
				norms[b] += fn1
				var fn2: Vector3 = (p_d - p_b).cross(p_c - p_b)
				norms[b] += fn2
				norms[c_idx] += fn2
				norms[d] += fn2
			else:
				indices.append(a)
				indices.append(b)
				indices.append(c_idx)
				indices.append(b)
				indices.append(d)
				indices.append(c_idx)
				var fn1: Vector3 = (p_c - p_a).cross(p_b - p_a)
				norms[a] += fn1
				norms[b] += fn1
				norms[c_idx] += fn1
				var fn2: Vector3 = (p_c - p_b).cross(p_d - p_b)
				norms[b] += fn2
				norms[d] += fn2
				norms[c_idx] += fn2

	# Stitch seam normals between si=0 and si=radial_seg so lighting wraps 360 deg seamlessly
	for ri in range(n_rings):
		var i0: int = ri * stride
		var i1: int = ri * stride + radial_seg
		var avg: Vector3 = (norms[i0] + norms[i1])
		norms[i0] = avg
		norms[i1] = avg

	for i in range(norms.size()):
		var n: Vector3 = norms[i]
		norms[i] = n.normalized() if n.length_squared() > 1e-10 else Vector3.UP

	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = norms
	arrays[Mesh.ARRAY_INDEX] = indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	if not cache_key.is_empty():
		_organic_cache[cache_key] = mesh
	return mesh

static func _add_organic_loft(
	parent: Node3D,
	cache_key: String,
	slices: Array,
	mat: Material,
	pos: Vector3 = Vector3.ZERO,
	rot: Vector3 = Vector3.ZERO,
	radial_seg: int = 24,
	along_z: bool = false,
	cap_bottom: bool = true,
	cap_top: bool = true
) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = _make_organic_loft_mesh(cache_key, slices, radial_seg, along_z, cap_bottom, cap_top)
	mi.material_override = mat
	mi.position = pos
	mi.rotation = rot
	parent.add_child(mi)
	return mi

## Builds an anatomical 5-finger hand (palm + thumb + 4 individually articulated fingers).
## `side`: 1.0 for Right hand, -1.0 for Left hand.
## `pose`: "grip" (pistol/rifle grip with trigger index finger), "cradle" (support hand under forend), "open" (guard/knife/pin pull).
static func _build_five_finger_hand(
	parent: Node3D,
	hand_name: String,
	pos: Vector3,
	rot: Vector3,
	side: float,
	pose: String,
	palm_mat: Material,
	_finger_mat: Material,
	_knuckle_mat: Material,
	scale_val: float = 1.0
) -> Node3D:
	var hand := Node3D.new()
	hand.name = hand_name
	hand.position = pos
	hand.rotation = rot
	hand.scale = Vector3.ONE * scale_val
	parent.add_child(hand)

	# Lòng bàn tay (bỏ tấm ốp đốt tay rời để mu bàn tay liền mạch)
	_add_rbox(hand, 0.068, 0.026, 0.076, Vector3(0.0, 0.0, -0.024), palm_mat, Vector3.ZERO, 0.42)

	# 4 individual fingers: index, middle, ring, pinky (ordered from inner thumb side outward)
	var f_lengths: Array[float] = [0.056, 0.062, 0.057, 0.045]
	var f_radii: Array[float] = [0.0082, 0.0084, 0.0079, 0.0069]
	var f_offsets_x: Array[float] = [-0.024 * side, -0.008 * side, 0.008 * side, 0.023 * side]

	for i in range(4):
		var fn := Node3D.new()
		fn.name = "Finger_%d" % i
		var fx: float = f_offsets_x[i]
		var fl: float = f_lengths[i]
		var fr: float = f_radii[i]
		fn.position = Vector3(fx, 0.002, -0.058)
		hand.add_child(fn)

		var curl_base: float = 0.65
		var curl_tip: float = 0.85
		if pose == "grip":
			if i == 0:
				# Index finger extended forward onto trigger
				curl_base = 0.22
				curl_tip = 0.42
			else:
				curl_base = 0.88 + float(i) * 0.08
				curl_tip = 1.05
		elif pose == "cradle":
			# Curled upward/inward to hug handguard barrel cleanly
			curl_base = -0.22 - float(i) * 0.04
			curl_tip = -0.30
		elif pose == "support":
			# Natural palm-up cradle under rifle handguard (curls firmly toward palm)
			curl_base = 0.56 + float(i) * 0.06
			curl_tip = 0.68
		elif pose == "open":
			curl_base = 0.28 + float(i) * 0.07
			curl_tip = 0.36

		# Một ống cong liền mạch từ trong lòng bàn tay tới đầu ngón (hông lộ khớp nối).
		var seg1_dir := Vector3(0.0, -sin(curl_base), -cos(curl_base))
		var p1: Vector3 = seg1_dir * (fl * 0.56)
		var total_ang: float = curl_base + curl_tip
		var p2: Vector3 = p1 + Vector3(0.0, -sin(total_ang), -cos(total_ang)) * (fl * 0.48)
		_add_finger_tube(fn, "fing|%s|%d" % [pose, i], [Vector3(0.0, 0.0, 0.016), Vector3.ZERO, p1, p2], [fr, fr, fr * 0.92, fr * 0.8], palm_mat)

	# Opposable Thumb (2 phalanges)
	var thumb := Node3D.new()
	thumb.name = "Thumb"
	thumb.position = Vector3(-0.032 * side, -0.002, -0.022)
	hand.add_child(thumb)
	var t_p1 := Vector3(-0.020 * side, -0.006 if pose == "grip" else (0.002 if pose == "open" else 0.012), -0.024)
	var t_p2 := t_p1 + Vector3(-0.008 * side, -0.004 if pose == "grip" else (-0.006 if pose == "open" else 0.014), -0.026)
	_add_finger_tube(thumb, "thumb|%s|%d" % [pose, int(side)], [Vector3(0.016 * side, 0.0, 0.010), Vector3.ZERO, t_p1, t_p2], [0.0098, 0.0096, 0.0088, 0.0076], palm_mat)

	return hand

## Ngón tay = 1 ống spline; lưu điểm điều khiển để bộ chống xuyên súng đo va chạm.
static func _add_finger_tube(parent: Node3D, key: String, pts: Array[Vector3], radii: Array[float], mat: Material) -> MeshInstance3D:
	var mi := _add_spline_tube(parent, key, pts, radii, mat, 10, 5)
	mi.set_meta("solver_pts", pts)
	mi.set_meta("solver_r", radii[1])
	return mi

## Builds a complete First-Person forearm + wrist + 5-finger hand anchored cleanly into camera space.
static func _add_fp_arm_and_hand(
	root: Node3D,
	arm_name: String,
	elbow_pos: Vector3,
	wrist_pos: Vector3,
	hand_rot: Vector3,
	side: float,
	pose: String,
	mats: Dictionary
) -> Node3D:
	var arm_root := Node3D.new()
	arm_root.name = arm_name
	root.add_child(arm_root)

	# Cẳng tay là 1 ống thon liền mạch, đầu ống cắm sâu vào lòng bàn tay (hông còn khối cổ tay rời).
	var into_palm: Vector3 = wrist_pos + Basis.from_euler(hand_rot) * Vector3(0.0, 0.0, -0.024)
	var arm_pts: Array[Vector3] = [elbow_pos, elbow_pos.lerp(wrist_pos, 0.5), elbow_pos.lerp(wrist_pos, 0.86), wrist_pos, into_palm]
	var arm_r: Array[float] = [0.044, 0.042, 0.034, 0.022, 0.014]
	_add_spline_tube(arm_root, "", arm_pts, arm_r, mats["fp_sleeve"], 18, 6)

	var hand := _build_five_finger_hand(
		arm_root,
		"Hand_" + ("R" if side > 0.0 else "L"),
		wrist_pos,
		hand_rot,
		side,
		pose,
		mats["fp_glove"],
		mats["fp_finger_tip"],
		mats["glove_knuckle"],
		1.06
	)
	return hand

static func build_view_model(weapon_id: String, team: GameTypes.Team = GameTypes.Team.CT) -> Dictionary:
	var mats := _get_mats()
	apply_viewmodel_team_theme(team)
	var root := Node3D.new()
	root.name = "VM_" + weapon_id
	var muzzle := Node3D.new()
	muzzle.name = "MuzzlePoint"
	muzzle.position = Vector3(0.0, 0.04, -0.78)
	root.add_child(muzzle)

	var slide_or_bolt: Node3D = null
	var right_hand: Node3D = null
	var left_hand: Node3D = null

	var wg: Dictionary = water_gun_mats("fp")
	var solver_gun: Node3D = null
	if weapon_id in GUN_GLB_IDS:
		var built: Dictionary = build_gun_visual(root, weapon_id, wg)
		slide_or_bolt = built["slide"]
		muzzle.position = built["muzzle"]
		if built["from_glb"]:
			root.set_meta("gun_from_glb", true)
			# Bộ giải ngón tay cần hình khối gốc (capsule/cylinder...) nên dựng tạm bản code để đo.
			solver_gun = Node3D.new()
			root.add_child(solver_gun)
			_build_water_gun(solver_gun, weapon_id, wg)
	if weapon_id == "ak47" or weapon_id == "m4a1s":
		right_hand = _add_fp_arm_and_hand(root, "RightArm", Vector3(0.15, -0.20, 0.32), Vector3(0.024, -0.076, 0.075), Vector3(0.18, 0.12, -1.25), 1.0, "grip", mats)
		left_hand = _add_fp_arm_and_hand(root, "LeftArm", Vector3(-0.34, -0.22, 0.06), Vector3(-0.026, -0.044, -0.25), Vector3(0.12, -0.36, 0.42), -1.0, "cradle", mats)
	elif weapon_id == "awp":
		right_hand = _add_fp_arm_and_hand(root, "RightArm", Vector3(0.16, -0.20, 0.34), Vector3(0.028, -0.064, 0.095), Vector3(0.15, 0.12, -1.25), 1.0, "grip", mats)
		left_hand = _add_fp_arm_and_hand(root, "LeftArm", Vector3(-0.35, -0.23, 0.05), Vector3(-0.028, -0.052, -0.23), Vector3(0.10, -0.35, 0.42), -1.0, "cradle", mats)
	elif weapon_id == "p90":
		right_hand = _add_fp_arm_and_hand(root, "RightArm", Vector3(0.15, -0.19, 0.30), Vector3(0.024, -0.068, 0.05), Vector3(0.16, 0.10, -1.25), 1.0, "grip", mats)
		left_hand = _add_fp_arm_and_hand(root, "LeftArm", Vector3(-0.32, -0.21, 0.06), Vector3(-0.032, -0.052, -0.19), Vector3(0.12, -0.38, 0.46), -1.0, "cradle", mats)
	elif weapon_id == "nova":
		right_hand = _add_fp_arm_and_hand(root, "RightArm", Vector3(0.16, -0.20, 0.33), Vector3(0.024, -0.068, 0.09), Vector3(0.16, 0.12, -1.25), 1.0, "grip", mats)
		left_hand = _add_fp_arm_and_hand(root, "LeftArm", Vector3(-0.35, -0.22, 0.05), Vector3(-0.030, -0.052, -0.29), Vector3(0.10, -0.34, 0.44), -1.0, "cradle", mats)
	elif weapon_id == "deagle":
		right_hand = _add_fp_arm_and_hand(root, "RightArm", Vector3(0.16, -0.20, 0.27), Vector3(0.022, -0.058, 0.026), Vector3(0.14, 0.10, -1.28), 1.0, "grip", mats)
		left_hand = _add_fp_arm_and_hand(root, "LeftArm", Vector3(-0.26, -0.22, 0.24), Vector3(-0.026, -0.064, 0.018), Vector3(0.16, -0.22, 1.18), -1.0, "grip", mats)
	elif weapon_id == "usps":
		right_hand = _add_fp_arm_and_hand(root, "RightArm", Vector3(0.16, -0.20, 0.27), Vector3(0.020, -0.054, 0.024), Vector3(0.14, 0.10, -1.28), 1.0, "grip", mats)
		left_hand = _add_fp_arm_and_hand(root, "LeftArm", Vector3(-0.26, -0.22, 0.24), Vector3(-0.024, -0.060, 0.016), Vector3(0.16, -0.22, 1.18), -1.0, "grip", mats)
	else:
		_build_bubble_item(root, weapon_id, Vector3(0, 0.012, -0.10), 0.048)
		right_hand = _add_fp_arm_and_hand(root, "RightArm", Vector3(0.16, -0.20, 0.22), Vector3(0.036, -0.024, -0.045), Vector3(0.18, 0.18, -1.25), 1.0, "grip", mats)
		left_hand = _add_fp_arm_and_hand(root, "LeftArm", Vector3(-0.34, -0.19, 0.14), Vector3(-0.095, 0.040, -0.065), Vector3(0.10, -0.58, 0.92), -1.0, "open", mats)
		muzzle.position = Vector3(0.0, 0.02, -0.22)

	_resolve_finger_clipping(root, left_hand, solver_gun)
	if solver_gun != null:
		root.remove_child(solver_gun)
		solver_gun.free()
	_set_shadow_mode(root, GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
	merge_static_meshes(root, [slide_or_bolt])

	return {
		"root": root,
		"muzzle_point": muzzle,
		"slide_or_bolt": slide_or_bolt,
		"right_hand": right_hand,
		"left_hand": left_hand,
	}

## Tay trái: dời cả cánh tay ra khỏi thân súng, rồi xoay từng ngón (quanh trục gập)
## tới góc gần nhất không đâm xuyên súng.
static func _resolve_finger_clipping(root: Node3D, hand: Node3D, solid_src = null) -> void:
	if hand == null:
		return
	var solids: Array = _gun_solids(root, solid_src)
	var arm: Node3D = hand.get_parent()
	var arm_base: Vector3 = arm.position
	var dirs: Array = [Vector3.DOWN, Vector3(0.7, -0.7, 0.0), Vector3(-0.7, -0.7, 0.0), Vector3.RIGHT, Vector3.LEFT]
	var best_off := Vector3.ZERO
	var best_score: int = _hand_hits(root, hand, solids)
	for step in range(1, 11):
		if best_score == 0:
			break
		for d in dirs:
			arm.position = arm_base + (d as Vector3) * (0.004 * step)
			var sc: int = _hand_hits(root, hand, solids)
			if sc < best_score:
				best_score = sc
				best_off = arm.position - arm_base
	arm.position = arm_base + best_off
	for fn in hand.get_children():
		if not (fn.name.begins_with("Finger_") or fn.name == "Thumb"):
			continue
		var base: Vector3 = fn.rotation
		var best: Vector3 = base
		var best_hits: int = _finger_hits(root, fn, solids)
		var axes: Array = [Vector3.RIGHT, Vector3.UP] if fn.name == "Thumb" else [Vector3.RIGHT]
		for step in range(1, 8):
			if best_hits == 0:
				break
			for sgn in [1.0, -1.0]:
				for ax in axes:
					fn.rotation = base + (ax as Vector3) * (0.1 * step * sgn)
					var hits: int = _finger_hits(root, fn, solids)
					if hits < best_hits:
						best_hits = hits
						best = fn.rotation
		fn.rotation = best

static func _gun_solids(root: Node3D, src = null) -> Array:
	var solids: Array = []
	var mis: Array = []
	for n in (src if src is Array else [src if src != null else root]):
		mis.append_array((n as Node).find_children("*", "MeshInstance3D", true, false))
	for mi in mis:
		if _has_ancestor_named(mi, root, ["RightArm", "LeftArm"]) or mi.mesh is TorusMesh:
			continue
		solids.append([_xform_in(root, mi).affine_inverse(), mi.mesh])
	return solids

## Điểm va chạm của lòng bàn tay (nhân 3) cộng các ngón ở tư thế gốc.
static func _hand_hits(root: Node3D, hand: Node3D, solids: Array) -> int:
	var hits: int = 0
	var hx: Transform3D = _xform_in(root, hand)
	for cx in [-0.03, 0.0, 0.03]:
		for cz in [-0.06, -0.024, 0.012]:
			var p: Vector3 = hx * Vector3(cx, 0.0, cz)
			for sd in solids:
				if _point_in_solid((sd[0] as Transform3D) * p, sd[1], 0.012):
					hits += 3
					break
	for fn in hand.get_children():
		if fn.name.begins_with("Finger_") or fn.name == "Thumb":
			hits += _finger_hits(root, fn, solids)
	return hits

static func _finger_hits(root: Node3D, finger: Node3D, solids: Array) -> int:
	var hits: int = 0
	for seg in finger.get_children():
		if not (seg is MeshInstance3D and seg.has_meta("solver_pts")):
			continue
		var pts: Array = seg.get_meta("solver_pts")
		var margin: float = float(seg.get_meta("solver_r")) * 0.5
		var xf: Transform3D = _xform_in(root, seg)
		# Bỏ đoạn đầu (nằm trong lòng bàn tay), lấy mẫu dọc phần ngón lộ ra.
		for j in range(1, pts.size() - 1):
			for k in range(5):
				if j > 1 and k == 0:
					continue
				var p: Vector3 = xf * (pts[j] as Vector3).lerp(pts[j + 1], float(k) / 4.0)
				for sd in solids:
					if _point_in_solid((sd[0] as Transform3D) * p, sd[1], margin):
						hits += 1
						break
	return hits

static func _point_in_solid(lp: Vector3, mesh: Mesh, margin: float) -> bool:
	if mesh is CapsuleMesh:
		var half: float = maxf(0.0, mesh.height * 0.5 - mesh.radius)
		return Vector3(0.0, clampf(lp.y, -half, half), 0.0).distance_to(lp) < mesh.radius + margin
	if mesh is CylinderMesh:
		var h: float = mesh.height
		if absf(lp.y) > h * 0.5 + margin:
			return false
		var r: float = lerpf(mesh.bottom_radius, mesh.top_radius, clampf(lp.y / h + 0.5, 0.0, 1.0))
		return Vector2(lp.x, lp.z).length() < r + margin
	if mesh is SphereMesh:
		return lp.length() < mesh.radius + margin
	return mesh.get_aabb().grow(margin).has_point(lp)

static func _xform_in(root: Node, node: Node3D) -> Transform3D:
	var t: Transform3D = node.transform
	var n: Node = node.get_parent()
	while n != null and n != root:
		t = (n as Node3D).transform * t
		n = n.get_parent()
	return t

static func _has_ancestor_named(node: Node, root: Node, names: Array) -> bool:
	var n: Node = node
	while n != null and n != root:
		if String(n.name) in names:
			return true
		n = n.get_parent()
	return false

## Gộp các MeshInstance3D tĩnh cùng material và cùng chế độ bóng thành 1 mesh để giảm draw call.
## Bỏ qua mesh trong suốt, mesh có node con và các node trong `exclude` (kèm con của chúng).
## auto_shadow: tắt đổ bóng cho sàn (PlaneMesh), vật nằm sát đất và vật nhỏ.
static var merge_enabled: bool = true

static func merge_static_meshes(root: Node3D, exclude: Array = [], auto_shadow: bool = false) -> int:
	if not merge_enabled:
		return 0
	var groups: Dictionary = {}
	var originals: Array[MeshInstance3D] = []
	_collect_mergeable(root, Transform3D.IDENTITY, exclude, auto_shadow, groups, originals)
	for key in groups.keys():
		var g: Dictionary = groups[key]
		var st := SurfaceTool.new()
		for item in g["items"]:
			st.append_from(item[0], item[1], item[2])
		var merged := MeshInstance3D.new()
		merged.name = "Merged"
		merged.mesh = st.commit()
		merged.material_override = g["mat"]
		merged.cast_shadow = g["shadow"]
		root.add_child(merged)
	for mi in originals:
		mi.get_parent().remove_child(mi)
		mi.free()
	return groups.size()

static func _collect_mergeable(node: Node, xf: Transform3D, exclude: Array, auto_shadow: bool, groups: Dictionary, originals: Array[MeshInstance3D]) -> void:
	for child in node.get_children():
		if not (child is Node3D) or child in exclude or not (child as Node3D).visible:
			continue
		var c3: Node3D = child
		var cxf: Transform3D = xf * c3.transform
		if c3 is MeshInstance3D and c3.get_child_count() == 0 and _is_mergeable(c3):
			var mi: MeshInstance3D = c3
			var shadow: int = mi.cast_shadow
			if auto_shadow and shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
				var box: AABB = cxf * mi.get_aabb()
				if mi.mesh is PlaneMesh or maxf(box.size.x, maxf(box.size.y, box.size.z)) < 0.6 or (box.size.y < 0.15 and box.position.y < 0.3):
					shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			for s in range(mi.mesh.get_surface_count()):
				var mat: Material = mi.get_active_material(s)
				var key := "%d|%d" % [mat.get_instance_id(), shadow]
				if not groups.has(key):
					groups[key] = {"mat": mat, "shadow": shadow, "items": []}
				groups[key]["items"].append([mi.mesh, s, cxf])
			originals.append(mi)
		else:
			_collect_mergeable(c3, cxf, exclude, auto_shadow, groups, originals)

static func _is_mergeable(mi: MeshInstance3D) -> bool:
	if mi.mesh == null or mi.skin != null or mi.material_overlay != null or mi.has_meta("no_merge"):
		return false
	for s in range(mi.mesh.get_surface_count()):
		var mat: Material = mi.get_active_material(s)
		if not (mat is BaseMaterial3D) or (mat as BaseMaterial3D).transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
			return false
	return true

static func _set_shadow_mode(node: Node, mode: GeometryInstance3D.ShadowCastingSetting) -> void:
	if node is GeometryInstance3D:
		node.cast_shadow = mode
	for child in node.get_children():
		_set_shadow_mode(child, mode)

## Helper: builds a right-handed orthonormal Basis where -Z aligns with `finger_dir` and +Y aligns with `back_dir`.
static func _hand_basis(finger_dir: Vector3, back_dir: Vector3) -> Basis:
	var z_axis: Vector3 = -finger_dir.normalized()
	var y_approx: Vector3 = back_dir.normalized()
	var x_axis: Vector3 = y_approx.cross(z_axis)
	if x_axis.length_squared() < 1e-6:
		x_axis = Vector3.UP.cross(z_axis)
	x_axis = x_axis.normalized()
	var y_axis: Vector3 = z_axis.cross(x_axis).normalized()
	return Basis(x_axis, y_axis, z_axis)

## Builds a sculpted seamless leg with an organic overlapping knee contour (no ball-joint seams) & sleek tactical shoe.
const KNEE_RX := 0.080
const KNEE_RZ := 0.084
static func _build_articulated_leg(
	leg: Node3D,
	pants_mat: Material,
	_knee_pad_mat: Material,
	shoe_upper_mat: Material,
	shoe_sole_mat: Material,
	shoe_accent_mat: Material,
	forward_sign: float = 1.0
) -> Node3D:
	var f_tag: String = "p" if forward_sign >= 0.0 else "n"
	# Seamless tapered athletic thigh flowing smoothly from hip socket into rounded knee blend
	# Đùi và bắp chân gặp nhau đúng 1 vòng chung ở khớp gối (không nắp, cùng bán kính) -> liền 1 ống,
	# trọng số skin mềm ở khớp làm chỗ gập uốn cong thay vì gãy khúc.
	var thigh_slices: Array = [
		[Vector3(0.0, -0.41, 0.0), KNEE_RX, KNEE_RZ],
		[Vector3(0.0, -0.33, 0.006 * forward_sign), 0.087, 0.091],
		[Vector3(0.0, -0.20, 0.005 * forward_sign), 0.096, 0.100],
		[Vector3(0.0, -0.04, 0.0), 0.106, 0.108],
		[Vector3(0.0, 0.05, 0.0), 0.102, 0.104],
	]
	_add_organic_loft(leg, "thigh_" + f_tag, thigh_slices, pants_mat, Vector3.ZERO, Vector3.ZERO, 20, false, false, true)

	# Articulated Knee Pivot nested cleanly inside the thigh's rounded lower blend (zero gap when bending!)
	var knee := Node3D.new()
	knee.name = "KneePivot"
	knee.position = Vector3(0.0, -0.41, 0.0)
	leg.add_child(knee)

	# Seamless sculpted calf (rounded overlapping upper dome in same pants_mat -> muscular calf -> sleek ankle)
	var calf_slices: Array = [
		[Vector3(0.0, -0.36, -0.006 * forward_sign), 0.064, 0.068],
		[Vector3(0.0, -0.24, -0.014 * forward_sign), 0.074, 0.080],
		[Vector3(0.0, -0.11, -0.008 * forward_sign), 0.082, 0.086],
		[Vector3(0.0, 0.0, 0.0), KNEE_RX, KNEE_RZ],
	]
	_add_organic_loft(knee, "calf_" + f_tag, calf_slices, pants_mat, Vector3.ZERO, Vector3.ZERO, 20, false, true, false)

	# Detailed Tactical Shoe / Sneaker flowing smoothly out of the ankle cuff
	var shoe := Node3D.new()
	shoe.name = "Shoe"
	shoe.position = Vector3(0.0, -0.37, 0.0)
	knee.add_child(shoe)
	# Smooth contoured ankle collar blending into upper
	var collar_slices: Array = [
		[Vector3(0.0, -0.025, 0.002 * forward_sign), 0.076, 0.086],
		[Vector3(0.0, 0.025, -0.005 * forward_sign), 0.078, 0.084],
		[Vector3(0.0, 0.050, -0.006 * forward_sign), 0.077, 0.082],
	]
	_add_organic_loft(shoe, "shoe_collar_" + f_tag, collar_slices, shoe_upper_mat, Vector3.ZERO, Vector3.ZERO, 18)
	# Sleek aerodynamic shoe upper & rounded toe box
	var shoe_upper_slices: Array = [
		[Vector3(0.0, -0.032, -0.090 * forward_sign), 0.062, 0.044],
		[Vector3(0.0, -0.026, 0.010 * forward_sign), 0.074, 0.052],
		[Vector3(0.0, -0.034, 0.115 * forward_sign), 0.070, 0.042],
		[Vector3(0.0, -0.042, 0.195 * forward_sign), 0.052, 0.028],
	]
	_add_organic_loft(shoe, "shoe_upper_" + f_tag, shoe_upper_slices, shoe_upper_mat, Vector3.ZERO, Vector3.ZERO, 18, true)
	# Đế cao su ôm theo dáng giày (không còn tấm phẳng thò ra)
	var sole_slices: Array = [
		[Vector3(0.0, -0.064, -0.098 * forward_sign), 0.060, 0.020],
		[Vector3(0.0, -0.066, 0.010 * forward_sign), 0.078, 0.022],
		[Vector3(0.0, -0.066, 0.115 * forward_sign), 0.074, 0.022],
		[Vector3(0.0, -0.062, 0.200 * forward_sign), 0.054, 0.018],
	]
	_add_organic_loft(shoe, "shoe_sole_" + f_tag, sole_slices, shoe_sole_mat, Vector3.ZERO, Vector3.ZERO, 18, true)
	# Contoured tongue accent
	_add_rbox(shoe, 0.062, 0.026, 0.080, Vector3(0.0, 0.016, 0.048 * forward_sign), shoe_accent_mat, Vector3(-0.34 * forward_sign, 0.0, 0.0), 0.44)

	return knee

## Builds the smooth, sculpted Dog (CT Police) or Cat (T Robber) head with organic curved ears, seamless snout/cheeks & visor.
static func _build_species_head(
	head_group: Node3D,
	team: GameTypes.Team,
	helmet_mat: Material,
	visor_mat: Material,
	mats: Dictionary,
	forward_sign: float = 1.0
) -> MeshInstance3D:
	var f_tag: String = "p" if forward_sign >= 0.0 else "n"
	var visor_mesh: MeshInstance3D
	if team == GameTypes.Team.CT:
		# === POLICE DOG (K9 Tactical — Smooth Sculpted Canine Head) ===
		# High-res sculpted skull & organic cheek-jaw contour
		_add_sphere(head_group, 0.148, Vector3(0.0, 0.006, -0.005 * forward_sign), mats["dog_fur"], Vector3(0.98, 1.03, 1.06), 32, 18)
		var dog_cheek_slices: Array = [
			[Vector3(0.0, -0.100, 0.030 * forward_sign), 0.094, 0.096],
			[Vector3(0.0, -0.050, 0.042 * forward_sign), 0.150, 0.140],
			[Vector3(0.0, 0.000, 0.030 * forward_sign), 0.118, 0.116],
		]
		_add_organic_loft(head_group, "dog_cheek_" + f_tag, dog_cheek_slices, mats["dog_fur_light"], Vector3.ZERO, Vector3.ZERO, 32)

		# ONE continuous organic lofted canine muzzle/snout flowing seamlessly from face to nose tip
		var snout_slices: Array = [
			[Vector3(0.0, -0.030, 0.045 * forward_sign), 0.088, 0.068],
			[Vector3(0.0, -0.036, 0.105 * forward_sign), 0.066, 0.054],
			[Vector3(0.0, -0.038, 0.165 * forward_sign), 0.052, 0.044],
			[Vector3(0.0, -0.034, 0.212 * forward_sign), 0.038, 0.032],
		]
		_add_organic_loft(head_group, "dog_snout_" + f_tag, snout_slices, mats["dog_fur_light"], Vector3.ZERO, Vector3.ZERO, 22, true)
		# Dark sculpted nose bridge ridge blended along top of muzzle
		var bridge_slices: Array = [
			[Vector3(0.0, 0.004, 0.065 * forward_sign), 0.044, 0.022],
			[Vector3(0.0, -0.004, 0.135 * forward_sign), 0.034, 0.018],
			[Vector3(0.0, -0.014, 0.195 * forward_sign), 0.026, 0.016],
		]
		_add_organic_loft(head_group, "dog_bridge_" + f_tag, bridge_slices, mats["dog_fur_dark"], Vector3.ZERO, Vector3.ZERO, 16, true)
		# Smooth tucked lower jaw & glossy rounded canine nose pad
		var jaw_slices: Array = [
			[Vector3(0.0, -0.084, 0.060 * forward_sign), 0.060, 0.032],
			[Vector3(0.0, -0.086, 0.135 * forward_sign), 0.044, 0.026],
			[Vector3(0.0, -0.078, 0.185 * forward_sign), 0.030, 0.018],
		]
		_add_organic_loft(head_group, "dog_jaw_" + f_tag, jaw_slices, mats["dog_fur_dark"], Vector3.ZERO, Vector3.ZERO, 16, true)
		_add_sphere(head_group, 0.031, Vector3(0.0, -0.024, 0.228 * forward_sign), mats["dog_nose"], Vector3(1.18, 0.84, 0.82), 18, 10)

		# Two smoothly sculpted upright K9 German Shepherd ears (organic cupped profile, 18 segments)
		var dog_ear_outer: Array = [
			[Vector3(0.0, -0.015, 0.0), 0.052, 0.036],
			[Vector3(0.0, 0.045, 0.004 * forward_sign), 0.046, 0.028],
			[Vector3(0.0, 0.108, 0.008 * forward_sign), 0.030, 0.018],
			[Vector3(0.0, 0.155, 0.010 * forward_sign), 0.012, 0.009],
		]
		var dog_ear_inner: Array = [
			[Vector3(0.0, 0.002, 0.026 * forward_sign), 0.034, 0.016],
			[Vector3(0.0, 0.052, 0.024 * forward_sign), 0.028, 0.012],
			[Vector3(0.0, 0.105, 0.020 * forward_sign), 0.016, 0.008],
			[Vector3(0.0, 0.136, 0.015 * forward_sign), 0.006, 0.004],
		]
		for sx in [-1.0, 1.0]:
			var ear := Node3D.new()
			ear.name = "DogEar_" + ("L" if sx * forward_sign > 0.0 else "R")
			ear.position = Vector3(sx * 0.094, 0.112, -0.012 * forward_sign)
			ear.rotation = Vector3(0.14 * forward_sign, sx * 0.16, -sx * 0.20)
			head_group.add_child(ear)
			_add_organic_loft(ear, "dog_ear_out_" + f_tag, dog_ear_outer, mats["dog_fur_dark"], Vector3.ZERO, Vector3.ZERO, 18)
			_add_organic_loft(ear, "dog_ear_in_" + f_tag, dog_ear_inner, mats["dog_ear_inner"], Vector3.ZERO, Vector3.ZERO, 14)

		# Sleek contoured Police SWAT tactical helmet/cap snugly fitted between ears + curved brim + gold K9 badge
		_add_dome(head_group, 0.15, Vector3(0.0, 0.045, -0.010 * forward_sign), helmet_mat, Vector3(1.04, 0.85, 1.10))
		_add_torus(head_group, 0.136, 0.164, Vector3(0.0, 0.047, -0.008 * forward_sign), helmet_mat, Vector3.ZERO, 28, 10).scale = Vector3(1.04, 1.0, 1.09)
		_add_rbox(head_group, 0.20, 0.016, 0.085, Vector3(0.0, 0.050, 0.168 * forward_sign), helmet_mat, Vector3(0.12 * forward_sign, 0.0, 0.0), 0.46)
		_add_rbox(head_group, 0.042, 0.038, 0.016, Vector3(0.0, 0.108, 0.142 * forward_sign), mats["ct_badge"], Vector3(-0.5 * forward_sign, 0.0, 0.0), 0.36)

		# Smooth contoured glowing cyan tactical goggles
		visor_mesh = _add_capsule(head_group, 0.036, 0.222, Vector3(0.0, 0.028, 0.132 * forward_sign), visor_mat, Vector3(0.0, 0.0, PI * 0.5), 22, 8)
		visor_mesh.scale = Vector3(0.86, 1.0, 0.56)
	else:
		# === ROBBER CAT (Alley Cat Tactical — Smooth Sculpted Feline Head) ===
		# High-res sleek feline cranium & organically blended lower cheek-muzzle contour
		_add_sphere(head_group, 0.144, Vector3(0.0, 0.004, 0.0), mats["cat_fur"], Vector3(1.06, 0.96, 0.99), 32, 18)
		var cat_muzzle_slices: Array = [
			[Vector3(0.0, -0.036, 0.065 * forward_sign), 0.108, 0.062],
			[Vector3(0.0, -0.042, 0.118 * forward_sign), 0.082, 0.050],
			[Vector3(0.0, -0.044, 0.156 * forward_sign), 0.048, 0.036],
		]
		_add_organic_loft(head_group, "cat_muzzle_" + f_tag, cat_muzzle_slices, mats["cat_fur_light"], Vector3.ZERO, Vector3.ZERO, 22, true)
		_add_sphere(head_group, 0.046, Vector3(0.0, -0.078, 0.108 * forward_sign), mats["cat_fur_light"], Vector3(1.06, 0.68, 0.88), 16, 10)
		# Delicate sculpted pink feline nose
		_add_sphere(head_group, 0.021, Vector3(0.0, -0.026, 0.166 * forward_sign), mats["cat_nose"], Vector3(1.18, 0.78, 0.78), 16, 10)

		# 6 Smooth Curved & Tapered Feline Whiskers (3 each cheek via spline tubes)
		for sx in [-1.0, 1.0]:
			for wi in range(3):
				var wy: float = -0.032 - float(wi) * 0.013
				var droop: float = (0.012 - float(wi) * 0.018)
				var w_pts: Array[Vector3] = [
					Vector3(sx * 0.062, wy, 0.132 * forward_sign),
					Vector3(sx * 0.120, wy + droop * 0.5, 0.124 * forward_sign),
					Vector3(sx * 0.178, wy + droop, 0.102 * forward_sign),
				]
				var w_rads: Array[float] = [0.0036, 0.0024, 0.0012]
				var w_key: String = "cat_whisker_%s_%d_%d" % [f_tag, int(sx > 0.0), wi]
				_add_spline_tube(head_group, w_key, w_pts, w_rads, mats["cat_whisker"], 8, 3)

		# Two sleek pointed triangular Cat Ears (smooth organic loft, 18 segments, pink inner ear)
		var cat_ear_outer: Array = [
			[Vector3(0.0, -0.014, 0.0), 0.056, 0.038],
			[Vector3(0.0, 0.042, 0.004 * forward_sign), 0.044, 0.026],
			[Vector3(0.0, 0.098, 0.006 * forward_sign), 0.025, 0.015],
			[Vector3(0.0, 0.140, 0.006 * forward_sign), 0.008, 0.007],
		]
		var cat_ear_inner: Array = [
			[Vector3(0.0, 0.002, 0.027 * forward_sign), 0.036, 0.015],
			[Vector3(0.0, 0.048, 0.024 * forward_sign), 0.026, 0.011],
			[Vector3(0.0, 0.095, 0.018 * forward_sign), 0.013, 0.007],
			[Vector3(0.0, 0.122, 0.013 * forward_sign), 0.005, 0.004],
		]
		for sx in [-1.0, 1.0]:
			var ear := Node3D.new()
			ear.name = "CatEar_" + ("L" if sx * forward_sign > 0.0 else "R")
			ear.position = Vector3(sx * 0.092, 0.098, 0.004 * forward_sign)
			ear.rotation = Vector3(0.06 * forward_sign, sx * 0.12, -sx * 0.34)
			head_group.add_child(ear)
			_add_organic_loft(ear, "cat_ear_out_" + f_tag, cat_ear_outer, mats["cat_fur_dark"], Vector3.ZERO, Vector3.ZERO, 18)
			_add_organic_loft(ear, "cat_ear_in_" + f_tag, cat_ear_inner, mats["cat_ear_inner"], Vector3.ZERO, Vector3.ZERO, 14)

		# Sleek fitted street robber beanie hugging crown smoothly between ears
		_add_dome(head_group, 0.15, Vector3(0.0, 0.045, -0.005 * forward_sign), mats["t_bandana"], Vector3(1.07, 0.88, 1.03))
		_add_torus(head_group, 0.132, 0.172, Vector3(0.0, 0.058, -0.005 * forward_sign), mats["cat_fur_dark"], Vector3.ZERO, 28, 10).scale = Vector3(1.06, 1.0, 1.02)

		# Fierce slanted amber feline tactical visor
		visor_mesh = _add_capsule(head_group, 0.032, 0.228, Vector3(0.0, 0.020, 0.130 * forward_sign), visor_mat, Vector3(0.0, 0.0, PI * 0.5), 22, 8)
		visor_mesh.scale = Vector3(0.88, 0.86, 0.56)
	return visor_mesh

static func build_player_shadow_body(team: GameTypes.Team = GameTypes.Team.CT) -> Dictionary:
	var mats := _get_mats()
	var root := Node3D.new()
	root.name = "PlayerShadowBody"

	var body_pivot := Node3D.new()
	body_pivot.name = "BodyPivot"
	root.add_child(body_pivot)

	var shadow_caster_mat: Material = mats["bot_pants"]

	var leg_l := Node3D.new()
	leg_l.position = Vector3(-0.132, 0.86, 0.0)
	var knee_l := _build_articulated_leg(leg_l, shadow_caster_mat, shadow_caster_mat, shadow_caster_mat, shadow_caster_mat, shadow_caster_mat, -1.0)
	body_pivot.add_child(leg_l)

	var leg_r := Node3D.new()
	leg_r.position = Vector3(0.132, 0.86, 0.0)
	var knee_r := _build_articulated_leg(leg_r, shadow_caster_mat, shadow_caster_mat, shadow_caster_mat, shadow_caster_mat, shadow_caster_mat, -1.0)
	body_pivot.add_child(leg_r)

	# Seamless pelvis & species tail facing -Z (player forward)
	var pelvis_slices: Array = [
		[Vector3(0.0, 0.80, 0.0), 0.195, 0.128],
		[Vector3(0.0, 0.89, 0.0), 0.205, 0.138],
		[Vector3(0.0, 0.96, 0.0), 0.185, 0.128],
	]
	_add_organic_loft(body_pivot, "shadow_pelvis", pelvis_slices, shadow_caster_mat, Vector3.ZERO, Vector3.ZERO, 18)
	if team == GameTypes.Team.T:
		_add_spline_tube(body_pivot, "shadow_tail_t", [
			Vector3(0.0, 0.86, 0.12),
			Vector3(0.0, 0.78, 0.28),
			Vector3(0.0, 0.88, 0.44),
			Vector3(0.0, 1.00, 0.50),
		], [0.032, 0.028, 0.024, 0.018], shadow_caster_mat, 10, 4)
	else:
		_add_spline_tube(body_pivot, "shadow_tail_ct", [
			Vector3(0.0, 0.86, 0.12),
			Vector3(0.0, 0.80, 0.28),
			Vector3(0.0, 0.85, 0.40),
		], [0.044, 0.038, 0.022], shadow_caster_mat, 10, 4)

	# Torso pivot rotated slightly into bladed FPS gun stance
	var torso_pivot := Node3D.new()
	torso_pivot.position = Vector3(0.0, 0.92, 0.0)
	torso_pivot.rotation.y = -0.26
	body_pivot.add_child(torso_pivot)

	var torso_slices: Array = [
		[Vector3(0.0, -0.04, 0.0), 0.188, 0.132],
		[Vector3(0.0, 0.10, 0.0), 0.178, 0.126],
		[Vector3(0.0, 0.28, 0.0), 0.220, 0.145],
		[Vector3(0.0, 0.45, 0.0), 0.242, 0.142],
		[Vector3(0.0, 0.56, 0.0), 0.125, 0.102],
		[Vector3(0.0, 0.68, 0.0), 0.082, 0.082],
	]
	_add_organic_loft(torso_pivot, "shadow_torso", torso_slices, shadow_caster_mat, Vector3.ZERO, Vector3.ZERO, 18)

	var head_group := Node3D.new()
	head_group.position = Vector3(0.0, 0.72, 0.0)
	head_group.rotation.y = 0.26
	_build_species_head(head_group, team, shadow_caster_mat, shadow_caster_mat, mats, -1.0)
	torso_pivot.add_child(head_group)

	# Seamless continuous tactical arms holding rifle forward (-Z in player space)
	var arm_r := Node3D.new()
	arm_r.position = Vector3(0.0, 0.44, -0.02)
	arm_r.rotation.y = 0.26
	_add_spline_tube(arm_r, "shadow_arm_r", [
		Vector3(0.21, 0.01, 0.04),
		Vector3(0.26, -0.15, -0.12),
		Vector3(0.12, -0.10, -0.32),
	], [0.080, 0.058, 0.044], shadow_caster_mat, 12, 4)
	var gun_shadow := Node3D.new()
	gun_shadow.name = "GunShadow"
	_add_rbox(gun_shadow, 0.058, 0.086, 0.56, Vector3(0.11, -0.02, -0.44), shadow_caster_mat, Vector3.ZERO, 0.35)
	_add_cyl(gun_shadow, 0.016, 0.018, 0.44, Vector3(0.11, 0.0, -0.84), shadow_caster_mat, PI * 0.5, 10)
	arm_r.add_child(gun_shadow)
	torso_pivot.add_child(arm_r)

	var arm_l := Node3D.new()
	arm_l.position = Vector3(0.0, 0.0, 0.0)
	_add_spline_tube(arm_l, "shadow_arm_l", [
		Vector3(-0.21, 0.01, -0.02),
		Vector3(-0.19, -0.17, -0.30),
		Vector3(0.09, -0.06, -0.58),
	], [0.080, 0.058, 0.044], shadow_caster_mat, 12, 4)
	arm_r.add_child(arm_l)

	# Cast real directional sun shadow ONLY — invisible to first-person camera!
	_set_shadow_mode(body_pivot, GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY)

	var contact_shadow := MeshInstance3D.new()
	contact_shadow.mesh = _get_cyl_mesh(0.52, 0.52, 0.01, 16)
	contact_shadow.material_override = mats["bot_shadow"]
	contact_shadow.position = Vector3(0.0, 0.015, 0.0)
	contact_shadow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(contact_shadow)

	return {
		"root": root,
		"body_pivot": body_pivot,
		"torso_pivot": torso_pivot,
		"head_group": head_group,
		"leg_l": leg_l,
		"leg_r": leg_r,
		"knee_l": knee_l,
		"knee_r": knee_r,
		"arm_r": arm_r,
		"arm_l": arm_l,
		"gun_shadow": gun_shadow,
		"contact_shadow": contact_shadow,
		"team": team,
	}

## Bình tưới khổng lồ (thay cho C4). Giữ các key "led", "led_mat", "ring" để logic nhấp nháy cũ vẫn chạy.
## Trạm nạp đạn (map Bắn Chủ): thùng đạn xanh có nắp, dây đai, 3 viên đạn trên nắp và vòng sáng dưới đất.
static func build_ammo_station() -> Dictionary:
	var root := Node3D.new()
	root.name = "AmmoStation"
	var box_mat := StandardMaterial3D.new()
	box_mat.albedo_color = Color("#3f6b3a")
	box_mat.roughness = 0.75
	var trim_mat := StandardMaterial3D.new()
	trim_mat.albedo_color = Color("#23331f")
	trim_mat.roughness = 0.6
	trim_mat.metallic = 0.3
	var brass_mat := StandardMaterial3D.new()
	brass_mat.albedo_color = Color("#e0b44c")
	brass_mat.metallic = 0.8
	brass_mat.roughness = 0.3
	var glow_mat := StandardMaterial3D.new()
	glow_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glow_mat.albedo_color = Color("#facc15")

	_add_rbox(root, 0.90, 0.56, 0.60, Vector3(0.0, 0.28, 0.0), box_mat, Vector3.ZERO, 0.10)
	_add_rbox(root, 0.94, 0.12, 0.64, Vector3(0.0, 0.62, 0.0), trim_mat, Vector3.ZERO, 0.25)
	for sx in [-0.30, 0.30]:
		_add_rbox(root, 0.07, 0.60, 0.64, Vector3(sx, 0.31, 0.0), trim_mat, Vector3.ZERO, 0.3)
	# Quai xách
	_add_torus(root, 0.06, 0.085, Vector3(0.0, 0.69, 0.0), trim_mat, Vector3(PI * 0.5, 0.0, 0.0), 16, 6)
	# Dấu cộng vàng ở mặt trước + sau
	for sz in [0.305, -0.305]:
		_add_rbox(root, 0.20, 0.06, 0.02, Vector3(0.0, 0.30, sz), glow_mat, Vector3.ZERO, 0.3)
		_add_rbox(root, 0.06, 0.20, 0.02, Vector3(0.0, 0.30, sz), glow_mat, Vector3.ZERO, 0.3)
	# Mấy viên đạn dựng trên nắp
	for i in 3:
		var bx: float = -0.16 + 0.16 * float(i)
		_add_cyl(root, 0.035, 0.035, 0.12, Vector3(bx, 0.74, 0.17), brass_mat, 0.0, 12)
		_add_sphere(root, 0.035, Vector3(bx, 0.80, 0.17), brass_mat, Vector3(1.0, 1.6, 1.0), 12, 8)
	var ring := _add_torus(root, 0.80, 0.88, Vector3(0.0, 0.02, 0.0), glow_mat, Vector3.ZERO, 32, 6)
	ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return {"root": root, "ring": ring}

static func build_c4_bomb() -> Dictionary:
	var mats := _get_mats()
	var root := Node3D.new()
	root.name = "GiantWateringCan"

	_add_cyl(root, 0.20, 0.22, 0.34, Vector3(0.0, 0.17, 0.0), mats["can_body"], 0.0, 24)
	_add_cyl(root, 0.205, 0.205, 0.035, Vector3(0.0, 0.33, 0.0), mats["can_accent"], 0.0, 24)
	_add_cyl(root, 0.225, 0.225, 0.030, Vector3(0.0, 0.03, 0.0), mats["can_accent"], 0.0, 24)
	_add_cyl(root, 0.11, 0.11, 0.025, Vector3(0.0, 0.345, 0.0), mats["wg_water"], 0.0, 18)
	var spout := _add_cyl(root, 0.030, 0.045, 0.46, Vector3(0.0, 0.0, 0.0), mats["can_body"], 0.0, 14)
	spout.position = Vector3(0.0, 0.30, 0.32)
	spout.rotation = Vector3(0.95, 0.0, 0.0)
	var rose := _add_cyl(root, 0.075, 0.035, 0.06, Vector3.ZERO, mats["can_accent"], 0.0, 16)
	rose.position = Vector3(0.0, 0.47, 0.50)
	rose.rotation = Vector3(0.95, 0.0, 0.0)
	_add_torus(root, 0.12, 0.155, Vector3(0.0, 0.40, -0.06), mats["can_accent"], Vector3(0.0, PI * 0.5, PI * 0.5), 22, 8)
	var led_mat := StandardMaterial3D.new()
	led_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	led_mat.albedo_color = Color("#38bdf8")
	var led := _add_sphere(root, 0.035, Vector3(0.0, 0.22, 0.215), led_mat, Vector3.ONE, 10, 6)
	led.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	var ring := _add_torus(root, 0.46, 0.52, Vector3(0.0, 0.025, 0.0), led_mat, Vector3.ZERO, 24, 6)
	ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	return {
		"root": root,
		"led": led,
		"led_mat": led_mat,
		"ring": ring,
	}

static func build_grenade_projectile(kind: String) -> Node3D:
	var mesh := Node3D.new()
	_build_bubble_item(mesh, kind, Vector3.ZERO, 0.075)
	_set_shadow_mode(mesh, GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
	return mesh

static func build_world_weapon_pickup(weapon_id: String) -> Node3D:
	var mats := _get_mats()
	var root := Node3D.new()
	root.name = "Pickup_" + weapon_id

	var ring := _add_torus(root, 0.34, 0.40, Vector3(0.0, 0.03, 0.0), mats["pickup_ring"], Vector3.ZERO, 20, 6)
	ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	var gun := Node3D.new()
	gun.name = "GunVisual"
	gun.position = Vector3(0.0, 0.16, 0.0)
	gun.rotation = Vector3(0.0, 0.0, PI * 0.42)
	root.add_child(gun)

	if GameTypes.WEAPONS.has(weapon_id) and GameTypes.WEAPONS[weapon_id]["category"] == GameTypes.WeaponCategory.GRENADE:
		_build_bubble_item(gun, weapon_id, Vector3.ZERO, 0.07)
	else:
		build_gun_visual(gun, weapon_id, water_gun_mats("neutral"))
		merge_static_meshes(gun)

	return root

static func _attach_hitbox(parent: Node3D, size: Vector3, pos: Vector3, region: GameTypes.HitRegion, bot_id: String) -> Area3D:
	var area := Area3D.new()
	area.collision_layer = 2
	area.collision_mask = 0
	area.monitoring = false
	area.monitorable = true
	area.position = pos
	area.set_meta("hit_region", region)
	area.set_meta("bot_id", bot_id)
	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	col.shape = shape
	area.add_child(col)
	parent.add_child(area)
	return area

const BOT_MODEL_DIR := "res://assets/models/"
## Rig pivots that become skeleton bones in the exported skinned bot model (parent pivots listed first).
const BOT_BONES: Array[String] = ["body_pivot", "leg_l", "knee_l", "foot_l", "leg_r", "knee_r", "foot_r", "tail_pivot", "torso_pivot", "head_group", "arm_r", "arm_l"]
const BOT_SURFACE_BASE := "bot_base"
const BOT_SURFACE_ARMOR := "bot_armor"
const BOT_SURFACE_VISOR := "bot_visor"
const _BotSkinSync := preload("res://scripts/models/BotSkinSync.gd")
static var _bot_model_cache: Dictionary = {}

static func bot_model_path(team: GameTypes.Team, is_sniper: bool) -> String:
	return BOT_MODEL_DIR + "bot_%s_%s.glb" % ["dog" if team == GameTypes.Team.CT else "cat", "sniper" if is_sniper else "rifle"]

## Builds a bot rig. Pivots, hitboxes and muzzle point come from the procedural builder; the visible body is
## the pre-merged skinned GLB (1 mesh, 3 surfaces, colors baked into its materials) whose bones follow the pivots. Falls back to procedural meshes.
static func build_bot_rig(bot_id: String, archetype: GameTypes.BotArchetype, team: GameTypes.Team = GameTypes.Team.T) -> Dictionary:
	var rig := build_bot_rig_procedural(bot_id, archetype, team)
	var path := bot_model_path(team, archetype == GameTypes.BotArchetype.SNIPER)
	var scene: PackedScene = _bot_model_cache.get(path, null)
	if scene == null and ResourceLoader.exists(path):
		scene = load(path)
		_bot_model_cache[path] = scene
	if scene != null:
		_apply_skinned_bot_model(rig, scene.instantiate())
	return rig

static func _apply_skinned_bot_model(rig: Dictionary, model: Node3D) -> void:
	var skels := model.find_children("*", "Skeleton3D", true, false)
	var mis := model.find_children("*", "MeshInstance3D", true, false)
	if skels.is_empty() or mis.is_empty():
		model.free()
		return
	var skel: Skeleton3D = skels[0]
	var body_mi: MeshInstance3D = mis[0]
	for m in mis:
		if m.get_parent() == skels[0]:
			body_mi = m
			break
	var pivots: Array[Node3D] = []
	var bone_ids := PackedInt32Array()
	for bname in BOT_BONES:
		var bi: int = skel.find_bone(bname)
		if bi < 0:
			model.free()
			return
		pivots.append(rig[bname])
		bone_ids.append(bi)

	# Drop the ~80 procedural mesh pieces; keep pivots, hitboxes and marker nodes (ears, shoes, fingers, muzzle)
	var body_pivot: Node3D = rig["body_pivot"]
	for n in body_pivot.find_children("*", "MeshInstance3D", true, false):
		var piece: MeshInstance3D = n
		var parent := piece.get_parent()
		for c in piece.get_children():
			piece.remove_child(c)
			parent.add_child(c)
		parent.remove_child(piece)
		piece.free()

	var mesh: Mesh = body_mi.mesh
	for si in range(mesh.get_surface_count()):
		var smat: Material = mesh.surface_get_material(si)
		var sname: String = smat.resource_name if smat != null else ""
		# Colors come from the GLB materials; armor/visor get a per-bot copy for hit flash and bot state visor cues
		if smat is StandardMaterial3D and (sname == BOT_SURFACE_ARMOR or sname == BOT_SURFACE_VISOR):
			var own_mat: StandardMaterial3D = smat.duplicate()
			body_mi.set_surface_override_material(si, own_mat)
			rig["armor_mat" if sname == BOT_SURFACE_ARMOR else "visor_mat"] = own_mat
	body_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	# Mắt/má/đốm sáng trong GLB là mesh rời (không skin) nằm dưới Body: chuyển sang làm con của pivot đầu
	# để bám theo đầu khi ngồi, quay, ngước. Đổi transform từ không gian model sang không gian xương đầu lúc nghỉ.
	var head_pivot: Node3D = rig["head_group"]
	var head_bone: int = skel.find_bone("head_group")
	var head_rest_inv: Transform3D = (_rel_to(skel, model) * skel.get_bone_global_rest(head_bone)).affine_inverse()
	for m in mis:
		var face_mi: MeshInstance3D = m
		if face_mi == body_mi:
			continue
		var local_xf: Transform3D = head_rest_inv * _rel_to(face_mi, model)
		face_mi.get_parent().remove_child(face_mi)
		face_mi.owner = null
		face_mi.transform = local_xf
		face_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		head_pivot.add_child(face_mi)

	var root: Node3D = rig["root"]
	model.name = "SkinnedModel"
	root.add_child(model)
	var sync: Node = _BotSkinSync.new()
	sync.name = "BotSkinSync"
	root.add_child(sync)
	sync.setup(skel, pivots, bone_ids)
	rig["skeleton"] = skel
	rig["skinned_mesh"] = body_mi
	rig["visor_mesh"] = body_mi

## Transform của node so với ancestor (tính theo cây node, không cần nằm trong SceneTree).
static func _rel_to(node: Node3D, ancestor: Node) -> Transform3D:
	var xf := Transform3D.IDENTITY
	var n: Node = node
	while n != null and n != ancestor:
		if n is Node3D:
			xf = (n as Node3D).transform * xf
		n = n.get_parent()
	return xf

## Original procedural bot builder (~80 mesh pieces). Used as the source for tools/export_bot_models.gd and as fallback.
static func build_bot_rig_procedural(bot_id: String, archetype: GameTypes.BotArchetype, team: GameTypes.Team = GameTypes.Team.T) -> Dictionary:
	var mats := _get_mats()
	var is_ct: bool = (team == GameTypes.Team.CT)
	var root := Node3D.new()
	root.name = "Bot_" + bot_id
	var body_pivot := Node3D.new()
	body_pivot.name = "BodyPivot"
	root.add_child(body_pivot)

	var primary_col := Color("#8c3e2c")
	if is_ct:
		primary_col = Color("#1e3a5f")
		if archetype == GameTypes.BotArchetype.ENTRY:
			primary_col = Color("#2563eb")
		elif archetype == GameTypes.BotArchetype.SNIPER:
			primary_col = Color("#1e4e5f")
	else:
		primary_col = Color("#8c3e2c")
		if archetype == GameTypes.BotArchetype.ANCHOR:
			primary_col = Color("#6e4c2e")
		elif archetype == GameTypes.BotArchetype.SNIPER:
			primary_col = Color("#4a5335")

	var armor_mat := _make_mat(primary_col, 0.70, 0.14)
	var pants_mat: Material = mats["bot_pants_ct"] if is_ct else mats["bot_pants_t"]
	var helmet_mat: Material = mats["bot_helmet"]
	var fur_mat: Material = mats["dog_fur"] if is_ct else mats["cat_fur_light"]
	var shoe_upper: Material = mats["ct_shoe_upper"] if is_ct else mats["t_shoe_upper"]
	var shoe_sole: Material = mats["ct_shoe_sole"] if is_ct else mats["t_shoe_sole"]
	var shoe_accent: Material = mats["ct_shoe_accent"] if is_ct else mats["t_shoe_accent"]

	var default_visor_col: Color = Color("#38bdf8") if is_ct else Color("#f59e0b")
	var visor_mat := _make_mat(default_visor_col, 0.22, 0.72)
	visor_mat.emission_enabled = true
	visor_mat.emission = default_visor_col.darkened(0.18)
	visor_mat.emission_energy_multiplier = 0.75

	# Sculpted Seamless Legs (bot forward = +Z -> +X is Left, -X is Right!)
	var leg_l := Node3D.new()
	leg_l.name = "LegL"
	leg_l.position = Vector3(0.132, 0.86, 0.0)
	var knee_l := _build_articulated_leg(leg_l, pants_mat, helmet_mat, shoe_upper, shoe_sole, shoe_accent, 1.0)
	_attach_hitbox(leg_l, Vector3(0.22, 0.86, 0.26), Vector3(0, -0.43, 0), GameTypes.HitRegion.LIMB, bot_id)
	body_pivot.add_child(leg_l)

	var leg_r := Node3D.new()
	leg_r.name = "LegR"
	leg_r.position = Vector3(-0.132, 0.86, 0.0)
	var knee_r := _build_articulated_leg(leg_r, pants_mat, helmet_mat, shoe_upper, shoe_sole, shoe_accent, 1.0)
	_attach_hitbox(leg_r, Vector3(0.22, 0.86, 0.26), Vector3(0, -0.43, 0), GameTypes.HitRegion.LIMB, bot_id)
	body_pivot.add_child(leg_r)

	# Seamless Contoured Pelvis/Hip Block & Smooth Tactical Belt (overlaps smoothly with thigh tops and lower torso)
	var bot_pelvis_slices: Array = [
		[Vector3(0.0, 0.78, 0.0), 0.195, 0.130],
		[Vector3(0.0, 0.88, 0.0), 0.212, 0.142],
		[Vector3(0.0, 0.925, 0.0), 0.200, 0.136],
	]
	_add_organic_loft(body_pivot, "bot_pelvis", bot_pelvis_slices, pants_mat, Vector3.ZERO, Vector3.ZERO, 36)
	var bot_belt_slices: Array = [
		[Vector3(0.0, 0.885, 0.0), 0.228, 0.158],
		[Vector3(0.0, 0.945, 0.0), 0.216, 0.152],
	]
	_add_organic_loft(body_pivot, "bot_belt", bot_belt_slices, helmet_mat, Vector3.ZERO, Vector3.ZERO, 36)

	# Seamless Continuous One-Piece Species Tail (Spline-Swept, ZERO kinks or joints!)
	var tail_pivot := Node3D.new()
	tail_pivot.name = "TailPivot"
	tail_pivot.position = Vector3(0.0, 0.88, -0.11)
	body_pivot.add_child(tail_pivot)
	if is_ct:
		# Bushy curved K9 shepherd tail
		_add_spline_tube(tail_pivot, "bot_tail_dog", [
			Vector3(0.0, 0.0, 0.0),
			Vector3(0.0, -0.07, -0.14),
			Vector3(0.0, -0.05, -0.28),
			Vector3(0.0, 0.04, -0.37),
		], [0.045, 0.042, 0.034, 0.018], mats["dog_fur_dark"], 14, 5)
	else:
		# Graceful S-curved alley cat tail
		_add_spline_tube(tail_pivot, "bot_tail_cat", [
			Vector3(0.0, 0.0, 0.0),
			Vector3(0.0, -0.09, -0.15),
			Vector3(0.0, -0.02, -0.30),
			Vector3(0.0, 0.12, -0.40),
			Vector3(0.0, 0.18, -0.44),
		], [0.030, 0.028, 0.025, 0.022, 0.016], mats["cat_fur"], 14, 5)

	# === INDEPENDENT UPPER-BODY TORSO PIVOT (rotates smoothly for bladed stance, torso twist, breathing & recoil!) ===
	var torso_pivot := Node3D.new()
	torso_pivot.name = "TorsoPivot"
	torso_pivot.position = Vector3(0.0, 0.92, 0.0)
	body_pivot.add_child(torso_pivot)

	# ONE seamless organic lofted torso: waist -> ribcage -> broad athletic shoulders -> sloped trapezius -> collar!
	var torso_body_slices: Array = [
		[Vector3(0.0, -0.04, 0.0), 0.186, 0.130],
		[Vector3(0.0, 0.08, 0.0), 0.176, 0.124],
		[Vector3(0.0, 0.22, 0.006), 0.212, 0.144],
		[Vector3(0.0, 0.38, 0.008), 0.246, 0.148],
		[Vector3(0.0, 0.48, 0.004), 0.238, 0.136],
		[Vector3(0.0, 0.55, 0.0), 0.148, 0.108],
		[Vector3(0.0, 0.59, 0.0), 0.096, 0.092],
	]
	_add_organic_loft(torso_pivot, "bot_torso_body", torso_body_slices, armor_mat, Vector3.ZERO, Vector3.ZERO, 40)

	# Sleek contoured tactical vest shell hugging the chest curve seamlessly
	var vest_slices: Array = [
		[Vector3(0.0, 0.11, 0.008), 0.199, 0.147],
		[Vector3(0.0, 0.26, 0.012), 0.235, 0.163],
		[Vector3(0.0, 0.42, 0.010), 0.257, 0.161],
		[Vector3(0.0, 0.49, 0.004), 0.200, 0.130],
	]
	_add_organic_loft(torso_pivot, "bot_vest_shell", vest_slices, helmet_mat, Vector3.ZERO, Vector3.ZERO, 40)
	for px in [-0.09, 0.0, 0.09]:
		_add_rbox(torso_pivot, 0.064, 0.112, 0.044, Vector3(px, 0.21, 0.172), armor_mat, Vector3.ZERO, 0.44)
	if is_ct:
		# Golden Police K9 chest badge (left chest = +X)
		_add_rbox(torso_pivot, 0.052, 0.060, 0.018, Vector3(0.095, 0.40, 0.176), mats["ct_badge"], Vector3.ZERO, 0.34)
	else:
		# Soft draped street robber bandana scarf blending collar into shoulders
		_add_torus(torso_pivot, 0.028, 0.122, Vector3(0.0, 0.54, 0.012), mats["t_bandana"], Vector3(0.14, 0.0, 0.0), 22, 10)
	# Sleek contoured low-profile tactical backpack
	var pack_slices: Array = [
		[Vector3(0.0, 0.14, -0.175), 0.132, 0.072],
		[Vector3(0.0, 0.30, -0.190), 0.145, 0.082],
		[Vector3(0.0, 0.46, -0.175), 0.126, 0.068],
	]
	_add_organic_loft(torso_pivot, "bot_pack", pack_slices, pants_mat, Vector3.ZERO, Vector3.ZERO, 18)

	# Seamless tapered fur neck flowing organically from collar into skull base
	var neck_slices: Array = [
		[Vector3(0.0, 0.56, 0.0), 0.092, 0.088],
		[Vector3(0.0, 0.65, 0.0), 0.080, 0.080],
		[Vector3(0.0, 0.70, 0.0), 0.083, 0.083],
	]
	_add_organic_loft(torso_pivot, "bot_neck", neck_slices, mats["dog_fur"] if is_ct else mats["cat_fur"], Vector3.ZERO, Vector3.ZERO, 20)
	_attach_hitbox(torso_pivot, Vector3(0.52, 0.68, 0.38), Vector3(0, 0.26, -0.02), GameTypes.HitRegion.CHEST, bot_id)

	# === INDEPENDENT HEAD GROUP (tracks targets & scans naturally!) ===
	var head_group := Node3D.new()
	head_group.name = "HeadGroup"
	head_group.position = Vector3(0.0, 0.73, 0.0)
	var visor_mesh: MeshInstance3D = _build_species_head(head_group, team, helmet_mat, visor_mat, mats, 1.0)
	_attach_hitbox(head_group, Vector3(0.36, 0.34, 0.36), Vector3(0, 0.02, 0), GameTypes.HitRegion.HEAD, bot_id)
	torso_pivot.add_child(head_group)

	# === PROPER RIGHT-SHOULDER TACTICAL FPS RIFLE STANCE (Seamless Spline Arms + Exact Hand-to-Weapon Anchors!) ===
	# Bot faces +Z: Right shoulder = -X, Left shoulder = +X.
	# Both seamless arms & rifle sit inside `arm_r` so aiming pitch/yaw compensation & recoil move together cleanly.
	var arm_r := Node3D.new()
	arm_r.name = "WeaponArmsPivot"
	arm_r.position = Vector3(0.0, 0.43, 0.02)
	torso_pivot.add_child(arm_r)

	var gun_root := Node3D.new()
	gun_root.name = "BotWeapon"
	# Buttstock tucked directly into right shoulder pocket (-X), barrel aimed straight along +Z with authentic ~4 deg cant
	gun_root.position = Vector3(-0.125, -0.012, 0.35)
	gun_root.rotation = Vector3(0.01, 0.04, 0.07)
	arm_r.add_child(gun_root)

	var is_sniper: bool = (archetype == GameTypes.BotArchetype.SNIPER)
	# Súng nước của bot: dựng dọc -Z rồi xoay 180 độ để nòng hướng +Z như rig cũ.
	var water_gun := Node3D.new()
	water_gun.name = "BotWaterGun"
	water_gun.rotation = Vector3(0.0, PI, 0.0)
	gun_root.add_child(water_gun)
	var bot_wg: Dictionary = _build_water_gun(water_gun, "awp" if is_sniper else ("m4a1s" if is_ct else "ak47"), water_gun_mats(_palette_key_for_team(team)))
	var bot_muzzle: Vector3 = bot_wg["muzzle"]

	var muzzle_point := Node3D.new()
	muzzle_point.name = "MuzzlePoint"
	muzzle_point.position = Vector3(-bot_muzzle.x, bot_muzzle.y, -bot_muzzle.z)
	gun_root.add_child(muzzle_point)

	# Compute EXACT 3D grip & handguard anchor coordinates directly in `arm_r` space!
	var gun_xform: Transform3D = gun_root.transform
	var grip_anchor: Vector3 = gun_xform * Vector3(0.0, -0.082, -0.068)
	var forend_anchor: Vector3 = gun_xform * Vector3(0.0, -0.024, 0.30)

	# RIGHT SHOOTING ARM (-X side): ONE seamless continuous spline tube from shoulder -> tucked tactical elbow -> wrist (NO joint balls!)
	var r_wrist: Vector3 = grip_anchor + Vector3(-0.022, -0.004, -0.052)
	var r_arm_pts: Array[Vector3] = [
		Vector3(-0.205, 0.015, -0.025),
		Vector3(-0.268, -0.075, 0.035),
		Vector3(-0.258, -0.162, 0.145),
		Vector3(-0.195, -0.132, 0.215),
		r_wrist,
	]
	var r_arm_rads: Array[float] = [0.084, 0.068, 0.058, 0.050, 0.041]
	_add_spline_tube(arm_r, "bot_arm_r_seamless", r_arm_pts, r_arm_rads, armor_mat, 28, 8)

	var bot_hand_r := _build_five_finger_hand(
		arm_r,
		"BotRightHand",
		grip_anchor + Vector3(-0.016, 0.004, -0.018),
		Vector3.ZERO,
		1.0,
		"grip",
		mats["glove"],
		fur_mat,
		mats["glove_knuckle"],
		1.08
	)
	bot_hand_r.basis = _hand_basis(Vector3(0.28, -0.14, 0.95), Vector3(-0.92, 0.34, 0.14))

	# LEFT SUPPORT ARM (+X side): ONE seamless continuous spline tube reaching across to cradle handguard cleanly (NO joint balls!)
	var arm_l := Node3D.new()
	arm_l.name = "LeftSupportArm"
	arm_r.add_child(arm_l)
	var l_wrist: Vector3 = forend_anchor + Vector3(0.044, -0.032, -0.056)
	var l_arm_pts: Array[Vector3] = [
		Vector3(0.205, 0.015, 0.015),
		Vector3(0.245, -0.085, 0.125),
		Vector3(0.185, -0.175, 0.305),
		Vector3(0.065, -0.122, 0.455),
		l_wrist,
	]
	var l_arm_rads: Array[float] = [0.084, 0.068, 0.058, 0.050, 0.041]
	_add_spline_tube(arm_l, "bot_arm_l_seamless", l_arm_pts, l_arm_rads, armor_mat, 28, 8)

	var bot_hand_l := _build_five_finger_hand(
		arm_l,
		"BotLeftHand",
		forend_anchor + Vector3(0.014, -0.018, -0.012),
		Vector3.ZERO,
		-1.0,
		"support",
		mats["glove"],
		fur_mat,
		mats["glove_knuckle"],
		1.08
	)
	bot_hand_l.basis = _hand_basis(Vector3(-0.36, 0.10, 0.92), Vector3(0.42, -0.90, 0.08))
	_attach_hitbox(torso_pivot, Vector3(0.20, 0.46, 0.24), Vector3(0.26, 0.32, 0.10), GameTypes.HitRegion.LIMB, bot_id)

	# Bots rely on the contact shadow disc; skip real shadow casting (halves bot draw calls)
	_set_shadow_mode(body_pivot, GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)

	# Grounded contact shadow disc
	var contact_shadow := MeshInstance3D.new()
	contact_shadow.mesh = _get_cyl_mesh(0.55, 0.55, 0.01, 16)
	contact_shadow.material_override = mats["bot_shadow"]
	contact_shadow.position = Vector3(0.0, 0.015, 0.0)
	contact_shadow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(contact_shadow)

	return {
		"root": root,
		"body_pivot": body_pivot,
		"torso_pivot": torso_pivot,
		"tail_pivot": tail_pivot,
		"leg_l": leg_l,
		"leg_r": leg_r,
		"knee_l": knee_l,
		"knee_r": knee_r,
		"foot_l": knee_l.get_node("Shoe"),
		"foot_r": knee_r.get_node("Shoe"),
		"arm_r": arm_r,
		"arm_l": arm_l,
		"hand_r": bot_hand_r,
		"hand_l": bot_hand_l,
		"head_group": head_group,
		"visor_mesh": visor_mesh,
		"visor_mat": visor_mat,
		"armor_mat": armor_mat,
		"muzzle_point": muzzle_point,
		"contact_shadow": contact_shadow,
		"species": "dog" if is_ct else "cat",
	}

# ---------------------------------------------------------------------------
# Water Cat Dog: súng nước, vũ khí cận chiến, bong bóng và bình tưới
# ---------------------------------------------------------------------------

const WATER_GUN_PALETTES: Dictionary = {
	"dog": {"body": Color("#ff7043"), "accent": Color("#ffca28"), "tip": Color("#e53935")},
	"cat": {"body": Color("#ec407a"), "accent": Color("#26c6da"), "tip": Color("#7e57c2")},
	"neutral": {"body": Color("#42a5f5"), "accent": Color("#ffee58"), "tip": Color("#ef5350")},
}

static func _make_plastic(col: Color) -> StandardMaterial3D:
	var m := _make_mat(col, 0.32, 0.0)
	m.specular_mode = BaseMaterial3D.SPECULAR_SCHLICK_GGX
	return m

static func _make_clear(col: Color, alpha: float, emission: Color = Color.BLACK, emission_energy: float = 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(col.r, col.g, col.b, alpha)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.roughness = 0.06
	m.metallic = 0.0
	if emission_energy > 0.0:
		m.emission_enabled = true
		m.emission = emission
		m.emission_energy_multiplier = emission_energy
	return m

static func _palette_key_for_team(team: GameTypes.Team) -> String:
	return "dog" if team == GameTypes.Team.CT else "cat"

## Bộ vật liệu súng nước: "fp" là bộ đổi màu theo phe cho góc nhìn thứ nhất, còn lại là bộ màu cố định.
static func water_gun_mats(palette: String) -> Dictionary:
	var mats := _get_mats()
	var key := "wg_set_" + palette
	if mats.has(key):
		return mats[key]
	var pal: Dictionary = WATER_GUN_PALETTES["dog" if palette == "fp" else palette]
	var wset := {
		"body": _make_plastic(pal["body"]),
		"accent": _make_plastic(pal["accent"]),
		"tip": _make_plastic(pal["tip"]),
		"tank": mats["wg_tank"],
		"water": mats["wg_water"],
		"dark": mats["wg_dark"],
		"glass": mats["scope_glass"],
	}
	for k in wset.keys():
		(wset[k] as Material).resource_name = "wg_" + k
	mats[key] = wset
	return wset

const GUN_GLB_DIR := "res://assets/models/guns/"
const GUN_GLB_IDS: Array[String] = ["ak47", "m4a1s", "awp", "p90", "nova", "deagle", "usps"]
static var _gun_glb_cache: Dictionary = {}

## Súng nước load từ assets/models/guns/<id>.glb (chỉnh được bằng Blender). Vật liệu trong file được thay bằng
## bộ vật liệu dùng chung theo tên (wg_body, wg_accent...) để còn đổi màu theo phe. Thiếu file thì dựng bằng code.
static func build_gun_visual(parent: Node3D, weapon_id: String, m: Dictionary) -> Dictionary:
	var path := GUN_GLB_DIR + weapon_id + ".glb"
	var scene: PackedScene = _gun_glb_cache.get(path, null)
	if scene == null and ResourceLoader.exists(path):
		scene = load(path)
		_gun_glb_cache[path] = scene
	if scene == null:
		var built: Dictionary = _build_water_gun(parent, weapon_id, m)
		built["from_glb"] = false
		return built
	var model: Node3D = scene.instantiate()
	var muzzle := Vector3(0.0, 0.010, -0.65)
	var slide: Node3D = null
	for child in model.get_children():
		model.remove_child(child)
		if child.name == "MuzzlePoint":
			muzzle = (child as Node3D).position
			child.free()
			continue
		child.owner = null
		for d in child.find_children("*", "", true, false):
			d.owner = null
		parent.add_child(child)
		if child.name == "Slide":
			slide = child
	model.free()
	for n in parent.find_children("*", "MeshInstance3D", true, false):
		var mi: MeshInstance3D = n
		for si in range(mi.mesh.get_surface_count()):
			var src: Material = mi.mesh.surface_get_material(si)
			var key: String = src.resource_name.trim_prefix("wg_") if src != null else ""
			if m.has(key):
				mi.set_surface_override_material(si, m[key])
	return {"muzzle": muzzle, "slide": slide, "from_glb": true}

## Dựng thân súng nước dọc trục -Z (giống hệ tọa độ view model cũ). Trả về điểm đầu nòng và phần chuyển động.
static func _build_water_gun(parent: Node3D, weapon_id: String, m: Dictionary) -> Dictionary:
	var slide: Node3D = null
	var muzzle := Vector3(0.0, 0.010, -0.65)
	var X := Vector3(PI * 0.5, 0, 0)
	match weapon_id:
		"ak47":
			_add_capsule(parent, 0.040, 0.36, Vector3(0, 0, -0.06), m["body"], X, 22, 6)
			_add_rbox(parent, 0.046, 0.072, 0.16, Vector3(0, -0.014, 0.20), m["body"], Vector3(0.10, 0, 0), 0.42)
			_add_rbox(parent, 0.050, 0.090, 0.030, Vector3(0, -0.022, 0.29), m["accent"], Vector3(0.10, 0, 0), 0.40)
			_add_capsule(parent, 0.050, 0.21, Vector3(0, 0.078, -0.07), m["tank"], X, 22, 8)
			_add_capsule(parent, 0.041, 0.19, Vector3(0, 0.071, -0.07), m["water"], X, 18, 6)
			_add_cyl(parent, 0.020, 0.020, 0.020, Vector3(0, 0.132, -0.03), m["tip"], 0.0, 16)
			_add_cyl(parent, 0.012, 0.012, 0.040, Vector3(0, 0.040, -0.07), m["accent"], 0.0, 12)
			_add_cyl(parent, 0.014, 0.014, 0.36, Vector3(0, 0.010, -0.42), m["accent"], PI * 0.5, 18)
			_add_cyl(parent, 0.018, 0.024, 0.050, Vector3(0, 0.010, -0.61), m["tip"], PI * 0.5, 18)
			_add_cyl(parent, 0.006, 0.006, 0.020, Vector3(0, 0.010, -0.64), m["dark"], PI * 0.5, 10)
			_add_capsule(parent, 0.025, 0.17, Vector3(0, -0.032, -0.30), m["accent"], X, 18, 5)
			for i in range(3):
				_add_torus(parent, 0.022, 0.029, Vector3(0, -0.032, -0.35 + 0.05 * i), m["tip"], X, 18, 6)
			_add_rbox(parent, 0.032, 0.105, 0.042, Vector3(0, -0.078, 0.045), m["accent"], Vector3(-0.35, 0, 0), 0.40)
			_add_torus(parent, 0.012, 0.017, Vector3(0, -0.046, -0.005), m["tip"], Vector3(0, 0, PI * 0.5), 14, 6)
			muzzle = Vector3(0.0, 0.010, -0.65)
		"m4a1s":
			_add_capsule(parent, 0.037, 0.34, Vector3(0, 0, -0.05), m["body"], X, 22, 6)
			_add_rbox(parent, 0.042, 0.068, 0.18, Vector3(0, -0.010, 0.20), m["body"], Vector3.ZERO, 0.44)
			_add_rbox(parent, 0.046, 0.082, 0.028, Vector3(0, -0.012, 0.30), m["accent"], Vector3.ZERO, 0.40)
			_add_capsule(parent, 0.040, 0.17, Vector3(0, 0.068, 0.03), m["tank"], X, 20, 8)
			_add_capsule(parent, 0.032, 0.15, Vector3(0, 0.062, 0.03), m["water"], X, 16, 6)
			_add_cyl(parent, 0.016, 0.016, 0.018, Vector3(0, 0.112, 0.06), m["tip"], 0.0, 14)
			_add_cyl(parent, 0.016, 0.016, 0.050, Vector3(0, 0.062, -0.12), m["dark"], PI * 0.5, 14)
			_add_cyl(parent, 0.013, 0.013, 0.010, Vector3(0, 0.062, -0.148), m["glass"], PI * 0.5, 14)
			_add_cyl(parent, 0.016, 0.016, 0.26, Vector3(0, 0.008, -0.36), m["accent"], PI * 0.5, 18)
			_add_cyl(parent, 0.028, 0.028, 0.17, Vector3(0, 0.008, -0.58), m["tip"], PI * 0.5, 22)
			_add_torus(parent, 0.026, 0.031, Vector3(0, 0.008, -0.52), m["accent"], X, 20, 6)
			_add_torus(parent, 0.026, 0.031, Vector3(0, 0.008, -0.64), m["accent"], X, 20, 6)
			_add_capsule(parent, 0.026, 0.19, Vector3(0, -0.030, -0.28), m["accent"], X, 18, 5)
			_add_rbox(parent, 0.030, 0.100, 0.040, Vector3(0, -0.076, 0.045), m["accent"], Vector3(-0.32, 0, 0), 0.40)
			_add_torus(parent, 0.012, 0.017, Vector3(0, -0.044, -0.005), m["tip"], Vector3(0, 0, PI * 0.5), 14, 6)
			muzzle = Vector3(0.0, 0.008, -0.69)
		"awp":
			_add_capsule(parent, 0.042, 0.50, Vector3(0, -0.004, -0.06), m["body"], X, 22, 6)
			_add_rbox(parent, 0.048, 0.092, 0.24, Vector3(0, -0.022, 0.25), m["body"], Vector3.ZERO, 0.44)
			_add_rbox(parent, 0.052, 0.10, 0.030, Vector3(0, -0.026, 0.38), m["accent"], Vector3.ZERO, 0.40)
			_add_capsule(parent, 0.038, 0.15, Vector3(0, 0.070, 0.20), m["tank"], X, 20, 8)
			_add_capsule(parent, 0.030, 0.13, Vector3(0, 0.064, 0.20), m["water"], X, 16, 6)
			_add_cyl(parent, 0.013, 0.015, 0.54, Vector3(0, 0.022, -0.55), m["accent"], PI * 0.5, 20)
			_add_cyl(parent, 0.020, 0.026, 0.050, Vector3(0, 0.022, -0.82), m["tip"], PI * 0.5, 18)
			_add_cyl(parent, 0.019, 0.019, 0.30, Vector3(0, 0.090, -0.06), m["dark"], PI * 0.5, 20)
			_add_cyl(parent, 0.027, 0.019, 0.090, Vector3(0, 0.090, -0.22), m["tip"], PI * 0.5, 20)
			_add_cyl(parent, 0.023, 0.019, 0.060, Vector3(0, 0.090, 0.09), m["tip"], PI * 0.5, 20)
			_add_cyl(parent, 0.021, 0.021, 0.010, Vector3(0, 0.090, 0.12), m["glass"], PI * 0.5, 18)
			_add_rbox(parent, 0.014, 0.040, 0.020, Vector3(0, 0.060, -0.10), m["dark"], Vector3.ZERO, 0.35)
			_add_rbox(parent, 0.014, 0.040, 0.020, Vector3(0, 0.060, 0.02), m["dark"], Vector3.ZERO, 0.35)
			_add_capsule(parent, 0.020, 0.11, Vector3(0, -0.078, 0.085), m["accent"], Vector3(-0.35, 0, 0), 16, 5)
			var bolt := Node3D.new()
			bolt.position = Vector3(0.034, 0.030, 0.05)
			_add_cyl(bolt, 0.0065, 0.0065, 0.040, Vector3(0.014, 0.0, 0.0), m["accent"], 0.0, 12).rotation.z = PI * 0.5
			_add_sphere(bolt, 0.014, Vector3(0.034, -0.004, 0.0), m["tip"], Vector3.ONE, 14, 8)
			parent.add_child(bolt)
			slide = bolt
			muzzle = Vector3(0.0, 0.022, -0.85)
		"p90":
			_add_rbox(parent, 0.062, 0.088, 0.40, Vector3(0, -0.012, -0.06), m["body"], Vector3.ZERO, 0.46)
			_add_sphere(parent, 0.064, Vector3(0, 0.082, 0.02), m["tank"], Vector3(0.9, 0.85, 1.25), 22, 12)
			_add_sphere(parent, 0.054, Vector3(0, 0.074, 0.02), m["water"], Vector3(0.9, 0.8, 1.25), 18, 10)
			_add_cyl(parent, 0.018, 0.018, 0.020, Vector3(0, 0.140, 0.04), m["tip"], 0.0, 14)
			_add_rbox(parent, 0.050, 0.020, 0.30, Vector3(0, 0.032, -0.10), m["accent"], Vector3.ZERO, 0.40)
			_add_cyl(parent, 0.015, 0.015, 0.14, Vector3(0, 0.008, -0.32), m["accent"], PI * 0.5, 16)
			_add_cyl(parent, 0.020, 0.024, 0.040, Vector3(0, 0.008, -0.40), m["tip"], PI * 0.5, 16)
			_add_capsule(parent, 0.020, 0.10, Vector3(0, -0.070, 0.04), m["accent"], Vector3(-0.30, 0, 0), 16, 5)
			_add_torus(parent, 0.013, 0.018, Vector3(0, -0.060, -0.03), m["tip"], Vector3(0, 0, PI * 0.5), 14, 6)
			muzzle = Vector3(0.0, 0.008, -0.42)
		"nova":
			_add_rbox(parent, 0.056, 0.070, 0.28, Vector3(0, 0, -0.02), m["body"], Vector3.ZERO, 0.44)
			_add_rbox(parent, 0.046, 0.080, 0.24, Vector3(0, -0.024, 0.22), m["body"], Vector3(0.16, 0, 0), 0.45)
			_add_rbox(parent, 0.050, 0.090, 0.030, Vector3(0, -0.040, 0.33), m["accent"], Vector3(0.16, 0, 0), 0.40)
			_add_capsule(parent, 0.034, 0.16, Vector3(0, 0.064, -0.02), m["tank"], X, 18, 8)
			_add_capsule(parent, 0.027, 0.14, Vector3(0, 0.059, -0.02), m["water"], X, 14, 6)
			_add_cyl(parent, 0.019, 0.019, 0.42, Vector3(0, 0.020, -0.38), m["accent"], PI * 0.5, 20)
			_add_rbox(parent, 0.090, 0.026, 0.060, Vector3(0, 0.020, -0.61), m["tip"], Vector3.ZERO, 0.45)
			for i in range(5):
				_add_cyl(parent, 0.005, 0.005, 0.012, Vector3(-0.032 + 0.016 * i, 0.020, -0.643), m["dark"], PI * 0.5, 8)
			slide = _add_capsule(parent, 0.029, 0.19, Vector3(0, -0.016, -0.32), m["accent"], X, 20, 6)
			_add_capsule(parent, 0.020, 0.11, Vector3(0, -0.070, 0.07), m["accent"], Vector3(-0.30, 0, 0), 16, 5)
			muzzle = Vector3(0.0, 0.020, -0.65)
		"deagle":
			_add_rbox(parent, 0.050, 0.050, 0.22, Vector3(0, 0.006, -0.10), m["body"], Vector3.ZERO, 0.42)
			slide = _add_rbox(parent, 0.044, 0.028, 0.20, Vector3(0, 0.040, -0.11), m["accent"], Vector3.ZERO, 0.42)
			_add_sphere(parent, 0.040, Vector3(0, 0.090, -0.07), m["tank"], Vector3(1.0, 0.9, 1.2), 18, 10)
			_add_sphere(parent, 0.032, Vector3(0, 0.084, -0.07), m["water"], Vector3(1.0, 0.85, 1.2), 14, 8)
			_add_cyl(parent, 0.013, 0.013, 0.016, Vector3(0, 0.130, -0.06), m["tip"], 0.0, 12)
			_add_cyl(parent, 0.017, 0.022, 0.050, Vector3(0, 0.010, -0.235), m["tip"], PI * 0.5, 16)
			_add_capsule(parent, 0.023, 0.115, Vector3(0, -0.056, -0.012), m["accent"], Vector3(-0.28, 0, 0), 16, 5)
			_add_torus(parent, 0.014, 0.020, Vector3(0, -0.022, -0.075), m["tip"], Vector3(0, 0, PI * 0.5), 14, 6)
			muzzle = Vector3(0.0, 0.010, -0.27)
		"usps":
			_add_rbox(parent, 0.040, 0.036, 0.18, Vector3(0, 0.008, -0.08), m["body"], Vector3.ZERO, 0.42)
			slide = _add_rbox(parent, 0.036, 0.024, 0.17, Vector3(0, 0.032, -0.09), m["accent"], Vector3.ZERO, 0.42)
			_add_capsule(parent, 0.020, 0.10, Vector3(0, 0.060, -0.05), m["tank"], X, 14, 6)
			_add_capsule(parent, 0.015, 0.085, Vector3(0, 0.057, -0.05), m["water"], X, 12, 5)
			_add_cyl(parent, 0.011, 0.011, 0.19, Vector3(0, 0.024, -0.28), m["tip"], PI * 0.5, 14)
			_add_torus(parent, 0.010, 0.014, Vector3(0, 0.024, -0.22), m["accent"], X, 14, 6)
			_add_torus(parent, 0.010, 0.014, Vector3(0, 0.024, -0.34), m["accent"], X, 14, 6)
			_add_capsule(parent, 0.019, 0.102, Vector3(0, -0.050, -0.012), m["accent"], Vector3(-0.25, 0, 0), 16, 5)
			_add_torus(parent, 0.012, 0.017, Vector3(0, -0.016, -0.068), m["tip"], Vector3(0, 0, PI * 0.5), 14, 6)
			muzzle = Vector3(0.0, 0.024, -0.39)
	if slide != null:
		slide.name = "Slide"
	return {"muzzle": muzzle, "slide": slide}

static func _build_bubble_item(parent: Node3D, kind: String, center: Vector3, size: float) -> void:
	var mats := _get_mats()
	match kind:
		"he_grenade":
			_add_sphere(parent, size, center, mats["balloon_water"], Vector3(1.0, 1.12, 1.0), 22, 14)
			_add_cyl(parent, size * 0.10, size * 0.26, size * 0.28, center + Vector3(0, size * 1.20, 0), mats["balloon_knot"], 0.0, 12)
			_add_sphere(parent, size * 0.14, center + Vector3(0, size * 1.38, 0), mats["balloon_knot"], Vector3.ONE, 10, 6)
			_add_sphere(parent, size * 0.18, center + Vector3(-size * 0.42, size * 0.48, size * 0.55), mats["bubble_shine"], Vector3.ONE, 10, 6)
		"flashbang":
			_add_sphere(parent, size, center, mats["bubble_stun"], Vector3.ONE, 22, 14)
			_add_sphere(parent, size * 0.36, center, mats["bubble_stun_core"], Vector3.ONE, 14, 8)
			_add_torus(parent, size * 0.92, size * 1.0, center, mats["bubble_shine"], Vector3(PI * 0.5, 0, 0), 22, 6)
			_add_sphere(parent, size * 0.16, center + Vector3(-size * 0.45, size * 0.45, size * 0.5), mats["bubble_shine"], Vector3.ONE, 10, 6)
		_:
			_add_sphere(parent, size * 0.78, center, mats["foam"], Vector3.ONE, 18, 10)
			_add_sphere(parent, size * 0.58, center + Vector3(size * 0.62, size * 0.30, 0.0), mats["foam"], Vector3.ONE, 14, 8)
			_add_sphere(parent, size * 0.52, center + Vector3(-size * 0.55, size * 0.36, size * 0.18), mats["foam"], Vector3.ONE, 14, 8)
			_add_sphere(parent, size * 0.48, center + Vector3(0.0, size * 0.72, -size * 0.10), mats["foam"], Vector3.ONE, 14, 8)

## Đám bọt của Bong Bóng Khói (khối cầu bọt dày, che tầm nhìn).
static func build_smoke_cloud(radius: float) -> Node3D:
	var mats := _get_mats()
	var root := Node3D.new()
	root.name = "SmokeBubbleCloud"
	var rng := RandomNumberGenerator.new()
	rng.seed = 7331
	_add_sphere(root, radius * 0.62, Vector3.ZERO, mats["foam"], Vector3(1.0, 0.82, 1.0), 20, 12)
	for i in range(16):
		var ang: float = float(i) / 16.0 * TAU + rng.randf() * 0.3
		var ring: float = radius * rng.randf_range(0.30, 0.62)
		var y: float = radius * rng.randf_range(-0.30, 0.42)
		var r: float = radius * rng.randf_range(0.28, 0.46)
		_add_sphere(root, r, Vector3(cos(ang) * ring, y, sin(ang) * ring), mats["foam" if i % 3 != 0 else "foam_shade"], Vector3.ONE, 14, 8)
	_set_shadow_mode(root, GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
	return root

# --- Chủ (boss chế độ Bắn Chủ) ----------------------------------------------

const OWNER_SHIRT_COLORS: Array[Color] = [Color("#5c8dd6"), Color("#e08a3c"), Color("#c62828")]

## Người chủ cao ~3.3 m: bụng phệ, đầu hói viền tóc, mí mắt chau, ria mép rậm, cằm hai ngấn, cầm chổi tay phải.
## Thân/chân/tay là các khối loft + ống spline liền mạch (hông lộ khớp). Pivot và hitbox giữ nguyên cho controller.
## Trả về các khớp để controller tự diễn hoạt: body_pivot, leg_l/r, torso_pivot, head_group, arm_l/r, broom.
static func build_owner_rig(bot_id: String, level: int = 1) -> Dictionary:
	var skin := _make_mat(Color("#e8b48f"), 0.55, 0.0)
	var skin_dark := _make_mat(Color("#cf9471"), 0.7, 0.0)
	var shirt_col: Color = OWNER_SHIRT_COLORS[clampi(level - 1, 0, 2)]
	var shirt := _make_mat(shirt_col, 0.85, 0.0)
	var shirt_trim := _make_mat(shirt_col.darkened(0.3), 0.85, 0.0)
	var pants := _make_mat(Color("#3e4a5c"), 0.9, 0.0)
	var belt := _make_mat(Color("#3b2a20"), 0.5, 0.1)
	var hair := _make_mat(Color("#6d6966"), 0.95, 0.0)
	var dark := _make_mat(Color("#2a1f1c"), 0.6, 0.0)
	var white := _make_mat(Color("#fafafa"), 0.3, 0.0)
	var slipper := _make_mat(Color("#8d6e63"), 0.8, 0.0)
	var wood := _make_mat(Color("#a1774f"), 0.7, 0.0)
	var straw := _make_mat(Color("#e0b85a"), 0.95, 0.0)
	var band := _make_mat(Color("#c62828"), 0.6, 0.0)

	var root := Node3D.new()
	root.name = "Owner_" + bot_id
	var body_pivot := Node3D.new()
	body_pivot.name = "body_pivot"
	root.add_child(body_pivot)

	# Chân: 1 ống quần liền từ hông tới mắt cá, gấu quần, cổ chân, dép lê
	var legs: Array[Node3D] = []
	for sx in [-1.0, 1.0]:
		var leg := Node3D.new()
		leg.name = "leg_l" if sx < 0.0 else "leg_r"
		leg.position = Vector3(0.24 * sx, 1.5, 0.0)
		body_pivot.add_child(leg)
		_add_organic_loft(leg, "owner_leg", [
			[Vector3(0.0, -1.36, 0.0), 0.118, 0.122],
			[Vector3(0.0, -1.10, -0.01), 0.140, 0.150],
			[Vector3(0.0, -0.78, 0.0), 0.160, 0.166],
			[Vector3(0.0, -0.45, 0.01), 0.185, 0.195],
			[Vector3(0.0, -0.10, 0.0), 0.212, 0.220],
			[Vector3(0.0, 0.06, 0.0), 0.200, 0.210],
		], pants, Vector3.ZERO, Vector3.ZERO, 28)
		_add_organic_loft(leg, "owner_hem", [
			[Vector3(0.0, -1.37, 0.0), 0.134, 0.138],
			[Vector3(0.0, -1.29, 0.0), 0.136, 0.140],
		], pants, Vector3.ZERO, Vector3.ZERO, 28)
		_add_organic_loft(leg, "owner_ankle", [
			[Vector3(0.0, -1.45, 0.01), 0.088, 0.094],
			[Vector3(0.0, -1.34, 0.0), 0.096, 0.100],
		], skin, Vector3.ZERO, Vector3.ZERO, 20)
		_add_organic_loft(leg, "owner_slipper", [
			[Vector3(0.0, -1.445, -0.14), 0.118, 0.050],
			[Vector3(0.0, -1.445, 0.0), 0.140, 0.056],
			[Vector3(0.0, -1.450, 0.18), 0.135, 0.050],
			[Vector3(0.0, -1.455, 0.30), 0.095, 0.036],
		], slipper, Vector3.ZERO, Vector3.ZERO, 24, true)
		_attach_hitbox(leg, Vector3(0.42, 1.45, 0.42), Vector3(0, -0.72, 0), GameTypes.HitRegion.LIMB, bot_id)
		legs.append(leg)

	# Hông quần ẩn dưới thắt lưng
	_add_organic_loft(body_pivot, "owner_pelvis", [
		[Vector3(0.0, 1.26, 0.0), 0.40, 0.28],
		[Vector3(0.0, 1.40, 0.0), 0.455, 0.315],
		[Vector3(0.0, 1.50, 0.01), 0.45, 0.31],
	], pants, Vector3.ZERO, Vector3.ZERO, 36)

	var torso := Node3D.new()
	torso.name = "torso_pivot"
	torso.position = Vector3(0, 1.48, 0)
	body_pivot.add_child(torso)
	# Thân áo 1 khối: eo -> bụng phệ -> ngực -> vai -> chân cổ
	_add_organic_loft(torso, "owner_torso", [
		[Vector3(0.0, -0.06, 0.0), 0.44, 0.30],
		[Vector3(0.0, 0.15, 0.06), 0.50, 0.40],
		[Vector3(0.0, 0.40, 0.10), 0.53, 0.44],
		[Vector3(0.0, 0.70, 0.05), 0.52, 0.36],
		[Vector3(0.0, 0.95, 0.0), 0.55, 0.30],
		[Vector3(0.0, 1.12, 0.0), 0.40, 0.24],
		[Vector3(0.0, 1.22, 0.0), 0.18, 0.16],
	], shirt, Vector3.ZERO, Vector3.ZERO, 40)
	_add_organic_loft(torso, "owner_belt", [
		[Vector3(0.0, -0.08, 0.004), 0.478, 0.342],
		[Vector3(0.0, 0.08, 0.044), 0.508, 0.400],
	], belt, Vector3.ZERO, Vector3.ZERO, 40)
	_add_rbox(torso, 0.11, 0.08, 0.03, Vector3(0, 0.03, 0.415), _make_mat(Color("#d4af37"), 0.3, 0.8), Vector3(-0.35, 0, 0), 0.3)
	for b in [[0.85, 0.346], [0.60, 0.455], [0.35, 0.526]]:
		_add_sphere(torso, 0.026, Vector3(0, float(b[0]), float(b[1])), white, Vector3(1.0, 1.0, 0.6), 12, 8)
	# Cổ áo
	_add_torus(torso, 0.15, 0.25, Vector3(0, 1.17, 0.0), shirt_trim, Vector3(0.12, 0, 0), 32, 10).scale = Vector3(1.0, 1.0, 0.92)
	# Cổ
	_add_organic_loft(torso, "owner_neck", [
		[Vector3(0.0, 1.14, 0.0), 0.19, 0.18],
		[Vector3(0.0, 1.30, 0.01), 0.17, 0.17],
		[Vector3(0.0, 1.42, 0.02), 0.17, 0.17],
	], skin, Vector3.ZERO, Vector3.ZERO, 24)
	_attach_hitbox(torso, Vector3(1.0, 1.12, 0.66), Vector3(0, 0.56, 0.04), GameTypes.HitRegion.CHEST, bot_id)

	# Đầu khó tính
	var head := Node3D.new()
	head.name = "head_group"
	head.position = Vector3(0, 1.38, 0.02)
	torso.add_child(head)
	_add_sphere(head, 0.3, Vector3(0, 0.12, 0), skin, Vector3(1.0, 1.1, 1.0), 36, 20)
	# Cằm hai ngấn
	_add_sphere(head, 0.2, Vector3(0, -0.12, 0.06), skin, Vector3(1.3, 0.6, 1.0), 28, 14)
	# Viền tóc hình móng ngựa quanh gáy + vài sợi tóc vuốt ngang đỉnh hói
	_add_spline_tube(head, "owner_hair_ring", [
		Vector3(-0.27, 0.17, 0.11), Vector3(-0.31, 0.15, -0.05), Vector3(-0.21, 0.15, -0.24),
		Vector3(0.0, 0.15, -0.31), Vector3(0.21, 0.15, -0.24), Vector3(0.31, 0.15, -0.05), Vector3(0.27, 0.17, 0.11),
	], [0.04, 0.06, 0.065, 0.065, 0.065, 0.06, 0.04] as Array[float], hair, 24, 10)
	for k in range(3):
		var hz: float = 0.06 - 0.1 * float(k)
		_add_spline_tube(head, "owner_hair_strand_%d" % k, [
			Vector3(-0.27, 0.26, hz - 0.02), Vector3(-0.12, 0.425, hz), Vector3(0.10, 0.43, hz), Vector3(0.25, 0.30, hz - 0.03),
		], [0.012, 0.014, 0.014, 0.010] as Array[float], hair, 8, 10)
	for sx in [-1.0, 1.0]:
		# Tai
		_add_sphere(head, 0.085, Vector3(0.31 * sx, 0.11, -0.01), skin_dark, Vector3(0.42, 1.0, 0.68), 16, 10).rotation = Vector3(0, -0.35 * sx, 0)
		# Mắt + mí trên sụp xuống phía mũi (nhìn cau có)
		_add_sphere(head, 0.05, Vector3(0.11 * sx, 0.16, 0.27), white, Vector3(1.0, 0.8, 0.6), 16, 10)
		_add_sphere(head, 0.022, Vector3(0.105 * sx, 0.152, 0.296), dark, Vector3.ONE, 12, 8)
		_add_dome(head, 0.056, Vector3(0.11 * sx, 0.152, 0.272), skin_dark, Vector3(1.0, 0.55, 0.68)).rotation = Vector3(0.25, 0, -0.38 * sx)
		# Lông mày rậm xếch xuống sống mũi
		_add_spline_tube(head, "owner_brow_%d" % int(sx), [
			Vector3(0.19 * sx, 0.255, 0.215), Vector3(0.12 * sx, 0.245, 0.262), Vector3(0.04 * sx, 0.205, 0.292),
		], [0.020, 0.026, 0.022] as Array[float], hair, 10, 8)
	# Nếp nhăn trán
	for wy in [0.31, 0.35]:
		var rz: float = 0.3 * sqrt(1.0 - pow((wy - 0.12) / 0.33, 2.0))
		_add_spline_tube(head, "owner_wrinkle_%d" % int(wy * 100), [
			Vector3(-0.12, wy - 0.01, sqrt(rz * rz - 0.0144)), Vector3(0.0, wy, rz), Vector3(0.12, wy - 0.01, sqrt(rz * rz - 0.0144)),
		], [0.007, 0.008, 0.007] as Array[float], skin_dark, 8, 6)
	# Mũi to tròn
	_add_organic_loft(head, "owner_nose_bridge", [
		[Vector3(0.0, 0.19, 0.27), 0.035, 0.03],
		[Vector3(0.0, 0.11, 0.30), 0.045, 0.04],
	], skin, Vector3.ZERO, Vector3.ZERO, 16)
	_add_sphere(head, 0.068, Vector3(0, 0.075, 0.315), skin_dark, Vector3(1.0, 0.95, 0.95), 20, 12)
	# Ria mép rậm, hai đầu xệ xuống
	_add_spline_tube(head, "owner_mustache", [
		Vector3(-0.15, -0.06, 0.225), Vector3(-0.09, 0.0, 0.282), Vector3(0.0, 0.012, 0.305),
		Vector3(0.09, 0.0, 0.282), Vector3(0.15, -0.06, 0.225),
	], [0.018, 0.034, 0.038, 0.034, 0.018] as Array[float], hair, 14, 12)
	# Miệng trề (cong xuống)
	_add_spline_tube(head, "owner_mouth", [
		Vector3(-0.09, -0.118, 0.232), Vector3(0.0, -0.088, 0.256), Vector3(0.09, -0.118, 0.232),
	], [0.010, 0.012, 0.010] as Array[float], dark, 8, 8)
	_attach_hitbox(head, Vector3(0.6, 0.66, 0.6), Vector3(0, 0.12, 0), GameTypes.HitRegion.HEAD, bot_id)

	# Tay: pivot ở vai; tay áo ngắn + cánh tay liền 1 ống + bàn tay mập
	var arms: Array[Node3D] = []
	for sx in [-1.0, 1.0]:
		var arm := Node3D.new()
		arm.name = "arm_l" if sx < 0.0 else "arm_r"
		arm.position = Vector3(0.6 * sx, 1.0, 0.0)
		torso.add_child(arm)
		_add_spline_tube(arm, "owner_sleeve_%d" % int(sx), [
			Vector3(-0.12 * sx, 0.06, 0.0), Vector3(0.0, -0.08, 0.0), Vector3(0.03 * sx, -0.40, 0.02),
		], [0.20, 0.19, 0.175] as Array[float], shirt, 24, 8)
		_add_spline_tube(arm, "owner_arm_%d" % int(sx), [
			Vector3(0.0, -0.10, 0.0), Vector3(0.035 * sx, -0.30, 0.015), Vector3(0.03 * sx, -0.62, 0.06),
			Vector3(0.0, -0.95, 0.12), Vector3(0.0, -1.03, 0.13),
		], [0.14, 0.135, 0.125, 0.10, 0.095] as Array[float], skin, 24, 10)
		_add_sphere(arm, 0.13, Vector3(0, -1.10, 0.13), skin, Vector3(0.85, 1.05, 0.78), 20, 12)
		_add_spline_tube(arm, "owner_thumb_%d" % int(sx), [
			Vector3(-0.05 * sx, -1.06, 0.17), Vector3(-0.08 * sx, -1.12, 0.22), Vector3(-0.07 * sx, -1.17, 0.24),
		], [0.04, 0.036, 0.03] as Array[float], skin, 12, 6)
		arms.append(arm)

	# Chổi cầm ở tay phải
	var broom := Node3D.new()
	broom.name = "broom"
	broom.position = Vector3(0, -1.10, 0.14)
	broom.rotation = Vector3(-1.2, 0, 0)
	arms[1].add_child(broom)
	_add_cyl(broom, 0.035, 0.035, 1.9, Vector3(0, 0.3, 0), wood, 0.0, 14)
	_add_sphere(broom, 0.045, Vector3(0, 1.25, 0), wood, Vector3.ONE, 12, 8)
	_add_organic_loft(broom, "owner_broom_head", [
		[Vector3(0.0, -1.12, 0.0), 0.30, 0.09],
		[Vector3(0.0, -0.90, 0.0), 0.27, 0.085],
		[Vector3(0.0, -0.66, 0.0), 0.13, 0.07],
		[Vector3(0.0, -0.58, 0.0), 0.06, 0.05],
	], straw, Vector3.ZERO, Vector3.ZERO, 24)
	_add_cyl(broom, 0.10, 0.12, 0.08, Vector3(0, -0.66, 0), band, 0.0, 20)

	_set_shadow_mode(root, GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
	return {
		"root": root,
		"body_pivot": body_pivot,
		"leg_l": legs[0],
		"leg_r": legs[1],
		"torso_pivot": torso,
		"head_group": head,
		"arm_l": arms[0],
		"arm_r": arms[1],
		"broom": broom,
		"shirt_mat": shirt,
		"muzzle_point": broom,
	}
