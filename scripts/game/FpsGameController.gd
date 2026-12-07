class_name FpsGameController
extends Node3D

## Complete 3D FPS Game Engine ported 1:1 from src/game/engine.ts

signal hud_updated(snapshot: Dictionary)
signal phase_changed(next_phase: GameTypes.GamePhase)

const MAX_ROUNDS: int = 5
const MAX_TEAM_SIZE: int = 10
const TRACER_POOL_SIZE: int = 24
const PARTICLE_POOL_SIZE: int = 192
const GRENADE_CHARGE_TIME: float = 0.90
const GRENADE_MIN_SPEED: float = 14.5
const GRENADE_MAX_SPEED: float = 31.5
const GRENADE_MIN_UP_BOOST: float = 3.2
const GRENADE_MAX_UP_BOOST: float = 6.2
const PICKUP_INTERACT_RADIUS: float = 2.6
const BOMB_PLANT_TIME: float = 3.0
const BOMB_DEFUSE_TIME: float = 4.0
const BOMB_FUSE_TIME: float = 35.0
const BOMB_DEFUSE_RADIUS: float = 2.8
const MULTI_KILL_WINDOW: float = 6.0
const ROUND_FREEZE_TIME: float = 3.0
## Chỉ mua đồ trong 20 giây đầu hiệp (tính luôn thời gian đứng yên) và khi đứng ở khu xuất phát
const BUY_TIME_LIMIT: float = 20.0
const BUY_ZONE_RADIUS: float = 8.0

var phase: GameTypes.GamePhase = GameTypes.GamePhase.TITLE
var difficulty: GameTypes.BotDifficulty = GameTypes.BotDifficulty.TACTICAL
var bot_count: int = 4
var selected_map_id: String = MapData.DEFAULT_MAP_ID
var map_mode: GameTypes.MapMode = GameTypes.MapMode.BOMB
var player_team: GameTypes.Team = GameTypes.Team.CT
var buy_menu_open: bool = false

var _arena_node: Node3D = null
var _colliders: Array[Dictionary] = []
var _map_cover_spots: Array[Vector3] = []
## Lưới A* cho bot tìm đường, dựng lại mỗi khi nạp map
var _nav_grid: AStarGrid2D = null
var _nav_half: float = 34.0
var _map_bomb_sites: Array = []
var _textures: Dictionary = {}
var _elapsed: float = 0.0
var _hud_sync_timer: float = 0.0
var _pending_next_match_bonus_cash: int = 0

# Player state
var player_pos: Vector3 = MapData.PLAYER_SPAWN
var player_vel: Vector3 = Vector3.ZERO
var player_yaw: float = MapData.PLAYER_SPAWN_YAW
var player_pitch: float = 0.0
var player_grounded: bool = true
var player_hp: float = 100.0
var player_armor: float = 100.0
var player_has_helmet: bool = true
var player_cash: int = 2000
var _walk_bob_phase: float = 0.0
var _step_dist_accum: float = 0.0

# Weapons & recoil
var slots: Dictionary = {}
var active_slot: int = 1
var he_count: int = 1
var flash_count: int = 1
var smoke_count: int = 0
var _fire_cooldown: float = 0.0
var _equip_timer: float = 0.0
var _equip_duration: float = 0.0
var _equip_rack_sound_played: bool = false
var _reload_timer: float = 0.0
var is_reloading: bool = false
var is_scoped: bool = false
var _awp_rescope_pending: bool = false
var _awp_bolt_timer: float = 0.0
var _awp_bolt_duration: float = 0.0
var _awp_bolt_sound_played: bool = false
var _recoil_pitch: float = 0.0
var _recoil_yaw: float = 0.0
var _recoil_bloom: float = 0.0
var _spray_count: int = 0
var _spray_reset_timer: float = 0.0
var _view_kick_z: float = 0.0
var _view_kick_rot: float = 0.0
var _grenade_charging: bool = false
var _grenade_charge_kind: String = ""
var _grenade_charge_ratio: float = 0.0
var _grenade_charge_source: String = ""

# Juice & feedback
var _hitstop_timer: float = 0.0
var _camera_trauma: float = 0.0
var _flash_alpha: float = 0.0
var _damage_flash_alpha: float = 0.0
var _hitmarker_type: String = "none"
var _hitmarker_timer: float = 0.0
var _round_banner: String = ""
var _round_banner_key: String = ""
var _round_banner_arg: int = 0
var _round_banner_timer: float = 0.0

# Match stats
var round_num: int = 1
var player_score: int = 0
var bot_score: int = 0
var kills: int = 0
var headshots: int = 0
var shots_fired: int = 0
var shots_hit: int = 0
var damage_dealt: int = 0
var _round_end_delay: float = 0.0
var _round_pending_state: String = "none"
var _round_freeze_timer: float = 0.0
var _round_buy_timer: float = 0.0
var _buy_zone_center: Vector3 = Vector3.ZERO
var _freeze_last_sec: int = 0
var _lets_go_banner_timer: float = 0.0
var killfeed: Array[Dictionary] = []
var _next_kill_id: int = 1
var _killfeed_version: int = 0
var _kill_streak_count: int = 0
var _kill_streak_window_timer: float = 0.0
var _kill_streak_event_id: int = 0
var _kill_streak_headshot: bool = false

# Input state
var _mouse_down: bool = false
var _mouse_just_pressed: bool = false
var _is_dragging_look: bool = false
var _pointer_locked: bool = false
var _macos_checked: bool = false
var _is_macos_cached: bool = false
var _touch_controls_enabled: bool = false
var _virtual_move: Vector2 = Vector2.ZERO
var _virtual_fire_down: bool = false
var _virtual_fire_just_pressed: bool = false
var _virtual_crouch: bool = false
var _virtual_jump_queued: bool = false
var _virtual_bomb_hold: bool = false
var _spectating: bool = false
var _spectate_bot_id: String = ""

# Bomb defusal state
var bomb_state: GameTypes.BombState = GameTypes.BombState.IDLE
var bomb_pos: Vector3 = Vector3.ZERO
var bomb_site_label: String = ""
var bomb_timer: float = 0.0
var bomb_action_progress: float = 0.0
var bomb_prompt_action: String = ""
var bomb_prompt_site: String = ""
var _bomb_beep_accum: float = 0.0
var _bot_defuse_progress: float = 0.0
var _c4_rig: Dictionary = {}

# Chế độ Bắn Chủ: 3 Chủ lần lượt từ dễ tới khó
const BOSS_TOTAL: int = 3
## Chủ trâu máu, chạy nhanh hơn người chơi (6.4 m/s). "poise": sau mỗi lần khựng sẽ lì đòn bấy nhiêu giây.
const BOSS_LEVELS: Array[Dictionary] = [
	{"hp": 9000.0, "speed": 6.8, "lunge_cd": 4.0, "dmg": 20, "attack_cd": 1.1, "stagger": 0.30, "poise": 1.6},
	{"hp": 13500.0, "speed": 7.8, "lunge_cd": 3.0, "dmg": 28, "attack_cd": 0.9, "stagger": 0.24, "poise": 1.3},
	{"hp": 19500.0, "speed": 8.8, "lunge_cd": 2.2, "dmg": 36, "attack_cd": 0.75, "stagger": 0.18, "poise": 1.0},
]
const BOSS_RADIUS: float = 0.8
const BOSS_HIT_CASH: int = 1
const BOSS_HEIGHT: float = 3.0
const BOSS_REACH: float = 2.7
const BOSS_LUNGE_TIME: float = 0.7
const BOSS_LUNGE_MULT: float = 2.1
## Nhảy cao ~3.1 m: lên được gác lửng và mọi bục leo
const BOSS_JUMP_VEL: float = 10.5
## Chế độ Bắn Chủ: số đạn trong băng và đạn dự trữ gấp mấy lần bình thường
const BOSS_AMMO_MULT: int = 5
## Đẩy lùi Chủ khi bị bắn: vận tốc tối đa và tốc độ giảm dần
const BOSS_KNOCK_MAX_SPEED: float = 8.5
const BOSS_KNOCK_DECAY: float = 7.0
var _boss_level: int = 0
var _boss_next_timer: float = 0.0

# Scene nodes
var camera: Camera3D
var view_model_mount: Node3D
var view_models: Dictionary = {}
var _player_shadow_rig: Dictionary = {}
var _muzzle_flash_mesh: MeshInstance3D
var _muzzle_flash_timer: float = 0.0
var _bots_container: Node3D
var _grenades_container: Node3D
var _pickups_container: Node3D
var _fx_container: Node3D

var bots: Array[Dictionary] = []
var _bots_by_id: Dictionary = {}
var _grenades: Array[Dictionary] = []
var _smoke_clouds: Array[Dictionary] = []
var _dropped_weapons: Array[Dictionary] = []
var _next_pickup_id: int = 1
var _nearby_pickup_id: int = -1
var _nearby_pickup_weapon_id: String = ""
## Trạm nạp đạn (map Bắn Chủ): lại gần bấm E để nạp đầy đạn súng chính + súng phụ
const AMMO_STATION_RADIUS: float = 2.2
var _ammo_station_pos: Variant = null
var _ammo_station_ring: Node3D = null
var _ammo_station_node: Node3D = null
var _near_ammo_station: bool = false
var _bot_laser_mesh: BoxMesh
var _bot_laser_mat: StandardMaterial3D
var _tracer_pool: Array[Dictionary] = []
var _tracer_cursor: int = 0
var _particle_mmi: MultiMeshInstance3D
var _particles: Array[Dictionary] = []
var _particle_cursor: int = 0
var _active_particle_count: int = 0

func _ready() -> void:
	_enforce_landscape_orientation()
	Localization.ensure_loaded()
	_textures = ProceduralTextures.create_texture_set()

	camera = Camera3D.new()
	camera.name = "MainCamera"
	camera.fov = 75.0
	camera.near = 0.08
	camera.far = 220.0
	camera.rotation_order = EULER_ORDER_YXZ
	camera.current = true
	add_child(camera)

	_setup_view_models()
	_setup_player_shadow()

	_bots_container = Node3D.new()
	_bots_container.name = "Bots"
	add_child(_bots_container)

	_grenades_container = Node3D.new()
	_grenades_container.name = "Grenades"
	add_child(_grenades_container)

	_pickups_container = Node3D.new()
	_pickups_container.name = "WeaponPickups"
	add_child(_pickups_container)

	_fx_container = Node3D.new()
	_fx_container.name = "Effects"
	add_child(_fx_container)

	_bot_laser_mesh = BoxMesh.new()
	_bot_laser_mesh.size = Vector3(0.015, 0.015, 1.0)
	_bot_laser_mat = StandardMaterial3D.new()
	_bot_laser_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_bot_laser_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_bot_laser_mat.albedo_color = Color(1.0, 0.23, 0.19, 0.78)

	_setup_fx_pools()
	_load_map_geometry(selected_map_id)
	_init_default_loadout()
	_spawn_round_bots()
	_update_visible_view_model()
	push_hud_snapshot()

func _setup_player_shadow() -> void:
	if not _player_shadow_rig.is_empty():
		var old_root: Node3D = _player_shadow_rig.get("root", null)
		if old_root != null and is_instance_valid(old_root):
			old_root.queue_free()
		_player_shadow_rig.clear()
	_player_shadow_rig = ProceduralModels.build_player_shadow_body(player_team)
	var s_root: Node3D = _player_shadow_rig["root"]
	s_root.visible = false
	add_child(s_root)

func _ensure_player_shadow_matches_team() -> void:
	if _player_shadow_rig.is_empty() or _player_shadow_rig.get("team", null) != player_team:
		_setup_player_shadow()
	ProceduralModels.apply_viewmodel_team_theme(player_team)

func is_round_frozen() -> bool:
	return phase == GameTypes.GamePhase.PLAYING and _round_freeze_timer > 0.0

func is_weapon_equipping() -> bool:
	return _equip_timer > 0.0

func _start_weapon_equip(weapon_id: String, play_audio: bool = true) -> void:
	var spec: Dictionary = GameTypes.WEAPONS.get(weapon_id, {})
	var dur: float = float(spec.get("equip_time", 0.60))
	_equip_duration = maxf(0.15, dur)
	_equip_timer = _equip_duration
	_equip_rack_sound_played = false
	if play_audio and _audio() != null:
		_audio().play_weapon_draw(weapon_id, false)

func _load_map_geometry(map_id: String) -> void:
	var m: Dictionary = MapData.get_map(map_id)
	selected_map_id = String(m["id"])
	map_mode = m["mode"]
	_colliders = MapData.get_map_colliders_for(selected_map_id)
	_map_cover_spots.clear()
	for cp in m["cover_spots"]:
		_map_cover_spots.append(cp)
	_map_bomb_sites = m.get("bomb_sites", [])

	if _arena_node != null and is_instance_valid(_arena_node):
		remove_child(_arena_node)
		_arena_node.queue_free()
		_arena_node = null
	_arena_node = ArenaBuilder.build_arena(self, _textures, selected_map_id)
	_build_ammo_station()
	_nav_half = float(m["half_size"])
	_nav_grid = GameRules.build_nav_grid(_colliders, _nav_half)

func _build_ammo_station() -> void:
	if _ammo_station_node != null and is_instance_valid(_ammo_station_node):
		_ammo_station_node.queue_free()
	_ammo_station_node = null
	_ammo_station_pos = MapData.get_ammo_station(selected_map_id)
	_ammo_station_ring = null
	_near_ammo_station = false
	if _ammo_station_pos == null:
		return
	var p: Vector3 = _ammo_station_pos
	var rig: Dictionary = ProceduralModels.build_ammo_station()
	_ammo_station_node = rig["root"]
	_ammo_station_node.position = p
	add_child(_ammo_station_node)
	_ammo_station_ring = rig["ring"]
	_colliders.append({
		"id": "ammo_station", "min_x": p.x - 0.47, "max_x": p.x + 0.47, "min_y": p.y, "max_y": p.y + 0.68,
		"min_z": p.z - 0.32, "max_z": p.z + 0.32, "material_type": "metal", "penetrable": false,
	})

func _update_ammo_station() -> void:
	if _ammo_station_pos == null:
		_near_ammo_station = false
		return
	var p: Vector3 = _ammo_station_pos
	var dx: float = p.x - player_pos.x
	var dz: float = p.z - player_pos.z
	_near_ammo_station = player_hp > 0.0 and not _spectating and sqrt(dx * dx + dz * dz) <= AMMO_STATION_RADIUS and absf(p.y - player_pos.y) <= 1.8
	if is_instance_valid(_ammo_station_ring):
		var pulse: float = 1.0 + 0.06 * sin(_elapsed * 4.0)
		_ammo_station_ring.scale = Vector3(pulse, 1.0, pulse)

## Nạp đầy đạn ở trạm. Trả true nếu đã nạp.
func try_use_ammo_station() -> bool:
	if phase != GameTypes.GamePhase.PLAYING or buy_menu_open or not _near_ammo_station:
		return false
	is_reloading = false
	_refill_player_guns()
	if _audio() != null:
		_audio().play_ammo_refill()
	push_hud_snapshot()
	return true

func select_map(map_id: String) -> void:
	var m: Dictionary = MapData.get_map(map_id)
	if String(m["id"]) == selected_map_id and _arena_node != null:
		return
	_load_map_geometry(map_id)
	if phase == GameTypes.GamePhase.TITLE:
		_spawn_round_bots()
	push_hud_snapshot()

func set_player_team(team: GameTypes.Team) -> void:
	player_team = team
	_ensure_player_shadow_matches_team()
	if phase == GameTypes.GamePhase.TITLE:
		_spawn_round_bots()
	push_hud_snapshot()

func _enforce_landscape_orientation() -> void:
	if DisplayServer.get_name() == "headless":
		return
	var os_name: String = OS.get_name()
	if os_name == "Android" or os_name == "iOS":
		DisplayServer.screen_set_orientation(DisplayServer.SCREEN_SENSOR_LANDSCAPE)

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		cancel_grenade_charge()
		reset_virtual_inputs()
		_mouse_down = false
		_mouse_just_pressed = false
		_is_dragging_look = false
		if phase == GameTypes.GamePhase.PLAYING and not buy_menu_open:
			set_phase(GameTypes.GamePhase.PAUSED)
	elif what == NOTIFICATION_APPLICATION_RESUMED or what == NOTIFICATION_APPLICATION_FOCUS_IN:
		_enforce_landscape_orientation()

func _init_default_loadout() -> void:
	var primary_id: String = "m4a1s" if player_team == GameTypes.Team.CT else "ak47"
	slots = {
		1: GameTypes.create_weapon_instance(primary_id),
		2: GameTypes.create_weapon_instance("usps"),
		3: GameTypes.create_weapon_instance("he_grenade"),
		4: GameTypes.create_weapon_instance("flashbang"),
		5: null,
	}
	active_slot = 1
	he_count = 1
	flash_count = 1
	smoke_count = 0

func _setup_view_models() -> void:
	view_model_mount = Node3D.new()
	view_model_mount.name = "ViewModelMount"
	view_model_mount.position = Vector3(0.24, -0.22, -0.35)
	camera.add_child(view_model_mount)

	for wid in GameTypes.ALL_WEAPON_IDS:
		var vm: Dictionary = ProceduralModels.build_view_model(wid)
		var vm_root: Node3D = vm["root"]
		vm_root.visible = false
		var sob: Node3D = vm.get("slide_or_bolt", null)
		if sob != null:
			vm["slide_base_pos"] = sob.position
		view_model_mount.add_child(vm_root)
		view_models[wid] = vm

	_muzzle_flash_mesh = MeshInstance3D.new()
	var flash_sphere := SphereMesh.new()
	flash_sphere.radius = 0.075
	flash_sphere.height = 0.15
	flash_sphere.radial_segments = 6
	flash_sphere.rings = 4
	_muzzle_flash_mesh.mesh = flash_sphere
	var flash_mat := StandardMaterial3D.new()
	flash_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	flash_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	flash_mat.albedo_color = Color(0.70, 0.90, 1.0, 0.85)
	_muzzle_flash_mesh.material_override = flash_mat
	_muzzle_flash_mesh.visible = false
	view_model_mount.add_child(_muzzle_flash_mesh)

func _setup_fx_pools() -> void:
	var tracer_box := BoxMesh.new()
	tracer_box.size = Vector3(0.03, 0.03, 1.0)
	for i in range(TRACER_POOL_SIZE):
		var mi := MeshInstance3D.new()
		mi.mesh = tracer_box
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.albedo_color = Color(0.55, 0.85, 1.0, 0.0)
		mi.material_override = mat
		mi.visible = false
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_fx_container.add_child(mi)
		_tracer_pool.append({"mesh": mi, "mat": mat, "life": 0.0, "max_life": 0.16})

	_particle_mmi = MultiMeshInstance3D.new()
	_particle_mmi.name = "Particles"
	_particle_mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	var p_box := BoxMesh.new()
	p_box.size = Vector3(0.09, 0.09, 0.09)
	mm.mesh = p_box
	mm.instance_count = PARTICLE_POOL_SIZE
	var p_mat := StandardMaterial3D.new()
	p_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	p_mat.vertex_color_use_as_albedo = true
	_particle_mmi.material_override = p_mat
	for i in range(PARTICLE_POOL_SIZE):
		_particles.append({
			"active": false,
			"pos": Vector3(0.0, -50.0, 0.0),
			"vel": Vector3.ZERO,
			"life": 0.0,
			"max_life": 0.4,
			"scale": 0.0,
		})
		mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ZERO), Vector3(0, -50, 0)))
		mm.set_instance_color(i, Color("#ffc168"))
	_particle_mmi.multimesh = mm
	_fx_container.add_child(_particle_mmi)

func get_active_weapon_id() -> String:
	var inst = slots.get(active_slot, null)
	return String(inst["id"]) if inst != null else "usps"

func _update_visible_view_model() -> void:
	var active_id: String = get_active_weapon_id()
	var show_fp: bool = (not is_scoped and phase == GameTypes.GamePhase.PLAYING and player_hp > 0.0 and not _spectating)
	for wid in view_models.keys():
		var vm_root: Node3D = view_models[wid]["root"]
		vm_root.visible = (wid == active_id and show_fp)
	if not _player_shadow_rig.is_empty():
		var s_root: Node3D = _player_shadow_rig["root"]
		# Thân bóng của người chơi luôn ẩn: game hông vẽ bóng cho người chơi nữa.
		s_root.visible = false
		var gun_shadow: Node3D = _player_shadow_rig["gun_shadow"]
		var cat: GameTypes.WeaponCategory = GameTypes.WEAPONS[active_id]["category"]
		gun_shadow.visible = (cat != GameTypes.WeaponCategory.GRENADE)

