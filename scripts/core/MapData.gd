class_name MapData
extends RefCounted

const DEFAULT_MAP_ID: String = "dust_sector"
const MAP_HALF_SIZE: float = 34.0
const PLAYER_SPAWN: Vector3 = Vector3(0.0, 0.0, 24.0)
const PLAYER_SPAWN_YAW: float = 0.0

const BOT_NAMES: Array[String] = [
	"Bubbles",
	"Sunny",
	"Poppy",
	"Sky",
	"Mint",
	"Pearl",
	"Splash",
	"Wave",
	"Mango",
	"Kiwi",
]

const CT_BOT_NAMES: Array[String] = [
	"Biscuit",
	"Waffle",
	"Pudding",
	"Coco",
	"Mochi",
	"Cookie",
	"Pepper",
	"Peanut",
	"Toffee",
	"Honey",
]

const T_BOT_NAMES: Array[String] = [
	"Luna",
	"Nori",
	"Miso",
	"Peach",
	"Berry",
	"Jelly",
	"Bean",
	"Taro",
	"Chai",
	"Maple",
]

const MAP_ORDER: Array[String] = [
	"dust_sector",
	"cargo_dock",
	"old_citadel",
	"snow_outpost",
	"killhouse",
	"night_refinery",
	"owner_house",
]

# Legacy Dust Sector defaults kept for backwards compatibility
const MAP_PROPS: Array[Dictionary] = [
	# Central Mid Archway Pillars & Overhead Beam
	{"id": "mid_pillar_w", "kind": "wall", "x": -5.5, "y": 0.0, "z": 4.0, "w": 3.0, "h": 4.5, "d": 3.0, "penetrable": false},
	{"id": "mid_pillar_e", "kind": "wall", "x": 5.5, "y": 0.0, "z": 4.0, "w": 3.0, "h": 4.5, "d": 3.0, "penetrable": false},
	{"id": "mid_arch_lintel", "kind": "arch", "x": 0.0, "y": 3.6, "z": 4.0, "w": 14.0, "h": 1.4, "d": 3.0, "penetrable": false},

	# Mid Tactical Cover
	{"id": "mid_xbox", "kind": "crate", "x": -2.2, "y": 0.0, "z": -2.5, "w": 2.2, "h": 1.7, "d": 2.2, "penetrable": true},
	{"id": "mid_crate_low", "kind": "crate", "x": 3.2, "y": 0.0, "z": -6.5, "w": 1.8, "h": 1.35, "d": 1.8, "penetrable": true},

	# Courtyard flanking walls
	{"id": "div_wall_sw", "kind": "wall", "x": -12.0, "y": 0.0, "z": 10.0, "w": 2.0, "h": 3.8, "d": 9.0, "penetrable": false},
	{"id": "div_wall_se", "kind": "wall", "x": 12.0, "y": 0.0, "z": 10.0, "w": 2.0, "h": 3.8, "d": 9.0, "penetrable": false},
	{"id": "div_wall_nw", "kind": "wall", "x": -12.0, "y": 0.0, "z": -12.0, "w": 2.0, "h": 3.8, "d": 9.0, "penetrable": false},
	{"id": "div_wall_ne", "kind": "wall", "x": 12.0, "y": 0.0, "z": -12.0, "w": 2.0, "h": 3.8, "d": 9.0, "penetrable": false},

	# West A-Site
	{"id": "a_container_blue", "kind": "container", "x": -22.0, "y": 0.0, "z": -4.0, "w": 3.2, "h": 2.8, "d": 7.5, "penetrable": false, "tint": Color("#2c4b66")},
	{"id": "a_container_rust", "kind": "container", "x": -25.0, "y": 0.0, "z": 11.0, "w": 7.0, "h": 2.8, "d": 3.2, "penetrable": false, "tint": Color("#7c3e2b")},
	{"id": "a_crate_site_1", "kind": "crate", "x": -18.0, "y": 0.0, "z": -14.0, "w": 2.2, "h": 2.0, "d": 2.2, "penetrable": true},
	{"id": "a_crate_site_2", "kind": "crate", "x": -20.5, "y": 0.0, "z": -14.0, "w": 1.8, "h": 1.4, "d": 1.8, "penetrable": true},
	{"id": "a_sandbag_1", "kind": "sandbag", "x": -16.0, "y": 0.0, "z": 2.0, "w": 3.0, "h": 1.05, "d": 1.0, "penetrable": true},
	{"id": "a_barrel_1", "kind": "barrel", "x": -19.8, "y": 0.0, "z": -11.8, "w": 0.9, "h": 1.25, "d": 0.9, "penetrable": true},

	# East B-Site
	{"id": "b_platform", "kind": "ramp_block", "x": 22.0, "y": 0.0, "z": -4.0, "w": 8.0, "h": 1.2, "d": 8.0, "penetrable": false},
	{"id": "b_step_1", "kind": "ramp_block", "x": 22.0, "y": 0.0, "z": 1.0, "w": 4.0, "h": 0.45, "d": 2.0, "penetrable": false},
	{"id": "b_step_2", "kind": "ramp_block", "x": 22.0, "y": 0.0, "z": -0.2, "w": 4.0, "h": 0.85, "d": 1.2, "penetrable": false},
	{"id": "b_crate_top", "kind": "crate", "x": 23.5, "y": 1.2, "z": -5.5, "w": 1.8, "h": 1.5, "d": 1.8, "penetrable": true},
	{"id": "b_container_olive", "kind": "container", "x": 25.0, "y": 0.0, "z": 12.0, "w": 6.8, "h": 2.8, "d": 3.1, "penetrable": false, "tint": Color("#45583a")},
	{"id": "b_crate_mid_e", "kind": "crate", "x": 18.0, "y": 0.0, "z": -15.0, "w": 2.0, "h": 1.8, "d": 2.0, "penetrable": true},
	{"id": "b_sandbag_e", "kind": "sandbag", "x": 16.0, "y": 0.0, "z": 3.0, "w": 3.0, "h": 1.05, "d": 1.0, "penetrable": true},
	{"id": "b_barrel_e", "kind": "barrel", "x": 19.6, "y": 0.0, "z": -13.2, "w": 0.9, "h": 1.25, "d": 0.9, "penetrable": true},

	# North Plaza
	{"id": "north_sandbag_c", "kind": "sandbag", "x": 0.0, "y": 0.0, "z": -19.0, "w": 4.5, "h": 1.1, "d": 1.1, "penetrable": true},
	{"id": "north_crate_w", "kind": "crate", "x": -7.0, "y": 0.0, "z": -23.0, "w": 2.1, "h": 1.8, "d": 2.1, "penetrable": true},
	{"id": "north_crate_e", "kind": "crate", "x": 7.0, "y": 0.0, "z": -23.0, "w": 2.1, "h": 1.8, "d": 2.1, "penetrable": true},

	# South Spawn Flank Cover
	{"id": "south_crate_w", "kind": "crate", "x": -7.5, "y": 0.0, "z": 19.0, "w": 1.8, "h": 1.4, "d": 1.8, "penetrable": true},
	{"id": "south_crate_e", "kind": "crate", "x": 7.5, "y": 0.0, "z": 19.0, "w": 1.8, "h": 1.4, "d": 1.8, "penetrable": true},
	{"id": "south_barrel", "kind": "barrel", "x": -5.4, "y": 0.0, "z": 19.2, "w": 0.9, "h": 1.25, "d": 0.9, "penetrable": true},
]

const COVER_SPOTS: Array[Vector3] = [
	Vector3(-2.2, 0.0, -5.2),
	Vector3(3.2, 0.0, -9.0),
	Vector3(-18.0, 0.0, -17.0),
	Vector3(-19.0, 0.0, -4.0),
	Vector3(18.0, 0.0, -18.0),
	Vector3(22.0, 1.2, -7.5),
	Vector3(0.0, 0.0, -21.5),
	Vector3(-7.0, 0.0, -26.0),
	Vector3(7.0, 0.0, -26.0),
	Vector3(-16.0, 0.0, 0.0),
	Vector3(16.0, 0.0, 1.0),
]

