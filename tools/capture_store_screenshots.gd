extends SceneTree

## Chụp lại bộ ảnh màn hình chuẩn App Store bằng tiếng Anh:
##   - iPad 13" (Landscape): 2752 x 2064 (RGB8, không alpha)
##   - iPhone 6.3" (Landscape): 2622 x 1206 (RGB8, không alpha)
##
## Cách chạy (cần màn hình để render 3D):
##   /Applications/Godot.app/Contents/MacOS/Godot --path . --rendering-driver opengl3 --script tools/capture_store_screenshots.gd

const BASE_W := 1280.0
const BASE_H := 720.0

var PROFILES: Array[Dictionary] = [
	{
		"dir": "res://store/screenshots/app_store_ipad_13_2752x2064",
		"size": Vector2i(2752, 2064),
	},
	{
		"dir": "res://store/screenshots/app_store_iphone_6.3_2622x1206",
		"size": Vector2i(2622, 1206),
	},
]

var SHOTS: Array[Dictionary] = [
	{
		"file": "01_backyard.png",
		"kind": "match",
		"map_id": "dust_sector",
		"team": GameTypes.Team.CT,
		"bots": 4,
		"steps": 40,
	},
	{
		"file": "02_shoot_the_owner.png",
		"kind": "boss",
		"map_id": "owner_house",
		"team": GameTypes.Team.CT,
		"bots": 4,
		"steps": 95,
	},
	{
		"file": "03_water_park.png",
		"kind": "match",
		"map_id": "cargo_dock",
		"team": GameTypes.Team.CT,
		"bots": 4,
		"steps": 40,
	},
	{
		"file": "04_kitchen.png",
		"kind": "match",
		"map_id": "old_citadel",
		"team": GameTypes.Team.CT,
		"bots": 4,
		"steps": 40,
	},
	{
		"file": "05_owner_bedroom.png",
		"kind": "match",
		"map_id": "snow_outpost",
		"team": GameTypes.Team.CT,
		"bots": 4,
		"steps": 40,
	},
	{
		"file": "06_night_garage.png",
		"kind": "match",
		"map_id": "night_refinery",
		"team": GameTypes.Team.CT,
		"bots": 4,
		"steps": 40,
	},
	{
		"file": "07_menu.png",
		"kind": "menu",
		"map_id": "dust_sector",
		"team": GameTypes.Team.CT,
		"bots": 4,
		"steps": 10,
	},
]

var _prev_lang: String = "en"
var _prev_touch: String = "auto"
var _prof_idx: int = 0
var _shot_idx: int = 0
var _vp: SubViewport = null
var _main: FpsGameController = null
var _ui: GameUI = null
var _wait_frames: int = 0
var _stage: String = "setup_profile"

func _initialize() -> void:
	if OS.get_cmdline_user_args().has("play_boss"):
		PROFILES = [{"dir": "res://store/screenshots/google_play_phone_1920x1080", "size": Vector2i(1920, 1080)}]
		SHOTS = SHOTS.filter(func(shot: Dictionary) -> bool: return shot["kind"] == "boss")
		SHOTS[0]["file"] = "07_shoot_the_owner.png"
	Localization.ensure_loaded()
	_prev_lang = Localization.get_language()
	_prev_touch = Localization.get_touch_mode()
	for p in PROFILES:
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(String(p["dir"])))

func _logical_size_for(px: Vector2i) -> Vector2i:
	var scale: float = minf(float(px.x) / BASE_W, float(px.y) / BASE_H)
	return Vector2i(int(round(float(px.x) / scale)), int(round(float(px.y) / scale)))

func _setup_profile() -> void:
	if _vp != null and is_instance_valid(_vp):
		_vp.queue_free()
		_vp = null
		_main = null
		_ui = null
	var prof: Dictionary = PROFILES[_prof_idx]
	var px: Vector2i = prof["size"]
	var log_sz: Vector2i = _logical_size_for(px)

	_vp = SubViewport.new()
	_vp.size = px
	_vp.size_2d_override = log_sz
	_vp.size_2d_override_stretch = true
	_vp.own_world_3d = true
	_vp.transparent_bg = false
	_vp.msaa_3d = Viewport.MSAA_4X
	_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(_vp)

	var packed: PackedScene = load("res://scenes/Main.tscn")
	var inst: Node = packed.instantiate()
	_vp.add_child(inst)
	_main = inst as FpsGameController
	_ui = inst.get_node("GameUI") as GameUI

	_ui.set_language("en")
	_ui.set_touch_mode("on")
	_shot_idx = 0
	_wait_frames = 6
	_stage = "wait_profile_ready"