func _create_bot_entry(
	bid: String,
	display_name: String,
	bot_team: GameTypes.Team,
	arch: GameTypes.BotArchetype,
	spawn_pos: Vector3,
	patrol_route: Array[Vector3],
	slot_index: int,
	tuning: Dictionary,
	visual_team: int = -1
) -> Dictionary:
	var rig: Dictionary = ProceduralModels.build_bot_rig(bid, arch, bot_team if visual_team < 0 else visual_team as GameTypes.Team)
	var root_node: Node3D = rig["root"]
	root_node.position = spawn_pos
	var initial_yaw: float = 0.0 if bot_team == GameTypes.Team.T else PI
	root_node.rotation.y = initial_yaw
	# Thông yêu cầu bỏ hết bóng của bot (cả bóng đổ lẫn vệt bóng dưới chân).
	ProceduralModels._set_shadow_mode(root_node, GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
	if rig.get("contact_shadow", null) != null:
		(rig["contact_shadow"] as Node3D).visible = false
	_bots_container.add_child(root_node)

	var wid: String
	if arch == GameTypes.BotArchetype.SNIPER:
		wid = "awp"
	elif bot_team == GameTypes.Team.CT:
		wid = "m4a1s" if slot_index % 4 != 3 else "p90"
	else:
		wid = "ak47" if slot_index % 4 != 3 else "p90"

	var laser := MeshInstance3D.new()
	laser.mesh = _bot_laser_mesh
	laser.material_override = _bot_laser_mat
	laser.visible = false
	laser.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_bots_container.add_child(laser)

	var default_cover: Vector3 = _map_cover_spots[0] if not _map_cover_spots.is_empty() else Vector3.ZERO
	return {
		"id": bid,
		"name": display_name,
		"team": bot_team,
		"is_ally": (bot_team == player_team),
		"archetype": arch,
		"rig": rig,
		"pos": spawn_pos,
		"vel": Vector3.ZERO,
		"yaw": initial_yaw,
		"lower_yaw": initial_yaw,
		"dodge_cooldown": 0.0,
		"dodge_request": false,
		"crouch_timer": 0.0,
		"crouch_amt": 0.0,
		"torso_twist": -0.18,
		"head_yaw": 0.0,
		"head_pitch": 0.0,
		"recoil_kick": 0.0,
		"strafe_tilt": 0.0,
		"anim_phase": float(slot_index) * 1.13,
		"hp": float(tuning["bot_hp"]),
		"max_hp": float(tuning["bot_hp"]),
		"armor": 35.0 if difficulty == GameTypes.BotDifficulty.RECRUIT else 85.0,
		"has_helmet": difficulty == GameTypes.BotDifficulty.ELITE,
		"ammo_in_mag": mag_cap(wid),
		"max_mag": mag_cap(wid),
		"reload_timer": 0.0,
		"fire_cooldown": 0.45 + float(slot_index % 5) * 0.14,
		"reaction_timer": 0.0,
		"blind_timer": 0.0,
		"hit_flash_timer": 0.0,
		"ko_timer": 0.0,
		"corpse_removed": false,
		"los_timer": float(slot_index % 6) * 0.018,
		"cached_can_see": false,
		"target_id": "",
		"target_pos": Vector3.ZERO,
		"cover_timer": 0.0,
		"cached_cover_spot": default_cover,
		"state": GameTypes.BotAIState.PATROL,
		"patrol_route": patrol_route,
		"patrol_idx": 0,
		"last_heard_pos": spawn_pos,
		"time_since_heard": 99.0,
		"strafe_phase": float(slot_index) * 1.4,
		"flank_side": 1.0 if slot_index % 2 == 0 else -1.0,
		"avoid_side": 1.0 if slot_index % 2 == 0 else -1.0,
		"avoid_timer": 0.0,
		"stuck_time": 0.0,
		"nav_path": [],
		"nav_idx": 0,
		"nav_goal": Vector3(INF, 0.0, INF),
		"nav_repath": float(slot_index % 5) * 0.07,
		"aim_shots": 0,
		"aim_target": "",
		"walk_dist": 0.0,
		"weapon_id": wid,
		"laser": laser,
		"is_bomb_carrier": false,
	}

func _spawn_round_bots() -> void:
	for child in _bots_container.get_children():
		child.queue_free()
	bots.clear()
	_bots_by_id.clear()

	var tuning: Dictionary = GameRules.get_difficulty_tuning(difficulty)
	var team_size: int = clampi(bot_count, 1, MAX_TEAM_SIZE)
	var enemy_team: GameTypes.Team = GameTypes.opposite_team(player_team)
	if map_mode == GameTypes.MapMode.BOSS:
		_spawn_boss_mode_bots(tuning)
		return
	var ally_spawns: Array[Vector3] = MapData.get_team_spawns(selected_map_id, player_team)
	var enemy_spawns: Array[Vector3] = MapData.get_team_spawns(selected_map_id, enemy_team)
	var arch_cycle: Array[GameTypes.BotArchetype] = [
		GameTypes.BotArchetype.ENTRY,
		GameTypes.BotArchetype.ANCHOR,
		GameTypes.BotArchetype.ANCHOR,
		GameTypes.BotArchetype.SNIPER,
		GameTypes.BotArchetype.ENTRY,
		GameTypes.BotArchetype.ANCHOR,
		GameTypes.BotArchetype.ENTRY,
		GameTypes.BotArchetype.SNIPER,
		GameTypes.BotArchetype.ANCHOR,
		GameTypes.BotArchetype.ENTRY,
	]

	# Spawn (team_size - 1) Ally Bots on player_team (slot 0 is reserved for the Player)
	for i in range(1, team_size):
		var sp: Vector3 = ally_spawns[i % ally_spawns.size()]
		sp = GameRules.resolve_horizontal_collision(sp, 0.45, 1.8, _colliders)
		var arch: GameTypes.BotArchetype = arch_cycle[i % arch_cycle.size()]
		var route: Array[Vector3] = MapData.build_patrol_route(selected_map_id, player_team, i)
		var bid: String = "ally_%d" % i
		var bot := _create_bot_entry(bid, "__N:%d:%d__" % [player_team, i], player_team, arch, sp, route, i, tuning)
		bots.append(bot)
		_bots_by_id[bid] = bot

	# Spawn team_size Enemy Bots on opposite team so both sides have equal total members (team_size vs team_size)
	for i in range(team_size):
		var sp: Vector3 = enemy_spawns[i % enemy_spawns.size()]
		sp = GameRules.resolve_horizontal_collision(sp, 0.45, 1.8, _colliders)
		var arch: GameTypes.BotArchetype = arch_cycle[i % arch_cycle.size()]
		var route: Array[Vector3] = MapData.build_patrol_route(selected_map_id, enemy_team, i)
		var bid: String = "enemy_%d" % i
		var bot := _create_bot_entry(bid, "__N:%d:%d__" % [enemy_team, i], enemy_team, arch, sp, route, i + team_size, tuning)
		if map_mode == GameTypes.MapMode.BOMB and enemy_team == GameTypes.Team.T and i == 0:
			bot["is_bomb_carrier"] = true
		bots.append(bot)
		_bots_by_id[bid] = bot

## Bắn Chủ: chó và mèo chung một phe với người chơi (bot_count đồng đội), Chủ ra lần lượt.
func _spawn_boss_mode_bots(tuning: Dictionary) -> void:
	var ally_spawns: Array[Vector3] = MapData.get_team_spawns(selected_map_id, player_team)
	var arch_cycle: Array[GameTypes.BotArchetype] = [GameTypes.BotArchetype.ENTRY, GameTypes.BotArchetype.ANCHOR, GameTypes.BotArchetype.SNIPER]
	var ally_count: int = clampi(bot_count, 1, MAX_TEAM_SIZE - 1)
	for i in range(1, ally_count + 1):
		var sp: Vector3 = GameRules.resolve_horizontal_collision(ally_spawns[i % ally_spawns.size()], 0.45, 1.8, _colliders)
		var arch: GameTypes.BotArchetype = arch_cycle[i % arch_cycle.size()]
		# Xen kẽ chó / mèo cho đội hợp lực
		var vis_team: int = player_team if i % 2 == 0 else GameTypes.opposite_team(player_team)
		var route: Array[Vector3] = MapData.build_patrol_route(selected_map_id, player_team, i)
		var bid: String = "ally_%d" % i
		var bot := _create_bot_entry(bid, "__N:%d:%d__" % [vis_team, i], player_team, arch, sp, route, i, tuning, vis_team)
		bot["yaw"] = PI
		bots.append(bot)
		_bots_by_id[bid] = bot
	_boss_level = 0
	_boss_next_timer = 0.0
	_spawn_next_boss()

## Đạn trong 1 băng của súng (Bắn Chủ tăng x5 cả băng đạn lẫn đạn dự trữ).
func mag_cap(weapon_id: String) -> int:
	var spec: Dictionary = GameTypes.WEAPONS[weapon_id]
	var mag: int = int(spec["magazine_size"])
	if spec["category"] == GameTypes.WeaponCategory.GRENADE:
		return mag
	return mag * BOSS_AMMO_MULT if map_mode == GameTypes.MapMode.BOSS else mag

## Đạn dự trữ tối đa của 1 súng (Bắn Chủ tăng x5 cả băng đạn lẫn đạn dự trữ).
func reserve_cap(weapon_id: String) -> int:
	var res: int = int(GameTypes.WEAPONS[weapon_id]["reserve_max"])
	return res * BOSS_AMMO_MULT if map_mode == GameTypes.MapMode.BOSS else res

## Nạp đầy băng + đạn dự trữ cho súng chính và súng phụ.
func _refill_player_guns() -> void:
	for s in [1, 2]:
		var w = slots.get(s, null)
		if w != null:
			var wid: String = String(w["id"])
			w["ammo_in_mag"] = mag_cap(wid)
			w["reserve_ammo"] = reserve_cap(wid)

func _spawn_next_boss() -> void:
	_boss_level += 1
	if _boss_level > 1:
		_refill_player_guns()
	var lvl: Dictionary = BOSS_LEVELS[clampi(_boss_level - 1, 0, BOSS_LEVELS.size() - 1)]
	var diff_mult: float = [0.8, 1.0, 1.3][int(difficulty)]
	var bid: String = "boss_%d" % _boss_level
	var spawns: Array[Vector3] = MapData.get_boss_spawns(selected_map_id)
	var sp: Vector3 = spawns[(_boss_level - 1) % spawns.size()]
	var rig: Dictionary = ProceduralModels.build_owner_rig(bid, _boss_level)
	var root_node: Node3D = rig["root"]
	root_node.position = sp
	_bots_container.add_child(root_node)
	var hp: float = float(lvl["hp"]) * diff_mult * (1.0 + 0.12 * float(maxi(0, bot_count - 3)))
	var boss := {
		"id": bid,
		"name": "__BOSS__",
		"team": GameTypes.opposite_team(player_team),
		"is_ally": false,
		"is_boss": true,
		"boss_level": _boss_level,
		"archetype": GameTypes.BotArchetype.ENTRY,
		"rig": rig,
		"laser": null,
		"weapon_id": "",
		"pos": sp,
		"vel": Vector3.ZERO,
		"knock_vel": Vector3.ZERO,
		"yaw": 0.0,
		"hp": hp,
		"max_hp": hp,
		"armor": 0.0,
		"has_helmet": false,
		"state": GameTypes.BotAIState.PATROL,
		"hit_flash_timer": 0.0,
		"last_heard_pos": player_pos,
		"time_since_heard": 0.0,
		"blind_timer": 0.0,
		"dodge_request": false,
		"stagger": 0.0,
		"lunge_t": 0.0,
		"lunge_dir": Vector3.ZERO,
		"lunge_hit": false,
		"lunge_cd": float(lvl["lunge_cd"]) * 0.6,
		"attack_cd": 1.0,
		"swing_t": 0.0,
		"walk_dist": 0.0,
		"ko_timer": 0.0,
		"corpse_removed": false,
		"speed": float(lvl["speed"]),
		"dmg": int(lvl["dmg"]),
		"attack_rate": float(lvl["attack_cd"]),
		"stagger_time": float(lvl["stagger"]),
		"lunge_rate": float(lvl["lunge_cd"]),
		"poise_time": float(lvl["poise"]),
		"poise_t": 0.0,
		"target_id": "",
		"stuck_t": 0.0,
		"zig_phase": randf() * TAU,
	}
	bots.append(boss)
	_bots_by_id[bid] = boss

func get_active_boss() -> Dictionary:
	for b in bots:
		if bool(b.get("is_boss", false)) and b["state"] != GameTypes.BotAIState.KO:
			return b
	return {}

## Tính lực đẩy lùi Chủ theo từng loại súng (đẩy lùi nhẹ rõ rệt thay vì đứng yên).
static func _boss_knockback_for_weapon(wid: String) -> float:
	match wid:
		"awp":
			return 8.5
		"deagle":
			return 6.0
		"nova":
			return 2.5
		"p90":
			return 3.0
		"usps":
			return 3.8
		_:
			return 4.2

func _apply_boss_knockback(boss: Dictionary, dir: Vector3, strength: float) -> void:
	var hdir := Vector3(dir.x, 0.0, dir.z)
	if hdir.length_squared() < 0.0001:
		return
	hdir = hdir.normalized()
	var mult: float = 0.25 if float(boss.get("lunge_t", 0.0)) > 0.0 else 1.0
	var k_vel: Vector3 = boss.get("knock_vel", Vector3.ZERO) + hdir * (strength * mult)
	k_vel.y = 0.0
	var k_spd: float = k_vel.length()
	if k_spd > BOSS_KNOCK_MAX_SPEED:
		k_vel = k_vel * (BOSS_KNOCK_MAX_SPEED / k_spd)
	boss["knock_vel"] = k_vel

## Chủ chọn mục tiêu theo điểm: gần + ưu tiên người chơi + đứa yếu máu + giữ mục tiêu cũ (khỏi đổi qua đổi lại).
## Trả thêm vận tốc mục tiêu để đón đầu.
func _boss_pick_target(boss: Dictionary) -> Dictionary:
	var b_pos: Vector3 = boss["pos"]
	var cur: String = String(boss.get("target_id", ""))
	var best: Dictionary = {}
	var best_score: float = 1e9
	if player_hp > 0.0 and not _spectating:
		var d: float = b_pos.distance_to(player_pos)
		var sc: float = d - 5.0 - (1.0 - player_hp / 100.0) * 4.0 - (2.5 if cur == "__PLAYER__" else 0.0)
		best_score = sc
		best = {"id": "__PLAYER__", "pos": player_pos, "vel": player_vel, "dist": d}
	for o in bots:
		if bool(o.get("is_boss", false)) or o["team"] == boss["team"] or o["state"] == GameTypes.BotAIState.KO:
			continue
		var od: float = b_pos.distance_to(o["pos"])
		var osc: float = od - (1.0 - float(o["hp"]) / 100.0) * 4.0 - (2.5 if cur == String(o["id"]) else 0.0)
		if osc < best_score:
			best_score = osc
			best = {"id": String(o["id"]), "pos": o["pos"], "vel": o["vel"], "dist": od}
	if not best.is_empty():
		boss["target_id"] = best["id"]
	return best

## Hướng đi không bị chặn gần hướng mong muốn nhất. Trả Vector3 (x, z) + w=1 nếu phải nhảy qua vật thấp.
func _boss_steer(b_pos: Vector3, want_dir: Vector3) -> Dictionary:
	var angles: Array[float] = [0.0, 0.45, -0.45, 0.9, -0.9, 1.4, -1.4, 2.0, -2.0]
	for a in angles:
		var d: Vector3 = want_dir.rotated(Vector3.UP, a)
		var probe_low := Vector3(b_pos.x, b_pos.y + 0.7, b_pos.z)
		var probe_high := Vector3(b_pos.x, b_pos.y + 2.4, b_pos.z)
		var blocked_low := false
		var blocked_high := false
		for box in _colliders:
			if float(box["max_y"]) <= b_pos.y + 0.55:
				continue
			if not blocked_low and GameRules.intersect_segment_aabb(probe_low, probe_low + d * 2.4, box) >= 0.0:
				blocked_low = true
			if not blocked_high and GameRules.intersect_segment_aabb(probe_high, probe_high + d * 2.4, box) >= 0.0:
				blocked_high = true
			if blocked_low and blocked_high:
				break
		if not blocked_low:
			return {"dir": d, "jump": false}
		if not blocked_high and a == 0.0:
			# Vật thấp chắn ngay hướng đi: nhảy qua luôn
			return {"dir": d, "jump": true}
	return {"dir": want_dir, "jump": true}

## Người chơi đang chĩa súng gần trúng điểm này.
func _player_aiming_at(p: Vector3) -> bool:
	if player_hp <= 0.0 or camera == null:
		return false
	var cam_xf: Transform3D = camera.global_transform
	var to_p: Vector3 = (p - cam_xf.origin).normalized()
	return (-cam_xf.basis.z).dot(to_p) > 0.985

func _boss_hit_target(boss: Dictionary, target_id: String, dmg: int) -> void:
	if target_id == "__PLAYER__":
		_apply_player_damage(dmg, "__BOSS__", "__BROOM__")
		_camera_trauma = minf(1.0, _camera_trauma + 0.5)
		return
	var tb: Dictionary = _bots_by_id.get(target_id, {})
	if tb.is_empty() or tb["state"] == GameTypes.BotAIState.KO:
		return
	tb["hp"] = maxf(0.0, float(tb["hp"]) - float(dmg))
	tb["hit_flash_timer"] = 0.08
	var push: Vector3 = (tb["pos"] - boss["pos"])
	push.y = 0.0
	if push.length_squared() > 0.001:
		tb["vel"] = tb["vel"] + push.normalized() * 6.0
	if float(tb["hp"]) <= 0.0:
		_handle_bot_eliminated(tb, "__BROOM__", false, 0, "__BOSS__", false)

func _update_boss(boss: Dictionary, dt: float, combat_mode: bool, freeze_locked: bool) -> void:
	# Xác đã queue_free thì hông được gán vào biến kiểu Node3D (debug báo "previously freed instance")
	if bool(boss.get("corpse_removed", false)):
		return
	var rig: Dictionary = boss["rig"]
	if not is_instance_valid(rig["root"]):
		return
	var root_node: Node3D = rig["root"]
	if boss["state"] == GameTypes.BotAIState.KO:
		boss["ko_timer"] = float(boss["ko_timer"]) + dt
		var bp: Node3D = rig["body_pivot"]
		bp.rotation.x = lerpf(bp.rotation.x, -PI * 0.5, 1.0 - exp(-5.0 * dt))
		if float(boss["ko_timer"]) > 3.0:
			root_node.queue_free()
			boss["corpse_removed"] = true
		return

	var b_pos: Vector3 = boss["pos"]
	var b_vel: Vector3 = boss["vel"]
	var k_vel: Vector3 = boss.get("knock_vel", Vector3.ZERO)
	boss["blind_timer"] = maxf(0.0, float(boss["blind_timer"]) - dt)
	boss["hit_flash_timer"] = maxf(0.0, float(boss["hit_flash_timer"]) - dt)
	boss["attack_cd"] = maxf(0.0, float(boss["attack_cd"]) - dt)
	boss["swing_t"] = maxf(0.0, float(boss["swing_t"]) - dt)
	var lunge_t: float = maxf(0.0, float(boss["lunge_t"]) - dt)
	var stagger: float = maxf(0.0, float(boss["stagger"]) - dt)
	# Trúng đạn thì khựng lại, trừ lúc đang chòm tới (đạn hông cản được)
	boss["poise_t"] = maxf(0.0, float(boss["poise_t"]) - dt)
	if bool(boss["dodge_request"]):
		boss["dodge_request"] = false
		# Lì đòn: sau mỗi lần khựng, một lúc sau mới khựng tiếp được
		if lunge_t <= 0.0 and stagger <= 0.0 and float(boss["poise_t"]) <= 0.0:
			stagger = float(boss["stagger_time"])
			boss["poise_t"] = float(boss["stagger_time"]) + float(boss["poise_time"])
	if float(boss["blind_timer"]) > 0.0 and lunge_t <= 0.0:
		stagger = maxf(stagger, 0.1)

	var target: Dictionary = _boss_pick_target(boss) if combat_mode else {}
	var speed: float = float(boss["speed"])
	var want := Vector3.ZERO
	var grounded_now: bool = b_pos.y <= GameRules.get_support_floor_y(b_pos.x, b_pos.z, b_pos.y, BOSS_RADIUS, _colliders) + 0.02
	if freeze_locked or target.is_empty():
		b_vel.x *= 0.8
		b_vel.z *= 0.8
	else:
		var t_pos: Vector3 = target["pos"]
		var t_vel: Vector3 = target.get("vel", Vector3.ZERO)
		var dist: float = float(target["dist"])
		# Đón đầu: nhắm vị trí mục tiêu sắp tới thay vì vị trí hiện tại
		var lead: float = clampf(dist / maxf(1.0, speed), 0.0, 0.8)
		var aim_pos: Vector3 = t_pos + Vector3(t_vel.x, 0.0, t_vel.z) * lead
		var to_t: Vector3 = t_pos - b_pos
		to_t.y = 0.0
		var to_aim: Vector3 = aim_pos - b_pos
		to_aim.y = 0.0
		var dir: Vector3 = to_aim.normalized() if to_aim.length() > 0.05 else to_t / maxf(0.001, dist)
		if lunge_t > 0.0:
			var ld: Vector3 = boss["lunge_dir"]
			want = ld * speed * BOSS_LUNGE_MULT
			if not bool(boss["lunge_hit"]) and dist <= BOSS_REACH * 0.8:
				boss["lunge_hit"] = true
				_boss_hit_target(boss, String(target["id"]), int(round(float(boss["dmg"]) * 1.3)))
		elif stagger > 0.0:
			want = Vector3.ZERO
		else:
			var steer: Dictionary = _boss_steer(b_pos, dir)
			var move_dir: Vector3 = steer["dir"]
			# Bị người chơi ngắm từ xa: lạng zigzag cho khó bắn
			if target["id"] == "__PLAYER__" and dist > BOSS_REACH * 1.6 and _player_aiming_at(b_pos + Vector3(0, 1.8, 0)):
				var side_v := Vector3(-move_dir.z, 0.0, move_dir.x)
				move_dir = (move_dir + side_v * sin(_elapsed * 5.5 + float(boss["zig_phase"])) * 0.85).normalized()
			want = move_dir * (speed if dist > BOSS_REACH * 0.7 else 0.0)
			boss["lunge_cd"] = float(boss["lunge_cd"]) - dt
			if float(boss["lunge_cd"]) <= 0.0 and dist > 3.5 and dist < 18.0 and absf(t_pos.y - b_pos.y) < 1.5 and _has_line_of_sight(b_pos + Vector3(0, 2.4, 0), t_pos + Vector3(0, 1.0, 0)):
				lunge_t = BOSS_LUNGE_TIME
				boss["lunge_dir"] = dir
				boss["lunge_hit"] = false
				boss["lunge_cd"] = float(boss["lunge_rate"]) * randf_range(0.8, 1.2)
				if _audio() != null:
					_audio().play_round_sting(false)
			if dist <= BOSS_REACH and float(boss["attack_cd"]) <= 0.0 and absf(t_pos.y - b_pos.y) < 3.2:
				boss["attack_cd"] = float(boss["attack_rate"])
				boss["swing_t"] = 0.45
				_boss_hit_target(boss, String(target["id"]), int(boss["dmg"]))
			# Kẹt (muốn chạy mà hông nhúc nhích) thì nhảy (không tính lúc đang bị đạn đẩy lùi)
			var h_now: float = Vector2(b_vel.x, b_vel.z).length()
			if want.length() > 0.1 and h_now < speed * 0.3 and k_vel.length() < 0.8:
				boss["stuck_t"] = float(boss["stuck_t"]) + dt
			else:
				boss["stuck_t"] = 0.0
			# Nhảy: vượt vật thấp, thoát kẹt, hoặc mục tiêu đứng trên cao gần đó
			var target_above: bool = t_pos.y > b_pos.y + 0.6 and dist < 7.0
			if grounded_now and (bool(steer["jump"]) or float(boss["stuck_t"]) > 0.25 or target_above):
				b_vel.y = BOSS_JUMP_VEL
				boss["stuck_t"] = 0.0
		boss["yaw"] = lerp_angle(float(boss["yaw"]), atan2(to_t.x, to_t.z), 1.0 - exp(-(4.0 if lunge_t > 0.0 else 10.0) * dt))
	boss["lunge_t"] = lunge_t
	boss["stagger"] = stagger

	var accel: float = 14.0 if lunge_t > 0.0 else (10.0 if grounded_now else 3.0)
	b_vel.x = lerpf(b_vel.x, want.x, 1.0 - exp(-accel * dt))
	b_vel.z = lerpf(b_vel.z, want.z, 1.0 - exp(-accel * dt))
	b_vel.y -= 17.5 * dt
	var move_x: float = b_vel.x + k_vel.x
	var move_z: float = b_vel.z + k_vel.z
	var nb := GameRules.resolve_horizontal_collision(Vector3(b_pos.x + move_x * dt, b_pos.y, b_pos.z + move_z * dt), BOSS_RADIUS, BOSS_HEIGHT, _colliders)
	b_pos.x = nb.x
	b_pos.z = nb.z
	b_pos.y += b_vel.y * dt
	var floor_y: float = GameRules.get_support_floor_y(b_pos.x, b_pos.z, b_pos.y, BOSS_RADIUS, _colliders)
	if b_pos.y <= floor_y:
		b_pos.y = floor_y
		b_vel.y = 0.0
	var k_decay: float = BOSS_KNOCK_DECAY * (2.2 if lunge_t > 0.0 else 1.0)
	k_vel *= exp(-k_decay * dt)
	if k_vel.length_squared() < 0.0025:
		k_vel = Vector3.ZERO
	boss["pos"] = b_pos
	boss["vel"] = b_vel
	boss["knock_vel"] = k_vel

	# Diễn hoạt: đi, khựng (ngửa người), chòm tới (đổ người tới), vung chổi
	root_node.position = b_pos
	root_node.rotation.y = float(boss["yaw"])
	var h_speed: float = Vector2(b_vel.x, b_vel.z).length()
	boss["walk_dist"] = float(boss["walk_dist"]) + h_speed * dt * 1.6
	var wd: float = float(boss["walk_dist"])
	var sn: float = clampf(h_speed / 5.0, 0.0, 1.0)
	(rig["leg_l"] as Node3D).rotation.x = sin(wd) * 0.55 * sn
	(rig["leg_r"] as Node3D).rotation.x = -sin(wd) * 0.55 * sn
	var torso: Node3D = rig["torso_pivot"]
	var lean: float = 0.0
	if lunge_t > 0.0:
		lean = 0.45
	elif stagger > 0.0:
		lean = -0.35
	elif k_vel.length() > 1.2:
		lean = -0.22
	torso.rotation.x = lerpf(torso.rotation.x, lean, 1.0 - exp(-12.0 * dt))
	var swing_p: float = 1.0 - float(boss["swing_t"]) / 0.45 if float(boss["swing_t"]) > 0.0 else 0.0
	var arm_r: Node3D = rig["arm_r"]
	arm_r.rotation.x = -1.9 * sin(swing_p * PI) - 0.35 + sin(wd) * 0.3 * sn
	(rig["arm_l"] as Node3D).rotation.x = -sin(wd) * 0.4 * sn - (0.9 if lunge_t > 0.0 else 0.0)
	var shirt: StandardMaterial3D = rig["shirt_mat"]
	shirt.emission_enabled = float(boss["hit_flash_timer"]) > 0.0 or stagger > 0.0
	shirt.emission = Color.WHITE
	shirt.emission_energy_multiplier = 0.5 if float(boss["hit_flash_timer"]) > 0.0 else 0.15

func start_new_match(
	diff: GameTypes.BotDifficulty = difficulty,
	count: int = bot_count,
	map_id: String = selected_map_id,
	team: GameTypes.Team = player_team
) -> void:
	difficulty = diff
	bot_count = clampi(count, 1, MAX_TEAM_SIZE)
	player_team = team
	if map_id != selected_map_id or _arena_node == null:
		_load_map_geometry(map_id)
	buy_menu_open = false

	round_num = 1
	player_score = 0
	bot_score = 0
	kills = 0
	headshots = 0
	shots_fired = 0
	shots_hit = 0
	damage_dealt = 0
	player_cash = mini(10000, 2000 + _pending_next_match_bonus_cash)
	_pending_next_match_bonus_cash = 0
	killfeed.clear()
	_killfeed_version += 1

	_init_default_loadout()
	if map_mode == GameTypes.MapMode.BOSS:
		_reset_round_state("", 0)
	else:
		_reset_round_state("banner_round_1", 1)
	set_phase(GameTypes.GamePhase.PLAYING)

func _clear_c4_visual() -> void:
	if not _c4_rig.is_empty():
		var r: Node3D = _c4_rig.get("root", null)
		if r != null and is_instance_valid(r):
			r.queue_free()
		_c4_rig.clear()

func _reset_round_state(banner_key: String, banner_arg: int = 0) -> void:
	var team_spawns: Array[Vector3] = MapData.get_team_spawns(selected_map_id, player_team)
	var sp0: Vector3 = team_spawns[0] if not team_spawns.is_empty() else MapData.PLAYER_SPAWN
	player_pos = GameRules.resolve_horizontal_collision(sp0, 0.45, 1.8, _colliders)
	_buy_zone_center = player_pos
	_round_buy_timer = BUY_TIME_LIMIT
	player_vel = Vector3.ZERO
	player_yaw = 0.0 if map_mode == GameTypes.MapMode.BOSS else MapData.get_team_spawn_yaw(player_team)
	player_pitch = 0.0
	player_grounded = true
	player_hp = 100.0
	player_armor = 100.0
	player_has_helmet = true
	_spectating = false
	_spectate_bot_id = ""
	is_reloading = false
	is_scoped = false
	_awp_rescope_pending = false
	_awp_bolt_timer = 0.0
	_awp_bolt_duration = 0.0
	_awp_bolt_sound_played = false
	_fire_cooldown = 0.0
	_hitstop_timer = 0.0
	camera.fov = 75.0
	_recoil_pitch = 0.0
	_recoil_yaw = 0.0
	_recoil_bloom = 0.0
	_spray_count = 0
	_flash_alpha = 0.0
	_damage_flash_alpha = 0.0
	_round_pending_state = "none"
	_round_end_delay = 0.0
	_round_freeze_timer = ROUND_FREEZE_TIME
	_freeze_last_sec = int(ceil(ROUND_FREEZE_TIME)) + 1
	_lets_go_banner_timer = 0.0
	_kill_streak_count = 0
	_kill_streak_window_timer = 0.0
	_kill_streak_headshot = false

	# Reset bomb defusal state
	bomb_state = GameTypes.BombState.IDLE
	bomb_pos = Vector3.ZERO
	bomb_site_label = ""
	bomb_timer = 0.0
	bomb_action_progress = 0.0
	bomb_prompt_action = ""
	bomb_prompt_site = ""
	_bomb_beep_accum = 0.0
	_bot_defuse_progress = 0.0
	_virtual_bomb_hold = false
	_clear_c4_visual()

	# Clear ALL mouse & touch fire/look latches so a death or Skip Round click never auto-fires next round
	_mouse_down = false
	_mouse_just_pressed = false
	_is_dragging_look = false
	cancel_grenade_charge()
	reset_virtual_inputs()
	_ensure_player_shadow_matches_team()

	_refill_player_guns()

	for child in _grenades_container.get_children():
		child.queue_free()
	_grenades.clear()
	_smoke_clouds.clear()
	_clear_fx_items()

	_clear_dropped_weapons()

	_spawn_round_bots()
	_sync_player_shadow(0.0, false)
	_round_banner_key = banner_key
	_round_banner_arg = banner_arg
	_round_banner = Localization.format_banner(banner_key, banner_arg)
	_round_banner_timer = 0.0 if banner_key.is_empty() else 2.4
	_start_weapon_equip(get_active_weapon_id(), false)
	_update_visible_view_model()
	push_hud_snapshot()

func set_phase(next_phase: GameTypes.GamePhase) -> void:
	phase = next_phase
	_mouse_down = false
	_mouse_just_pressed = false
	_is_dragging_look = false
	cancel_grenade_charge()
	reset_virtual_inputs()
	if next_phase != GameTypes.GamePhase.PLAYING:
		buy_menu_open = false
		is_scoped = false
		camera.fov = 75.0
		release_pointer_lock()
	else:
		if not buy_menu_open and not _touch_controls_enabled:
			request_pointer_lock()
	_update_visible_view_model()
	emit_signal("phase_changed", next_phase)
	push_hud_snapshot()

func set_buy_menu_open(open_state: bool) -> void:
	buy_menu_open = open_state
	_mouse_down = false
	_is_dragging_look = false
	if open_state:
		cancel_grenade_charge()
		reset_virtual_inputs()
		release_pointer_lock()
	elif phase == GameTypes.GamePhase.PLAYING and not _touch_controls_enabled:
		request_pointer_lock()
	push_hud_snapshot()

func request_pointer_lock() -> void:
	if phase == GameTypes.GamePhase.PLAYING and not buy_menu_open and not _touch_controls_enabled and DisplayServer.get_name() != "headless":
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		_pointer_locked = true
		push_hud_snapshot()

func release_pointer_lock() -> void:
	if DisplayServer.get_name() != "headless":
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_pointer_locked = false

func set_touch_controls_enabled(enabled: bool) -> void:
	_touch_controls_enabled = enabled
	if enabled:
		_mouse_down = false
		_mouse_just_pressed = false
		_is_dragging_look = false
		release_pointer_lock()
	else:
		reset_virtual_inputs()
	push_hud_snapshot()

func reset_virtual_inputs() -> void:
	_virtual_move = Vector2.ZERO
	_virtual_fire_down = false
	_virtual_fire_just_pressed = false
	_virtual_crouch = false
	_virtual_jump_queued = false
	_virtual_bomb_hold = false
	cancel_grenade_charge()

func set_virtual_move(move_vec: Vector2) -> void:
	_virtual_move = move_vec.limit_length(1.0)

func _apply_look_delta(dx: float, dy: float, base_sens: float) -> void:
	var sens: float = base_sens * Localization.get_camera_sensitivity()
	var sx: float = -1.0 if Localization.get_invert_mouse_x() else 1.0
	var sy: float = -1.0 if Localization.get_invert_mouse_y() else 1.0
	player_yaw -= dx * sens * sx
	player_pitch = clampf(player_pitch - dy * sens * sy, -PI * 0.46, PI * 0.46)

func apply_virtual_look(delta_px: Vector2) -> void:
	if phase != GameTypes.GamePhase.PLAYING or buy_menu_open or _spectating or player_hp <= 0.0:
		return
	var base_sens: float = 0.0020 if is_scoped else 0.0048
	_apply_look_delta(delta_px.x, delta_px.y, base_sens)

func set_virtual_bomb_hold(held: bool) -> void:
	_virtual_bomb_hold = held

func skip_spectator_round() -> void:
	if not _spectating or phase != GameTypes.GamePhase.PLAYING or _round_pending_state != "none":
		return
	_mouse_down = false
	_mouse_just_pressed = false
	_is_dragging_look = false
	reset_virtual_inputs()
	var enemy_team: GameTypes.Team = GameTypes.opposite_team(player_team)
	var allies_alive: int = _count_alive_on_team(player_team)
	var enemies_alive: int = _count_alive_on_team(enemy_team)
	var player_side_wins: bool = false
	if bomb_state == GameTypes.BombState.PLANTED:
		# If bomb is already planted, T side has advantage unless CT heavily outnumbers
		player_side_wins = (player_team == GameTypes.Team.T) if allies_alive >= enemies_alive else (player_team == GameTypes.Team.CT and allies_alive > enemies_alive)
	else:
		player_side_wins = allies_alive > enemies_alive
	var winner: GameTypes.Team = player_team if player_side_wins else enemy_team
	if map_mode == GameTypes.MapMode.BOSS:
		_finish_round(winner, "banner_boss_won" if player_side_wins else "banner_boss_lost")
		return
	_finish_round(winner, "banner_ct_won" if winner == GameTypes.Team.CT else "banner_t_won")

func set_virtual_fire(pressed: bool) -> void:
	if phase != GameTypes.GamePhase.PLAYING or buy_menu_open or is_round_frozen():
		_virtual_fire_down = false
		_virtual_fire_just_pressed = false
		return
	var active_id: String = get_active_weapon_id()
	if active_id == "he_grenade" or active_id == "flashbang" or active_id == "smoke_grenade":
		if pressed:
			start_grenade_charge(active_id, "fire")
		else:
			release_grenade_charge("fire")
		_virtual_fire_down = false
		_virtual_fire_just_pressed = false
		return
	if pressed and not _virtual_fire_down:
		_virtual_fire_just_pressed = true
	_virtual_fire_down = pressed

func set_virtual_crouch(active: bool) -> void:
	_virtual_crouch = active
	push_hud_snapshot()

func trigger_virtual_jump() -> void:
	if phase == GameTypes.GamePhase.PLAYING and not buy_menu_open:
		_virtual_jump_queued = true

func trigger_virtual_reload() -> void:
	if phase == GameTypes.GamePhase.PLAYING and not buy_menu_open:
		_try_start_reload()

func trigger_virtual_scope() -> void:
	if phase == GameTypes.GamePhase.PLAYING and not buy_menu_open:
		_toggle_scope()

func start_grenade_charge(kind: String, source: String = "touch") -> bool:
	if phase != GameTypes.GamePhase.PLAYING or buy_menu_open or is_round_frozen():
		return false
	if kind == "he_grenade":
		if he_count <= 0:
			return false
		if active_slot != 3:
			select_slot(3)
	elif kind == "flashbang":
		if flash_count <= 0:
			return false
		if active_slot != 4:
			select_slot(4)
	elif kind == "smoke_grenade":
		if smoke_count <= 0:
			return false
		if active_slot != 5:
			select_slot(5)
	else:
		return false
	_grenade_charging = true
	_grenade_charge_kind = kind
	_grenade_charge_ratio = 0.0
	_grenade_charge_source = source
	_play_click(1180.0)
	push_hud_snapshot()
	return true

func release_grenade_charge(source: String = "") -> bool:
	if not _grenade_charging:
		return false
	if not source.is_empty() and source != _grenade_charge_source:
		return false
	var kind: String = _grenade_charge_kind
	var charge: float = _grenade_charge_ratio
	_grenade_charging = false
	_grenade_charge_kind = ""
	_grenade_charge_ratio = 0.0
	_grenade_charge_source = ""
	_throw_active_grenade(kind, charge)
	return true

func cancel_grenade_charge() -> void:
	if not _grenade_charging:
		return
	_grenade_charging = false
	_grenade_charge_kind = ""
	_grenade_charge_ratio = 0.0
	_grenade_charge_source = ""

func trigger_virtual_grenade(kind: String, charge: float = 0.35) -> void:
	if phase != GameTypes.GamePhase.PLAYING or buy_menu_open:
		return
	if kind == "he_grenade" and he_count > 0:
		select_slot(3)
		_throw_active_grenade("he_grenade", charge)
	elif kind == "flashbang" and flash_count > 0:
		select_slot(4)
		_throw_active_grenade("flashbang", charge)
	elif kind == "smoke_grenade" and smoke_count > 0:
		select_slot(5)
		_throw_active_grenade("smoke_grenade", charge)

func trigger_virtual_pickup() -> bool:
	return try_use_ammo_station() or try_pickup_nearby_weapon()

func _is_player_crouching() -> bool:
	return Input.is_action_pressed("crouch") or _virtual_crouch

func _is_macos_platform() -> bool:
	if _macos_checked:
		return _is_macos_cached
	_macos_checked = true
	if OS.has_feature("macos") or OS.has_feature("web_macos"):
		_is_macos_cached = true
		return true
	if OS.has_feature("web") and Engine.has_singleton("JavaScriptBridge"):
		var res = JavaScriptBridge.eval(
			"(function(){try{return /Mac/i.test(navigator.platform||'')||/Macintosh/i.test(navigator.userAgent||'');}catch(e){return false;}})()"
		)
		_is_macos_cached = bool(res)
	return _is_macos_cached

func _is_macos_ctrl_fire_click(event: InputEventMouseButton) -> bool:
	# On macOS (native & web), holding Ctrl (crouch) + Left Click is remapped by the OS to Right Click.
	return (
		_is_macos_platform()
		and event.button_index == MOUSE_BUTTON_RIGHT
		and (event.ctrl_pressed or Input.is_key_pressed(KEY_CTRL))
	)

func _toggle_scope() -> void:
	if _spectating or player_hp <= 0.0 or is_weapon_equipping():
		return
	var spec: Dictionary = GameTypes.WEAPONS[get_active_weapon_id()]
	if bool(spec["can_scope"]) and not is_reloading:
		if _awp_bolt_timer > 0.0:
			# Allow player to cancel or queue auto-rescope during bolt cycle
			_awp_rescope_pending = not _awp_rescope_pending
			_play_click(1200.0)
			push_hud_snapshot()
			return
		_awp_rescope_pending = false
		is_scoped = not is_scoped
		camera.fov = 28.0 if is_scoped else 75.0
		_play_click(1450.0)
		_update_visible_view_model()
		push_hud_snapshot()

func _audio() -> TacticalAudioManager:
	return get_node_or_null("/root/TacticalAudio") as TacticalAudioManager

func _play_click(freq: float) -> void:
	var a := _audio()
	if a != null:
		a.play_metallic_click(freq)

func select_slot(slot_idx: int, force_equip: bool = false) -> void:
	if slots.get(slot_idx, null) == null:
		return
	if slot_idx == 3 and he_count <= 0:
		return
	if slot_idx == 4 and flash_count <= 0:
		return
	if slot_idx == 5 and smoke_count <= 0:
		return
	if slot_idx == active_slot and not force_equip:
		return
	if _grenade_charging and slot_idx != active_slot:
		cancel_grenade_charge()
	active_slot = slot_idx
	is_reloading = false
	is_scoped = false
	_awp_rescope_pending = false
	_awp_bolt_timer = 0.0
	camera.fov = 75.0
	_spray_count = 0
	_view_kick_z = -0.05
	_start_weapon_equip(get_active_weapon_id(), true)
	_update_visible_view_model()
	push_hud_snapshot()

## "" nếu được mua; "buy_time_over" khi quá 20 giây; "buy_go_home" khi đứng ngoài khu xuất phát (map Bắn Chủ luôn mua được)
func buy_block_reason() -> String:
	# Bắn Chủ: mua lúc nào, ở đâu cũng được (tiền kiếm từ bắn Chủ)
	if map_mode == GameTypes.MapMode.BOSS:
		return ""
	if _round_buy_timer <= 0.0:
		return "buy_time_over"
	var off := Vector2(player_pos.x - _buy_zone_center.x, player_pos.z - _buy_zone_center.z)
	if off.length() > BUY_ZONE_RADIUS:
		return "buy_go_home"
	return ""

func can_buy() -> bool:
	return buy_block_reason() == ""

func buy_item(item: String) -> Dictionary:
	var block: String = buy_block_reason()
	if block != "":
		_play_click(320.0)
		return {"ok": false, "cost": 0, "reason": block}
	var primary_id: String = String(slots[1]["id"]) if slots.get(1, null) != null else ""
	var pistol_id: String = String(slots[2]["id"]) if slots.get(2, null) != null else "usps"
	var check: Dictionary = GameRules.evaluate_purchase(
		item,
		player_cash,
		player_armor,
		player_has_helmet,
		he_count,
		flash_count,
		primary_id,
		pistol_id,
		smoke_count
	)
	if not bool(check["ok"]):
		_play_click(320.0)
		return check

	player_cash -= int(check["cost"])
	_play_click(1260.0)

	if item == "kevlar_helmet":
		player_armor = 100.0
		player_has_helmet = true
	elif item == "he_grenade":
		he_count += 1
		slots[3] = GameTypes.create_weapon_instance("he_grenade")
	elif item == "flashbang":
		flash_count += 1
		slots[4] = GameTypes.create_weapon_instance("flashbang")
	elif item == "smoke_grenade":
		smoke_count += 1
		slots[5] = GameTypes.create_weapon_instance("smoke_grenade")
	else:
		var spec: Dictionary = GameTypes.WEAPONS[item]
		var slot_idx: int = int(spec["slot"])
		slots[slot_idx] = GameTypes.create_weapon_instance(item)
		slots[slot_idx]["ammo_in_mag"] = mag_cap(item)
		slots[slot_idx]["reserve_ammo"] = reserve_cap(item)
		select_slot(slot_idx, true)

	push_hud_snapshot()
	return {"ok": true, "cost": check["cost"], "reason": ""}

func grant_ad_bonus_cash(amount: int = 1500) -> void:
	if amount <= 0:
		return
	player_cash = mini(10000, player_cash + amount)
	_play_click(1420.0)
	push_hud_snapshot()

func queue_next_match_bonus_cash(amount: int = 1500) -> void:
	if amount <= 0:
		return
	_pending_next_match_bonus_cash = mini(6000, _pending_next_match_bonus_cash + amount)
	_play_click(1420.0)

func _unhandled_input(event: InputEvent) -> void:
	if phase != GameTypes.GamePhase.PLAYING or buy_menu_open:
		return

	if event is InputEventKey and not event.echo:
		var kc: Key = event.physical_keycode
		if _spectating:
			if event.pressed and kc == KEY_SPACE:
				skip_spectator_round()
			return
		if event.pressed:
			if kc == KEY_1:
				select_slot(1)
			elif kc == KEY_2:
				select_slot(2)
			elif kc == KEY_3:
				select_slot(3)
			elif kc == KEY_4:
				select_slot(4)
			elif kc == KEY_5:
				select_slot(5)
			elif kc == KEY_G:
				if not is_round_frozen():
					start_grenade_charge("he_grenade", "key_g")
			elif kc == KEY_F:
				if not is_round_frozen():
					start_grenade_charge("flashbang", "key_f")
			elif kc == KEY_Q:
				if not is_round_frozen():
					start_grenade_charge("smoke_grenade", "key_q")
			elif kc == KEY_E:
				if not is_round_frozen() and bomb_prompt_action.is_empty():
					if not try_use_ammo_station():
						try_pickup_nearby_weapon()
			elif kc == KEY_R:
				_try_start_reload()
		else:
			if kc == KEY_G:
				release_grenade_charge("key_g")
			elif kc == KEY_F:
				release_grenade_charge("key_f")
			elif kc == KEY_Q:
				release_grenade_charge("key_q")
	elif event is InputEventMouseButton:
		# Always allow button release to clear fire/drag latches even while dead, spectating, or frozen
		if not event.pressed:
			var rel_fire: bool = (event.button_index == MOUSE_BUTTON_LEFT) or _is_macos_ctrl_fire_click(event)
			if rel_fire:
				if _grenade_charging and _grenade_charge_source == "fire":
					release_grenade_charge("fire")
				_mouse_down = false
				_is_dragging_look = false
			elif event.button_index == MOUSE_BUTTON_RIGHT and _mouse_down and not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
				_mouse_down = false
				_is_dragging_look = false
			return
		if _spectating or player_hp <= 0.0:
			return
		# Ignore emulated or synthetic mouse events when touch controls are active so screen taps never fire or jerk aim.
		if event.device == InputEvent.DEVICE_ID_EMULATION or _touch_controls_enabled:
			return
		var is_fire_click: bool = (event.button_index == MOUSE_BUTTON_LEFT) or _is_macos_ctrl_fire_click(event)
		if is_fire_click:
			if is_round_frozen():
				# Allow dragging to look & locking pointer during 3s countdown without firing!
				_is_dragging_look = true
				if not _touch_controls_enabled and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
					request_pointer_lock()
				return
			var cur_wid: String = get_active_weapon_id()
			var holding_grenade: bool = (cur_wid == "he_grenade" or cur_wid == "flashbang" or cur_wid == "smoke_grenade")
			if holding_grenade:
				start_grenade_charge(cur_wid, "fire")
			else:
				_mouse_down = true
				_mouse_just_pressed = true
				_is_dragging_look = true
			if not _touch_controls_enabled and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
				request_pointer_lock()
		elif event.button_index == MOUSE_BUTTON_RIGHT:
			if _grenade_charging:
				cancel_grenade_charge()
			else:
				_toggle_scope()
	elif event is InputEventMouseMotion:
		if _spectating or player_hp <= 0.0:
			return
		if event.device == InputEvent.DEVICE_ID_EMULATION or _touch_controls_enabled:
			return
		var base_sens: float = 0.00095 if is_scoped else 0.0022
		if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
			_apply_look_delta(event.relative.x, event.relative.y, base_sens)
		elif _is_dragging_look:
			_apply_look_delta(event.relative.x, event.relative.y, base_sens * 1.4)

func _physics_process(delta: float) -> void:
	step_simulation(minf(delta, 0.05))

func step_simulation(dt: float) -> void:
	_elapsed += dt
	if DisplayServer.get_name() != "headless":
		_pointer_locked = (Input.mouse_mode == Input.MOUSE_MODE_CAPTURED)

	if phase == GameTypes.GamePhase.TITLE:
		var t: float = _elapsed * 0.22 + 0.55
		var cam_pos := Vector3(sin(t) * 24.0, 9.5 + sin(t * 1.4) * 1.6, cos(t) * 26.0)
		camera.look_at_from_position(cam_pos, Vector3(0.0, 1.8, -4.0), Vector3.UP)
		_update_bots(dt, false, false)
		_update_effects(dt)
	elif phase == GameTypes.GamePhase.PLAYING:
		if _round_buy_timer > 0.0:
			var could_buy: bool = can_buy()
			_round_buy_timer = maxf(0.0, _round_buy_timer - dt)
			if could_buy != can_buy():
				push_hud_snapshot()
		# 3-second tactical round freeze countdown (no movement, no firing, look-around allowed)
		if _round_freeze_timer > 0.0:
			var sec_before: int = int(ceil(_round_freeze_timer))
			if sec_before < _freeze_last_sec and sec_before >= 1:
				_freeze_last_sec = sec_before
				if _audio() != null:
					_audio().play_countdown_tick(sec_before)
				push_hud_snapshot()
			_round_freeze_timer = maxf(0.0, _round_freeze_timer - dt)
			if _round_freeze_timer <= 0.0:
				_freeze_last_sec = 0
				_lets_go_banner_timer = 1.45
				_mouse_down = false
				_mouse_just_pressed = false
				_virtual_fire_down = false
				_virtual_fire_just_pressed = false
				if _audio() != null:
					_audio().play_lets_go(player_team)
				push_hud_snapshot()

		var frozen_now: bool = is_round_frozen()
		if _hitstop_timer > 0.0:
			_hitstop_timer -= dt
			_update_effects(dt)
		else:
			if not buy_menu_open:
				if _spectating or player_hp <= 0.0:
					_update_spectator_camera(dt)
				else:
					_update_player(dt)
			_update_bots(dt, not frozen_now, frozen_now)
			if not frozen_now:
				_update_bomb(dt)
			_update_grenades(dt)
			_update_dropped_weapons(dt)
			_update_ammo_station()
			_update_effects(dt)

		if _boss_next_timer > 0.0 and _round_pending_state == "none":
			_boss_next_timer -= dt
			if _boss_next_timer <= 0.0:
				_boss_next_timer = 0.0
				_spawn_next_boss()
				_round_banner_key = "banner_boss_next"
				_round_banner_arg = _boss_level
				_round_banner = Localization.format_banner(_round_banner_key, _boss_level)
				_round_banner_timer = 2.4
				push_hud_snapshot()

		if _round_pending_state != "none":
			_round_end_delay -= dt
			if _round_end_delay <= 0.0:
				var match_over: bool = (player_score >= 3 or bot_score >= 3 or round_num >= MAX_ROUNDS or map_mode == GameTypes.MapMode.BOSS)
				if match_over:
					set_phase(GameTypes.GamePhase.GAMEOVER)
				else:
					round_num += 1
					_reset_round_state("banner_round_n", round_num)

		_mouse_just_pressed = false
		_virtual_fire_just_pressed = false
		_hud_sync_timer += dt
		if _hud_sync_timer >= 0.05:
			_hud_sync_timer = 0.0
			push_hud_snapshot()

func _try_start_reload() -> void:
	if is_weapon_equipping():
		return
	var inst = slots.get(active_slot, null)
	if inst == null:
		return
	var spec: Dictionary = GameTypes.WEAPONS[inst["id"]]
	var cat: GameTypes.WeaponCategory = spec["category"]
	if cat == GameTypes.WeaponCategory.GRENADE:
		return
	if is_reloading or int(inst["ammo_in_mag"]) >= mag_cap(String(inst["id"])) or int(inst["reserve_ammo"]) <= 0:
		return
	is_reloading = true
	_reload_timer = float(spec["reload_time"])
	is_scoped = false
	_awp_rescope_pending = false
	_awp_bolt_timer = 0.0
	camera.fov = 75.0
	_update_visible_view_model()

func _finish_reload() -> void:
	is_reloading = false
	var inst = slots.get(active_slot, null)
	if inst == null:
		return
	var spec: Dictionary = GameTypes.WEAPONS[inst["id"]]
	var need: int = mag_cap(String(inst["id"])) - int(inst["ammo_in_mag"])
	var take: int = mini(need, int(inst["reserve_ammo"]))
	inst["ammo_in_mag"] = int(inst["ammo_in_mag"]) + take
	inst["reserve_ammo"] = int(inst["reserve_ammo"]) - take

func _try_fire_weapon() -> void:
	var inst = slots.get(active_slot, null)
	if inst == null:
		return
	var wid: String = String(inst["id"])
	var spec: Dictionary = GameTypes.WEAPONS[wid]
	var cat: GameTypes.WeaponCategory = spec["category"]

	if cat == GameTypes.WeaponCategory.GRENADE:
		_throw_active_grenade(wid, 0.35)
		return

	if int(inst["ammo_in_mag"]) <= 0:
		_try_start_reload()
		return
	inst["ammo_in_mag"] = int(inst["ammo_in_mag"]) - 1

	_fire_cooldown = 60.0 / float(spec["fire_rate_rpm"])
	_spray_reset_timer = 0.4

	var shot_idx: int = _spray_count
	var kick: Vector2 = GameRules.get_recoil_for_shot(wid, shot_idx)
	var crouching: bool = _is_player_crouching()
	var horiz_speed: float = Vector2(player_vel.x, player_vel.z).length()
	var spread: float = GameRules.compute_dynamic_spread(wid, horiz_speed, player_grounded, crouching, is_scoped, _recoil_bloom)
	if wid == "awp" and is_scoped and player_grounded and horiz_speed < 0.35:
		spread = 0.0

	# Capture exact current camera origin & forward axis BEFORE applying post-shot recoil kick
	var eye_origin: Vector3 = camera.global_position
	var cam_basis: Basis = camera.global_transform.basis
	var cam_fwd: Vector3 = (-cam_basis.z).normalized()
	var cam_right: Vector3 = cam_basis.x.normalized()
	var cam_up: Vector3 = cam_basis.y.normalized()

	# First shot (and scoped sniper shots) fires straight down the crosshair; spray kick only shifts subsequent rapid shots
	var apply_spray_kick: bool = (shot_idx > 0 and not is_scoped and cat != GameTypes.WeaponCategory.SNIPER)
	var kick_rx: float = deg_to_rad(kick.x * 0.35) if apply_spray_kick else 0.0
	var kick_ry: float = deg_to_rad(kick.y * 0.35) if apply_spray_kick else 0.0

	_recoil_yaw += kick.x
	_recoil_pitch += kick.y
	_spray_count += 1
	_recoil_bloom = minf(1.6, _recoil_bloom + (0.36 if cat == GameTypes.WeaponCategory.PISTOL else 0.24))
	_view_kick_z = 0.065
	_view_kick_rot = 0.09
	_camera_trauma = minf(0.65, _camera_trauma + (0.45 if wid == "awp" else 0.14))

	shots_fired += 1
	_muzzle_flash_timer = 0.045
	_muzzle_flash_mesh.visible = not bool(spec["silenced"])
	if view_models.has(wid):
		var mp: Node3D = view_models[wid]["muzzle_point"]
		_muzzle_flash_mesh.position = mp.position
		_muzzle_flash_mesh.rotation.z = randf() * PI
	var hear_radius: float = 16.0 if bool(spec["silenced"]) else 36.0
	for b in bots:
		if not bool(b["is_ally"]) and b["pos"].distance_to(player_pos) <= hear_radius:
			b["last_heard_pos"] = player_pos
			b["time_since_heard"] = 0.0

	if _audio() != null:
		_audio().play_gunshot(wid, 1.0)

	var hit_something: bool = false
	var best_hit_type: String = "body"
	var space: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	var max_range: float = float(spec["range"])
	var wall_pen: float = float(spec["wall_penetration"])

	for _p in range(int(spec["pellets"])):
		var rx: float = (randf_range(-spread, spread) if spread > 0.0 else 0.0) + kick_rx
		var ry: float = (randf_range(-spread, spread) if spread > 0.0 else 0.0) + kick_ry
		var ray_dir: Vector3 = (cam_fwd + cam_right * rx + cam_up * ry).normalized()
		var ray_end: Vector3 = eye_origin + ray_dir * max_range

		var wall_hits: Array[Dictionary] = []
		for box in _colliders:
			var t: float = GameRules.intersect_segment_aabb(eye_origin, ray_end, box)
			if t >= 0.0:
				wall_hits.append({"t": t, "penetrable": bool(box["penetrable"])})
		wall_hits.sort_custom(func(a, b): return float(a["t"]) < float(b["t"]))

		var max_allowed_dist: float = max_range
		var pen_count: int = 0
		for wh in wall_hits:
			if not bool(wh["penetrable"]) or wall_pen <= 0.1:
				max_allowed_dist = float(wh["t"]) * max_range
				break
			pen_count += 1
			if pen_count > 1:
				max_allowed_dist = float(wh["t"]) * max_range
				break

		var query := PhysicsRayQueryParameters3D.create(eye_origin, eye_origin + ray_dir * max_allowed_dist)
		query.collision_mask = 2
		query.collide_with_areas = true
		query.collide_with_bodies = false
		var hit: Dictionary = space.intersect_ray(query)
		var end_point: Vector3 = eye_origin + ray_dir * minf(max_allowed_dist, 65.0)

		if not hit.is_empty():
			var hit_pos: Vector3 = hit["position"]
			var hit_dist: float = eye_origin.distance_to(hit_pos)
			var col_area: Object = hit["collider"]
			end_point = hit_pos
			if col_area != null and col_area.has_meta("bot_id"):
				var bid: String = String(col_area.get_meta("bot_id"))
				var bot: Dictionary = _bots_by_id.get(bid, {})
				if not bot.is_empty() and bot["state"] != GameTypes.BotAIState.KO and not bool(bot["is_ally"]):
					var region: GameTypes.HitRegion = col_area.get_meta("hit_region", GameTypes.HitRegion.CHEST)
					var walls_through: int = 0
					for wh in wall_hits:
						if float(wh["t"]) * max_range < hit_dist and bool(wh["penetrable"]):
							walls_through += 1
					var dmg_res: Dictionary = GameRules.calculate_ballistic_damage(
						wid, region, hit_dist, float(bot["armor"]), bool(bot["has_helmet"]), walls_through
					)
					var hp_dmg: int = int(dmg_res["hp_damage"])
					bot["hp"] = maxf(0.0, float(bot["hp"]) - float(hp_dmg))
					bot["dodge_request"] = true
					bot["armor"] = maxf(0.0, float(bot["armor"]) - float(dmg_res["armor_damage"]))
					bot["hit_flash_timer"] = 0.055
					bot["last_heard_pos"] = player_pos
					bot["time_since_heard"] = 0.0
					damage_dealt += hp_dmg
					hit_something = true
					# Bắn Chủ: mỗi viên trúng +1 tiền để vừa bắn vừa mua súng, đồng thời đẩy lùi nhẹ
					if bool(bot.get("is_boss", false)):
						player_cash = mini(10000, player_cash + BOSS_HIT_CASH)
						_apply_boss_knockback(bot, ray_dir, _boss_knockback_for_weapon(wid))
					else:
						bot["vel"] = bot["vel"] + ray_dir * (3.5 if wid == "nova" else 1.4)
					var is_hs: bool = bool(dmg_res["is_headshot"])
					_spawn_particle_burst(hit_pos, Color("#e1f5fe") if is_hs else Color("#4fc3f7"), 14)

					if float(bot["hp"]) <= 0.0:
						_handle_bot_eliminated(bot, _weapon_token(String(spec["id"]), player_team), is_hs, int(spec["kill_reward"]), "__YOU__", true)
						best_hit_type = "kill"
						_hitstop_timer = 0.045
					elif is_hs and best_hit_type != "kill":
						best_hit_type = "head"
						_hitstop_timer = 0.03
		elif not wall_hits.is_empty():
			var first_dist: float = float(wall_hits[0]["t"]) * max_range
			end_point = eye_origin + ray_dir * first_dist
			_spawn_particle_burst(end_point, Color("#81d4fa"), 6)

		var start_pt: Vector3
		if view_models.has(wid) and not is_scoped:
			var mp: Node3D = view_models[wid]["muzzle_point"]
			start_pt = mp.global_position
		else:
			start_pt = eye_origin + cam_right * 0.12 - cam_up * 0.08
		_spawn_tracer(start_pt, end_point)

	if hit_something:
		shots_hit += 1
		_hitmarker_type = best_hit_type
		_hitmarker_timer = 0.22
		if _audio() != null:
			_audio().play_hitmarker(best_hit_type == "head" or best_hit_type == "kill")

	if wid == "awp":
		var was_scoped: bool = is_scoped
		_awp_bolt_duration = _fire_cooldown
		_awp_bolt_timer = _fire_cooldown
		_awp_bolt_sound_played = false
		if was_scoped:
			is_scoped = false
			camera.fov = 75.0
			_update_visible_view_model()
		if int(inst["ammo_in_mag"]) > 0:
			_awp_rescope_pending = was_scoped
		else:
			_awp_rescope_pending = false
			_awp_bolt_timer = 0.0
			if int(inst["reserve_ammo"]) > 0:
				_try_start_reload()

func _throw_active_grenade(kind: String, charge: float = 0.35) -> void:
	if kind == "he_grenade":
		if he_count <= 0:
			return
		he_count -= 1
		if he_count == 0:
			slots[3] = null
	elif kind == "smoke_grenade":
		if smoke_count <= 0:
			return
		smoke_count -= 1
		if smoke_count == 0:
			slots[5] = null
	else:
		if flash_count <= 0:
			return
		flash_count -= 1
		if flash_count == 0:
			slots[4] = null

	if _audio() != null:
		_audio().play_gunshot("throw", 0.8)

	var c: float = clampf(charge, 0.0, 1.0)
	var mesh: Node3D = ProceduralModels.build_grenade_projectile(kind)
	var forward: Vector3 = (-camera.global_transform.basis.z).normalized()
	var start_pos: Vector3 = camera.global_position + forward * 0.62
	mesh.position = start_pos
	_grenades_container.add_child(mesh)

	var throw_speed: float = lerpf(GRENADE_MIN_SPEED, GRENADE_MAX_SPEED, c)
	var up_boost: float = lerpf(GRENADE_MIN_UP_BOOST, GRENADE_MAX_UP_BOOST, c)
	var throw_vel: Vector3 = forward * throw_speed
	throw_vel.x += player_vel.x * 0.35
	throw_vel.z += player_vel.z * 0.35
	throw_vel.y += up_boost

	var fuse_sec: float = lerpf(1.45, 2.05, c) if kind != "flashbang" else lerpf(1.20, 1.75, c)
	_grenades.append({
		"kind": kind,
		"mesh": mesh,
		"pos": start_pos,
		"vel": throw_vel,
		"fuse": fuse_sec,
		"active": true,
	})

	if slots.get(1, null) != null:
		select_slot(1)
	elif slots.get(2, null) != null:
		select_slot(2)

func _detonate_grenade(g: Dictionary) -> void:
	g["active"] = false
	var g_mesh: Node3D = g["mesh"]
	if is_instance_valid(g_mesh):
		g_mesh.queue_free()

	var is_flash: bool = (String(g["kind"]) == "flashbang")
	var g_pos: Vector3 = g["pos"]
	if String(g["kind"]) == "smoke_grenade":
		_spawn_smoke_cloud(g_pos)
		return
	if _audio() != null:
		_audio().play_explosion(is_flash)
	if is_flash:
		_spawn_flash_fx(g_pos)
	else:
		_spawn_explosion_fx(g_pos)
	_camera_trauma = minf(1.0, _camera_trauma + (0.25 if is_flash else 0.65))

	for b in bots:
		if b["state"] != GameTypes.BotAIState.KO and b["pos"].distance_to(g_pos) < 35.0:
			b["last_heard_pos"] = g_pos
			b["time_since_heard"] = 0.0

	if is_flash:
		var player_eye := Vector3(player_pos.x, player_pos.y + 1.6, player_pos.z)
		var dist_p: float = player_eye.distance_to(g_pos)
		if dist_p < 18.0 and _has_line_of_sight(g_pos, player_eye):
			var to_flash: Vector3 = (g_pos - player_eye).normalized()
			var look_dir: Vector3 = (-camera.global_transform.basis.z).normalized()
			# Nhìn thẳng thì chói nặng, quay lưng vẫn bị chói nhẹ
			var facing: float = 1.0 if to_flash.dot(look_dir) > 0.15 else 0.35
			_flash_alpha = maxf(_flash_alpha, minf(1.0, facing * (1.0 - dist_p / 20.0) * 1.15))

		for b in bots:
			if b["state"] == GameTypes.BotAIState.KO:
				continue
			var b_pos: Vector3 = b["pos"]
			var bot_eye := Vector3(b_pos.x, b_pos.y + 1.65, b_pos.z)
			var dist_b: float = bot_eye.distance_to(g_pos)
			if dist_b < 18.0 and _has_line_of_sight(g_pos, bot_eye):
				b["blind_timer"] = maxf(float(b["blind_timer"]), 3.2 * (1.0 - dist_b / 22.0))
		return

	var blast_radius: float = float(GameTypes.WEAPONS["he_grenade"]["range"])
	var he_dmg: float = float(GameTypes.WEAPONS["he_grenade"]["damage"])
	for b in bots:
		if b["state"] == GameTypes.BotAIState.KO or bool(b["is_ally"]):
			continue
		var b_pos: Vector3 = b["pos"]
		var dist: float = b_pos.distance_to(g_pos)
		if dist <= blast_radius:
			var falloff: float = maxf(0.15, 1.0 - dist / blast_radius)
			var dmg: int = int(round(he_dmg * falloff))
			b["hp"] = maxf(0.0, float(b["hp"]) - float(dmg))
			b["hit_flash_timer"] = 0.08
			damage_dealt += dmg
			var push_dir: Vector3 = (b_pos - g_pos)
			if push_dir.length_squared() > 0.001:
				if bool(b.get("is_boss", false)):
					_apply_boss_knockback(b, push_dir, 9.5 * falloff)
				else:
					b["vel"] = b["vel"] + push_dir.normalized() * (8.0 * falloff)
			if float(b["hp"]) <= 0.0:
				_handle_bot_eliminated(b, "__HE_FRAG__", false, 150, "__YOU__", true)

	var p_dist: float = player_pos.distance_to(g_pos)
	if p_dist <= blast_radius:
		var falloff: float = maxf(0.1, 1.0 - p_dist / blast_radius)
		_apply_player_damage(int(round(58.0 * falloff)))

## Token weapon cho killfeed/slot: GameUI dịch sang tên theo ngôn ngữ (và theo phe cho vũ khí cận chiến).
static func _weapon_token(weapon_id: String, team: int = -1) -> String:
	return "__W:%s:%d__" % [weapon_id, team]

func _disable_bot_hitboxes(node: Node) -> void:
	if node is Area3D:
		node.monitorable = false
	for child in node.get_children():
		_disable_bot_hitboxes(child)

func _clear_dropped_weapons() -> void:
	if _pickups_container != null:
		for child in _pickups_container.get_children():
			child.queue_free()
	_dropped_weapons.clear()
	_nearby_pickup_id = -1
	_nearby_pickup_weapon_id = ""

func _spawn_dropped_weapon(weapon_id: String, world_pos: Vector3, ammo_in_mag: int = -1, reserve_ammo: int = -1) -> Dictionary:
	if not GameTypes.WEAPONS.has(weapon_id):
		return {}
	var spec: Dictionary = GameTypes.WEAPONS[weapon_id]
	var cat: GameTypes.WeaponCategory = spec["category"]
	if cat == GameTypes.WeaponCategory.GRENADE:
		return {}

	var floor_y: float = GameRules.get_support_floor_y(world_pos.x, world_pos.z, world_pos.y + 0.5, 0.3, _colliders, 0.55)
	var drop_pos := Vector3(world_pos.x, floor_y, world_pos.z)
	var mag_size: int = mag_cap(weapon_id)
	var res_max: int = reserve_cap(weapon_id)
	var final_mag: int = clampi(ammo_in_mag, 0, mag_size) if ammo_in_mag >= 0 else maxi(1, int(ceil(float(mag_size) * 0.6)))
	var final_res: int = clampi(reserve_ammo, 0, res_max) if reserve_ammo >= 0 else int(ceil(float(res_max) * 0.5))

	var pickup_node: Node3D = ProceduralModels.build_world_weapon_pickup(weapon_id)
	pickup_node.position = drop_pos
	pickup_node.rotation.y = randf() * TAU
	_pickups_container.add_child(pickup_node)

	var entry: Dictionary = {
		"id": _next_pickup_id,
		"weapon_id": weapon_id,
		"pos": drop_pos,
		"ammo_in_mag": final_mag,
		"reserve_ammo": final_res,
		"node": pickup_node,
		"gun_visual": pickup_node.get_node_or_null("GunVisual"),
	}
	_next_pickup_id += 1
	_dropped_weapons.append(entry)
	return entry

func _update_dropped_weapons(dt: float) -> void:
	if _dropped_weapons.is_empty():
		_nearby_pickup_id = -1
		_nearby_pickup_weapon_id = ""
		return

	var cam_fwd: Vector3 = Vector3(-sin(player_yaw), 0.0, -cos(player_yaw)).normalized()
	var best_id: int = -1
	var best_wid: String = ""
	var best_score: float = 1e9

	for item in _dropped_weapons:
		var gv: Node3D = item["gun_visual"]
		if is_instance_valid(gv):
			gv.rotation.y += dt * 1.15
			gv.position.y = 0.17 + sin(_elapsed * 2.6 + float(item["id"])) * 0.025
		var pos: Vector3 = item["pos"]
		var dx: float = pos.x - player_pos.x
		var dz: float = pos.z - player_pos.z
		var dy: float = absf(pos.y - player_pos.y)
		var dist_h: float = sqrt(dx * dx + dz * dz)
		if dist_h <= PICKUP_INTERACT_RADIUS and dy <= 1.8:
			var to_item := Vector3(dx, 0.0, dz)
			var align_bonus: float = 0.0
			if dist_h > 0.05:
				align_bonus = -to_item.normalized().dot(cam_fwd) * 0.65
			var score: float = dist_h + align_bonus
			if score < best_score:
				best_score = score
				best_id = int(item["id"])
				best_wid = String(item["weapon_id"])

	_nearby_pickup_id = best_id
	_nearby_pickup_weapon_id = best_wid

func try_pickup_nearby_weapon() -> bool:
	if phase != GameTypes.GamePhase.PLAYING or buy_menu_open:
		return false
	if _nearby_pickup_id == -1:
		_update_dropped_weapons(0.0)
	if _nearby_pickup_id == -1:
		return false

	var found_idx: int = -1
	for i in range(_dropped_weapons.size()):
		if int(_dropped_weapons[i]["id"]) == _nearby_pickup_id:
			found_idx = i
			break
	if found_idx == -1:
		_nearby_pickup_id = -1
		_nearby_pickup_weapon_id = ""
		return false

	var pickup: Dictionary = _dropped_weapons[found_idx]
	var new_wid: String = String(pickup["weapon_id"])
	var new_mag: int = int(pickup["ammo_in_mag"])
	var new_res: int = int(pickup["reserve_ammo"])
	var drop_pos: Vector3 = pickup["pos"]
	var node: Node3D = pickup["node"]
	if is_instance_valid(node):
		node.queue_free()
	_dropped_weapons.remove_at(found_idx)

	var spec: Dictionary = GameTypes.WEAPONS[new_wid]
	var slot_idx: int = int(spec["slot"])
	var old_inst = slots.get(slot_idx, null)
	if old_inst != null:
		_spawn_dropped_weapon(
			String(old_inst["id"]),
			drop_pos,
			int(old_inst["ammo_in_mag"]),
			int(old_inst["reserve_ammo"])
		)

	slots[slot_idx] = {
		"id": new_wid,
		"ammo_in_mag": new_mag,
		"reserve_ammo": new_res,
	}
	select_slot(slot_idx, true)
	_update_dropped_weapons(0.0)
	push_hud_snapshot()
	return true

func _count_alive_on_team(team: GameTypes.Team) -> int:
	var alive: int = 0
	if player_team == team and player_hp > 0.0:
		alive += 1
	for b in bots:
		if b["team"] == team and b["state"] != GameTypes.BotAIState.KO:
			alive += 1
	return alive

func _finish_round(winner_team: GameTypes.Team, banner_key: String) -> void:
	if _round_pending_state != "none":
		return
	var player_side_won: bool = (winner_team == player_team)
	_round_pending_state = "won" if player_side_won else "lost"
	_round_end_delay = 1.6 if player_side_won else 1.25
	if player_side_won:
		player_score += 1
		player_cash = mini(10000, player_cash + 2000)
	else:
		bot_score += 1
		player_cash = mini(10000, player_cash + 1200)
	_round_banner_key = banner_key
	_round_banner_arg = 0
	_round_banner = Localization.format_banner(_round_banner_key, 0)
	_round_banner_timer = 2.5
	if _audio() != null:
		_audio().play_round_sting(player_side_won)
	push_hud_snapshot()

func _check_team_round_end() -> void:
	if _round_pending_state != "none":
		return
	var ct_alive: int = _count_alive_on_team(GameTypes.Team.CT)
	var t_alive: int = _count_alive_on_team(GameTypes.Team.T)
	if map_mode == GameTypes.MapMode.BOSS:
		var own_alive: int = ct_alive if player_team == GameTypes.Team.CT else t_alive
		var boss_alive: int = t_alive if player_team == GameTypes.Team.CT else ct_alive
		if own_alive <= 0:
			_finish_round(GameTypes.opposite_team(player_team), "banner_boss_lost")
		elif boss_alive <= 0 and _boss_next_timer <= 0.0:
			if _boss_level >= BOSS_TOTAL:
				_finish_round(player_team, "banner_boss_won")
			else:
				_boss_next_timer = 3.0
		return
	if ct_alive <= 0:
		_finish_round(GameTypes.Team.T, "banner_t_won")
	elif t_alive <= 0:
		# In Bomb mode, if C4 is already planted, CT must still defuse it!
		if map_mode == GameTypes.MapMode.BOMB and bomb_state == GameTypes.BombState.PLANTED:
			return
		_finish_round(GameTypes.Team.CT, "banner_ct_won")

func _handle_bot_eliminated(
	bot: Dictionary,
	weapon_short: String,
	is_hs: bool,
	reward: int,
	killer_name: String = "__YOU__",
	killer_is_player: bool = true
) -> void:
	if bot["state"] == GameTypes.BotAIState.KO:
		return
	bot["state"] = GameTypes.BotAIState.KO
	bot["ko_timer"] = 0.25
	bot["corpse_removed"] = false
	var laser: Node3D = bot["laser"]
	if is_instance_valid(laser):
		laser.visible = false
	if is_instance_valid(bot["rig"]["root"]):
		_disable_bot_hitboxes(bot["rig"]["root"])

	# Pass bomb carrier role to another living T bot if carrier died before planting
	if bool(bot.get("is_bomb_carrier", false)) and bomb_state == GameTypes.BombState.IDLE:
		bot["is_bomb_carrier"] = false
		for other in bots:
			if other["team"] == GameTypes.Team.T and other["state"] != GameTypes.BotAIState.KO:
				other["is_bomb_carrier"] = true
				break

	if bool(bot.get("is_boss", false)):
		if killer_is_player:
			player_cash = mini(10000, player_cash + 1500)
		killfeed.push_front({"id": _next_kill_id, "killer": killer_name, "victim": bot["name"], "weapon": weapon_short, "headshot": is_hs, "timestamp": _elapsed})
		_next_kill_id += 1
		_killfeed_version += 1
		if killfeed.size() > 4:
			killfeed.resize(4)
		_check_team_round_end()
		push_hud_snapshot()
		return

	# Drop the bot's weapon on the ground so players can pick it up and swap
	var bot_wid: String = String(bot["weapon_id"])
	var drop_mag: int = maxi(int(bot["ammo_in_mag"]), maxi(1, int(ceil(float(mag_cap(bot_wid)) * 0.5))))
	var drop_res: int = int(ceil(float(reserve_cap(bot_wid)) * 0.5))
	_spawn_dropped_weapon(bot_wid, bot["pos"], drop_mag, drop_res)

	if killer_is_player:
		kills += 1
		if is_hs:
			headshots += 1
		player_cash = mini(10000, player_cash + reward)
		if not bool(bot.get("is_ally", false)):
			if _kill_streak_window_timer > 0.0:
				_kill_streak_count += 1
			else:
				_kill_streak_count = 1
			_kill_streak_window_timer = MULTI_KILL_WINDOW
			_kill_streak_event_id += 1
			_kill_streak_headshot = is_hs
			if _kill_streak_count >= 2 and _audio() != null:
				_audio().play_multikill(_kill_streak_count, player_team)

	killfeed.push_front({
		"id": _next_kill_id,
		"killer": killer_name,
		"victim": bot["name"],
		"weapon": weapon_short,
		"headshot": is_hs,
		"timestamp": _elapsed,
	})
	_next_kill_id += 1
	_killfeed_version += 1
	if killfeed.size() > 4:
		killfeed.resize(4)

	_check_team_round_end()
	if killer_is_player and _round_pending_state == "none":
		push_hud_snapshot()

## Chỉ người chơi kêu (bot hông kêu): mèo (phe T) kêu meo, chó (phe CT) kêu ẳng.
## Bị thương thì giãn cách để hông kêu liên tục; chết thì luôn kêu.
var _player_cry_t: float = -9.0
func _player_pet_cry(dying: bool) -> void:
	if _audio() == null:
		return
	if not dying:
		if _elapsed - _player_cry_t < 0.45:
			return
		_player_cry_t = _elapsed
	_audio().play_pet_cry(player_team == GameTypes.Team.T, dying)

func _apply_player_damage(raw_dmg: int, killer_name: String = "__BOT_SQUAD__", weapon_short: String = "__RIFLE__") -> void:
	if phase != GameTypes.GamePhase.PLAYING or player_hp <= 0.0:
		return
	var hp_dmg: int = raw_dmg
	if player_armor > 0.0:
		var absorbed: float = minf(player_armor, round(float(raw_dmg) * 0.35))
		player_armor -= absorbed
		hp_dmg = maxi(1, raw_dmg - int(absorbed))
	player_hp = maxf(0.0, player_hp - float(hp_dmg))
	_damage_flash_alpha = minf(0.85, _damage_flash_alpha + 0.55)
	_camera_trauma = minf(0.85, _camera_trauma + 0.32)
	if _audio() != null:
		_audio().play_player_hurt()
	_player_pet_cry(player_hp <= 0.0)

	if player_hp <= 0.0:
		is_scoped = false
		_awp_rescope_pending = false
		_awp_bolt_timer = 0.0
		_kill_streak_count = 0
		_kill_streak_window_timer = 0.0
		_kill_streak_headshot = false
		_mouse_down = false
		_mouse_just_pressed = false
		_is_dragging_look = false
		camera.fov = 75.0
		cancel_grenade_charge()
		reset_virtual_inputs()
		killfeed.push_front({
			"id": _next_kill_id,
			"killer": killer_name,
			"victim": "__YOU__",
			"weapon": weapon_short,
			"headshot": false,
			"timestamp": _elapsed,
		})
		_next_kill_id += 1
		_killfeed_version += 1
		if killfeed.size() > 4:
			killfeed.resize(4)

		var allies_alive: int = _count_alive_on_team(player_team)
		if allies_alive > 0 and _round_pending_state == "none":
			_spectating = true
			_spectate_bot_id = _find_living_ally_id()
			_update_visible_view_model()
			push_hud_snapshot()
		else:
			_update_visible_view_model()
			_check_team_round_end()

func _has_line_of_sight(from_pt: Vector3, to_pt: Vector3) -> bool:
	for box in _colliders:
		if GameRules.intersect_segment_aabb(from_pt, to_pt, box) >= 0.0:
			return false
	return true

func _orient_beam(beam: MeshInstance3D, start_pt: Vector3, end_pt: Vector3) -> void:
	var diff: Vector3 = end_pt - start_pt
	var length: float = diff.length()
	if length < 0.001:
		beam.visible = false
		return
	var mid: Vector3 = (start_pt + end_pt) * 0.5
	var up_vec: Vector3 = Vector3.UP if absf(diff.normalized().y) < 0.99 else Vector3.RIGHT
	beam.look_at_from_position(mid, end_pt, up_vec)
	beam.scale = Vector3(1.0, 1.0, length)

func _spawn_tracer(start_pt: Vector3, end_pt: Vector3) -> void:
	if not Localization.get_show_tracers():
		return
	var slot: Dictionary = _tracer_pool[_tracer_cursor]
	_tracer_cursor = (_tracer_cursor + 1) % _tracer_pool.size()
	var mi: MeshInstance3D = slot["mesh"]
	var mat: StandardMaterial3D = slot["mat"]
	_orient_beam(mi, start_pt, end_pt)
	slot["life"] = slot["max_life"]
	mat.albedo_color = Color(0.55, 0.85, 1.0, 0.85)
	mi.visible = true

func _spawn_particle_burst(origin: Vector3, col: Color, count: int, speed: float = 1.0, life_mult: float = 1.0) -> void:
	var mm: MultiMesh = _particle_mmi.multimesh
	for _i in range(count):
		var idx: int = _particle_cursor
		var p: Dictionary = _particles[idx]
		_particle_cursor = (_particle_cursor + 1) % _particles.size()
		if not bool(p["active"]):
			_active_particle_count += 1
		p["active"] = true
		p["pos"] = origin
		p["vel"] = Vector3(randf_range(-3.5, 3.5), randf_range(1.5, 6.0), randf_range(-3.5, 3.5)) * speed
		var ml: float = randf_range(0.25, 0.50) * life_mult
		p["max_life"] = ml
		p["life"] = ml
		p["scale"] = randf_range(0.7, 1.5)
		mm.set_instance_color(idx, col)

func _sync_player_shadow(h_speed: float, crouching: bool) -> void:
	if _player_shadow_rig.is_empty():
		return
	var s_root: Node3D = _player_shadow_rig["root"]
	s_root.visible = false
	if not s_root.visible:
		return
	s_root.position = player_pos
	s_root.rotation.y = player_yaw
	var bp: Node3D = _player_shadow_rig["body_pivot"]
	bp.position.y = -0.32 if crouching else 0.0
	bp.scale.y = 0.78 if crouching else 1.0
	var swing: float = sin(_walk_bob_phase) * minf(0.62, h_speed * 0.14) if player_grounded else 0.22
	_player_shadow_rig["leg_l"].rotation.x = swing
	_player_shadow_rig["leg_r"].rotation.x = -swing
	if _player_shadow_rig.has("knee_l"):
		var bend_amp: float = minf(0.75, h_speed * 0.16)
		_player_shadow_rig["knee_l"].rotation.x = maxf(0.0, -sin(_walk_bob_phase)) * bend_amp if player_grounded else 0.35
		_player_shadow_rig["knee_r"].rotation.x = maxf(0.0, sin(_walk_bob_phase)) * bend_amp if player_grounded else 0.25
	if _player_shadow_rig.has("head_group"):
		_player_shadow_rig["head_group"].rotation.x = clampf(player_pitch * 0.65, -0.45, 0.45)

func _find_living_ally_id() -> String:
	for b in bots:
		if bool(b["is_ally"]) and b["state"] != GameTypes.BotAIState.KO:
			return String(b["id"])
	return ""

func _get_spectated_ally_name() -> String:
	var b: Dictionary = _bots_by_id.get(_spectate_bot_id, {})
	if not b.is_empty() and b["state"] != GameTypes.BotAIState.KO:
		return String(b["name"])
	return ""

func _update_spectator_camera(dt: float) -> void:
	var b: Dictionary = _bots_by_id.get(_spectate_bot_id, {})
	if b.is_empty() or b["state"] == GameTypes.BotAIState.KO:
		_spectate_bot_id = _find_living_ally_id()
		b = _bots_by_id.get(_spectate_bot_id, {})
	if b.is_empty():
		return
	var bpos: Vector3 = b["pos"]
	var byaw: float = float(b["yaw"])
	var back_dir := Vector3(-sin(byaw), 0.0, -cos(byaw))
	var desired_cam: Vector3 = bpos + Vector3(0.0, 2.35, 0.0) + back_dir * 3.4
	var look_target: Vector3 = bpos + Vector3(0.0, 1.45, 0.0) - back_dir * 6.0
	camera.position = camera.position.lerp(desired_cam, 1.0 - exp(-8.0 * dt))
	camera.look_at(look_target, Vector3.UP)

func _plant_bomb_at(site_label: String, plant_pos: Vector3) -> void:
	if bomb_state != GameTypes.BombState.IDLE and bomb_state != GameTypes.BombState.PLANTING:
		return
	var floor_y: float = GameRules.get_support_floor_y(plant_pos.x, plant_pos.z, plant_pos.y + 0.5, 0.3, _colliders, 0.55)
	bomb_pos = Vector3(plant_pos.x, floor_y, plant_pos.z)
	bomb_site_label = site_label
	bomb_state = GameTypes.BombState.PLANTED
	bomb_timer = BOMB_FUSE_TIME
	bomb_action_progress = 0.0
	_bomb_beep_accum = 0.0
	_bot_defuse_progress = 0.0

	_clear_c4_visual()
	_c4_rig = ProceduralModels.build_c4_bomb()
	var c4_root: Node3D = _c4_rig["root"]
	c4_root.position = bomb_pos
	_fx_container.add_child(c4_root)

	_round_banner_key = "banner_bomb_planted"
	_round_banner_arg = 0
	_round_banner = Localization.format_banner("banner_bomb_planted", site_label)
	_round_banner_timer = 2.6
	if _audio() != null:
		_audio().play_bomb_beep(0.4)
	push_hud_snapshot()

func _find_site_at_pos(pos: Vector3) -> Dictionary:
	for s in _map_bomb_sites:
		var spos: Vector3 = s["pos"]
		var rad: float = float(s["radius"])
		var d_h: float = Vector2(pos.x - spos.x, pos.z - spos.z).length()
		if d_h <= rad and absf(pos.y - spos.y) <= 2.2:
			return s
	return {}

func _update_bomb(dt: float) -> void:
	if map_mode != GameTypes.MapMode.BOMB:
		bomb_prompt_action = ""
		bomb_prompt_site = ""
		bomb_action_progress = 0.0
		return

	# Check player context prompt & hold action
	var want_hold: bool = (
		not _spectating
		and player_hp > 0.0
		and not buy_menu_open
		and _round_pending_state == "none"
		and (Input.is_key_pressed(KEY_E) or _virtual_bomb_hold)
	)
	bomb_prompt_action = ""
	bomb_prompt_site = ""

	if bomb_state == GameTypes.BombState.IDLE or bomb_state == GameTypes.BombState.PLANTING:
		if player_team == GameTypes.Team.T and player_hp > 0.0 and not _spectating and _round_pending_state == "none":
			var site := _find_site_at_pos(player_pos)
			if not site.is_empty():
				bomb_prompt_action = "plant"
				bomb_prompt_site = String(site["label"])
				if want_hold:
					bomb_state = GameTypes.BombState.PLANTING
					bomb_action_progress = minf(1.0, bomb_action_progress + dt / BOMB_PLANT_TIME)
					if bomb_action_progress >= 1.0:
						_plant_bomb_at(bomb_prompt_site, player_pos)
						return
				else:
					bomb_state = GameTypes.BombState.IDLE
					bomb_action_progress = 0.0
			else:
				if bomb_state == GameTypes.BombState.PLANTING:
					bomb_state = GameTypes.BombState.IDLE
				bomb_action_progress = 0.0
		else:
			bomb_action_progress = 0.0
	elif bomb_state == GameTypes.BombState.PLANTED or bomb_state == GameTypes.BombState.DEFUSING:
		bomb_timer = maxf(0.0, bomb_timer - dt)

		# Escalating C4 beep & LED pulse
		var urgency: float = clampf(1.0 - bomb_timer / BOMB_FUSE_TIME, 0.0, 1.0)
		var beep_interval: float = lerpf(1.0, 0.16, urgency * urgency)
		_bomb_beep_accum += dt
		if _bomb_beep_accum >= beep_interval:
			_bomb_beep_accum = 0.0
			if _audio() != null:
				_audio().play_bomb_beep(urgency)
		if not _c4_rig.is_empty():
			var led: Node3D = _c4_rig["led"]
			if is_instance_valid(led):
				led.visible = (_bomb_beep_accum < beep_interval * 0.45)

		if bomb_timer <= 0.0:
			bomb_state = GameTypes.BombState.EXPLODED
			bomb_action_progress = 0.0
			_clear_c4_visual()
			if _audio() != null:
				_audio().play_explosion(false)
			_spawn_particle_burst(bomb_pos + Vector3(0.0, 0.6, 0.0), Color("#29b6f6"), 60)
			_spawn_particle_burst(bomb_pos + Vector3(0.0, 1.2, 0.0), Color("#e1f5fe"), 40)
			_camera_trauma = 1.0
			_finish_round(GameTypes.Team.T, "banner_bomb_exploded")
			return

		# Player CT defuse check
		if player_team == GameTypes.Team.CT and player_hp > 0.0 and not _spectating and _round_pending_state == "none":
			var d_bomb: float = player_pos.distance_to(bomb_pos)
			if d_bomb <= BOMB_DEFUSE_RADIUS:
				bomb_prompt_action = "defuse"
				bomb_prompt_site = bomb_site_label
				if want_hold:
					bomb_state = GameTypes.BombState.DEFUSING
					bomb_action_progress = minf(1.0, bomb_action_progress + dt / BOMB_DEFUSE_TIME)
					if bomb_action_progress >= 1.0:
						bomb_state = GameTypes.BombState.DEFUSED
						bomb_action_progress = 0.0
						_clear_c4_visual()
						_play_click(1500.0)
						_finish_round(GameTypes.Team.CT, "banner_bomb_defused")
						return
				else:
					bomb_state = GameTypes.BombState.PLANTED
					bomb_action_progress = 0.0
			else:
				if bomb_state == GameTypes.BombState.DEFUSING:
					bomb_state = GameTypes.BombState.PLANTED
				bomb_action_progress = 0.0

func _update_player(dt: float) -> void:
	var sens_mul: float = Localization.get_camera_sensitivity()
	var inv_x: float = -1.0 if Localization.get_invert_mouse_x() else 1.0
	var inv_y: float = -1.0 if Localization.get_invert_mouse_y() else 1.0
	var key_turn_speed: float = 2.0 * sens_mul
	if Input.is_key_pressed(KEY_LEFT):
		player_yaw += key_turn_speed * dt * inv_x
	if Input.is_key_pressed(KEY_RIGHT):
		player_yaw -= key_turn_speed * dt * inv_x
	if Input.is_key_pressed(KEY_UP):
		player_pitch = clampf(player_pitch + 1.5 * sens_mul * dt * inv_y, -1.4, 1.4)
	if Input.is_key_pressed(KEY_DOWN):
		player_pitch = clampf(player_pitch - 1.5 * sens_mul * dt * inv_y, -1.4, 1.4)

	var frozen_now: bool = is_round_frozen()
	var kb_fwd: float = 0.0 if frozen_now else ((1.0 if Input.is_action_pressed("move_forward") else 0.0) - (1.0 if Input.is_action_pressed("move_back") else 0.0))
	var kb_str: float = 0.0 if frozen_now else ((1.0 if Input.is_action_pressed("move_right") else 0.0) - (1.0 if Input.is_action_pressed("move_left") else 0.0))
	var fwd_in: float = 0.0 if frozen_now else clampf(kb_fwd + _virtual_move.y, -1.0, 1.0)
	var str_in: float = 0.0 if frozen_now else clampf(kb_str + _virtual_move.x, -1.0, 1.0)
	var crouching: bool = false if frozen_now else _is_player_crouching()
	var walking: bool = Input.is_action_pressed("walk")

	var fwd_x: float = -sin(player_yaw)
	var fwd_z: float = -cos(player_yaw)
	var right_x: float = cos(player_yaw)
	var right_z: float = -sin(player_yaw)

	var wish_x: float = fwd_x * fwd_in + right_x * str_in
	var wish_z: float = fwd_z * fwd_in + right_z * str_in
	var wish_len: float = Vector2(wish_x, wish_z).length()
	if wish_len > 0.001:
		wish_x /= wish_len
		wish_z /= wish_len

	var spec: Dictionary = GameTypes.WEAPONS[get_active_weapon_id()]
	var base_speed: float = 3.2 if crouching else (3.8 if walking else 6.4)
	var max_speed: float = 0.0 if frozen_now else (base_speed * float(spec["move_speed_multiplier"]) * (0.55 if is_scoped else 1.0))

	if frozen_now:
		player_vel.x = 0.0
		player_vel.z = 0.0
		_virtual_jump_queued = false
		_mouse_down = false
		_mouse_just_pressed = false
		_virtual_fire_down = false
		_virtual_fire_just_pressed = false
	elif player_grounded:
		var h_spd: float = Vector2(player_vel.x, player_vel.z).length()
		if h_spd > 0.01:
			var drop: float = h_spd * 11.5 * dt
			var factor: float = maxf(0.0, h_spd - drop) / h_spd
			player_vel.x *= factor
			player_vel.z *= factor
		var cur_proj: float = player_vel.x * wish_x + player_vel.z * wish_z
		var add_spd: float = max_speed - cur_proj
		if add_spd > 0.0 and wish_len > 0.001:
			var accel: float = minf(48.0 * dt, add_spd)
			player_vel.x += wish_x * accel
			player_vel.z += wish_z * accel
	else:
		var cur_proj: float = player_vel.x * wish_x + player_vel.z * wish_z
		var add_spd: float = max_speed - cur_proj
		if add_spd > 0.0 and wish_len > 0.001:
			var accel: float = minf(12.0 * dt, add_spd)
			player_vel.x += wish_x * accel
			player_vel.z += wish_z * accel

	if not frozen_now and (Input.is_action_pressed("jump") or _virtual_jump_queued) and player_grounded:
		player_vel.y = 5.6
		player_grounded = false
	_virtual_jump_queued = false

	player_vel.y -= 17.5 * dt

	var next_pos := Vector3(player_pos.x + player_vel.x * dt, player_pos.y, player_pos.z + player_vel.z * dt)
	var resolved: Vector3 = GameRules.resolve_horizontal_collision(next_pos, 0.45, 1.3 if crouching else 1.8, _colliders)
	player_pos.x = resolved.x
	player_pos.z = resolved.z

	player_pos.y += player_vel.y * dt
	var support_y: float = GameRules.get_support_floor_y(player_pos.x, player_pos.z, player_pos.y, 0.45, _colliders)
	if player_pos.y <= support_y:
		player_pos.y = support_y
		player_vel.y = 0.0
		player_grounded = true
	else:
		player_grounded = false

	var h_speed: float = Vector2(player_vel.x, player_vel.z).length()
	if player_grounded and h_speed > 0.4:
		_walk_bob_phase += h_speed * dt * 2.2
		_step_dist_accum += h_speed * dt
		if _step_dist_accum >= 2.2 and not walking and not crouching:
			_step_dist_accum = 0.0
			if _audio() != null:
				_audio().play_footstep()
			for b in bots:
				if not bool(b["is_ally"]) and b["pos"].distance_to(player_pos) <= 12.0:
					b["last_heard_pos"] = player_pos
					b["time_since_heard"] = 0.0

	_fire_cooldown = maxf(0.0, _fire_cooldown - dt)
	var active_wid: String = get_active_weapon_id()
	var equip_progress: float = 1.0
	var equip_rack_pulse: float = 0.0
	if _equip_timer > 0.0:
		_equip_timer = maxf(0.0, _equip_timer - dt)
		equip_progress = 1.0 - (_equip_timer / maxf(0.01, _equip_duration))
		var rack_t: float = clampf((equip_progress - 0.46) / 0.44, 0.0, 1.0)
		equip_rack_pulse = sin(rack_t * PI)
		if not _equip_rack_sound_played and equip_progress >= 0.50:
			_equip_rack_sound_played = true
			if _audio() != null:
				_audio().play_weapon_draw(active_wid, true)

	_recoil_bloom = maxf(0.0, _recoil_bloom - dt * 3.8)
	if _spray_reset_timer > 0.0:
		_spray_reset_timer -= dt
		if _spray_reset_timer <= 0.0:
			_spray_count = 0

	# AWP bolt-action cycle & automatic re-scope after cycling next round
	var bolt_pull_norm: float = 0.0
	if _awp_bolt_timer > 0.0:
		_awp_bolt_timer = maxf(0.0, _awp_bolt_timer - dt)
		var cycle_frac: float = 1.0 - (_awp_bolt_timer / maxf(0.01, _awp_bolt_duration))
		bolt_pull_norm = sin(cycle_frac * PI)
		if not _awp_bolt_sound_played and cycle_frac >= 0.42:
			_awp_bolt_sound_played = true
			if _audio() != null:
				_audio().play_bolt_cycle()
		if _awp_bolt_timer <= 0.0 and _awp_rescope_pending:
			_awp_rescope_pending = false
			if active_wid == "awp" and not is_reloading and not is_weapon_equipping() and not buy_menu_open and phase == GameTypes.GamePhase.PLAYING and player_hp > 0.0:
				is_scoped = true
				camera.fov = 28.0
				_play_click(1450.0)
				_update_visible_view_model()
				push_hud_snapshot()

	if view_models.has("awp"):
		var bolt_node: Node3D = view_models["awp"].get("slide_or_bolt", null)
		if bolt_node != null:
			var awp_rack: float = equip_rack_pulse * 0.72 if (active_wid == "awp" and _equip_timer > 0.0) else 0.0
			var bolt_amt: float = maxf(bolt_pull_norm, awp_rack)
			bolt_node.position = Vector3(0.030, 0.040 + bolt_amt * 0.016, 0.04 + bolt_amt * 0.075)
			bolt_node.rotation.z = bolt_amt * 0.85

	for slide_wid in ["nova", "deagle", "usps"]:
		if view_models.has(slide_wid):
			var vm_d: Dictionary = view_models[slide_wid]
			var sob: Node3D = vm_d.get("slide_or_bolt", null)
			if sob != null and vm_d.has("slide_base_pos"):
				var base_p: Vector3 = vm_d["slide_base_pos"]
				var pull_z: float = 0.0
				if active_wid == slide_wid and _equip_timer > 0.0:
					pull_z = equip_rack_pulse * (0.075 if slide_wid == "nova" else 0.048)
				sob.position = base_p + Vector3(0.0, 0.0, pull_z)

	if _grenade_charging:
		_grenade_charge_ratio = minf(1.0, _grenade_charge_ratio + dt / GRENADE_CHARGE_TIME)

	_recoil_pitch = lerpf(_recoil_pitch, 0.0, 1.0 - exp(-10.0 * dt))
	_recoil_yaw = lerpf(_recoil_yaw, 0.0, 1.0 - exp(-10.0 * dt))
	_view_kick_z = lerpf(_view_kick_z, 0.0, 1.0 - exp(-14.0 * dt))
	_view_kick_rot = lerpf(_view_kick_rot, 0.0, 1.0 - exp(-14.0 * dt))

	var eye_h: float = 1.25 if crouching else 1.62
	# Keep scoped optics completely steady (no vertical walk-bob drift while aiming through AWP scope)
	var bob_y: float = (sin(_walk_bob_phase) * 0.035 * minf(1.0, h_speed / 5.0)) if (player_grounded and not is_scoped) else 0.0
	var shake: float = _camera_trauma * _camera_trauma
	var shake_x: float = randf_range(-0.03, 0.03) * shake
	var shake_y: float = randf_range(-0.03, 0.03) * shake

	# Sync camera transform BEFORE firing so flick shots & AWP raycasts use exact current-frame aim
	camera.position = Vector3(player_pos.x, player_pos.y + eye_h + bob_y, player_pos.z)
	camera.rotation = Vector3(
		player_pitch + deg_to_rad(_recoil_pitch) + shake_x,
		player_yaw + deg_to_rad(_recoil_yaw) + shake_y,
		0.0
	)

	if is_reloading:
		_reload_timer -= dt
		if _reload_timer <= 0.0:
			_finish_reload()
	elif not frozen_now and not _grenade_charging and not is_weapon_equipping():
		var fire_down: bool = _mouse_down or _virtual_fire_down
		var fire_just: bool = _mouse_just_pressed or _virtual_fire_just_pressed
		var want_fire: bool = fire_down if bool(spec["automatic"]) else fire_just
		if want_fire and _fire_cooldown <= 0.0:
			_try_fire_weapon()
			# Immediately reflect post-shot recoil & trauma visually on the camera
			camera.rotation = Vector3(
				player_pitch + deg_to_rad(_recoil_pitch) + shake_x,
				player_yaw + deg_to_rad(_recoil_yaw) + shake_y,
				0.0
			)

	var reload_dip: float = (sin((_reload_timer / maxf(0.1, float(spec["reload_time"]))) * PI) * 0.14) if is_reloading else 0.0
	var charge_pull: float = _grenade_charge_ratio if _grenade_charging else 0.0
	var bolt_tilt: float = bolt_pull_norm * 0.22 if active_wid == "awp" else 0.0

	# Multi-stage procedural weapon draw / raise / chamber animation
	var eq_pos := Vector3.ZERO
	var eq_rot := Vector3.ZERO
	if _equip_timer > 0.0:
		var lift_t: float = clampf(equip_progress / 0.58, 0.0, 1.0)
		var inv_l: float = 1.0 - lift_t
		var ease_inv: float = inv_l * inv_l * inv_l
		var settle_over: float = sin(lift_t * PI) * 0.016
		var cat: GameTypes.WeaponCategory = spec["category"]
		eq_pos.x = ease_inv * 0.09
		eq_pos.y = -ease_inv * 0.29 + settle_over
		eq_pos.z = ease_inv * 0.17
		eq_rot.x = -ease_inv * 0.88
		eq_rot.y = ease_inv * 0.34
		eq_rot.z = -ease_inv * 0.42
		if cat == GameTypes.WeaponCategory.GRENADE:
			eq_pos.y += equip_rack_pulse * 0.022
			eq_rot.z += equip_rack_pulse * 0.28
		elif active_wid == "awp" or active_wid == "nova":
			eq_pos.x -= equip_rack_pulse * 0.028
			eq_pos.y -= equip_rack_pulse * 0.018
			eq_pos.z += equip_rack_pulse * 0.042
			eq_rot.x += equip_rack_pulse * 0.16
			eq_rot.z += equip_rack_pulse * 0.38
		elif cat == GameTypes.WeaponCategory.PISTOL:
			eq_pos.z += equip_rack_pulse * 0.028
			eq_rot.x += equip_rack_pulse * 0.14
			eq_rot.z += equip_rack_pulse * 0.24
		else:
			# Rifles & SMGs: tactical cant + charging handle rack
			eq_pos.x -= equip_rack_pulse * 0.024
			eq_pos.y -= equip_rack_pulse * 0.014
			eq_pos.z += equip_rack_pulse * 0.036
			eq_rot.x += equip_rack_pulse * 0.12
			eq_rot.z += equip_rack_pulse * 0.34

	var idle_breath_y: float = sin(_elapsed * 2.1) * 0.0045
	var idle_breath_x: float = cos(_elapsed * 1.15) * 0.0030
	view_model_mount.position = Vector3(
		0.20 + idle_breath_x + cos(_walk_bob_phase * 0.5) * 0.012 * minf(1.0, h_speed / 5.0) + charge_pull * 0.06 - bolt_tilt * 0.08 + eq_pos.x,
		-0.21 + idle_breath_y + absf(sin(_walk_bob_phase * 0.5)) * 0.012 * minf(1.0, h_speed / 5.0) - reload_dip - charge_pull * 0.05 - bolt_tilt * 0.05 + eq_pos.y,
		-0.34 + _view_kick_z + charge_pull * 0.14 + bolt_tilt * 0.06 + eq_pos.z
	)
	view_model_mount.rotation = Vector3(
		_view_kick_rot - reload_dip * 1.4 - charge_pull * 0.35 + bolt_tilt * 0.45 + eq_rot.x,
		eq_rot.y,
		-charge_pull * 0.18 + bolt_tilt * 0.65 + eq_rot.z
	)
	_sync_player_shadow(h_speed, crouching)

func _acquire_bot_target(bot: Dictionary, combat_mode: bool) -> Dictionary:
	if not combat_mode:
		return {"can_see": false, "target_id": "", "target_pos": Vector3.ZERO, "dist": 999.0}

	var b_pos: Vector3 = bot["pos"]
	var bot_eye := Vector3(b_pos.x, b_pos.y + 1.62, b_pos.z)
	var bot_team: GameTypes.Team = bot["team"]

	# Build small candidate list of closest living opposing units (max 2 LOS checks for 60fps in 10v10)
	var c1_id: String = ""
	var c1_pos := Vector3.ZERO
	var c1_dist: float = 56.0
	var c2_id: String = ""
	var c2_pos := Vector3.ZERO
	var c2_dist: float = 56.0

	if bot_team != player_team and player_hp > 0.0 and not _spectating:
		var pd: float = b_pos.distance_to(player_pos)
		if pd < c1_dist:
			c1_dist = pd
			c1_id = "__PLAYER__"
			c1_pos = player_pos

	for other in bots:
		if other["team"] == bot_team or other["state"] == GameTypes.BotAIState.KO:
			continue
		var opos: Vector3 = other["pos"]
		var d: float = b_pos.distance_to(opos)
		if d < c1_dist:
			c2_dist = c1_dist
			c2_id = c1_id
			c2_pos = c1_pos
			c1_dist = d
			c1_id = String(other["id"])
			c1_pos = opos
		elif d < c2_dist:
			c2_dist = d
			c2_id = String(other["id"])
			c2_pos = opos

	if not c1_id.is_empty() and _bot_can_notice(bot, c1_id, c1_pos):
		var eye1 := Vector3(c1_pos.x, c1_pos.y + 1.5, c1_pos.z)
		if _has_line_of_sight(bot_eye, eye1) and not _smoke_blocks_sight(bot_eye, eye1):
			return {"can_see": true, "target_id": c1_id, "target_pos": c1_pos, "dist": c1_dist}
	if not c2_id.is_empty() and _bot_can_notice(bot, c2_id, c2_pos):
		var eye2 := Vector3(c2_pos.x, c2_pos.y + 1.5, c2_pos.z)
		if _has_line_of_sight(bot_eye, eye2) and not _smoke_blocks_sight(bot_eye, eye2):
			return {"can_see": true, "target_id": c2_id, "target_pos": c2_pos, "dist": c2_dist}
	return {"can_see": false, "target_id": "", "target_pos": c1_pos if not c1_id.is_empty() else b_pos, "dist": c1_dist}

## Bot không có mắt sau ót: chỉ để ý mục tiêu trong góc nhìn, sát bên, hoặc đang bám theo.
func _bot_can_notice(bot: Dictionary, cand_id: String, cand_pos: Vector3) -> bool:
	if String(bot.get("target_id", "")) == cand_id and bool(bot.get("cached_can_see", false)):
		return true
	return GameRules.is_in_view_cone(float(bot["yaw"]), bot["pos"], cand_pos, BOT_HALF_FOV, BOT_NEAR_SENSE_RADIUS)

## Điểm kế tiếp bot nên đi tới trên đường A* để tới `goal`.
func _bot_nav_waypoint(bot: Dictionary, goal: Vector3, dt: float) -> Vector3:
	if _nav_grid == null:
		return goal
	var b_pos: Vector3 = bot["pos"]
	if b_pos.y > 0.6:
		# Đang đứng trên thùng/bục: lưới chỉ phủ mặt đất, đi thẳng
		return goal
	var repath: float = float(bot.get("nav_repath", 0.0)) - dt
	var old_goal: Vector3 = bot.get("nav_goal", Vector3(INF, 0.0, INF))
	var goal_moved: bool = Vector2(old_goal.x - goal.x, old_goal.z - goal.z).length() > BOT_NAV_GOAL_SLACK
	if repath <= 0.0 or (goal_moved and repath < BOT_NAV_REPATH_TIME - 0.25):
		bot["nav_path"] = GameRules.find_nav_path(_nav_grid, b_pos, goal, _nav_half)
		bot["nav_idx"] = 0
		bot["nav_goal"] = goal
		repath = BOT_NAV_REPATH_TIME + randf() * 0.25
	bot["nav_repath"] = repath
	var path: Array = bot["nav_path"]
	if path.is_empty():
		return goal
	var idx: int = mini(int(bot.get("nav_idx", 0)), path.size() - 1)
	while idx < path.size() - 1:
		var wp: Vector3 = path[idx]
		if Vector2(wp.x - b_pos.x, wp.z - b_pos.z).length() >= BOT_NAV_REACH:
			break
		idx += 1
	bot["nav_idx"] = idx
	var last_wp: Vector3 = path[idx]
	if idx == path.size() - 1 and Vector2(last_wp.x - b_pos.x, last_wp.z - b_pos.z).length() < BOT_NAV_REACH:
		# Tới cuối đường rồi (đích có thể sát tường): đi thẳng tới đích
		return goal
	return last_wp

func _probe_blocked(from_pt: Vector3, to_pt: Vector3) -> bool:
	for box in _colliders:
		if GameRules.intersect_segment_aabb(from_pt, to_pt, box) >= 0.0:
			return true
	return false

func _update_bots(dt: float, combat_mode: bool, freeze_locked: bool = false) -> void:
	var tuning: Dictionary = GameRules.get_difficulty_tuning(difficulty)
	var bot_defusing_this_frame: bool = false

	for bot in bots:
		if bool(bot.get("is_boss", false)):
			_update_boss(bot, dt, combat_mode, freeze_locked)
			continue
		if bot["state"] == GameTypes.BotAIState.KO:
			if bool(bot.get("corpse_removed", false)):
				continue
			bot["ko_timer"] = maxf(0.0, float(bot["ko_timer"]) - dt)
			var ko_rig: Dictionary = bot["rig"]
			var ko_root: Node3D = ko_rig["root"] if is_instance_valid(ko_rig["root"]) else null
			var ko_laser: MeshInstance3D = bot["laser"] if is_instance_valid(bot["laser"]) else null
			if float(bot["ko_timer"]) <= 0.0:
				bot["corpse_removed"] = true
				_spawn_particle_burst(bot["pos"] + Vector3(0.0, 0.7, 0.0), Color("#81d4fa"), 12)
				if is_instance_valid(ko_root):
					ko_root.queue_free()
				if is_instance_valid(ko_laser):
					ko_laser.queue_free()
			elif is_instance_valid(ko_root):
				var ko_pivot: Node3D = ko_rig["body_pivot"]
				ko_pivot.rotation.x = lerpf(ko_pivot.rotation.x, -PI * 0.48, 1.0 - exp(-14.0 * dt))
				ko_pivot.position.y = lerpf(ko_pivot.position.y, 0.18, 1.0 - exp(-14.0 * dt))
				ko_rig["contact_shadow"].visible = false
				if is_instance_valid(ko_laser):
					ko_laser.visible = false
			continue

		var rig: Dictionary = bot["rig"]
		var armor_mat: StandardMaterial3D = rig["armor_mat"]
		if float(bot["hit_flash_timer"]) > 0.0:
			bot["hit_flash_timer"] = float(bot["hit_flash_timer"]) - dt
			armor_mat.emission_enabled = true
			armor_mat.emission = Color.WHITE
			armor_mat.emission_energy_multiplier = 0.7
		else:
			armor_mat.emission_enabled = false

		var laser: MeshInstance3D = bot["laser"]

		bot["time_since_heard"] = float(bot["time_since_heard"]) + dt
		bot["fire_cooldown"] = maxf(0.0, float(bot["fire_cooldown"]) - dt)
		bot["blind_timer"] = maxf(0.0, float(bot["blind_timer"]) - dt)

		if bot["state"] == GameTypes.BotAIState.RELOAD:
			bot["reload_timer"] = float(bot["reload_timer"]) - dt
			if float(bot["reload_timer"]) <= 0.0:
				bot["ammo_in_mag"] = bot["max_mag"]

		var b_pos: Vector3 = bot["pos"]
		var los_timer: float = float(bot["los_timer"]) - dt
		var can_see: bool = false
		var target_id: String = String(bot.get("target_id", ""))
		var target_pos: Vector3 = bot.get("target_pos", b_pos)
		var dist_to_target: float = 50.0

		if not combat_mode:
			bot["cached_can_see"] = false
			bot["target_id"] = ""
			bot["los_timer"] = 0.0
		elif los_timer <= 0.0:
			var acq: Dictionary = _acquire_bot_target(bot, true)
			can_see = bool(acq["can_see"])
			target_id = String(acq["target_id"])
			target_pos = acq["target_pos"]
			dist_to_target = float(acq["dist"])
			bot["cached_can_see"] = can_see
			bot["target_id"] = target_id
			bot["target_pos"] = target_pos
			bot["los_timer"] = 0.11
		else:
			bot["los_timer"] = los_timer
			can_see = bool(bot["cached_can_see"])
			if can_see:
				if target_id == "__PLAYER__":
					if player_hp <= 0.0 or _spectating:
						can_see = false
						bot["cached_can_see"] = false
						target_id = ""
					else:
						target_pos = player_pos
				elif not target_id.is_empty():
					var tb: Dictionary = _bots_by_id.get(target_id, {})
					if tb.is_empty() or tb["state"] == GameTypes.BotAIState.KO:
						can_see = false
						bot["cached_can_see"] = false
						target_id = ""
					else:
						target_pos = tb["pos"]
				dist_to_target = b_pos.distance_to(target_pos)

		if can_see:
			bot["last_heard_pos"] = target_pos
			bot["time_since_heard"] = 0.0

		var prev_state: GameTypes.BotAIState = bot["state"]
		var next_state: GameTypes.BotAIState = GameRules.evaluate_bot_next_state(
			float(bot["hp"]),
			float(bot["max_hp"]),
			int(bot["ammo_in_mag"]),
			float(bot["blind_timer"]),
			can_see,
			dist_to_target,
			float(bot["time_since_heard"]),
			GameRules.has_cover_within(_map_cover_spots, b_pos, BOT_COVER_SEARCH_RADIUS),
			bot["archetype"],
			difficulty
		)
		bot["state"] = next_state
		if next_state != GameTypes.BotAIState.ENGAGE:
			bot["aim_shots"] = 0
		if next_state == GameTypes.BotAIState.RELOAD and prev_state != GameTypes.BotAIState.RELOAD:
			bot["reload_timer"] = 2.0

		# Team-colored visor cues (CT cyan, T amber, red when engaging, white when blinded)
		var visor_mat: StandardMaterial3D = rig["visor_mat"]
		var is_ct: bool = (bot["team"] == GameTypes.Team.CT)
		if next_state == GameTypes.BotAIState.BLINDED:
			visor_mat.albedo_color = Color.WHITE
			visor_mat.emission = Color("#e2e8f0")
		elif next_state == GameTypes.BotAIState.ENGAGE:
			visor_mat.albedo_color = Color("#ff3b30") if not is_ct else Color("#60a5fa")
			visor_mat.emission = Color("#dc2626") if not is_ct else Color("#2563eb")
		elif next_state == GameTypes.BotAIState.TAKE_COVER or next_state == GameTypes.BotAIState.RELOAD:
			visor_mat.albedo_color = Color("#38bdf8")
			visor_mat.emission = Color("#0284c7")
		else:
			visor_mat.albedo_color = Color("#38bdf8") if is_ct else Color("#f59e0b")
			visor_mat.emission = Color("#0284c7") if is_ct else Color("#d97706")

		var has_target: bool = false
		var move_target := Vector3.ZERO
		var move_speed: float = float(tuning["move_speed"])
		var b_vel: Vector3 = bot["vel"]
		var head_group: Node3D = rig["head_group"]
		var anim_phase: float = float(bot.get("anim_phase", 0.0))
		var target_head_yaw: float = 0.0
		var target_head_pitch: float = 0.0
		var is_engaging_now: bool = false
		var face_point := Vector3.ZERO
		var has_face_point: bool = false
		laser.visible = false

		if freeze_locked:
			b_vel.x = 0.0
			b_vel.z = 0.0
			bot["reaction_timer"] = 0.0
			target_head_yaw = sin(_elapsed * 1.65 + anim_phase) * 0.34
			target_head_pitch = sin(_elapsed * 0.95 + anim_phase) * 0.06
		elif next_state == GameTypes.BotAIState.BLINDED:
			b_vel.x *= 0.85
			b_vel.z *= 0.85
			target_head_yaw = sin(_elapsed * 9.5 + anim_phase) * 0.50
		elif next_state == GameTypes.BotAIState.ENGAGE and not target_id.is_empty():
			is_engaging_now = true
			var to_t: Vector3 = target_pos - b_pos
			var target_yaw: float = atan2(to_t.x, to_t.z)
			bot["yaw"] = lerp_angle(float(bot["yaw"]), target_yaw, 1.0 - exp(-11.0 * dt))
			var horiz_d: float = maxf(0.5, Vector2(to_t.x, to_t.z).length())
			target_head_pitch = clampf(-atan2(to_t.y, horiz_d), -BOT_MAX_AIM_PITCH, BOT_MAX_AIM_PITCH)

			bot["strafe_phase"] = float(bot["strafe_phase"]) + dt * float(tuning["strafe_frequency"])
			var byaw: float = float(bot["yaw"])
			var strafe: float = sin(float(bot["strafe_phase"]))
			b_vel.x = cos(byaw) * strafe * move_speed * 0.65
			b_vel.z = -sin(byaw) * strafe * move_speed * 0.65

			bot["reaction_timer"] = float(bot["reaction_timer"]) + dt
			var target_eye := Vector3(target_pos.x, target_pos.y + 1.45, target_pos.z)
			if bot["archetype"] == GameTypes.BotArchetype.SNIPER and float(bot["fire_cooldown"]) < 0.45 and float(bot["reaction_timer"]) >= float(tuning["reaction_delay"]) * 0.5:
				laser.visible = true
				var mp: Node3D = rig["muzzle_point"]
				_orient_beam(laser, mp.global_position, target_eye)

			var facing_err: float = absf(angle_difference(float(bot["yaw"]), target_yaw))
			if float(bot["reaction_timer"]) >= float(tuning["reaction_delay"]) and float(bot["fire_cooldown"]) <= 0.0 and facing_err <= BOT_FIRE_FACING_TOLERANCE:
				_fire_bot_weapon(bot, target_id, target_pos, float(tuning["aim_error_rad"]), float(tuning["headshot_chance"]))
		elif next_state == GameTypes.BotAIState.TAKE_COVER or next_state == GameTypes.BotAIState.RELOAD:
			var c_timer: float = float(bot["cover_timer"]) - dt
			if (c_timer <= 0.0 or prev_state != next_state) and not _map_cover_spots.is_empty():
				var threat_eye := Vector3(target_pos.x, target_pos.y + 1.45, target_pos.z)
				var best_spot: Vector3 = b_pos
				var best_score: float = -1e9
				for c in _map_cover_spots:
					var d_bot: float = Vector2(c.x - b_pos.x, c.z - b_pos.z).length()
					# Chỉ núp chỗ gần, không chạy băng ngang cả map giữa chỗ trống
					if d_bot > BOT_COVER_SEARCH_RADIUS * 1.25:
						continue
					var blocked: bool = not _has_line_of_sight(Vector3(c.x, c.y + 1.4, c.z), threat_eye)
					var score: float = (30.0 if blocked else 0.0) - d_bot
					if score > best_score:
						best_score = score
						best_spot = c
				bot["cached_cover_spot"] = best_spot
				bot["cover_timer"] = 0.35
			else:
				bot["cover_timer"] = c_timer
			move_target = bot["cached_cover_spot"]
			has_target = true
			move_speed *= 1.1
			target_head_yaw = sin(_elapsed * 2.4 + anim_phase) * 0.25
		elif combat_mode and map_mode == GameTypes.MapMode.BOMB and bomb_state == GameTypes.BombState.PLANTED and is_ct and _round_pending_state == "none":
			# CT bots prioritize moving to planted C4 and defusing it
			bot["reaction_timer"] = 0.0
			var d_c4: float = Vector2(bomb_pos.x - b_pos.x, bomb_pos.z - b_pos.z).length()
			if d_c4 <= 2.3:
				b_vel.x *= 0.75
				b_vel.z *= 0.75
				bot_defusing_this_frame = true
				target_head_pitch = 0.32
			else:
				move_target = bomb_pos
				has_target = true
				move_speed *= 1.05
		elif combat_mode and map_mode == GameTypes.MapMode.BOMB and bomb_state == GameTypes.BombState.IDLE and bool(bot.get("is_bomb_carrier", false)) and not _map_bomb_sites.is_empty() and _round_pending_state == "none":
			# T bomb carrier pushes toward Site A/B and plants when clear
			bot["reaction_timer"] = 0.0
			var site_idx: int = int(round_num) % _map_bomb_sites.size()
			var site: Dictionary = _map_bomb_sites[site_idx]
			var spos: Vector3 = site["pos"]
			if Vector2(spos.x - b_pos.x, spos.z - b_pos.z).length() <= float(site["radius"]) * 0.75:
				_plant_bomb_at(String(site["label"]), b_pos)
			else:
				move_target = spos
				has_target = true
		elif next_state == GameTypes.BotAIState.INVESTIGATE or next_state == GameTypes.BotAIState.FLANK:
			bot["reaction_timer"] = 0.0
			var heard_pos: Vector3 = bot["last_heard_pos"]
			move_target = heard_pos
			if next_state == GameTypes.BotAIState.FLANK:
				var f_side: float = float(bot.get("flank_side", 1.0))
				if bot["archetype"] == GameTypes.BotArchetype.ENTRY:
					# Vòng sang hông mục tiêu thay vì lao thẳng vô mặt
					move_target = GameRules.compute_flank_point(b_pos, heard_pos, f_side, 7.0)
				elif bot["archetype"] == GameTypes.BotArchetype.SNIPER:
					# Bắn tỉa bị áp sát thì lùi ra giãn khoảng cách
					move_target = GameRules.compute_sniper_fallback_point(b_pos, heard_pos, f_side)
			has_target = true
			if float(bot["time_since_heard"]) < BOT_ALERT_FACE_TIME:
				# Vừa nghe tiếng súng / bị bắn: quay mặt về phía đó trong lúc di chuyển
				face_point = heard_pos
				has_face_point = true
			target_head_yaw = sin(_elapsed * 2.1 + anim_phase) * 0.28
		else:
			bot["reaction_timer"] = 0.0
			var route: Array = bot["patrol_route"]
			if not route.is_empty():
				var p_idx: int = int(bot["patrol_idx"]) % route.size()
				var wp: Vector3 = route[p_idx]
				if Vector2(wp.x - b_pos.x, wp.z - b_pos.z).length() < 1.8:
					p_idx = (p_idx + 1) % route.size()
					bot["patrol_idx"] = p_idx
				move_target = route[p_idx]
				has_target = true
				move_speed *= 0.82
			target_head_yaw = sin(_elapsed * 1.45 + anim_phase) * 0.30

		var avoid_timer: float = maxf(0.0, float(bot.get("avoid_timer", 0.0)) - dt)
		var goal_dist: float = 0.0
		if has_target and not freeze_locked:
			goal_dist = Vector2(move_target.x - b_pos.x, move_target.z - b_pos.z).length()
			if goal_dist > 0.4:
				# Đi theo đường A* thay vì đâm thẳng vô tường
				var steer_to: Vector3 = _bot_nav_waypoint(bot, move_target, dt)
				var dx: float = steer_to.x - b_pos.x
				var dz: float = steer_to.z - b_pos.z
				var dist: float = maxf(0.001, Vector2(dx, dz).length())
				var dir_x: float = dx / dist
				var dir_z: float = dz / dist
				var start_probe := Vector3(b_pos.x, b_pos.y + 0.9, b_pos.z)
				var probe := Vector3(b_pos.x + dir_x * 1.3, b_pos.y + 0.9, b_pos.z + dir_z * 1.3)
				if _probe_blocked(start_probe, probe):
					# Né vật cản: chọn phía còn trống, giữ phía đã chọn một lúc cho khỏi giật qua lại
					var side: float = float(bot.get("avoid_side", 1.0))
					if avoid_timer <= 0.0:
						var side_probe := Vector3(b_pos.x - dir_z * side * 1.3, b_pos.y + 0.9, b_pos.z + dir_x * side * 1.3)
						var other_probe := Vector3(b_pos.x + dir_z * side * 1.3, b_pos.y + 0.9, b_pos.z - dir_x * side * 1.3)
						if _probe_blocked(start_probe, side_probe) and not _probe_blocked(start_probe, other_probe):
							side = -side
						bot["avoid_side"] = side
						avoid_timer = 0.6
					var rx: float = -dir_z * side
					var rz: float = dir_x * side
					dir_x = dir_x * 0.35 + rx * 0.85
					dir_z = dir_z * 0.35 + rz * 0.85
					var n: float = maxf(0.001, Vector2(dir_x, dir_z).length())
					dir_x /= n
					dir_z /= n
				b_vel.x = lerpf(b_vel.x, dir_x * move_speed, 1.0 - exp(-8.0 * dt))
				b_vel.z = lerpf(b_vel.z, dir_z * move_speed, 1.0 - exp(-8.0 * dt))
				var want_yaw: float = atan2(dir_x, dir_z)
				if has_face_point:
					want_yaw = atan2(face_point.x - b_pos.x, face_point.z - b_pos.z)
				bot["yaw"] = lerp_angle(float(bot["yaw"]), want_yaw, 1.0 - exp(-8.0 * dt))
			else:
				b_vel.x *= 0.8
				b_vel.z *= 0.8
				if has_face_point:
					bot["yaw"] = lerp_angle(float(bot["yaw"]), atan2(face_point.x - b_pos.x, face_point.z - b_pos.z), 1.0 - exp(-8.0 * dt))
		bot["avoid_timer"] = avoid_timer
		var pos_before_move: Vector3 = b_pos

		# Né đạn: bị bắn trúng hoặc đang đọ súng thì có lúc ngồi thụp hoặc nhảy lên.
		var b_grounded: bool = b_pos.y <= GameRules.get_support_floor_y(b_pos.x, b_pos.z, b_pos.y, 0.45, _colliders) + 0.02
		var dodge_cd: float = maxf(0.0, float(bot["dodge_cooldown"]) - dt)
		var want_dodge: bool = false
		if not freeze_locked and dodge_cd <= 0.0 and b_grounded:
			if bool(bot["dodge_request"]):
				want_dodge = randf() < float(tuning.get("dodge_on_hit", 0.5))
			elif is_engaging_now:
				want_dodge = randf() < float(tuning.get("dodge_per_sec", 0.25)) * dt
		bot["dodge_request"] = false
		if want_dodge:
			if randf() < 0.45:
				b_vel.y = 6.4
			else:
				bot["crouch_timer"] = randf_range(0.55, 1.1)
			dodge_cd = randf_range(1.1, 2.0)
		bot["dodge_cooldown"] = dodge_cd
		var crouch_timer: float = maxf(0.0, float(bot["crouch_timer"]) - dt)
		bot["crouch_timer"] = crouch_timer
		var crouch_amt: float = lerpf(float(bot["crouch_amt"]), 1.0 if crouch_timer > 0.0 else 0.0, 1.0 - exp(-14.0 * dt))
		bot["crouch_amt"] = crouch_amt
		if crouch_amt > 0.05:
			b_vel.x *= 1.0 - 0.5 * crouch_amt
			b_vel.z *= 1.0 - 0.5 * crouch_amt

		b_vel.y -= 17.5 * dt
		var next_b := GameRules.resolve_horizontal_collision(
			Vector3(b_pos.x + b_vel.x * dt, b_pos.y, b_pos.z + b_vel.z * dt),
			0.45,
			1.8,
			_colliders
		)
		b_pos.x = next_b.x
		b_pos.z = next_b.z
		b_pos.y += b_vel.y * dt
		var floor_y: float = GameRules.get_support_floor_y(b_pos.x, b_pos.z, b_pos.y, 0.45, _colliders)
		if b_pos.y <= floor_y:
			b_pos.y = floor_y
			b_vel.y = 0.0

		bot["pos"] = b_pos
		bot["vel"] = b_vel

		# Kẹt: muốn đi mà gần như đứng yên gần 1 giây thì tìm đường lại và đổi phía né
		var stuck_time: float = float(bot.get("stuck_time", 0.0))
		var moved: float = Vector2(b_pos.x - pos_before_move.x, b_pos.z - pos_before_move.z).length()
		if has_target and not freeze_locked and goal_dist > 1.0 and moved < move_speed * dt * 0.15:
			stuck_time += dt
			if stuck_time > 0.8:
				stuck_time = 0.0
				bot["nav_repath"] = 0.0
				bot["avoid_side"] = -float(bot.get("avoid_side", 1.0))
				bot["avoid_timer"] = 0.6
		else:
			stuck_time = 0.0
		bot["stuck_time"] = stuck_time

		# === SMOOTH MULTI-JOINT HUMANOID / DOG / CAT ANIMATION ===
		var aim_yaw: float = float(bot["yaw"])
		var speed: float = Vector2(b_vel.x, b_vel.z).length()
		var lower_yaw: float = float(bot.get("lower_yaw", aim_yaw))
		var desired_lower_yaw: float = aim_yaw
		if speed > 0.35:
			var move_yaw: float = atan2(b_vel.x, b_vel.z)
			if absf(angle_difference(aim_yaw, move_yaw)) > PI * 0.62:
				move_yaw = wrapf(move_yaw + PI, -PI, PI)
			# Giữ thân dưới trong biên độ thân trên xoay bù được, để nòng súng luôn trùng hướng ngắm
			desired_lower_yaw = aim_yaw + clampf(angle_difference(aim_yaw, move_yaw), -BOT_MAX_HIP_OFFSET, BOT_MAX_HIP_OFFSET)
		lower_yaw = lerp_angle(lower_yaw, desired_lower_yaw, 1.0 - exp(-7.5 * dt))
		bot["lower_yaw"] = lower_yaw

		# Torso twist toward aim direction + authentic right-handed bladed tactical FPS stance (left shoulder forward)
		var bladed_offset: float = -0.24 if is_engaging_now else -0.16
		var raw_twist: float = clampf(angle_difference(lower_yaw, aim_yaw), -1.1, 1.1)
		var smooth_twist: float = lerpf(float(bot.get("torso_twist", bladed_offset)), raw_twist + bladed_offset, 1.0 - exp(-12.0 * dt))
		bot["torso_twist"] = smooth_twist

		# Lateral strafe body lean
		var local_strafe: float = b_vel.x * cos(aim_yaw) - b_vel.z * sin(aim_yaw)
		var target_tilt: float = clampf(-local_strafe * 0.025, -0.11, 0.11)
		var smooth_tilt: float = lerpf(float(bot.get("strafe_tilt", 0.0)), target_tilt, 1.0 - exp(-9.0 * dt))
		bot["strafe_tilt"] = smooth_tilt

		# Smooth head turn (compensates bladed torso so eyes & cheek-weld align cleanly with rifle sights!)
		var desired_head_y: float = target_head_yaw - bladed_offset * (0.95 if is_engaging_now else 0.65)
		var smooth_head_y: float = lerpf(float(bot.get("head_yaw", 0.0)), desired_head_y, 1.0 - exp(-10.0 * dt))
		var smooth_head_x: float = lerpf(float(bot.get("head_pitch", 0.0)), target_head_pitch, 1.0 - exp(-10.0 * dt))
		bot["head_yaw"] = smooth_head_y
		bot["head_pitch"] = smooth_head_x

		# Smooth firing recoil decay
		var recoil_kick: float = maxf(0.0, float(bot.get("recoil_kick", 0.0)) - dt * 6.5)
		bot["recoil_kick"] = recoil_kick

		var root_node: Node3D = rig["root"]
		root_node.position = b_pos
		root_node.rotation.y = lower_yaw

		bot["walk_dist"] = float(bot["walk_dist"]) + speed * dt * 3.3
		var wd: float = float(bot["walk_dist"])
		var speed_norm: float = clampf(speed / 5.5, 0.0, 1.0)
		var swing: float = sin(wd) * (0.64 * speed_norm)
		rig["leg_l"].rotation.x = lerpf(rig["leg_l"].rotation.x, swing, 1.0 - exp(-16.0 * dt))
		rig["leg_r"].rotation.x = lerpf(rig["leg_r"].rotation.x, -swing, 1.0 - exp(-16.0 * dt))

		# Articulated knee bend during stride
		if rig.has("knee_l"):
			var knee_amp: float = 0.78 * speed_norm
			var kl_target: float = maxf(0.0, sin(wd + 0.35)) * knee_amp
			var kr_target: float = maxf(0.0, -sin(wd + 0.35)) * knee_amp
			rig["knee_l"].rotation.x = lerpf(rig["knee_l"].rotation.x, kl_target, 1.0 - exp(-16.0 * dt))
			rig["knee_r"].rotation.x = lerpf(rig["knee_r"].rotation.x, kr_target, 1.0 - exp(-16.0 * dt))

		# Breathing + run bounce on body_pivot
		var body_pivot: Node3D = rig["body_pivot"]
		var run_bounce: float = absf(sin(wd)) * 0.032 * speed_norm
		var breath_bob: float = sin(_elapsed * 2.5 + anim_phase) * 0.011
		var crouch_drop: float = crouch_amt * BOT_CROUCH_DROP
		body_pivot.position.y = run_bounce + breath_bob - crouch_drop
		if crouch_amt > 0.01 and rig.has("knee_l"):
			# Ngồi thụp: IK 2 khúc giữ bàn chân nằm đúng trên sàn khi hông hạ xuống
			var ik: Vector2 = bot_crouch_leg_ik(crouch_drop - run_bounce - breath_bob)
			var ik_w: float = minf(1.0, crouch_amt * 3.0)
			for leg_key in ["l", "r"]:
				rig["leg_" + leg_key].rotation.x = lerpf(rig["leg_" + leg_key].rotation.x, ik.x, ik_w)
				rig["knee_" + leg_key].rotation.x = lerpf(rig["knee_" + leg_key].rotation.x, ik.y, ik_w)
		if rig.has("foot_l"):
			# Bàn chân luôn giữ phẳng song song mặt sàn
			for leg_key in ["l", "r"]:
				var shin_ang: float = rig["leg_" + leg_key].rotation.x + rig["knee_" + leg_key].rotation.x
				rig["foot_" + leg_key].rotation.x = -shin_ang * lerpf(0.45, 1.0, crouch_amt)

		# Ngắm lên/xuống: thân trên gập ở eo gánh một phần góc, đầu & tay súng bù phần còn lại (hông/chân đứng yên)
		var torso_pitch: float = clampf(smooth_head_x * BOT_TORSO_PITCH_SHARE, -BOT_MAX_TORSO_PITCH, BOT_MAX_TORSO_PITCH)
		var upper_pitch: float = smooth_head_x - torso_pitch

		# Torso twist, forward combat lean, strafe tilt & subtle recoil torso snap
		if rig.has("torso_pivot"):
			var torso_pivot: Node3D = rig["torso_pivot"]
			var combat_lean: float = (0.09 if is_engaging_now else 0.045) + speed_norm * 0.06
			torso_pivot.rotation.y = smooth_twist
			torso_pivot.rotation.x = combat_lean + torso_pitch - recoil_kick * 0.08
			torso_pivot.rotation.z = smooth_tilt

		# Smooth head rotation with subtle cheek-weld tilt when engaging
		head_group.rotation.y = smooth_head_y
		head_group.rotation.x = upper_pitch + sin(_elapsed * 2.5 + anim_phase) * 0.015
		head_group.rotation.z = (0.06 if is_engaging_now else 0.0)

		# Weapon arms fully counter-rotate bladed torso so barrel aims straight at target & kicks cleanly on shots
		var arm_r: Node3D = rig["arm_r"]
		arm_r.rotation.y = -bladed_offset
		arm_r.rotation.x = upper_pitch - recoil_kick * 0.14 + sin(wd) * 0.022 * speed_norm
		arm_r.position.z = 0.02 - recoil_kick * 0.045

		# Lively Dog/Cat tail sway
		if rig.has("tail_pivot"):
			var tail_pivot: Node3D = rig["tail_pivot"]
			var tail_freq: float = (5.2 if is_ct else 2.8) + speed_norm * 3.0
			var tail_amp: float = (0.26 if is_ct else 0.34) + speed_norm * 0.14
			tail_pivot.rotation.y = sin(_elapsed * tail_freq + anim_phase) * tail_amp

	if bot_defusing_this_frame and bomb_state == GameTypes.BombState.PLANTED and _round_pending_state == "none":
		_bot_defuse_progress += dt / BOMB_DEFUSE_TIME
		if _bot_defuse_progress >= 1.0:
			bomb_state = GameTypes.BombState.DEFUSED
			_bot_defuse_progress = 0.0
			_clear_c4_visual()
			_finish_round(GameTypes.Team.CT, "banner_bomb_defused")
	else:
		_bot_defuse_progress = maxf(0.0, _bot_defuse_progress - dt * 0.5)

const BOT_MAX_HIP_OFFSET: float = 0.55
## Góc ngắm dọc tối đa của bot (~63°) và phần thân trên gánh khi ngắm lên/xuống
const BOT_MAX_AIM_PITCH: float = 1.1
const BOT_TORSO_PITCH_SHARE: float = 0.5
const BOT_MAX_TORSO_PITCH: float = 0.55
## Bot ngồi: hông hạ bao nhiêu mét; chiều dài đùi/ống chân khớp với _build_articulated_leg.
const BOT_CROUCH_DROP := 0.36
const BOT_THIGH_LEN := 0.41
const BOT_SHIN_LEN := 0.37
const BOT_FOOT_FWD := 0.05

## Góc (đùi, gối) để bàn chân nằm dưới hông, cách đúng chiều dài chân trừ đi độ hạ `drop`.
static func bot_crouch_leg_ik(drop: float) -> Vector2:
	var l1: float = BOT_THIGH_LEN
	var l2: float = BOT_SHIN_LEN
	var d: float = maxf(0.05, l1 + l2 - drop)
	var r: float = clampf(sqrt(d * d + BOT_FOOT_FWD * BOT_FOOT_FWD), absf(l1 - l2) + 0.01, l1 + l2 - 0.0001)
	var inner: float = acos(clampf((l1 * l1 + l2 * l2 - r * r) / (2.0 * l1 * l2), -1.0, 1.0))
	var alpha: float = acos(clampf((l1 * l1 + r * r - l2 * l2) / (2.0 * l1 * r), -1.0, 1.0))
	var phi: float = atan2(-BOT_FOOT_FWD, d)
	return Vector2(phi - alpha, PI - inner)
const BOT_FIRE_FACING_TOLERANCE: float = 0.14
## Nửa góc nhìn của bot (~110° tổng) và bán kính "cảm thấy" mục tiêu sát bên dù không nhìn
const BOT_HALF_FOV: float = 0.96
const BOT_NEAR_SENSE_RADIUS: float = 3.0
## Chỉ núp ở chỗ trong bán kính này
const BOT_COVER_SEARCH_RADIUS: float = 12.0
## Tìm đường: chu kỳ tính lại, khoảng tới coi như tới điểm mốc, độ dời đích mới cần tính lại
const BOT_NAV_REPATH_TIME: float = 0.7
const BOT_NAV_REACH: float = 0.7
const BOT_NAV_GOAL_SLACK: float = 1.5
## Bao lâu sau khi nghe tiếng súng / bị bắn thì bot còn quay mặt về hướng đó
const BOT_ALERT_FACE_TIME: float = 1.5

func _fire_bot_weapon(bot: Dictionary, target_id: String, target_pos: Vector3, aim_error_rad: float, headshot_chance: float) -> void:
	var wid: String = String(bot["weapon_id"])
	var spec: Dictionary = GameTypes.WEAPONS[wid]
	bot["ammo_in_mag"] = maxi(0, int(bot["ammo_in_mag"]) - 1)
	bot["fire_cooldown"] = 1.55 if bot["archetype"] == GameTypes.BotArchetype.SNIPER else (60.0 / float(spec["fire_rate_rpm"]) + randf() * 0.08)
	bot["recoil_kick"] = minf(1.0, float(bot.get("recoil_kick", 0.0)) + 0.65)

	var mp: Node3D = bot["rig"]["muzzle_point"]
	var muzzle_pos: Vector3 = mp.global_position
	var dist_to_cam: float = muzzle_pos.distance_to(camera.global_position)
	var atten: float = maxf(0.10, 1.0 - dist_to_cam / 48.0)
	if _audio() != null:
		_audio().play_gunshot(wid, atten * 0.58)

	var target_center := Vector3(target_pos.x, target_pos.y + 1.38, target_pos.z)

	# Độ lệch: mục tiêu chạy càng nhanh càng khó trúng, mấy phát đầu dễ hụt
	var target_speed: float = 0.0
	if target_id == "__PLAYER__":
		target_speed = Vector2(player_vel.x, player_vel.z).length()
	else:
		var tb_aim: Dictionary = _bots_by_id.get(target_id, {})
		if not tb_aim.is_empty():
			var tv: Vector3 = tb_aim["vel"]
			target_speed = Vector2(tv.x, tv.z).length()
	if String(bot.get("aim_target", "")) != target_id:
		bot["aim_target"] = target_id
		bot["aim_shots"] = 0
	var shots_on_target: int = int(bot.get("aim_shots", 0))
	bot["aim_shots"] = shots_on_target + 1
	var aim_err: float = GameRules.compute_bot_aim_error(
		aim_error_rad,
		muzzle_pos.distance_to(target_center),
		target_speed,
		shots_on_target,
		bot["archetype"] == GameTypes.BotArchetype.SNIPER
	)

	var dir: Vector3 = (target_center - muzzle_pos).normalized()
	dir += Vector3(
		randf_range(-aim_err, aim_err),
		randf_range(-aim_err, aim_err),
		randf_range(-aim_err, aim_err)
	)
	dir = dir.normalized()

	var end_pt: Vector3 = muzzle_pos + dir * 50.0
	var to_target: Vector3 = target_center - muzzle_pos
	var proj: float = to_target.dot(dir)

	var hit_target: bool = false
	if proj > 0.0 and proj < 56.0:
		var closest: Vector3 = muzzle_pos + dir * proj
		if closest.distance_to(target_center) < 0.52 and _has_line_of_sight(muzzle_pos, closest):
			hit_target = true
			end_pt = closest
			var is_head: bool = randf() < headshot_chance
			var base_dmg: float = 48.0 if bot["archetype"] == GameTypes.BotArchetype.SNIPER else 16.0
			var final_dmg: int = int(round(base_dmg * 1.65)) if is_head else int(base_dmg)

			if target_id == "__PLAYER__":
				if not bool(bot["is_ally"]):
					_apply_player_damage(final_dmg, String(bot["name"]), _weapon_token(wid, int(bot["team"])))
			else:
				var target_bot: Dictionary = _bots_by_id.get(target_id, {})
				if not target_bot.is_empty() and target_bot["state"] != GameTypes.BotAIState.KO and target_bot["team"] != bot["team"]:
					target_bot["hp"] = maxf(0.0, float(target_bot["hp"]) - float(final_dmg))
					target_bot["dodge_request"] = true
					target_bot["hit_flash_timer"] = 0.055
					target_bot["last_heard_pos"] = bot["pos"]
					target_bot["time_since_heard"] = 0.0
					if bool(target_bot.get("is_boss", false)):
						_apply_boss_knockback(target_bot, dir, 1.4)
					else:
						target_bot["vel"] = target_bot["vel"] + dir * 1.1
					_spawn_particle_burst(closest, Color("#e1f5fe") if is_head else Color("#4fc3f7"), 7)
					if float(target_bot["hp"]) <= 0.0:
						_handle_bot_eliminated(target_bot, _weapon_token(wid, int(bot["team"])), is_head, 0, String(bot["name"]), false)

	if not hit_target:
		for box in _colliders:
			var t: float = GameRules.intersect_segment_aabb(muzzle_pos, end_pt, box)
			if t >= 0.0:
				end_pt = muzzle_pos.lerp(end_pt, t)
				break

	_spawn_tracer(muzzle_pos, end_pt)

const SMOKE_CLOUD_DURATION: float = 13.0

func _spawn_smoke_cloud(origin: Vector3) -> void:
	var radius: float = float(GameTypes.WEAPONS["smoke_grenade"]["range"])
	var center := Vector3(origin.x, origin.y + radius * 0.45, origin.z)
	var mesh: Node3D = ProceduralModels.build_smoke_cloud(radius)
	mesh.position = center
	mesh.scale = Vector3.ONE * 0.2
	_grenades_container.add_child(mesh)
	_smoke_clouds.append({"pos": center, "radius": radius, "life": SMOKE_CLOUD_DURATION, "mesh": mesh})
	if _audio() != null:
		_audio().play_explosion(true)
	_spawn_particle_burst(origin, Color("#e0f2fe"), 28, 1.4, 1.6)
	_spawn_fx_sphere(origin + Vector3(0, 0.6, 0), Color(0.88, 0.95, 1.0, 0.7), 0.4, radius * 0.9, 1.0)
	for b in bots:
		if b["state"] != GameTypes.BotAIState.KO and b["pos"].distance_to(origin) < 30.0:
			b["last_heard_pos"] = origin
			b["time_since_heard"] = 0.0

## Hiệu ứng nổ (chỉ phần hình): quả cầu phình/mờ, vòng sóng, ánh sáng ngắn.
var _fx_items: Array[Dictionary] = []

func _fx_material(col: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.no_depth_test = false
	mat.albedo_color = col
	return mat

func _spawn_fx_sphere(pos: Vector3, col: Color, r_from: float, r_to: float, life: float) -> void:
	var mi := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 1.0
	sm.height = 2.0
	sm.radial_segments = 18
	sm.rings = 10
	mi.mesh = sm
	mi.material_override = _fx_material(col)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.position = pos
	mi.scale = Vector3.ONE * r_from
	_fx_container.add_child(mi)
	_fx_items.append({"node": mi, "kind": "sphere", "life": life, "max_life": life, "from": r_from, "to": r_to, "alpha": col.a})

func _spawn_fx_ring(pos: Vector3, col: Color, r_to: float, life: float) -> void:
	var mi := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = 0.82
	tm.outer_radius = 1.0
	tm.rings = 32
	tm.ring_segments = 6
	mi.mesh = tm
	mi.material_override = _fx_material(col)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.position = pos
	mi.scale = Vector3(0.3, 0.3, 0.3)
	_fx_container.add_child(mi)
	_fx_items.append({"node": mi, "kind": "ring", "life": life, "max_life": life, "from": 0.3, "to": r_to, "alpha": col.a})

func _spawn_fx_light(pos: Vector3, col: Color, energy: float, range_m: float, life: float) -> void:
	var light := OmniLight3D.new()
	light.light_color = col
	light.light_energy = energy
	light.omni_range = range_m
	light.shadow_enabled = false
	light.position = pos
	_fx_container.add_child(light)
	_fx_items.append({"node": light, "kind": "light", "life": life, "max_life": life, "energy": energy})

func _spawn_explosion_fx(pos: Vector3) -> void:
	var blast_r: float = float(GameTypes.WEAPONS["he_grenade"]["range"])
	var c := pos + Vector3(0, 0.4, 0)
	_spawn_fx_sphere(c, Color(0.16, 0.62, 0.96, 0.75), 0.3, blast_r * 0.55, 0.45)
	_spawn_fx_sphere(c, Color(0.85, 0.96, 1.0, 0.9), 0.2, blast_r * 0.3, 0.25)
	_spawn_fx_ring(Vector3(pos.x, pos.y + 0.08, pos.z), Color(0.6, 0.88, 1.0, 0.8), blast_r * 0.9, 0.55)
	_spawn_fx_light(c, Color(0.55, 0.85, 1.0), 6.0, blast_r * 2.2, 0.3)
	_spawn_particle_burst(c, Color("#29b6f6"), 48, 2.2, 1.8)
	_spawn_particle_burst(c, Color("#e1f5fe"), 24, 1.5, 1.4)

func _spawn_flash_fx(pos: Vector3) -> void:
	var c := pos + Vector3(0, 0.3, 0)
	_spawn_fx_sphere(c, Color(1.0, 1.0, 0.96, 0.95), 0.2, 2.6, 0.22)
	_spawn_fx_light(c, Color(1.0, 0.98, 0.9), 12.0, 18.0, 0.35)
	_spawn_particle_burst(c, Color("#fffde7"), 32, 1.8, 1.2)

func _update_fx_items(dt: float) -> void:
	if _fx_items.is_empty():
		return
	var kept: Array[Dictionary] = []
	for fx in _fx_items:
		var node: Node3D = fx["node"]
		var life: float = float(fx["life"]) - dt
		fx["life"] = life
		if life <= 0.0 or not is_instance_valid(node):
			if is_instance_valid(node):
				node.queue_free()
			continue
		var t: float = 1.0 - life / float(fx["max_life"])
		var ease_t: float = 1.0 - pow(1.0 - t, 3.0)
		match String(fx["kind"]):
			"light":
				(node as OmniLight3D).light_energy = float(fx["energy"]) * (1.0 - t)
			_:
				var r: float = lerpf(float(fx["from"]), float(fx["to"]), ease_t)
				node.scale = Vector3(r, r, r) if fx["kind"] == "sphere" else Vector3(r, 1.0, r)
				var mat: StandardMaterial3D = (node as MeshInstance3D).material_override
				mat.albedo_color.a = float(fx["alpha"]) * (1.0 - t)
		kept.append(fx)
	_fx_items = kept

func _clear_fx_items() -> void:
	for fx in _fx_items:
		if is_instance_valid(fx["node"]):
			fx["node"].queue_free()
	_fx_items.clear()

## Đám bọt của Bong Bóng Khói che tầm nhìn: đoạn thẳng cắt qua khối cầu bọt thì coi như bị che.
func _smoke_blocks_sight(from_pt: Vector3, to_pt: Vector3) -> bool:
	for cloud in _smoke_clouds:
		var c: Vector3 = cloud["pos"]
		var r: float = float(cloud["radius"]) * clampf(float(cloud["life"]) / 1.5, 0.0, 1.0)
		var seg: Vector3 = to_pt - from_pt
		var len_sq: float = seg.length_squared()
		var t: float = 0.0 if len_sq < 0.0001 else clampf((c - from_pt).dot(seg) / len_sq, 0.0, 1.0)
		if (from_pt + seg * t).distance_to(c) < r * 0.85:
			return true
	return false

func _update_smoke_clouds(dt: float) -> void:
	if _smoke_clouds.is_empty():
		return
	var kept: Array[Dictionary] = []
	for cloud in _smoke_clouds:
		var life: float = float(cloud["life"]) - dt
		cloud["life"] = life
		var mesh: Node3D = cloud["mesh"]
		if life <= 0.0:
			if is_instance_valid(mesh):
				mesh.queue_free()
			continue
		if is_instance_valid(mesh):
			var age: float = SMOKE_CLOUD_DURATION - life
			# Bung ra mượt trong ~1 giây, gần hết thì xẹp dần, các cục bọt nhấp nhô nhẹ
			var g_t: float = clampf(age / 1.0, 0.0, 1.0)
			var grow: float = lerpf(0.2, 1.0, 1.0 - pow(1.0 - g_t, 3.0))
			var fade: float = clampf(life / 2.0, 0.0, 1.0)
			mesh.scale = Vector3.ONE * grow * lerpf(0.05, 1.0, fade * fade * (3.0 - 2.0 * fade))
			mesh.rotation.y += dt * 0.12
			var k: int = 0
			for puff in mesh.get_children():
				if puff is Node3D:
					if not puff.has_meta("base_y"):
						puff.set_meta("base_y", puff.position.y)
					puff.position.y = float(puff.get_meta("base_y")) + sin(age * 1.6 + float(k) * 1.3) * float(cloud["radius"]) * 0.04
					k += 1
		kept.append(cloud)
	_smoke_clouds = kept

func _update_grenades(dt: float) -> void:
	_update_smoke_clouds(dt)
	_update_fx_items(dt)
	if _grenades.is_empty():
		return
	var kept: Array[Dictionary] = []
	for g in _grenades:
		if not bool(g["active"]):
			continue
		g["fuse"] = float(g["fuse"]) - dt
		var g_vel: Vector3 = g["vel"]
		var g_pos: Vector3 = g["pos"]
		g_vel.y -= 16.5 * dt

		var next_x: float = g_pos.x + g_vel.x * dt
		var next_z: float = g_pos.z + g_vel.z * dt
		var hit_wall: Vector3 = GameRules.resolve_horizontal_collision(Vector3(next_x, g_pos.y, next_z), 0.12, 0.24, _colliders)
		if absf(hit_wall.x - next_x) > 0.001:
			g_vel.x *= -0.52
			if _audio() != null:
				_audio().play_grenade_bounce()
		if absf(hit_wall.z - next_z) > 0.001:
			g_vel.z *= -0.52
			if _audio() != null:
				_audio().play_grenade_bounce()
		g_pos.x = hit_wall.x
		g_pos.z = hit_wall.z

		g_pos.y += g_vel.y * dt
		var floor_y: float = GameRules.get_support_floor_y(g_pos.x, g_pos.z, g_pos.y, 0.12, _colliders, 0.1) + 0.08
		if g_pos.y <= floor_y:
			g_pos.y = floor_y
			if absf(g_vel.y) > 1.2:
				g_vel.y = -g_vel.y * 0.45
				g_vel.x *= 0.72
				g_vel.z *= 0.72
				if _audio() != null:
					_audio().play_grenade_bounce()
			else:
				g_vel.y = 0.0
				g_vel.x *= 0.85
				g_vel.z *= 0.85

		g["pos"] = g_pos
		g["vel"] = g_vel
		var mesh: Node3D = g["mesh"]
		mesh.position = g_pos
		mesh.rotation.x += dt * 7.0
		mesh.rotation.z += dt * 5.0

		if float(g["fuse"]) <= 0.0:
			_detonate_grenade(g)
		else:
			kept.append(g)
	_grenades = kept

func _update_effects(dt: float) -> void:
	if _muzzle_flash_timer > 0.0:
		_muzzle_flash_timer -= dt
		if _muzzle_flash_timer <= 0.0:
			_muzzle_flash_mesh.visible = false

	for t in _tracer_pool:
		var life: float = float(t["life"])
		if life > 0.0:
			life -= dt
			t["life"] = life
			var mat: StandardMaterial3D = t["mat"]
			mat.albedo_color.a = maxf(0.0, life / float(t["max_life"]))
			if life <= 0.0:
				t["mesh"].visible = false

	if _active_particle_count > 0:
		var mm: MultiMesh = _particle_mmi.multimesh
		for i in range(_particles.size()):
			var p: Dictionary = _particles[i]
			if not bool(p["active"]):
				continue
			var life: float = float(p["life"]) - dt
			p["life"] = life
			if life <= 0.0:
				p["active"] = false
				_active_particle_count = maxi(0, _active_particle_count - 1)
				mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ZERO), Vector3(0, -50, 0)))
				continue
			var vel: Vector3 = p["vel"]
			vel.y -= 11.0 * dt
			var pos: Vector3 = p["pos"] + vel * dt
			p["vel"] = vel
			p["pos"] = pos
			var s: float = float(p["scale"]) * (life / float(p["max_life"]))
			mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3(s, s, s)), pos))

	_camera_trauma = maxf(0.0, _camera_trauma - dt * 1.8)
	_flash_alpha = maxf(0.0, _flash_alpha - dt * 0.55)
	_damage_flash_alpha = maxf(0.0, _damage_flash_alpha - dt * 1.9)
	if _hitmarker_timer > 0.0:
		_hitmarker_timer -= dt
		if _hitmarker_timer <= 0.0:
			_hitmarker_type = "none"
	if _round_banner_timer > 0.0:
		_round_banner_timer -= dt
		if _round_banner_timer <= 0.0:
			_round_banner = ""
			_round_banner_key = ""
			_round_banner_arg = 0
	if _lets_go_banner_timer > 0.0:
		_lets_go_banner_timer = maxf(0.0, _lets_go_banner_timer - dt)
	if _kill_streak_window_timer > 0.0:
		_kill_streak_window_timer -= dt
		if _kill_streak_window_timer <= 0.0:
			_kill_streak_window_timer = 0.0
			_kill_streak_count = 0
			_kill_streak_headshot = false