static var _maps_cache: Dictionary = {}

static func _build_standard_team_spawns(half_size: float, z_ct: float, z_t: float) -> Dictionary:
	var spread: float = minf(22.0, half_size - 6.0)
	var ct_list: Array[Vector3] = [
		Vector3(0.0, 0.0, z_ct),
		Vector3(-4.5, 0.0, z_ct + 1.5),
		Vector3(4.5, 0.0, z_ct + 1.5),
		Vector3(-9.5, 0.0, z_ct + 1.0),
		Vector3(9.5, 0.0, z_ct + 1.0),
		Vector3(-14.5, 0.0, z_ct + 2.0),
		Vector3(14.5, 0.0, z_ct + 2.0),
		Vector3(-3.0, 0.0, z_ct + 4.5),
		Vector3(3.0, 0.0, z_ct + 4.5),
		Vector3(0.0, 0.0, minf(half_size - 3.0, z_ct + 5.2)),
	]
	var t_list: Array[Vector3] = [
		Vector3(0.0, 0.0, z_t),
		Vector3(-4.5, 0.0, z_t - 1.5),
		Vector3(4.5, 0.0, z_t - 1.5),
		Vector3(-11.0, 0.0, z_t - 1.0),
		Vector3(11.0, 0.0, z_t - 1.0),
		Vector3(-minf(16.5, spread), 0.0, z_t - 2.0),
		Vector3(minf(16.5, spread), 0.0, z_t - 2.0),
		Vector3(-3.0, 0.0, z_t - 4.2),
		Vector3(3.0, 0.0, z_t - 4.2),
		Vector3(0.0, 0.0, maxf(-half_size + 3.0, z_t - 5.0)),
	]
	return {"ct": ct_list, "t": t_list}