func _prepare_shot() -> void:
	var shot: Dictionary = SHOTS[_shot_idx]
	var kind: String = String(shot["kind"])
	var map_id: String = String(shot["map_id"])
	var team: GameTypes.Team = shot["team"]
	var bot_cnt: int = int(shot["bots"])

	_ui.set_language("en")
	_ui.set_touch_mode("on")

	if kind == "menu":
		_main.set_phase(GameTypes.GamePhase.TITLE)
		_ui._select_map_mode(GameTypes.MapMode.BOMB)
		_ui._select_map("dust_sector")
		_ui._apply_localization()
		_ui._apply_hud_layout()
		_main.push_hud_snapshot()
		_wait_frames = 8
		_stage = "wait_capture"
		return

	_main.start_new_match(GameTypes.BotDifficulty.TACTICAL, bot_cnt, map_id, team)
	# Bỏ qua thời gian đếm ngược đầu trận và banner mở đầu để ảnh gameplay sạch đẹp
	_main._round_freeze_timer = 0.0
	_main._lets_go_banner_timer = 0.0
	_main._round_banner_timer = 0.0
	_main._equip_timer = 0.0
	_main._hitmarker_timer = 0.0

	var steps: int = int(shot["steps"])
	for _i in range(steps):
		_main.step_simulation(0.016)
	# Dọn banner/flash nếu có sau mô phỏng
	_main._round_banner = ""
	_main._round_banner_key = ""
	_main._round_banner_timer = 0.0
	_main._lets_go_banner_timer = 0.0
	_main._flash_alpha = 0.0
	_main._damage_flash_alpha = 0.0

	if kind == "boss":
		# Hướng camera thẳng về phía Chủ để khung hình rõ nét nhất
		var boss: Dictionary = _main.get_active_boss()
		if not boss.is_empty():
			var b_pos: Vector3 = boss["pos"]
			# Đặt vị trí người chơi có tầm nhìn thoáng, nhìn trực diện vào Chủ
			var cam_pos := Vector3(b_pos.x, 0.0, clampf(b_pos.z + 11.5, -18.0, 22.0))
			_main.player_pos = GameRules.resolve_horizontal_collision(cam_pos, 0.45, 1.8, _main._colliders)
			var to_boss: Vector3 = (b_pos + Vector3(0.0, 1.6, 0.0)) - (_main.player_pos + Vector3(0.0, 1.62, 0.0))
			_main.player_yaw = atan2(-to_boss.x, -to_boss.z)
			_main.player_pitch = clampf(atan2(to_boss.y, Vector2(to_boss.x, to_boss.z).length()), -0.4, 0.4)
			_main.step_simulation(0.016)
			# Bắn 1 phát để hiện tia nước đang bắn Chủ
			_main._equip_timer = 0.0
			_main._fire_cooldown = 0.0
			_main._try_fire_weapon()
			_main.step_simulation(0.016)
	else:
		_main.step_simulation(0.016)

	_ui._apply_hud_layout()
	_main.push_hud_snapshot()
	_wait_frames = 8
	_stage = "wait_capture"

func _capture_current() -> void:
	var prof: Dictionary = PROFILES[_prof_idx]
	var shot: Dictionary = SHOTS[_shot_idx]
	var out_path: String = ProjectSettings.globalize_path(String(prof["dir"]) + "/" + String(shot["file"]))
	var img: Image = _vp.get_texture().get_image()
	# App Store yêu cầu PNG RGB8 không có kênh alpha
	if img.get_format() != Image.FORMAT_RGB8:
		img.convert(Image.FORMAT_RGB8)
	var err: Error = img.save_png(out_path)
	print("[capture] %s (%dx%d, err=%d)" % [out_path, img.get_width(), img.get_height(), int(err)])

func _process(_delta: float) -> bool:
	if _stage == "setup_profile":
		_setup_profile()
		return false

	if _stage == "wait_profile_ready":
		_wait_frames -= 1
		if _wait_frames <= 0:
			_prepare_shot()
		return false

	if _stage == "wait_capture":
		_wait_frames -= 1
		if _wait_frames <= 0:
			_capture_current()
			_shot_idx += 1
			if _shot_idx >= SHOTS.size():
				_prof_idx += 1
				if _prof_idx >= PROFILES.size():
					# Khôi phục ngôn ngữ / chế độ chạm cũ của máy dev
					Localization.set_language(_prev_lang)
					Localization.set_touch_mode(_prev_touch)
					print("[capture] Done all screenshots!")
					return true
				_stage = "setup_profile"
			else:
				_prepare_shot()
		return false

	return false