func get_hud_snapshot() -> Dictionary:
	var active_inst = slots.get(active_slot, null)
	var active_id: String = String(active_inst["id"]) if active_inst != null else "usps"
	var spec: Dictionary = GameTypes.WEAPONS[active_id]
	var h_speed: float = Vector2(player_vel.x, player_vel.z).length()
	var spread: float = GameRules.compute_dynamic_spread(
		active_id, h_speed, player_grounded, _is_player_crouching(), is_scoped, _recoil_bloom
	)

	var radar_blips: Array[Dictionary] = []
	var enemy_alive: int = 0
	var enemy_total: int = 0
	var ally_alive: int = 1 if player_hp > 0.0 else 0
	var ally_total: int = 1
	for b in bots:
		var is_ally: bool = bool(b["is_ally"])
		if is_ally:
			ally_total += 1
		else:
			enemy_total += 1
		if b["state"] != GameTypes.BotAIState.KO:
			if is_ally:
				ally_alive += 1
			else:
				enemy_alive += 1
			radar_blips.append({
				"id": b["id"],
				"x": float(b["pos"].x),
				"z": float(b["pos"].z),
				"state": b["state"],
				"is_ally": is_ally,
			})

	var ct_alive: int = ally_alive if player_team == GameTypes.Team.CT else enemy_alive
	var ct_total: int = ally_total if player_team == GameTypes.Team.CT else enemy_total
	var t_alive: int = ally_alive if player_team == GameTypes.Team.T else enemy_alive
	var t_total: int = ally_total if player_team == GameTypes.Team.T else enemy_total

	var slot_summary: Dictionary = {
		1: {"id": slots[1]["id"], "name": _weapon_token(String(slots[1]["id"]))} if slots.get(1, null) != null else null,
		2: {"id": slots[2]["id"], "name": _weapon_token(String(slots[2]["id"]))} if slots.get(2, null) != null else null,
		3: {"id": "he_grenade", "name": "__HE__"} if he_count > 0 else null,
		4: {"id": "flashbang", "name": "__FLASH__"} if flash_count > 0 else null,
		5: {"id": "smoke_grenade", "name": "__SMOKE__"} if smoke_count > 0 else null,
	}

	return {
		"phase": phase,
		"hp": int(round(player_hp)),
		"armor": int(round(player_armor)),
		"has_helmet": player_has_helmet,
		"cash": player_cash,
		"round": round_num,
		"max_rounds": MAX_ROUNDS,
		"player_score": player_score,
		"bot_score": bot_score,
		"bots_alive": enemy_alive,
		"total_bots": enemy_total,
		"ally_alive": ally_alive,
		"ally_total": ally_total,
		"ct_alive": ct_alive,
		"ct_total": ct_total,
		"t_alive": t_alive,
		"t_total": t_total,
		"player_team": player_team,
		"map_id": selected_map_id,
		"map_mode": map_mode,
		"boss": _boss_hud_info(),
		"bomb_state": bomb_state,
		"bomb_site_label": bomb_site_label,
		"bomb_timer": bomb_timer,
		"bomb_pos_x": bomb_pos.x,
		"bomb_pos_z": bomb_pos.z,
		"bomb_action_progress": bomb_action_progress,
		"bomb_prompt_action": bomb_prompt_action,
		"bomb_prompt_site": bomb_prompt_site,
		"spectating": _spectating,
		"spectate_ally_name": _get_spectated_ally_name(),
		"awp_bolt_cycling": _awp_bolt_timer > 0.0,
		"awp_rescope_pending": _awp_rescope_pending,
		"active_slot": active_slot,
		"active_weapon_id": active_id,
		"active_weapon_name": spec["name"],
		"ammo_in_mag": int(active_inst["ammo_in_mag"]) if active_inst != null else 0,
		"reserve_ammo": int(active_inst["reserve_ammo"]) if active_inst != null else 0,
		"is_reloading": is_reloading,
		"reload_progress": (1.0 - _reload_timer / maxf(0.1, float(spec["reload_time"]))) if is_reloading else 0.0,
		"is_equipping": is_weapon_equipping(),
		"equip_progress": (1.0 - _equip_timer / maxf(0.01, _equip_duration)) if is_weapon_equipping() else 1.0,
		"is_scoped": is_scoped,
		"crosshair_spread": spread,
		"flash_alpha": _flash_alpha,
		"damage_flash_alpha": _damage_flash_alpha,
		"hitmarker_type": _hitmarker_type,
		"he_count": he_count,
		"flash_count": flash_count,
		"smoke_count": smoke_count,
		"slots": slot_summary,
		"kills": kills,
		"headshots": headshots,
		"shots_fired": shots_fired,
		"shots_hit": shots_hit,
		"damage_dealt": damage_dealt,
		"round_banner": _round_banner,
		"round_banner_key": _round_banner_key,
		"round_banner_arg": _round_banner_arg,
		"freeze_timer": _round_freeze_timer,
		"buy_block": buy_block_reason(),
		"is_frozen": is_round_frozen(),
		"lets_go_timer": _lets_go_banner_timer,
		"killfeed": killfeed,
		"killfeed_version": _killfeed_version,
		"kill_streak_count": _kill_streak_count,
		"kill_streak_event_id": _kill_streak_event_id,
		"kill_streak_headshot": _kill_streak_headshot,
		"radar_blips": radar_blips,
		"player_x": player_pos.x,
		"player_z": player_pos.z,
		"player_yaw": player_yaw,
		"pointer_locked": _pointer_locked,
		"is_crouching": _is_player_crouching(),
		"touch_controls_enabled": _touch_controls_enabled,
		"grenade_charging": _grenade_charging,
		"grenade_charge_ratio": _grenade_charge_ratio,
		"grenade_charge_kind": _grenade_charge_kind,
		"nearby_pickup_weapon_id": _nearby_pickup_weapon_id,
		"near_ammo_station": _near_ammo_station,
		"is_victory": player_score >= bot_score,
		"difficulty": difficulty,
		"bot_count": bot_count,
	}

func _boss_hud_info() -> Dictionary:
	if map_mode != GameTypes.MapMode.BOSS:
		return {}
	var b: Dictionary = get_active_boss()
	if b.is_empty():
		return {"active": false, "level": _boss_level, "total": BOSS_TOTAL}
	return {
		"active": true,
		"level": int(b["boss_level"]),
		"total": BOSS_TOTAL,
		"hp": float(b["hp"]),
		"max_hp": float(b["max_hp"]),
		"lunging": float(b["lunge_t"]) > 0.0,
	}

func push_hud_snapshot() -> void:
	emit_signal("hud_updated", get_hud_snapshot())