static func _ensure_maps() -> void:
	if not _maps_cache.is_empty():
		return

	# 1. DUST SECTOR (Bomb Defusal)
	var dust_spawns := _build_standard_team_spawns(34.0, 24.0, -26.5)
	_maps_cache["dust_sector"] = {
		"id": "dust_sector",
		"name_key": "map_dust_sector",
		"mode": GameTypes.MapMode.BOMB,
		"half_size": 34.0,
		"props": MAP_PROPS,
		"cover_spots": COVER_SPOTS,
		"ct_spawns": dust_spawns["ct"],
		"t_spawns": dust_spawns["t"],
		"bomb_sites": [
			{"label": "A", "pos": Vector3(-20.0, 0.0, -10.0), "radius": 5.5},
			{"label": "B", "pos": Vector3(22.0, 1.2, -4.0), "radius": 5.5},
		],
		"theme": {
			"style": "backyard",
			"sky_top": Color("#4aa3e8"),
			"sky_horizon": Color("#cdeaf7"),
			"ground_bottom": Color("#3d6b2a"),
			"ground_horizon": Color("#86b86a"),
			"ambient": Color("#9cb8d0"),
			"ambient_energy": 0.36,
			"fog_color": Color("#cfe6f2"),
			"fog_density": 0.0036,
			"sun_color": Color("#fff0d8"),
			"sun_energy": 1.08,
			"sun_pos": Vector3(34.0, 36.0, 26.0),
			"rim_color": Color("#8fb2d4"),
			"rim_energy": 0.18,
			"outer_floor": Color("#5f9e3c"),
			"floor_tex": "grass",
			"floor_tint": Color.WHITE,
			"wall_tint": Color.WHITE,
			"trim_color": Color("#8a5a32"),
			"rock_color": Color("#3f7f3a"),
			"landmark": "house",
			"radar_bg": Color("#181511"),
		},
	}

	# 2. CARGO DOCK (Bomb Defusal — Industrial Harbor)
	var dock_props: Array[Dictionary] = [
		# Central gantry crane pillars & overhead beam
		{"id": "dock_crane_w", "kind": "wall", "x": -7.5, "y": 0.0, "z": 0.0, "w": 2.4, "h": 5.2, "d": 2.4, "penetrable": false},
		{"id": "dock_crane_e", "kind": "wall", "x": 7.5, "y": 0.0, "z": 0.0, "w": 2.4, "h": 5.2, "d": 2.4, "penetrable": false},
		{"id": "dock_crane_beam", "kind": "arch", "x": 0.0, "y": 4.4, "z": 0.0, "w": 17.5, "h": 1.2, "d": 2.2, "penetrable": false},
		# Mid containers & barrels
		{"id": "dock_mid_c1", "kind": "container", "x": -2.5, "y": 0.0, "z": 7.5, "w": 6.6, "h": 2.8, "d": 2.8, "penetrable": false, "tint": Color("#b45309")},
		{"id": "dock_mid_c2", "kind": "container", "x": 3.5, "y": 0.0, "z": -7.5, "w": 6.6, "h": 2.8, "d": 2.8, "penetrable": false, "tint": Color("#1d4ed8")},
		{"id": "dock_mid_crate", "kind": "crate", "x": 0.0, "y": 0.0, "z": 0.0, "w": 2.2, "h": 1.5, "d": 2.2, "penetrable": true},
		{"id": "dock_mid_barrel_w", "kind": "barrel", "x": -4.0, "y": 0.0, "z": -2.8, "w": 1.0, "h": 1.3, "d": 1.0, "penetrable": true},
		{"id": "dock_mid_barrel_e", "kind": "barrel", "x": 4.0, "y": 0.0, "z": 2.8, "w": 1.0, "h": 1.3, "d": 1.0, "penetrable": true},
		# West A-Site Container Yard
		{"id": "dock_a_c1", "kind": "container", "x": -16.5, "y": 0.0, "z": -13.0, "w": 3.0, "h": 2.8, "d": 8.0, "penetrable": false, "tint": Color("#9a3412")},
		{"id": "dock_a_c2", "kind": "container", "x": -25.0, "y": 0.0, "z": -5.0, "w": 3.0, "h": 2.8, "d": 8.0, "penetrable": false, "tint": Color("#1e3a5f")},
		{"id": "dock_a_c2_top", "kind": "container", "x": -25.0, "y": 2.8, "z": -5.0, "w": 3.0, "h": 2.6, "d": 7.6, "penetrable": false, "tint": Color("#3f6212")},
		{"id": "dock_a_c3", "kind": "container", "x": -19.0, "y": 0.0, "z": 9.5, "w": 7.5, "h": 2.8, "d": 3.0, "penetrable": false, "tint": Color("#374151")},
		{"id": "dock_a_crate", "kind": "crate", "x": -18.5, "y": 0.0, "z": -3.5, "w": 2.2, "h": 1.7, "d": 2.2, "penetrable": true},
		{"id": "dock_a_sandbag", "kind": "sandbag", "x": -13.5, "y": 0.0, "z": 2.0, "w": 3.4, "h": 1.1, "d": 1.1, "penetrable": true},
		# East B-Site Pier & Ramp
		{"id": "dock_b_plat", "kind": "ramp_block", "x": 21.0, "y": 0.0, "z": 2.0, "w": 8.5, "h": 1.1, "d": 8.5, "penetrable": false},
		{"id": "dock_b_step1", "kind": "ramp_block", "x": 21.0, "y": 0.0, "z": 7.0, "w": 4.2, "h": 0.45, "d": 1.8, "penetrable": false},
		{"id": "dock_b_step2", "kind": "ramp_block", "x": 21.0, "y": 0.0, "z": 5.8, "w": 4.2, "h": 0.85, "d": 1.2, "penetrable": false},
		{"id": "dock_b_c1", "kind": "container", "x": 16.5, "y": 0.0, "z": -12.5, "w": 7.4, "h": 2.8, "d": 3.0, "penetrable": false, "tint": Color("#14532d")},
		{"id": "dock_b_c2", "kind": "container", "x": 26.0, "y": 0.0, "z": -8.0, "w": 3.0, "h": 2.8, "d": 7.4, "penetrable": false, "tint": Color("#7c2d12")},
		{"id": "dock_b_crate", "kind": "crate", "x": 23.0, "y": 1.1, "z": 0.5, "w": 1.8, "h": 1.4, "d": 1.8, "penetrable": true},
		{"id": "dock_b_sandbag", "kind": "sandbag", "x": 13.5, "y": 0.0, "z": -3.0, "w": 3.2, "h": 1.1, "d": 1.1, "penetrable": true},
		# North & South Spawn Baffles
		{"id": "dock_n_wall_w", "kind": "wall", "x": -11.0, "y": 0.0, "z": -20.0, "w": 6.0, "h": 3.0, "d": 1.8, "penetrable": false},
		{"id": "dock_n_wall_e", "kind": "wall", "x": 11.0, "y": 0.0, "z": -20.0, "w": 6.0, "h": 3.0, "d": 1.8, "penetrable": false},
		{"id": "dock_s_crate_w", "kind": "crate", "x": -9.0, "y": 0.0, "z": 18.0, "w": 2.4, "h": 1.6, "d": 2.4, "penetrable": true},
		{"id": "dock_s_crate_e", "kind": "crate", "x": 9.0, "y": 0.0, "z": 18.0, "w": 2.4, "h": 1.6, "d": 2.4, "penetrable": true},
	]
	var dock_spawns := _build_standard_team_spawns(34.0, 24.5, -26.0)
	_maps_cache["cargo_dock"] = {
		"id": "cargo_dock",
		"name_key": "map_cargo_dock",
		"mode": GameTypes.MapMode.BOMB,
		"half_size": 34.0,
		"props": dock_props,
		"cover_spots": [
			Vector3(-2.5, 0.0, 4.0), Vector3(3.5, 0.0, -4.0), Vector3(-19.5, 0.0, -7.0),
			Vector3(-14.0, 0.0, 4.5), Vector3(17.0, 0.0, -8.5), Vector3(21.0, 1.1, -0.5),
			Vector3(12.5, 0.0, 0.0), Vector3(-11.0, 0.0, -16.5), Vector3(11.0, 0.0, -16.5),
		],
		"ct_spawns": dock_spawns["ct"],
		"t_spawns": dock_spawns["t"],
		"bomb_sites": [
			{"label": "A", "pos": Vector3(-20.5, 0.0, -7.5), "radius": 5.5},
			{"label": "B", "pos": Vector3(21.0, 1.1, 2.0), "radius": 5.5},
		],
		"theme": {
			"style": "waterpark",
			"sky_top": Color("#2e9be6"),
			"sky_horizon": Color("#bfe9fb"),
			"ground_bottom": Color("#1f6f9c"),
			"ground_horizon": Color("#5cb8e0"),
			"ambient": Color("#9fc6df"),
			"ambient_energy": 0.38,
			"fog_color": Color("#d2eefa"),
			"fog_density": 0.0032,
			"sun_color": Color("#ffd7a8"),
			"sun_energy": 1.12,
			"sun_pos": Vector3(-38.0, 24.0, 30.0),
			"rim_color": Color("#6e9bc4"),
			"rim_energy": 0.22,
			"outer_floor": Color("#4fc3f7"),
			"floor_tex": "pool_tiles",
			"floor_tint": Color("#ffffff"),
			"wall_tint": Color("#e0f2f7"),
			"trim_color": Color("#0288d1"),
			"rock_color": Color("#4caf50"),
			"landmark": "slide_tower",
			"radar_bg": Color("#11171f"),
		},
	}

	# 3. OLD CITADEL (Bomb Defusal — Limestone Courtyard)
	var citadel_props: Array[Dictionary] = [
		# Central courtyard fountain / obelisk & colonnades
		{"id": "cit_mid_obelisk", "kind": "wall", "x": 0.0, "y": 0.0, "z": 0.0, "w": 3.4, "h": 3.4, "d": 3.4, "penetrable": false},
		{"id": "cit_mid_step_w", "kind": "sandbag", "x": -5.5, "y": 0.0, "z": -1.5, "w": 3.0, "h": 1.1, "d": 1.2, "penetrable": true},
		{"id": "cit_mid_step_e", "kind": "sandbag", "x": 5.5, "y": 0.0, "z": 1.5, "w": 3.0, "h": 1.1, "d": 1.2, "penetrable": true},
		# Cloister divider walls with arches
		{"id": "cit_wall_w1", "kind": "wall", "x": -11.5, "y": 0.0, "z": 8.0, "w": 2.2, "h": 4.2, "d": 11.0, "penetrable": false},
		{"id": "cit_wall_e1", "kind": "wall", "x": 11.5, "y": 0.0, "z": 8.0, "w": 2.2, "h": 4.2, "d": 11.0, "penetrable": false},
		{"id": "cit_wall_w2", "kind": "wall", "x": -11.5, "y": 0.0, "z": -11.0, "w": 2.2, "h": 4.2, "d": 10.0, "penetrable": false},
		{"id": "cit_wall_e2", "kind": "wall", "x": 11.5, "y": 0.0, "z": -11.0, "w": 2.2, "h": 4.2, "d": 10.0, "penetrable": false},
		{"id": "cit_arch_w", "kind": "arch", "x": -11.5, "y": 3.2, "z": -1.5, "w": 2.4, "h": 1.2, "d": 9.5, "penetrable": false},
		{"id": "cit_arch_e", "kind": "arch", "x": 11.5, "y": 3.2, "z": -1.5, "w": 2.4, "h": 1.2, "d": 9.5, "penetrable": false},
		# West A-Site Plaza
		{"id": "cit_a_pillar", "kind": "wall", "x": -22.0, "y": 0.0, "z": -12.0, "w": 3.2, "h": 4.6, "d": 3.2, "penetrable": false},
		{"id": "cit_a_crate1", "kind": "crate", "x": -18.5, "y": 0.0, "z": -14.5, "w": 2.2, "h": 1.9, "d": 2.2, "penetrable": true},
		{"id": "cit_a_crate2", "kind": "crate", "x": -24.5, "y": 0.0, "z": -4.0, "w": 2.4, "h": 1.6, "d": 2.4, "penetrable": true},
		{"id": "cit_a_wall_s", "kind": "wall", "x": -22.0, "y": 0.0, "z": 6.0, "w": 8.0, "h": 3.0, "d": 2.0, "penetrable": false},
		# East B-Site Sanctuary
		{"id": "cit_b_pillar", "kind": "wall", "x": 22.0, "y": 0.0, "z": -12.0, "w": 3.2, "h": 4.6, "d": 3.2, "penetrable": false},
		{"id": "cit_b_crate1", "kind": "crate", "x": 18.5, "y": 0.0, "z": -14.5, "w": 2.2, "h": 1.9, "d": 2.2, "penetrable": true},
		{"id": "cit_b_crate2", "kind": "crate", "x": 24.5, "y": 0.0, "z": -4.0, "w": 2.4, "h": 1.6, "d": 2.4, "penetrable": true},
		{"id": "cit_b_wall_s", "kind": "wall", "x": 22.0, "y": 0.0, "z": 6.0, "w": 8.0, "h": 3.0, "d": 2.0, "penetrable": false},
		# North & South arches/cover
		{"id": "cit_n_barricade", "kind": "sandbag", "x": 0.0, "y": 0.0, "z": -16.5, "w": 5.0, "h": 1.15, "d": 1.2, "penetrable": true},
		{"id": "cit_s_barricade", "kind": "sandbag", "x": 0.0, "y": 0.0, "z": 16.5, "w": 5.0, "h": 1.15, "d": 1.2, "penetrable": true},
		{"id": "cit_n_crate_w", "kind": "crate", "x": -6.5, "y": 0.0, "z": -19.5, "w": 2.0, "h": 1.6, "d": 2.0, "penetrable": true},
		{"id": "cit_n_crate_e", "kind": "crate", "x": 6.5, "y": 0.0, "z": -19.5, "w": 2.0, "h": 1.6, "d": 2.0, "penetrable": true},
	]
	var cit_spawns := _build_standard_team_spawns(34.0, 24.5, -26.0)
	_maps_cache["old_citadel"] = {
		"id": "old_citadel",
		"name_key": "map_old_citadel",
		"mode": GameTypes.MapMode.BOMB,
		"half_size": 34.0,
		"props": citadel_props,
		"cover_spots": [
			Vector3(-3.5, 0.0, 0.0), Vector3(3.5, 0.0, 0.0), Vector3(-18.5, 0.0, -10.5),
			Vector3(18.5, 0.0, -10.5), Vector3(-16.5, 0.0, 1.5), Vector3(16.5, 0.0, 1.5),
			Vector3(0.0, 0.0, -14.0), Vector3(0.0, 0.0, 14.0), Vector3(-22.0, 0.0, 9.5), Vector3(22.0, 0.0, 9.5),
		],
		"ct_spawns": cit_spawns["ct"],
		"t_spawns": cit_spawns["t"],
		"bomb_sites": [
			{"label": "A", "pos": Vector3(-20.0, 0.0, -9.0), "radius": 5.5},
			{"label": "B", "pos": Vector3(20.0, 0.0, -9.0), "radius": 5.5},
		],
		"theme": {
			"style": "kitchen",
			"sky_top": Color("#f1e4cf"),
			"sky_horizon": Color("#fbf3e6"),
			"ground_bottom": Color("#d9c6a6"),
			"ground_horizon": Color("#efe2cc"),
			"ambient": Color("#d8cbb6"),
			"ambient_energy": 0.40,
			"fog_color": Color("#f3e8d6"),
			"fog_density": 0.0028,
			"sun_color": Color("#fff5e0"),
			"sun_energy": 1.12,
			"sun_pos": Vector3(28.0, 42.0, -24.0),
			"rim_color": Color("#90b8db"),
			"rim_energy": 0.20,
			"outer_floor": Color("#d9c6a6"),
			"floor_tex": "checker",
			"floor_tint": Color("#ffffff"),
			"wall_tint": Color("#f3e3c3"),
			"trim_color": Color("#8d5a34"),
			"rock_color": Color("#e6d6bb"),
			"landmark": "kitchen_window",
			"radar_bg": Color("#1b1713"),
		},
	}

	# 4. SNOW OUTPOST (Team Battle — Arctic Research Base)
	var snow_props: Array[Dictionary] = [
		# Central Helipad Bunker Platform
		{"id": "snow_heli_plat", "kind": "ramp_block", "x": 0.0, "y": 0.0, "z": 0.0, "w": 10.0, "h": 1.0, "d": 10.0, "penetrable": false},
		{"id": "snow_heli_s1", "kind": "ramp_block", "x": 0.0, "y": 0.0, "z": 6.0, "w": 4.2, "h": 0.5, "d": 2.0, "penetrable": false},
		{"id": "snow_heli_n1", "kind": "ramp_block", "x": 0.0, "y": 0.0, "z": -6.0, "w": 4.2, "h": 0.5, "d": 2.0, "penetrable": false},
		{"id": "snow_heli_crate_w", "kind": "crate", "x": -3.2, "y": 1.0, "z": -2.2, "w": 1.8, "h": 1.4, "d": 1.8, "penetrable": true},
		{"id": "snow_heli_crate_e", "kind": "crate", "x": 3.2, "y": 1.0, "z": 2.2, "w": 1.8, "h": 1.4, "d": 1.8, "penetrable": true},
		# Reinforced Concrete Bunkers (West & East)
		{"id": "snow_bunker_w1", "kind": "wall", "x": -16.0, "y": 0.0, "z": 0.0, "w": 3.0, "h": 3.6, "d": 12.0, "penetrable": false},
		{"id": "snow_bunker_e1", "kind": "wall", "x": 16.0, "y": 0.0, "z": 0.0, "w": 3.0, "h": 3.6, "d": 12.0, "penetrable": false},
		{"id": "snow_cont_nw", "kind": "container", "x": -22.5, "y": 0.0, "z": -13.0, "w": 7.0, "h": 2.8, "d": 3.2, "penetrable": false, "tint": Color("#335c67")},
		{"id": "snow_cont_ne", "kind": "container", "x": 22.5, "y": 0.0, "z": -13.0, "w": 7.0, "h": 2.8, "d": 3.2, "penetrable": false, "tint": Color("#335c67")},
		{"id": "snow_cont_sw", "kind": "container", "x": -22.5, "y": 0.0, "z": 13.0, "w": 7.0, "h": 2.8, "d": 3.2, "penetrable": false, "tint": Color("#9e2a2b")},
		{"id": "snow_cont_se", "kind": "container", "x": 22.5, "y": 0.0, "z": 13.0, "w": 7.0, "h": 2.8, "d": 3.2, "penetrable": false, "tint": Color("#9e2a2b")},
		# Trenches & Snow Sandbags
		{"id": "snow_sb_nw", "kind": "sandbag", "x": -9.0, "y": 0.0, "z": -14.0, "w": 4.2, "h": 1.15, "d": 1.2, "penetrable": true},
		{"id": "snow_sb_ne", "kind": "sandbag", "x": 9.0, "y": 0.0, "z": -14.0, "w": 4.2, "h": 1.15, "d": 1.2, "penetrable": true},
		{"id": "snow_sb_sw", "kind": "sandbag", "x": -9.0, "y": 0.0, "z": 14.0, "w": 4.2, "h": 1.15, "d": 1.2, "penetrable": true},
		{"id": "snow_sb_se", "kind": "sandbag", "x": 9.0, "y": 0.0, "z": 14.0, "w": 4.2, "h": 1.15, "d": 1.2, "penetrable": true},
		{"id": "snow_barrel_w", "kind": "barrel", "x": -25.0, "y": 0.0, "z": 0.0, "w": 1.1, "h": 1.35, "d": 1.1, "penetrable": true},
		{"id": "snow_barrel_e", "kind": "barrel", "x": 25.0, "y": 0.0, "z": 0.0, "w": 1.1, "h": 1.35, "d": 1.1, "penetrable": true},
		{"id": "snow_crate_n", "kind": "crate", "x": 0.0, "y": 0.0, "z": -17.5, "w": 2.4, "h": 1.7, "d": 2.4, "penetrable": true},
		{"id": "snow_crate_s", "kind": "crate", "x": 0.0, "y": 0.0, "z": 17.5, "w": 2.4, "h": 1.7, "d": 2.4, "penetrable": true},
	]
	var snow_spawns := _build_standard_team_spawns(34.0, 24.5, -26.0)
	_maps_cache["snow_outpost"] = {
		"id": "snow_outpost",
		"name_key": "map_snow_outpost",
		"mode": GameTypes.MapMode.TEAM_BATTLE,
		"half_size": 34.0,
		"props": snow_props,
		"cover_spots": [
			Vector3(0.0, 1.0, 0.0), Vector3(-11.0, 0.0, 0.0), Vector3(11.0, 0.0, 0.0),
			Vector3(-9.0, 0.0, -11.0), Vector3(9.0, 0.0, -11.0), Vector3(-9.0, 0.0, 11.0), Vector3(9.0, 0.0, 11.0),
			Vector3(-22.0, 0.0, -7.0), Vector3(22.0, 0.0, -7.0), Vector3(-22.0, 0.0, 7.0), Vector3(22.0, 0.0, 7.0),
		],
		"ct_spawns": snow_spawns["ct"],
		"t_spawns": snow_spawns["t"],
		"bomb_sites": [],
		"theme": {
			"style": "bedroom",
			"sky_top": Color("#cfd8f0"),
			"sky_horizon": Color("#eef1fb"),
			"ground_bottom": Color("#b9a48a"),
			"ground_horizon": Color("#d9cbb5"),
			"ambient": Color("#c3c8de"),
			"ambient_energy": 0.44,
			"fog_color": Color("#e6e8f4"),
			"fog_density": 0.0052,
			"sun_color": Color("#edf5ff"),
			"sun_energy": 0.96,
			"sun_pos": Vector3(24.0, 32.0, 32.0),
			"rim_color": Color("#a5c4e0"),
			"rim_energy": 0.24,
			"outer_floor": Color("#b07a48"),
			"floor_tex": "parquet",
			"floor_tint": Color("#ffffff"),
			"wall_tint": Color("#c5cae9"),
			"trim_color": Color("#5c6bc0"),
			"rock_color": Color("#e8eaf6"),
			"landmark": "bed_lamp",
			"radar_bg": Color("#131c26"),
		},
	}

	# 5. KILLHOUSE WAREHOUSE (Team Battle — Fast CQB Arena)
	var kh_props: Array[Dictionary] = [
		# Symmetrical CQB shooting house partitions (mix of concrete & penetrable wood crates)
		{"id": "kh_mid_wall_w", "kind": "wall", "x": -6.5, "y": 0.0, "z": 0.0, "w": 2.0, "h": 3.2, "d": 7.0, "penetrable": false},
		{"id": "kh_mid_wall_e", "kind": "wall", "x": 6.5, "y": 0.0, "z": 0.0, "w": 2.0, "h": 3.2, "d": 7.0, "penetrable": false},
		{"id": "kh_mid_crate", "kind": "crate", "x": 0.0, "y": 0.0, "z": 0.0, "w": 2.6, "h": 1.65, "d": 2.6, "penetrable": true},
		{"id": "kh_lane_nw", "kind": "crate", "x": -14.5, "y": 0.0, "z": -7.5, "w": 3.2, "h": 2.2, "d": 2.2, "penetrable": true},
		{"id": "kh_lane_ne", "kind": "crate", "x": 14.5, "y": 0.0, "z": -7.5, "w": 3.2, "h": 2.2, "d": 2.2, "penetrable": true},
		{"id": "kh_lane_sw", "kind": "crate", "x": -14.5, "y": 0.0, "z": 7.5, "w": 3.2, "h": 2.2, "d": 2.2, "penetrable": true},
		{"id": "kh_lane_se", "kind": "crate", "x": 14.5, "y": 0.0, "z": 7.5, "w": 3.2, "h": 2.2, "d": 2.2, "penetrable": true},
		{"id": "kh_flank_w", "kind": "container", "x": -20.5, "y": 0.0, "z": 0.0, "w": 3.0, "h": 2.8, "d": 8.0, "penetrable": false, "tint": Color("#475569")},
		{"id": "kh_flank_e", "kind": "container", "x": 20.5, "y": 0.0, "z": 0.0, "w": 3.0, "h": 2.8, "d": 8.0, "penetrable": false, "tint": Color("#475569")},
		{"id": "kh_mid_n_sb", "kind": "sandbag", "x": 0.0, "y": 0.0, "z": -11.0, "w": 4.8, "h": 1.15, "d": 1.2, "penetrable": true},
		{"id": "kh_mid_s_sb", "kind": "sandbag", "x": 0.0, "y": 0.0, "z": 11.0, "w": 4.8, "h": 1.15, "d": 1.2, "penetrable": true},
		{"id": "kh_b_nw", "kind": "barrel", "x": -8.5, "y": 0.0, "z": -12.5, "w": 1.0, "h": 1.3, "d": 1.0, "penetrable": true},
		{"id": "kh_b_ne", "kind": "barrel", "x": 8.5, "y": 0.0, "z": -12.5, "w": 1.0, "h": 1.3, "d": 1.0, "penetrable": true},
		{"id": "kh_b_sw", "kind": "barrel", "x": -8.5, "y": 0.0, "z": 12.5, "w": 1.0, "h": 1.3, "d": 1.0, "penetrable": true},
		{"id": "kh_b_se", "kind": "barrel", "x": 8.5, "y": 0.0, "z": 12.5, "w": 1.0, "h": 1.3, "d": 1.0, "penetrable": true},
		{"id": "kh_div_n", "kind": "wall", "x": 0.0, "y": 0.0, "z": -16.0, "w": 7.5, "h": 2.8, "d": 1.6, "penetrable": false},
		{"id": "kh_div_s", "kind": "wall", "x": 0.0, "y": 0.0, "z": 16.0, "w": 7.5, "h": 2.8, "d": 1.6, "penetrable": false},
	]
	var kh_spawns := _build_standard_team_spawns(28.0, 20.5, -21.5)
	_maps_cache["killhouse"] = {
		"id": "killhouse",
		"name_key": "map_killhouse",
		"mode": GameTypes.MapMode.TEAM_BATTLE,
		"half_size": 28.0,
		"props": kh_props,
		"cover_spots": [
			Vector3(-3.0, 0.0, 0.0), Vector3(3.0, 0.0, 0.0), Vector3(-11.0, 0.0, -5.0), Vector3(11.0, 0.0, -5.0),
			Vector3(-11.0, 0.0, 5.0), Vector3(11.0, 0.0, 5.0), Vector3(0.0, 0.0, -8.5), Vector3(0.0, 0.0, 8.5),
			Vector3(-16.0, 0.0, 0.0), Vector3(16.0, 0.0, 0.0),
		],
		"ct_spawns": kh_spawns["ct"],
		"t_spawns": kh_spawns["t"],
		"bomb_sites": [],
		"theme": {
			"style": "bathroom",
			"sky_top": Color("#6f9fb3"),
			"sky_horizon": Color("#a9c9d6"),
			"ground_bottom": Color("#7d97a3"),
			"ground_horizon": Color("#a9c3cf"),
			"ambient": Color("#8fa9b5"),
			"ambient_energy": 0.30,
			"fog_color": Color("#a9c9d6"),
			"fog_density": 0.0024,
			"sun_color": Color("#f8fafc"),
			"sun_energy": 0.86,
			"sun_pos": Vector3(18.0, 44.0, 14.0),
			"rim_color": Color("#cbd5e1"),
			"rim_energy": 0.22,
			"outer_floor": Color("#a9c3cf"),
			"floor_tex": "bath_tiles",
			"floor_tint": Color("#8fb3c2"),
			"wall_tint": Color("#b2ebf2"),
			"trim_color": Color("#00838f"),
			"rock_color": Color("#e0f7fa"),
			"landmark": "bath_mirror",
			"radar_bg": Color("#16181c"),
		},
	}

	# 6. NIGHT REFINERY (Team Battle — Nocturnal Industrial Complex)
	var ref_props: Array[Dictionary] = [
		# Central Pipeline Bridge
		{"id": "ref_p_w", "kind": "wall", "x": -8.0, "y": 0.0, "z": 0.0, "w": 2.4, "h": 4.6, "d": 2.4, "penetrable": false},
		{"id": "ref_p_e", "kind": "wall", "x": 8.0, "y": 0.0, "z": 0.0, "w": 2.4, "h": 4.6, "d": 2.4, "penetrable": false},
		{"id": "ref_bridge", "kind": "arch", "x": 0.0, "y": 3.8, "z": 0.0, "w": 18.5, "h": 1.1, "d": 2.6, "penetrable": false},
		# Large Oil Silo Barrels
		{"id": "ref_silo_nw", "kind": "barrel", "x": -18.5, "y": 0.0, "z": -10.5, "w": 4.8, "h": 4.2, "d": 4.8, "penetrable": false},
		{"id": "ref_silo_ne", "kind": "barrel", "x": 18.5, "y": 0.0, "z": -10.5, "w": 4.8, "h": 4.2, "d": 4.8, "penetrable": false},
		{"id": "ref_silo_sw", "kind": "barrel", "x": -18.5, "y": 0.0, "z": 10.5, "w": 4.8, "h": 4.2, "d": 4.8, "penetrable": false},
		{"id": "ref_silo_se", "kind": "barrel", "x": 18.5, "y": 0.0, "z": 10.5, "w": 4.8, "h": 4.2, "d": 4.8, "penetrable": false},
		# Industrial Containers & Mid Cover
		{"id": "ref_cont_w", "kind": "container", "x": -24.0, "y": 0.0, "z": 0.0, "w": 3.2, "h": 2.8, "d": 8.0, "penetrable": false, "tint": Color("#1e293b")},
		{"id": "ref_cont_e", "kind": "container", "x": 24.0, "y": 0.0, "z": 0.0, "w": 3.2, "h": 2.8, "d": 8.0, "penetrable": false, "tint": Color("#1e293b")},
		{"id": "ref_cont_n", "kind": "container", "x": 0.0, "y": 0.0, "z": -13.5, "w": 7.2, "h": 2.8, "d": 3.0, "penetrable": false, "tint": Color("#7c2d12")},
		{"id": "ref_cont_s", "kind": "container", "x": 0.0, "y": 0.0, "z": 13.5, "w": 7.2, "h": 2.8, "d": 3.0, "penetrable": false, "tint": Color("#1e3a5f")},
		{"id": "ref_crate_c1", "kind": "crate", "x": -3.2, "y": 0.0, "z": -4.0, "w": 2.0, "h": 1.6, "d": 2.0, "penetrable": true},
		{"id": "ref_crate_c2", "kind": "crate", "x": 3.2, "y": 0.0, "z": 4.0, "w": 2.0, "h": 1.6, "d": 2.0, "penetrable": true},
		{"id": "ref_sb_w", "kind": "sandbag", "x": -11.5, "y": 0.0, "z": -3.5, "w": 3.6, "h": 1.1, "d": 1.1, "penetrable": true},
		{"id": "ref_sb_e", "kind": "sandbag", "x": 11.5, "y": 0.0, "z": 3.5, "w": 3.6, "h": 1.1, "d": 1.1, "penetrable": true},
		{"id": "ref_crate_nw", "kind": "crate", "x": -10.0, "y": 0.0, "z": -18.5, "w": 2.2, "h": 1.7, "d": 2.2, "penetrable": true},
		{"id": "ref_crate_ne", "kind": "crate", "x": 10.0, "y": 0.0, "z": -18.5, "w": 2.2, "h": 1.7, "d": 2.2, "penetrable": true},
		{"id": "ref_crate_sw", "kind": "crate", "x": -10.0, "y": 0.0, "z": 18.5, "w": 2.2, "h": 1.7, "d": 2.2, "penetrable": true},
		{"id": "ref_crate_se", "kind": "crate", "x": 10.0, "y": 0.0, "z": 18.5, "w": 2.2, "h": 1.7, "d": 2.2, "penetrable": true},
	]
	var ref_spawns := _build_standard_team_spawns(34.0, 25.0, -26.5)
	_maps_cache["night_refinery"] = {
		"id": "night_refinery",
		"name_key": "map_night_refinery",
		"mode": GameTypes.MapMode.TEAM_BATTLE,
		"half_size": 34.0,
		"props": ref_props,
		"cover_spots": [
			Vector3(-3.2, 0.0, -1.0), Vector3(3.2, 0.0, 1.0), Vector3(-13.5, 0.0, -8.0), Vector3(13.5, 0.0, -8.0),
			Vector3(-13.5, 0.0, 8.0), Vector3(13.5, 0.0, 8.0), Vector3(0.0, 0.0, -9.5), Vector3(0.0, 0.0, 9.5),
			Vector3(-19.0, 0.0, 0.0), Vector3(19.0, 0.0, 0.0),
		],
		"ct_spawns": ref_spawns["ct"],
		"t_spawns": ref_spawns["t"],
		"bomb_sites": [],
		"theme": {
			"style": "garage",
			"sky_top": Color("#0b1324"),
			"sky_horizon": Color("#1e2d47"),
			"ground_bottom": Color("#0d1117"),
			"ground_horizon": Color("#1b2432"),
			"ambient": Color("#5b7496"),
			"ambient_energy": 0.45,
			"fog_color": Color("#172133"),
			"fog_density": 0.0046,
			"sun_color": Color("#c8dcff"),
			"sun_energy": 0.78,
			"sun_pos": Vector3(-30.0, 38.0, -24.0),
			"rim_color": Color("#f59e0b"),
			"rim_energy": 0.36,
			"outer_floor": Color("#131820"),
			"floor_tex": "garage",
			"floor_tint": Color("#9aa3ad"),
			"wall_tint": Color("#8a6f5a"),
			"trim_color": Color("#f9a825"),
			"rock_color": Color("#1e293b"),
			"landmark": "garage_door",
			"radar_bg": Color("#0b1018"),
		},
	}

	# 7. OWNER HOUSE (Boss — bắn Chủ): gác lửng + 2 cầu thang, nhiều mép tường để nhảy
	var oh_props: Array[Dictionary] = [
		{"id": "oh_mezz", "kind": "ramp_block", "x": 0.0, "y": 0.0, "z": -22.0, "w": 36.0, "h": 3.0, "d": 10.0, "penetrable": false},
		{"id": "oh_rail_w", "kind": "arch", "x": -6.5, "y": 3.0, "z": -17.4, "w": 9.0, "h": 0.9, "d": 0.5, "penetrable": true},
		{"id": "oh_rail_e", "kind": "arch", "x": 6.5, "y": 3.0, "z": -17.4, "w": 9.0, "h": 0.9, "d": 0.5, "penetrable": true},
		{"id": "oh_mezz_bed", "kind": "container", "x": -9.0, "y": 3.0, "z": -23.5, "w": 6.0, "h": 1.0, "d": 3.2, "penetrable": false, "tint": Color("#7986cb")},
		{"id": "oh_mezz_box", "kind": "crate", "x": 9.0, "y": 3.0, "z": -24.0, "w": 2.0, "h": 1.4, "d": 2.0, "penetrable": true},
		{"id": "oh_stair_w1", "kind": "ramp_block", "x": -15.5, "y": 0.0, "z": -10.25, "w": 3.4, "h": 0.375, "d": 0.9, "penetrable": false},
		{"id": "oh_stair_w2", "kind": "ramp_block", "x": -15.5, "y": 0.0, "z": -11.15, "w": 3.4, "h": 0.75, "d": 0.9, "penetrable": false},
		{"id": "oh_stair_w3", "kind": "ramp_block", "x": -15.5, "y": 0.0, "z": -12.05, "w": 3.4, "h": 1.125, "d": 0.9, "penetrable": false},
		{"id": "oh_stair_w4", "kind": "ramp_block", "x": -15.5, "y": 0.0, "z": -12.95, "w": 3.4, "h": 1.5, "d": 0.9, "penetrable": false},
		{"id": "oh_stair_w5", "kind": "ramp_block", "x": -15.5, "y": 0.0, "z": -13.85, "w": 3.4, "h": 1.875, "d": 0.9, "penetrable": false},
		{"id": "oh_stair_w6", "kind": "ramp_block", "x": -15.5, "y": 0.0, "z": -14.75, "w": 3.4, "h": 2.25, "d": 0.9, "penetrable": false},
		{"id": "oh_stair_w7", "kind": "ramp_block", "x": -15.5, "y": 0.0, "z": -15.65, "w": 3.4, "h": 2.625, "d": 0.9, "penetrable": false},
		{"id": "oh_stair_w8", "kind": "ramp_block", "x": -15.5, "y": 0.0, "z": -16.55, "w": 3.4, "h": 3.0, "d": 0.9, "penetrable": false},
		{"id": "oh_stair_e1", "kind": "ramp_block", "x": 15.5, "y": 0.0, "z": -10.25, "w": 3.4, "h": 0.375, "d": 0.9, "penetrable": false},
		{"id": "oh_stair_e2", "kind": "ramp_block", "x": 15.5, "y": 0.0, "z": -11.15, "w": 3.4, "h": 0.75, "d": 0.9, "penetrable": false},
		{"id": "oh_stair_e3", "kind": "ramp_block", "x": 15.5, "y": 0.0, "z": -12.05, "w": 3.4, "h": 1.125, "d": 0.9, "penetrable": false},
		{"id": "oh_stair_e4", "kind": "ramp_block", "x": 15.5, "y": 0.0, "z": -12.95, "w": 3.4, "h": 1.5, "d": 0.9, "penetrable": false},
		{"id": "oh_stair_e5", "kind": "ramp_block", "x": 15.5, "y": 0.0, "z": -13.85, "w": 3.4, "h": 1.875, "d": 0.9, "penetrable": false},
		{"id": "oh_stair_e6", "kind": "ramp_block", "x": 15.5, "y": 0.0, "z": -14.75, "w": 3.4, "h": 2.25, "d": 0.9, "penetrable": false},
		{"id": "oh_stair_e7", "kind": "ramp_block", "x": 15.5, "y": 0.0, "z": -15.65, "w": 3.4, "h": 2.625, "d": 0.9, "penetrable": false},
		{"id": "oh_stair_e8", "kind": "ramp_block", "x": 15.5, "y": 0.0, "z": -16.55, "w": 3.4, "h": 3.0, "d": 0.9, "penetrable": false},
		{"id": "oh_sofa", "kind": "container", "x": 0.0, "y": 0.0, "z": -6.0, "w": 7.0, "h": 0.9, "d": 2.6, "penetrable": false, "tint": Color("#a1887f")},
		{"id": "oh_table", "kind": "crate", "x": 0.0, "y": 0.0, "z": 1.0, "w": 3.0, "h": 0.7, "d": 1.8, "penetrable": true},
		{"id": "oh_pillar_w", "kind": "wall", "x": -8.0, "y": 0.0, "z": -1.0, "w": 1.4, "h": 5.0, "d": 1.4, "penetrable": false},
		{"id": "oh_pillar_e", "kind": "wall", "x": 8.0, "y": 0.0, "z": -1.0, "w": 1.4, "h": 5.0, "d": 1.4, "penetrable": false},
		{"id": "oh_cushion_a", "kind": "sandbag", "x": -5.0, "y": 0.0, "z": 6.0, "w": 3.0, "h": 0.8, "d": 1.1, "penetrable": true},
		{"id": "oh_cushion_b", "kind": "sandbag", "x": 6.0, "y": 0.0, "z": -11.5, "w": 3.0, "h": 0.8, "d": 1.1, "penetrable": true},
		{"id": "oh_ledge_w1", "kind": "crate", "x": -21.5, "y": 0.0, "z": 4.0, "w": 2.2, "h": 0.85, "d": 2.2, "penetrable": true},
		{"id": "oh_ledge_w2", "kind": "wall", "x": -24.4, "y": 0.0, "z": 4.0, "w": 2.6, "h": 1.7, "d": 6.0, "penetrable": false},
		{"id": "oh_ledge_w3", "kind": "wall", "x": -27.0, "y": 0.0, "z": 4.0, "w": 2.4, "h": 2.55, "d": 8.0, "penetrable": false},
		{"id": "oh_ledge_e1", "kind": "crate", "x": 21.5, "y": 0.0, "z": -3.0, "w": 2.2, "h": 0.85, "d": 2.2, "penetrable": true},
		{"id": "oh_ledge_e2", "kind": "wall", "x": 24.4, "y": 0.0, "z": -3.0, "w": 2.6, "h": 1.7, "d": 6.0, "penetrable": false},
		{"id": "oh_ledge_e3", "kind": "wall", "x": 27.0, "y": 0.0, "z": -3.0, "w": 2.4, "h": 2.55, "d": 8.0, "penetrable": false},
		{"id": "oh_counter", "kind": "wall", "x": 19.0, "y": 0.0, "z": 16.0, "w": 8.0, "h": 0.9, "d": 2.0, "penetrable": false},
		{"id": "oh_fridge", "kind": "wall", "x": 25.0, "y": 0.0, "z": 16.0, "w": 2.4, "h": 1.8, "d": 2.2, "penetrable": false},
		{"id": "oh_cabinet_top", "kind": "wall", "x": 27.0, "y": 0.0, "z": 10.0, "w": 2.4, "h": 2.6, "d": 4.0, "penetrable": false},
		{"id": "oh_plat_sw1", "kind": "ramp_block", "x": -14.0, "y": 0.0, "z": 16.0, "w": 6.0, "h": 0.85, "d": 4.0, "penetrable": false},
		{"id": "oh_plat_sw2", "kind": "ramp_block", "x": -18.5, "y": 0.0, "z": 16.0, "w": 3.0, "h": 1.7, "d": 4.0, "penetrable": false},
		{"id": "oh_box_a", "kind": "crate", "x": -10.0, "y": 0.0, "z": 10.0, "w": 1.6, "h": 1.6, "d": 1.6, "penetrable": true},
		{"id": "oh_box_b", "kind": "crate", "x": 11.0, "y": 0.0, "z": 8.0, "w": 2.0, "h": 1.2, "d": 2.0, "penetrable": true},
		{"id": "oh_box_c", "kind": "crate", "x": -17.0, "y": 0.0, "z": -8.0, "w": 2.0, "h": 1.4, "d": 2.0, "penetrable": true},
		{"id": "oh_box_d", "kind": "crate", "x": 17.0, "y": 0.0, "z": -9.0, "w": 1.6, "h": 0.85, "d": 1.6, "penetrable": true},
		{"id": "oh_plant_a", "kind": "barrel", "x": -13.0, "y": 0.0, "z": -12.0, "w": 1.1, "h": 1.4, "d": 1.1, "penetrable": true},
		{"id": "oh_plant_b", "kind": "barrel", "x": 13.0, "y": 0.0, "z": -12.0, "w": 1.1, "h": 1.4, "d": 1.1, "penetrable": true},
		{"id": "oh_plant_c", "kind": "barrel", "x": -26.0, "y": 0.0, "z": 22.0, "w": 1.1, "h": 1.4, "d": 1.1, "penetrable": true},
		{"id": "oh_plant_d", "kind": "barrel", "x": 4.0, "y": 0.0, "z": 14.0, "w": 1.1, "h": 1.4, "d": 1.1, "penetrable": true},
		{"id": "oh_tv_stand", "kind": "wall", "x": 0.0, "y": 0.0, "z": 27.2, "w": 8.0, "h": 1.1, "d": 1.4, "penetrable": false},
	]
	var oh_spawns: Array[Vector3] = [
		Vector3(0.0, 0.0, 22.0), Vector3(-4.0, 0.0, 23.0), Vector3(4.0, 0.0, 23.0), Vector3(-8.0, 0.0, 22.5),
		Vector3(8.0, 0.0, 22.5), Vector3(-12.0, 0.0, 23.0), Vector3(12.0, 0.0, 23.0), Vector3(-2.0, 0.0, 25.0),
		Vector3(2.0, 0.0, 25.0), Vector3(0.0, 0.0, 19.5),
	]
	_maps_cache["owner_house"] = {
		"id": "owner_house",
		"name_key": "map_owner_house",
		"mode": GameTypes.MapMode.BOSS,
		"half_size": 30.0,
		"props": oh_props,
		"cover_spots": [
			Vector3(0.0, 0.0, 3.5), Vector3(-8.0, 0.0, 1.5), Vector3(8.0, 0.0, 1.5), Vector3(-10.0, 0.0, 12.0),
			Vector3(11.0, 0.0, 10.5), Vector3(-14.0, 0.85, 16.0), Vector3(19.0, 0.9, 16.0), Vector3(-5.0, 3.0, -21.0),
			Vector3(5.0, 3.0, -21.0), Vector3(-24.4, 1.7, 4.0), Vector3(24.4, 1.7, -3.0),
		],
		"ct_spawns": oh_spawns,
		"t_spawns": oh_spawns,
		"boss_spawns": [Vector3(0.0, 0.0, -12.0), Vector3(-10.0, 0.0, -12.5), Vector3(10.0, 0.0, -12.5)],
		"ammo_station": Vector3(-7.0, 0.0, 17.5),
		"bomb_sites": [],
		"theme": {
			"style": "house",
			"sky_top": Color("#f3e5d0"),
			"sky_horizon": Color("#fbf3e6"),
			"ground_bottom": Color("#a1887f"),
			"ground_horizon": Color("#d7ccc8"),
			"ambient": Color("#e0d2c0"),
			"ambient_energy": 0.46,
			"fog_color": Color("#f1e7d8"),
			"fog_density": 0.0045,
			"sun_color": Color("#fff3e0"),
			"sun_energy": 1.0,
			"sun_pos": Vector3(20.0, 34.0, 26.0),
			"rim_color": Color("#ffe0b2"),
			"rim_energy": 0.2,
			"outer_floor": Color("#8d6e63"),
			"floor_tex": "parquet",
			"floor_tint": Color("#f5e6d3"),
			"wall_tint": Color("#d7ccc8"),
			"trim_color": Color("#6d4c41"),
			"rock_color": Color("#bcaaa4"),
			"landmark": "house_window",
			"radar_bg": Color("#1a1410"),
		},
	}

static func get_map(map_id: String = DEFAULT_MAP_ID) -> Dictionary:
	_ensure_maps()
	if _maps_cache.has(map_id):
		return _maps_cache[map_id]
	return _maps_cache[DEFAULT_MAP_ID]

static func get_all_maps() -> Array[Dictionary]:
	_ensure_maps()
	var list: Array[Dictionary] = []
	for mid in MAP_ORDER:
		list.append(_maps_cache[mid])
	return list

static func get_maps_by_mode(mode: GameTypes.MapMode) -> Array[Dictionary]:
	_ensure_maps()
	var list: Array[Dictionary] = []
	for mid in MAP_ORDER:
		var m: Dictionary = _maps_cache[mid]
		if m["mode"] == mode:
			list.append(m)
	return list

static func get_map_colliders_for(map_id: String = DEFAULT_MAP_ID) -> Array[Dictionary]:
	var m: Dictionary = get_map(map_id)
	var half: float = float(m["half_size"])
	var props: Array = m["props"]
	var result: Array[Dictionary] = []
	for p in props:
		var kind: String = p["kind"]
		var mat_type: String = "concrete"
		if kind == "crate":
			mat_type = "wood"
		elif kind == "container" or kind == "barrel":
			mat_type = "metal"
		elif kind == "sandbag":
			mat_type = "sandbag"
		var x: float = float(p["x"])
		var y: float = float(p["y"])
		var z: float = float(p["z"])
		var w: float = float(p["w"])
		var h: float = float(p["h"])
		var d: float = float(p["d"])
		result.append({
			"id": p["id"],
			"min_x": x - w * 0.5,
			"max_x": x + w * 0.5,
			"min_y": y,
			"max_y": y + h,
			"min_z": z - d * 0.5,
			"max_z": z + d * 0.5,
			"material_type": mat_type,
			"penetrable": bool(p["penetrable"]),
		})

	var outer: float = half + 2.0
	var inner: float = half - 0.5
	result.append({"id": "bound_n", "min_x": -outer, "max_x": outer, "min_y": 0.0, "max_y": 6.0, "min_z": -half - 1.0, "max_z": -inner, "material_type": "cliff", "penetrable": false})
	result.append({"id": "bound_s", "min_x": -outer, "max_x": outer, "min_y": 0.0, "max_y": 6.0, "min_z": inner, "max_z": half + 1.0, "material_type": "cliff", "penetrable": false})
	result.append({"id": "bound_w", "min_x": -half - 1.0, "max_x": -inner, "min_y": 0.0, "max_y": 6.0, "min_z": -outer, "max_z": outer, "material_type": "cliff", "penetrable": false})
	result.append({"id": "bound_e", "min_x": inner, "max_x": half + 1.0, "min_y": 0.0, "max_y": 6.0, "min_z": -outer, "max_z": outer, "material_type": "cliff", "penetrable": false})
	return result

static func get_team_spawns(map_id: String, team: GameTypes.Team) -> Array[Vector3]:
	var m: Dictionary = get_map(map_id)
	var raw: Array = m["ct_spawns"] if team == GameTypes.Team.CT else m["t_spawns"]
	var res: Array[Vector3] = []
	for pt in raw:
		res.append(pt)
	return res

## Trạm nạp đạn của map (chỉ map Bắn Chủ có), hông có thì trả null.
static func get_ammo_station(map_id: String) -> Variant:
	return get_map(map_id).get("ammo_station", null)

static func get_boss_spawns(map_id: String) -> Array[Vector3]:
	var res: Array[Vector3] = []
	for pt in get_map(map_id).get("boss_spawns", []):
		res.append(pt)
	if res.is_empty():
		res.append(Vector3(0.0, 0.0, -12.0))
	return res

static func get_team_spawn_yaw(team: GameTypes.Team) -> float:
	# CT spawns South (+Z) facing North (-Z, yaw = 0); T spawns North (-Z) facing South (+Z, yaw = PI)
	return 0.0 if team == GameTypes.Team.CT else PI

static func build_patrol_route(map_id: String, team: GameTypes.Team, slot_idx: int) -> Array[Vector3]:
	var m: Dictionary = get_map(map_id)
	var sites: Array = m["bomb_sites"]
	var covers: Array = m["cover_spots"]
	var lane: int = slot_idx % 3
	var route: Array[Vector3] = []
	var half: float = float(m["half_size"])
	var flank_x: float = minf(18.0, half * 0.56)

	if not sites.is_empty():
		var site_a: Vector3 = sites[0]["pos"]
		var site_b: Vector3 = sites[1]["pos"] if sites.size() > 1 else site_a
		if lane == 0:
			route = [Vector3(0.0, 0.0, -4.0 if team == GameTypes.Team.T else 4.0), Vector3(0.0, 0.0, 2.0 if team == GameTypes.Team.T else -6.0), site_a]
		elif lane == 1:
			route = [site_a, Vector3(-flank_x * 0.75, 0.0, 4.0 if team == GameTypes.Team.T else -6.0), Vector3(0.0, 0.0, 0.0)]
		else:
			route = [site_b, Vector3(flank_x * 0.75, 0.0, 4.0 if team == GameTypes.Team.T else -6.0), Vector3(0.0, 0.0, 0.0)]
		return route

	if not covers.is_empty():
		var c0: Vector3 = covers[slot_idx % covers.size()]
		var c1: Vector3 = covers[(slot_idx + 3) % covers.size()]
		var c2: Vector3 = covers[(slot_idx + 6) % covers.size()]
		route = [c0, c1, c2]
	else:
		route = [Vector3(-8.0, 0.0, 0.0), Vector3(8.0, 0.0, 0.0)]
	return route
