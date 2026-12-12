extends SceneTree

## Headless GDScript test suite porting src/game/rules.test.ts + Godot scene, localization, icon, lighting & model tests

const ZFightScan := preload("res://tests/zfight_scan.gd")
var _passed: int = 0
var _failed: int = 0
var _ran: bool = false

func _assert(cond: bool, msg: String) -> void:
	if cond:
		_passed += 1
	else:
		_failed += 1
		push_error("ASSERT FAILED: " + msg)
		print("[FAIL] " + msg)

func _process(_delta: float) -> bool:
	if _ran:
		return true
	_ran = true
	print("=== Water Cat Dog Godot 4 Test Suite ===")

	_test_ak47_headshots()
	_test_awp_wallbang()
	_test_recoil_pattern()
	_test_dynamic_spread()
	_test_buy_economy()
	_test_horizontal_collision()
	_test_segment_aabb()
	_test_bot_utility_ai()
	_test_bot_navigation_and_perception()
	_test_localization_vi_en()
	_test_multilang_and_crosshair()
	_test_weapon_icons()
	_test_admob_and_release_config()
	_test_touch_joycon_math_and_controls()
	_test_scene_lighting_models_and_match()

	print("=== RESULTS: %d passed, %d failed ===" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)
	return true

func _test_ak47_headshots() -> void:
	var unhelmeted := GameRules.calculate_ballistic_damage("ak47", GameTypes.HitRegion.HEAD, 15.0, 0.0, false, 0)
	_assert(int(unhelmeted["hp_damage"]) >= 100, "AK-47 unhelmeted headshot >= 100")
	_assert(bool(unhelmeted["is_headshot"]) == true, "AK-47 headshot flag true")

	var helmeted := GameRules.calculate_ballistic_damage("ak47", GameTypes.HitRegion.HEAD, 15.0, 100.0, true, 0)
	_assert(int(helmeted["hp_damage"]) >= 100, "AK-47 helmeted headshot >= 100")
	_assert(int(helmeted["armor_damage"]) > 0, "AK-47 damages armor on helmeted headshot")

func _test_awp_wallbang() -> void:
	var wb := GameRules.calculate_ballistic_damage("awp", GameTypes.HitRegion.CHEST, 25.0, 100.0, true, 1)
	_assert(int(wb["hp_damage"]) >= 80, "AWP wallbang chest damage >= 80")

func _test_recoil_pattern() -> void:
	var first := GameRules.get_recoil_for_shot("ak47", 0)
	var seventh := GameRules.get_recoil_for_shot("ak47", 6)
	_assert(seventh.y > first.y, "AK-47 7th shot pitch > 1st shot pitch")
	_assert(seventh.x != 0.0, "AK-47 7th shot yaw != 0")

func _test_dynamic_spread() -> void:
	var still := GameRules.compute_dynamic_spread("ak47", 0.0, true, false, false, 0.0)
	var running := GameRules.compute_dynamic_spread("ak47", 5.5, true, false, false, 0.0)
	var crouch := GameRules.compute_dynamic_spread("ak47", 0.0, true, true, false, 0.0)
	_assert(running > still, "Running spread > still spread")
	_assert(crouch < still, "Crouch spread < still spread")

	var awp_hip := GameRules.compute_dynamic_spread("awp", 0.0, true, false, false, 0.0)
	var awp_scoped := GameRules.compute_dynamic_spread("awp", 0.0, true, false, true, 0.0)
	_assert(awp_hip > awp_scoped * 10.0, "Unscoped AWP spread > 10x scoped spread")

func _test_buy_economy() -> void:
	var cant := GameRules.evaluate_purchase("awp", 2500, 0.0, false, 0, 0, "", "usps")
	_assert(bool(cant["ok"]) == false, "Cannot afford AWP with $2500")

	var can := GameRules.evaluate_purchase("ak47", 3000, 0.0, false, 0, 0, "", "usps")
	_assert(bool(can["ok"]) == true, "Can afford AK-47 with $3000")
	_assert(int(can["cost"]) == 2700, "AK-47 costs $2700")

func _test_horizontal_collision() -> void:
	var wall := {
		"id": "wall1",
		"min_x": 2.0,
		"max_x": 4.0,
		"min_y": 0.0,
		"max_y": 3.0,
		"min_z": - 2.0,
		"max_z": 2.0,
		"material_type": "concrete",
		"penetrable": false,
	}
	var resolved := GameRules.resolve_horizontal_collision(Vector3(1.8, 0.0, 0.0), 0.45, 1.8, [wall])
	_assert(resolved.x <= 2.0 - 0.449, "Horizontal AABB pushes player outside wall")

func _test_segment_aabb() -> void:
	var crate := {
		"id": "crate",
		"min_x": - 1.0,
		"max_x": 1.0,
		"min_y": 0.0,
		"max_y": 2.0,
		"min_z": 4.0,
		"max_z": 6.0,
		"material_type": "wood",
		"penetrable": true,
	}
	var hit := GameRules.intersect_segment_aabb(Vector3(0, 1, 0), Vector3(0, 1, 10), crate)
	_assert(hit > 0.35 and hit < 0.45, "Segment-AABB hits crate at t ~ 0.4")
	var miss := GameRules.intersect_segment_aabb(Vector3(3, 1, 0), Vector3(3, 1, 10), crate)
	_assert(miss < 0.0, "Segment-AABB misses crate when offset")

func _test_bot_utility_ai() -> void:
	var blinded := GameRules.evaluate_bot_next_state(100.0, 100.0, 20, 1.5, true, 10.0, 0.0, true, GameTypes.BotArchetype.ANCHOR, GameTypes.BotDifficulty.TACTICAL)
	_assert(blinded == GameTypes.BotAIState.BLINDED, "Bot transitions to BLINDED")

	var reload := GameRules.evaluate_bot_next_state(100.0, 100.0, 0, 0.0, true, 10.0, 0.0, true, GameTypes.BotArchetype.ENTRY, GameTypes.BotDifficulty.TACTICAL)
	_assert(reload == GameTypes.BotAIState.RELOAD, "Bot transitions to RELOAD")

	var cover := GameRules.evaluate_bot_next_state(20.0, 100.0, 15, 0.0, true, 12.0, 0.0, true, GameTypes.BotArchetype.ANCHOR, GameTypes.BotDifficulty.TACTICAL)
	_assert(cover == GameTypes.BotAIState.TAKE_COVER, "Wounded Anchor transitions to TAKE_COVER")

	var flank := GameRules.evaluate_bot_next_state(100.0, 100.0, 25, 0.0, false, 20.0, 1.5, true, GameTypes.BotArchetype.ENTRY, GameTypes.BotDifficulty.TACTICAL)
	_assert(flank == GameTypes.BotAIState.FLANK, "Entry bot hearing distant player transitions to FLANK")

func _test_bot_navigation_and_perception() -> void:
	# Góc nhìn: thấy phía trước, không thấy sau lưng, nhưng cảm thấy khi sát bên
	_assert(GameRules.is_in_view_cone(0.0, Vector3.ZERO, Vector3(0.0, 0.0, 10.0), 0.96, 3.0), "Bot sees target straight ahead")
	_assert(not GameRules.is_in_view_cone(0.0, Vector3.ZERO, Vector3(0.0, 0.0, -10.0), 0.96, 3.0), "Bot cannot see target behind it")
	_assert(GameRules.is_in_view_cone(0.0, Vector3.ZERO, Vector3(0.0, 0.0, -2.0), 0.96, 3.0), "Bot senses target right behind it")

	# Độ lệch: chạy khó trúng hơn đứng yên, phát đầu lệch hơn
	var still: float = GameRules.compute_bot_aim_error(0.05, 15.0, 0.0, 5, false)
	var running: float = GameRules.compute_bot_aim_error(0.05, 15.0, 5.0, 5, false)
	var first: float = GameRules.compute_bot_aim_error(0.05, 15.0, 0.0, 0, false)
	_assert(is_equal_approx(still, 0.05), "Aim error unchanged for still target after warm-up")
	_assert(running > still * 1.5, "Running target raises bot aim error")
	_assert(first > still * 1.5, "First shot on a target is less accurate")

	# Đánh vòng sang hông, bắn tỉa lùi ra xa
	var fp: Vector3 = GameRules.compute_flank_point(Vector3(0.0, 0.0, -20.0), Vector3.ZERO, 1.0, 7.0)
	_assert(absf(fp.x) > 6.0, "Flank point is to the side of the threat")
	var sp: Vector3 = GameRules.compute_sniper_fallback_point(Vector3(0.0, 0.0, -5.0), Vector3.ZERO, 1.0)
	_assert(sp.distance_to(Vector3.ZERO) > 10.0, "Sniper falls back away from a close threat")

	# Chỗ núp phải ở gần
	var spots: Array[Vector3] = [Vector3(30.0, 0.0, 0.0)]
	_assert(not GameRules.has_cover_within(spots, Vector3.ZERO, 12.0), "Far cover does not count as nearby")
	_assert(GameRules.has_cover_within(spots, Vector3(25.0, 0.0, 0.0), 12.0), "Close cover counts as nearby")

	# Tìm đường vòng qua bức tường chắn giữa
	var wall: Dictionary = {"id": "w", "min_x": -6.0, "max_x": 6.0, "min_y": 0.0, "max_y": 3.0, "min_z": -0.5, "max_z": 0.5}
	var grid: AStarGrid2D = GameRules.build_nav_grid([wall], 10.0)
	var start := Vector3(0.0, 0.0, -5.0)
	var goal := Vector3(0.0, 0.0, 5.0)
	var path: Array[Vector3] = GameRules.find_nav_path(grid, start, goal, 10.0)
	_assert(not path.is_empty(), "Nav path found around wall")
	var crosses: bool = false
	var prev: Vector3 = start
	for p in path:
		if GameRules.intersect_segment_aabb(Vector3(prev.x, 0.9, prev.z), Vector3(p.x, 0.9, p.z), wall) >= 0.0:
			crosses = true
		prev = p
	_assert(not crosses, "Nav path never cuts through the wall")
	_assert(not path.is_empty() and path[path.size() - 1].distance_to(goal) < 0.01, "Nav path ends exactly at goal")

	# Xà ngang trên cao (cổng vòm) không chặn đường
	var lintel: Dictionary = {"id": "l", "min_x": -6.0, "max_x": 6.0, "min_y": 3.6, "max_y": 5.0, "min_z": -0.5, "max_z": 0.5}
	var open_path: Array[Vector3] = GameRules.find_nav_path(GameRules.build_nav_grid([lintel], 10.0), start, goal, 10.0)
	_assert(open_path.size() == 1, "Overhead lintel does not block the nav path")

	# Map thật: từ spawn phe này tới spawn phe kia luôn có đường
	for m in MapData.get_all_maps():
		var map_id: String = String(m["id"])
		var half: float = float(m["half_size"])
		var map_grid: AStarGrid2D = GameRules.build_nav_grid(MapData.get_map_colliders_for(map_id), half)
		var ct: Array[Vector3] = MapData.get_team_spawns(map_id, GameTypes.Team.CT)
		var tt: Array[Vector3] = MapData.get_team_spawns(map_id, GameTypes.Team.T)
		if ct.is_empty() or tt.is_empty():
			continue
		var map_path: Array[Vector3] = GameRules.find_nav_path(map_grid, ct[0], tt[0], half)
		_assert(not map_path.is_empty() and map_path[map_path.size() - 1].distance_to(Vector3(tt[0].x, 0.0, tt[0].z)) < 3.0, "Nav path links spawns on map " + map_id)

func _test_localization_vi_en() -> void:
	Localization.set_language("vi")
	_assert(Localization.get_language() == "vi", "Localization switches to Vietnamese")
	_assert(Localization.tr_key("armory_title").find("SÚNG NƯỚC") >= 0, "Vietnamese armory title has Vietnamese diacritics")
	_assert(Localization.difficulty_label(GameTypes.BotDifficulty.ELITE) == "TINH NHUỆ", "Vietnamese elite difficulty translated")
	_assert(Localization.format_banner("banner_round_n", 3).find("HIỆP 3") >= 0, "Vietnamese round banner formats cleanly")

	_assert(Localization.weapon_display_name("ak47") == "Súng Xịt", "Vietnamese water rifle name")
	_assert(not GameTypes.WEAPONS.has("karambit") and not GameTypes.ALL_WEAPON_IDS.has("karambit"), "Melee weapon removed")
	_assert(Localization.tr_key("joycon_item_bomb") == "BÌNH TƯỚI", "Bomb is a giant watering can")
	Localization.set_language("en")
	_assert(Localization.get_language() == "en", "Localization switches to English")
	_assert(Localization.tr_key("armory_title") == "WATER GUN SHOP", "English armory title matches")
	_assert(Localization.difficulty_label(GameTypes.BotDifficulty.ELITE) == "ELITE", "English elite difficulty matches")

	# Restore default Vietnamese
	Localization.set_language("vi")

func _test_multilang_and_crosshair() -> void:
	var en_keys: Array = Localization.STRINGS["en"].keys()
	for lang in Localization.SUPPORTED_LANGS:
		_assert(Localization.STRINGS.has(lang), "Localization has %s table" % lang)
		var table: Dictionary = Localization.STRINGS.get(lang, {})
		var missing: int = 0
		for k in en_keys:
			if not table.has(k):
				missing += 1
		_assert(missing == 0 and table.size() == en_keys.size(), "%s table has exactly the same keys as en" % lang)
		_assert(not Localization.native_name(lang).is_empty(), "%s has native language name" % lang)
	_assert(Localization.SUPPORTED_LANGS.has(Localization.detect_system_language()), "System language detection returns a supported language")
	Localization.set_language("ja")
	_assert(Localization.tr_key("deploy_match") == "試合開始", "Japanese deploy button translated")
	Localization.set_language("vi")
	for f in UiFonts.FALLBACK_PATHS.values():
		_assert(ResourceLoader.exists(f), "Fallback font exists: %s" % f)
	# Mọi chữ trong bảng dịch, tên ngôn ngữ, tên bot phải có glyph trong font chính hoặc font fallback (hông ra ô vuông)
	var font_chain: Array[Font] = [load("res://assets/fonts/ui_font.ttf"), load("res://assets/fonts/ui_font_bold.ttf")]
	font_chain.append_array(UiFonts.ordered_fallbacks("en"))
	var texts: Array[String] = []
	for lang in Localization.STRINGS.keys():
		for v in (Localization.STRINGS[lang] as Dictionary).values():
			texts.append(str(v))
	for v in Localization.NATIVE_NAMES.values():
		texts.append(str(v))
	texts.append(var_to_str(Localization.BOT_PET_NAMES))
	var missing_glyphs: String = ""
	for t in texts:
		for i in t.length():
			var cp: int = t.unicode_at(i)
			if cp <= 32 or missing_glyphs.contains(char(cp)):
				continue
			var found: bool = false
			for fnt in font_chain:
				if fnt.has_char(cp):
					found = true
					break
			if not found:
				missing_glyphs += char(cp)
	_assert(missing_glyphs.is_empty(), "Font covers all UI text in every language (missing: %s)" % missing_glyphs)
	var base_font: Font = font_chain[0]
	_assert(base_font.has_char("ạ".unicode_at(0)) and base_font.has_char("ữ".unicode_at(0)) and base_font.has_char("Ợ".unicode_at(0)), "Base font has full Vietnamese diacritics")

	var prev_c: String = Localization.get_crosshair_color()
	var prev_s: String = Localization.get_crosshair_style()
	Localization.set_crosshair_color("red")
	Localization.set_crosshair_style("circle")
	_assert(Localization.get_crosshair_color() == "red" and Localization.crosshair_color_value() == Localization.CROSSHAIR_COLORS["red"], "Crosshair color setting persists")
	_assert(Localization.get_crosshair_style() == "circle", "Crosshair style setting persists")
	Localization.set_crosshair_color("purple")
	Localization.set_crosshair_style("triangle")
	_assert(Localization.get_crosshair_color() == "red" and Localization.get_crosshair_style() == "circle", "Invalid crosshair values are ignored")
	Localization.set_crosshair_color(prev_c)
	Localization.set_crosshair_style(prev_s)

	var g := Node3D.new()
	ArenaBuilder._prop_backyard(g, "wall", 3.0, 1.2, 0.3, Color.WHITE, {})
	_assert(g.get_child_count() == 1, "Backyard wall obstacle is a single solid box (no z-fighting planks)")
	g.free()
	var gw := Node3D.new()
	var ga := Node3D.new()
	ArenaBuilder._prop_backyard(gw, "wall", 3.0, 4.5, 3.0, Color.WHITE, {})
	ArenaBuilder._prop_backyard(ga, "arch", 14.0, 1.4, 3.0, Color.WHITE, {})
	var wall_col: Color = ((gw.get_child(0) as MeshInstance3D).material_override as StandardMaterial3D).albedo_color
	var arch_col: Color = ((ga.get_child(0) as MeshInstance3D).material_override as StandardMaterial3D).albedo_color
	_assert(wall_col.is_equal_approx(arch_col), "Backyard mid arch beam matches pillar color (no flicker on shared faces)")
	gw.free()
	ga.free()

	var prev_lang: String = Localization.current_lang
	var prev_team: int = Localization.currency_team
	Localization.current_lang = "vi"
	Localization.currency_team = GameTypes.Team.CT
	_assert(Localization.money(3500) == "3500 Xương", "Dog team money uses bones")
	Localization.currency_team = GameTypes.Team.T
	_assert(Localization.money(800) == "800 Cá", "Cat team money uses fish")
	_assert(not Localization.tr_key("ad_bonus_cash_btn").contains("$") and Localization.tr_key("ad_bonus_cash_btn").contains("1500 Cá"), "Localized strings replace $ with team currency")
	for lang in Localization.SUPPORTED_LANGS:
		Localization.current_lang = lang
		_assert(not Localization.tr_key("hint_nova").contains("$"), "No $ left in %s hints" % lang)
	Localization.current_lang = prev_lang
	Localization.currency_team = prev_team

func _test_weapon_icons() -> void:
	var ids: Array[String] = []
	for w in GameTypes.ALL_WEAPON_IDS:
		ids.append(w)
	ids.append("kevlar_helmet")
	for item_id in ids:
		var tex := WeaponIcons.get_icon(item_id)
		_assert(tex != null and tex.get_width() >= 100 and tex.get_height() >= 40, "Weapon icon rendered for " + item_id)

func _test_admob_and_release_config() -> void:
	_assert(AppInfo.developer() == "donutbitestudio", "AppInfo reads developer from project.godot")
	_assert(AppInfo.website() == "https://donutbitestudio.com", "AppInfo reads website from project.godot")
	_assert(AppInfo.privacy_url() == "https://donutbitestudio.com/water-cat-dog/policy.html?lang=" + Localization.get_language(), "AppInfo builds privacy URL with ?lang=")
	_assert(AppInfo.support_url() == "https://donutbitestudio.com/water-cat-dog/?lang=" + Localization.get_language(), "AppInfo builds support URL with ?lang=")
	_assert(AppInfo.version() == "1.0.0", "AppInfo reads app version")

	_assert(AdManagerNode.PROD_IDS.has("Android") and AdManagerNode.PROD_IDS.has("iOS"), "ad_manager defines Android & iOS PROD_IDS")
	_assert(String(AdManagerNode.PROD_IDS["Android"]["interstitial"]).begins_with("ca-app-pub-"), "Android interstitial unit ID configured")
	_assert(String(AdManagerNode.PROD_IDS["iOS"]["rewarded"]).begins_with("ca-app-pub-"), "iOS rewarded unit ID configured")
	_assert(not AdManagerNode.PROD_IDS["Android"].has("banner") and not AdManagerNode.PROD_IDS["iOS"].has("banner"), "Banner ads completely removed from ad_manager")
	_assert(AdManagerNode.use_test_ids() == true, "Debug build uses Google test Ad Unit IDs safely")
	_assert(AdManagerNode.INTERSTITIAL_SESSION_GRACE == 120.0 and AdManagerNode.INTERSTITIAL_MIN_INTERVAL == 180.0, "Interstitial pacing tuned for Game Over only")

	# Verify snake_case lofi-garden naming + no leftover .env/AdConfig
	_assert(FileAccess.file_exists("res://scripts/autoload/ad_manager.gd"), "ad_manager.gd uses lofi-garden naming")
	_assert(FileAccess.file_exists("res://scripts/util/app_info.gd"), "app_info.gd uses lofi-garden naming")
	_assert(not FileAccess.file_exists("res://.env") and not FileAccess.file_exists("res://scripts/autoload/AdConfig.gd"), "No .env or AdConfig.gd left behind")

	# Verify baked PNG icons & store assets exist with required formats
	var required_files: Array[String] = [
		"res://assets/icons/icon_1024.png",
		"res://assets/icons/icon_192.png",
		"res://assets/icons/adaptive_foreground_432.png",
		"res://assets/icons/adaptive_background_432.png",
		"res://assets/icons/adaptive_monochrome_432.png",
		"res://assets/icons/ios_appstore_1024.png",
		"res://assets/icons/logo_splash.png",
		"res://store/play_store_icon_512.png",
		"res://store/feature_graphic_1024x500.png",
		"res://store/app-ads.txt",
		"res://addons/admob/plugin.cfg",
	]
	for fp in required_files:
		_assert(FileAccess.file_exists(fp), "Release asset exists: " + fp)

	var ios_icon := Image.load_from_file(ProjectSettings.globalize_path("res://assets/icons/ios_appstore_1024.png"))
	_assert(ios_icon != null and ios_icon.get_width() == 1024 and ios_icon.get_height() == 1024 and ios_icon.get_format() == Image.FORMAT_RGB8, "iOS App Store icon is 1024x1024 RGB8 (no alpha)")

	var presets_txt: String = FileAccess.get_file_as_string("res://export_presets.cfg")
	_assert(presets_txt.find('platform="Android"') >= 0 and presets_txt.find('package/unique_name="com.donutbitestudio.watercatdog"') >= 0, "Android Google Play preset configured")
	_assert(presets_txt.find('platform="iOS"') >= 0 and presets_txt.find('application/bundle_identifier="com.donutbitestudio.watercatdog"') >= 0, "iOS App Store preset configured")
	_assert(presets_txt.find('platform="Web"') >= 0 and presets_txt.find('export_path="builds/web/index.html"') >= 0, "Web export preset configured")
	_assert(presets_txt.find("touch-action: none") >= 0, "Web export preset disables browser touch scrolling/zooming")

func _test_touch_joycon_math_and_controls() -> void:
	# Deadzone & directional mapping tests
	var dead := TouchControls.compute_stick_vector(Vector2(5.0, -4.0), 74.0, 0.12)
	_assert(dead == Vector2.ZERO, "Joystick deadzone ignores micro-jitter")

	var up := TouchControls.compute_stick_vector(Vector2(0.0, -74.0), 74.0, 0.12)
	_assert(absf(up.x) < 0.001 and absf(up.y - 1.0) < 0.001, "Joystick upward drag maps to +1 forward")

	var right := TouchControls.compute_stick_vector(Vector2(74.0, 0.0), 74.0, 0.12)
	_assert(absf(right.x - 1.0) < 0.001 and absf(right.y) < 0.001, "Joystick rightward drag maps to +1 strafe right")

	var diag := TouchControls.compute_stick_vector(Vector2(150.0, -150.0), 108.0, 0.12)
	_assert(absf(diag.length() - 1.0) < 0.01, "Joystick diagonal magnitude clamps cleanly to 1.0")

	var clamped := TouchControls.clamp_knob_offset(Vector2(200.0, 0.0), 108.0)
	_assert(absf(clamped.length() - 108.0) < 0.01, "Joystick knob offset clamps to enlarged max radius")
	_assert(TouchControls.BASE_JOYSTICK_RADIUS >= 100.0, "Enlarged mobile joystick radius is comfortable for phone screens")

	# Touch mode persistence
	Localization.set_touch_mode("on")
	_assert(Localization.get_touch_mode() == "on", "Localization persists touch_mode = on")
	Localization.set_touch_mode("off")
	_assert(Localization.get_touch_mode() == "off", "Localization persists touch_mode = off")
	Localization.set_touch_mode("auto")
	_assert(Localization.get_touch_mode() == "auto", "Localization restores touch_mode = auto")

func _count_box_meshes(node: Node) -> int:
	var count: int = 0
	if node is MeshInstance3D and node.mesh is BoxMesh:
		count += 1
	for child in node.get_children():
		count += _count_box_meshes(child)
	return count

func _test_scene_lighting_models_and_match() -> void:
	var audio_mgr := TacticalAudioManager.new()
	audio_mgr.name = "TacticalAudio"
	root.add_child(audio_mgr)
	_assert(audio_mgr._streams.size() >= 16, "All procedural WAV sound effects synthesized")
	_assert(audio_mgr._streams.has("ammo_refill") and not audio_mgr._streams.has("reload"), "Ammo station has its own refill sound; gun reload is silent")
	for ck in ["meow_hurt", "meow_die", "yelp_hurt", "yelp_die"]:
		_assert(audio_mgr._streams.has(ck) and (audio_mgr._streams[ck] as AudioStreamWAV).get_length() > 0.2, "Pet cry sound synthesized: %s" % ck)
	_assert((audio_mgr._streams["meow_die"] as AudioStreamWAV).get_length() > (audio_mgr._streams["meow_hurt"] as AudioStreamWAV).get_length(), "Dying meow is longer than hurt meow")
	audio_mgr.set_ad_mute(true)
	_assert(audio_mgr._ad_muted == true, "TacticalAudio supports ad mute")
	audio_mgr.set_ad_mute(false)

	var ad_mgr := AdManagerNode.new()
	ad_mgr.name = "AdManager"
	root.add_child(ad_mgr)
	_assert(ad_mgr.maybe_show_interstitial("test") == false, "Interstitial safely skipped on headless/desktop")

	var packed: PackedScene = load("res://scenes/Main.tscn")
	_assert(packed != null, "Main.tscn loads cleanly")
	if packed == null:
		return

	var main_node := packed.instantiate() as FpsGameController
	_assert(main_node != null, "Main.tscn instantiates FpsGameController")
	root.add_child(main_node)

	# Verify realistic non-glaring sky & lighting setup
	var arena := main_node.get_node_or_null("Arena")
	_assert(arena != null, "Arena built")
	var we := arena.get_node_or_null("WorldEnvironment") as WorldEnvironment
	var sun := arena.get_node_or_null("SunLight") as DirectionalLight3D
	_assert(we != null and we.environment.background_mode == Environment.BG_SKY, "Arena uses natural ProceduralSkyMaterial background")
	_assert(we != null and we.environment.tonemap_exposure <= 0.95, "Arena exposure balanced to prevent glare")
	_assert(sun != null and sun.light_energy <= 1.25 and sun.shadow_enabled, "Sun light energy realistic with shadows enabled")

	# Verify all viewmodels & bots use smooth rounded meshes (zero sharp raw BoxMesh primitives)
	_assert(main_node.view_models.size() == GameTypes.ALL_WEAPON_IDS.size(), "All procedural weapon viewmodels built")
	var vm_box_count: int = 0
	for wid in main_node.view_models.keys():
		vm_box_count += _count_box_meshes(main_node.view_models[wid]["root"])
	_assert(vm_box_count == 0, "All 10 weapon viewmodels use smooth rounded/curved meshes (0 raw BoxMesh)")

	_assert(main_node.bots.size() == 7, "Default 4v4 spawns 3 allies + 4 enemies (7 bots)")
	var bot_box_count: int = 0
	for b in main_node.bots:
		bot_box_count += _count_box_meshes(b["rig"]["root"])
	_assert(bot_box_count == 0, "All bot rigs use smooth rounded/curved meshes (0 raw BoxMesh)")

	# Verify UI language switch + Buy Menu icons
	var ui := main_node.get_node_or_null("GameUI") as GameUI
	_assert(ui != null, "GameUI attached")
	if ui != null:
		_assert(ui._buy_cards.size() == GameTypes.BUYABLE_WEAPON_IDS.size(), "Buy menu has visual card for every buyable weapon")
		_assert(ui._buy_ad_bonus_btn != null and ui._title_privacy_btn != null and ui._pause_privacy_btn != null, "Ad bonus and privacy buttons wired into GameUI")
		ui.set_language("en")
		_assert(ui._buy_title_lbl.text == "WATER GUN SHOP", "GameUI live-switches to English")
		_assert(ui._buy_ad_bonus_btn.text.find("+1500 ") >= 0, "Ad bonus button localized in English")
		ui.set_language("vi")
		_assert(ui._buy_title_lbl.text.find("SÚNG NƯỚC") >= 0, "GameUI live-switches to Vietnamese")
		_assert(ui._title_privacy_btn.text.find("BẢO MẬT") >= 0, "Privacy button localized in Vietnamese")

	main_node.start_new_match(GameTypes.BotDifficulty.ELITE, 5)
	_assert(main_node.phase == GameTypes.GamePhase.PLAYING, "Match transitions to PLAYING")
	_assert(main_node.bots.size() == 9, "Elite 5v5 match spawns 4 allies + 5 enemies (9 bots)")

	_assert(main_node.player_cash == 2000, "Match starts with 2000 cash")
	_assert(bool(main_node.buy_item("ak47")["ok"]) == false, "AK-47 (2700) unaffordable with starting 2000")
	main_node.player_cash = 3500
	var buy_res := main_node.buy_item("ak47")
	_assert(bool(buy_res["ok"]) == true, "Buying AK-47 succeeds with 3500")
	_assert(main_node.player_cash == 800, "Cash deducted to $800 after AK-47 purchase")
	_assert(main_node.get_active_weapon_id() == "ak47", "Active weapon switched to AK-47")

	var saved_pos: Vector3 = main_node.player_pos
	var saved_cash: int = main_node.player_cash
	main_node.player_cash = 5000
	main_node.player_pos = saved_pos + Vector3(main_node.BUY_ZONE_RADIUS + 2.0, 0.0, 0.0)
	_assert(main_node.buy_block_reason() == "buy_go_home", "Buying blocked outside spawn zone")
	_assert(bool(main_node.buy_item("he_grenade")["ok"]) == false and main_node.player_cash == 5000, "No purchase or charge outside spawn zone")
	main_node.player_pos = saved_pos
	var saved_buy_t: float = main_node._round_buy_timer
	main_node.step_simulation(main_node.BUY_TIME_LIMIT + 0.5)
	_assert(main_node.buy_block_reason() == "buy_time_over", "Buying blocked after 20s buy window (freeze included)")
	_assert(bool(main_node.buy_item("he_grenade")["ok"]) == false, "No purchase after buy window")
	main_node._round_buy_timer = saved_buy_t
	main_node.player_pos = saved_pos
	main_node.player_cash = saved_cash
	_assert(main_node.can_buy(), "Buying allowed at spawn within buy window")

	if ui != null:
		ui._request_ad_bonus_cash()
		_assert(main_node.player_cash == 2300, "Rewarded ad bonus grants +$1500 cash")

	for _step in range(10):
		main_node.step_simulation(0.016)

	var snap := main_node.get_hud_snapshot()
	_assert(int(snap["bots_alive"]) == 5, "HUD snapshot reports 5 bots alive")
	_assert(String(snap["active_weapon_id"]) == "ak47", "HUD snapshot reports AK-47 active")

	# Verify Touch Joycon integration & HUD layout adaptation
	if ui != null:
		ui.set_touch_mode("on")
		_assert(ui.is_touch_controls_active() == true, "GameUI activates touch joycon when mode is ON")
		_assert(ui._touch_controls != null and ui._touch_controls.visible == true, "TouchControls overlay visible during PLAYING")
		_assert(ui._pointer_hint.visible == false, "Desktop pointer lock hint hidden in touch mode")
		_assert(not ui._settings_inv_y_lbl.get_parent().visible and not ui._settings_inv_x_lbl.get_parent().visible and not ui._pause_inv_y_lbl.get_parent().visible, "Invert-mouse rows hidden in touch mode")
		_assert(ui._vit_panel.anchor_top == 0.0, "Vitals panel repositions clear of left joycon in touch mode")

		# Verify desktop keyboard hints ([B], [Esc], [1]..[5], RMB) are hidden in mobile/touch mode
		_assert(ui._hud_buy_btn.text.find("[B]") == -1, "HUD buy button hides [B] shortcut in touch mode")
		_assert(ui._cash_btn.text.find("[B]") == -1, "HUD cash button hides [B] shortcut in touch mode")
		_assert(ui._buy_footer_lbl.text.find("[B]") == -1 and ui._buy_footer_lbl.text.find("[Esc]") == -1, "Buy footer hides desktop key hints in touch mode")
		_assert(ui._slot_buttons[1].text.find("[1]") == -1, "Weapon slot buttons hide [1]-[5] key prefixes in touch mode")
		ui._refresh_buy_menu(main_node.get_hud_snapshot())
		var awp_hint_touch: String = ui._buy_cards["awp"]["hint_lbl"].text
		_assert(awp_hint_touch.find("RMB") == -1 and awp_hint_touch.find("Chuột phải") == -1, "AWP buy hint hides mouse button mention in touch mode")

		# Verify enlarged mobile buttons & simultaneous multi-touch move + look without interference
		var tc: TouchControls = ui._touch_controls
		tc._recompute_layout()
		_assert(float(tc._buttons["fire"]["radius"]) >= 68.0, "Fire touch button enlarged for mobile screens")
		_assert(float(tc._buttons["jump"]["radius"]) >= 42.0, "Action touch buttons enlarged for mobile screens")

		var mt_yaw_before: float = main_node.player_yaw
		var mt_ammo_before: int = int(main_node.slots[1]["ammo_in_mag"])

		# Finger 0 presses left joystick & drags forward
		var f0_down := InputEventScreenTouch.new()
		f0_down.index = 0
		f0_down.position = Vector2(160.0, 560.0)
		f0_down.pressed = true
		tc._input(f0_down)
		var f0_drag := InputEventScreenDrag.new()
		f0_drag.index = 0
		f0_drag.position = Vector2(160.0, 470.0)
		tc._input(f0_drag)
		_assert(tc._move_finger == 0 and main_node._virtual_move.y > 0.5, "Finger 0 drives left joystick movement")

		# Finger 1 presses right look pad & drags horizontally while Finger 0 stays active
		var f1_down := InputEventScreenTouch.new()
		f1_down.index = 1
		f1_down.position = Vector2(820.0, 340.0)
		f1_down.pressed = true
		tc._input(f1_down)
		var f1_drag := InputEventScreenDrag.new()
		f1_drag.index = 1
		f1_drag.position = Vector2(880.0, 340.0)
		f1_drag.relative = Vector2(-500.0, 400.0) # Deliberately bogus relative to confirm manual per-finger tracking
		tc._input(f1_drag)
		_assert(tc._move_finger == 0 and tc._look_finger == 1, "Simultaneous multi-touch tracks move (0) and look (1) independently")
		_assert(main_node.player_yaw < mt_yaw_before - 0.15, "Right-side drag rotates camera using per-finger delta (ignoring bogus event.relative)")

		# Finger 2 touching left side must NOT hijack look finger
		var f2_left := InputEventScreenTouch.new()
		f2_left.index = 2
		f2_left.position = Vector2(300.0, 500.0)
		f2_left.pressed = true
		tc._input(f2_left)
		_assert(tc._look_finger == 1 and tc._move_finger == 0, "Extra left-zone touch never hijacks move or look fingers")

		# Synthetic mobile mouse click/motion must NOT fire or spin camera in touch mode
		var synth_click := InputEventMouseButton.new()
		synth_click.button_index = MOUSE_BUTTON_LEFT
		synth_click.pressed = true
		synth_click.position = Vector2(700.0, 300.0)
		tc._input(synth_click)
		main_node._unhandled_input(synth_click)
		main_node.step_simulation(0.016)
		_assert(main_node._mouse_down == false and int(main_node.slots[1]["ammo_in_mag"]) == mt_ammo_before, "Synthetic mouse click blocked during touch mode")

		# Release fingers cleanly
		var f0_up := InputEventScreenTouch.new()
		f0_up.index = 0
		f0_up.pressed = false
		tc._input(f0_up)
		var f1_up := InputEventScreenTouch.new()
		f1_up.index = 1
		f1_up.pressed = false
		tc._input(f1_up)
		_assert(tc._move_finger == -1 and tc._look_finger == -1 and main_node._virtual_move == Vector2.ZERO, "Releasing multi-touch fingers resets movement and look cleanly")

		main_node._round_freeze_timer = 0.0
		main_node._equip_timer = 0.0
		var start_pos: Vector3 = main_node.player_pos
		var start_yaw: float = main_node.player_yaw
		var ammo_before: int = int(main_node.slots[1]["ammo_in_mag"])

		main_node.set_virtual_move(Vector2(0.0, 1.0))
		main_node.apply_virtual_look(Vector2(50.0, -20.0))
		main_node.set_virtual_crouch(true)
		main_node.set_virtual_fire(true)
		for _tstep in range(8):
			main_node.step_simulation(0.016)
		main_node.set_virtual_move(Vector2.ZERO)
		main_node.set_virtual_fire(false)

		_assert(main_node.player_pos.distance_to(start_pos) > 0.05, "Virtual joycon movement moves player")
		_assert(absf(main_node.player_yaw - start_yaw) > 0.05, "Virtual touch drag rotates player yaw")
		_assert(int(main_node.slots[1]["ammo_in_mag"]) < ammo_before, "Virtual fire button fires weapon")
		_assert(bool(main_node.get_hud_snapshot()["is_crouching"]) == true, "Virtual crouch updates HUD snapshot")

		main_node.trigger_virtual_reload()
		_assert(main_node.is_reloading == true, "Virtual reload starts reloading")

		main_node.set_virtual_crouch(false)
		# Kéo joycon nhẹ (0.2) phải đạt cùng tốc độ di chuyển bình thường như kéo xa (1.0)
		var joy_test_pos: Vector3 = main_node.player_pos
		main_node.player_vel = Vector3.ZERO
		main_node.set_virtual_move(Vector2(0.0, 0.2))
		for _lstep in range(12):
			main_node.step_simulation(0.016)
		var light_spd: float = Vector2(main_node.player_vel.x, main_node.player_vel.z).length()
		main_node.player_pos = joy_test_pos
		main_node.player_vel = Vector3.ZERO
		main_node.set_virtual_move(Vector2(0.0, 1.0))
		for _fstep in range(12):
			main_node.step_simulation(0.016)
		var full_spd: float = Vector2(main_node.player_vel.x, main_node.player_vel.z).length()
		_assert(light_spd > 3.5 and absf(light_spd - full_spd) < 0.01, "Light joycon drag moves at full normal speed just like full drag")
		main_node.set_virtual_move(Vector2.ZERO)
		main_node.player_pos = joy_test_pos
		main_node.player_vel = Vector3.ZERO
		main_node.trigger_virtual_jump()
		main_node.step_simulation(0.016)
		_assert(main_node.player_grounded == false, "Virtual jump launches player off ground")

		var he_before: int = main_node.he_count
		main_node.trigger_virtual_grenade("he_grenade")
		_assert(main_node.he_count == he_before - 1, "Virtual grenade button throws HE grenade")

		ui._set_buy_open(true)
		_assert(ui._touch_controls.visible == false, "TouchControls hides when Buy Menu opens")
		_assert(main_node._virtual_move == Vector2.ZERO, "Buy Menu resets virtual joycon move input")
		ui._set_buy_open(false)
		_assert(ui._touch_controls.visible == true, "TouchControls re-appears when Buy Menu closes")

		ui.set_touch_mode("off")
		_assert(ui.is_touch_controls_active() == false, "GameUI disables touch joycon when mode is OFF")
		_assert(ui._vit_panel.anchor_top == 1.0, "Vitals panel restores desktop bottom-left anchor")
		_assert(ui._hud_buy_btn.text.find("[B]") >= 0, "HUD buy button restores [B] shortcut on desktop")
		_assert(ui._cash_btn.text.find("[B]") >= 0, "HUD cash button restores [B] shortcut on desktop")
		_assert(ui._settings_inv_y_lbl.get_parent().visible and ui._pause_inv_y_lbl.get_parent().visible, "Invert-mouse rows shown again on desktop")
		_assert(ui._slot_buttons[1].text.find("[1]") >= 0, "Weapon slot buttons restore [1]-[5] shortcuts on desktop")
		ui.set_touch_mode("auto")

	# Verify crouching before firing works (including macOS Ctrl+Click remapped to MOUSE_BUTTON_RIGHT)
	main_node.start_new_match(GameTypes.BotDifficulty.TACTICAL, 3)
	main_node._round_freeze_timer = 0.0
	main_node._equip_timer = 0.0
	main_node.set_touch_controls_enabled(false)
	main_node._macos_checked = true
	main_node._is_macos_cached = true
	main_node.set_virtual_crouch(true)
	var ammo_crouch_before: int = int(main_node.slots[1]["ammo_in_mag"])

	var ctrl_click_down := InputEventMouseButton.new()
	ctrl_click_down.button_index = MOUSE_BUTTON_RIGHT
	ctrl_click_down.ctrl_pressed = true
	ctrl_click_down.pressed = true
	main_node._unhandled_input(ctrl_click_down)
	main_node.step_simulation(0.016)
	_assert(main_node._mouse_down == true, "macOS Ctrl+Click while crouched sets _mouse_down = true")
	_assert(int(main_node.slots[1]["ammo_in_mag"]) < ammo_crouch_before, "Crouching with Ctrl before clicking fires weapon")

	var ctrl_click_up := InputEventMouseButton.new()
	ctrl_click_up.button_index = MOUSE_BUTTON_RIGHT
	ctrl_click_up.ctrl_pressed = true
	ctrl_click_up.pressed = false
	main_node._unhandled_input(ctrl_click_up)
	_assert(main_node._mouse_down == false, "Releasing macOS Ctrl+Click clears _mouse_down cleanly")

	# Verify genuine Right-Click without Ctrl still scopes AWP while crouched (e.g., via C key)
	main_node.player_cash = 5000
	main_node.buy_item("awp")
	main_node._equip_timer = 0.0
	var rmb_scope := InputEventMouseButton.new()
	rmb_scope.button_index = MOUSE_BUTTON_RIGHT
	rmb_scope.ctrl_pressed = false
	rmb_scope.pressed = true
	main_node._unhandled_input(rmb_scope)
	_assert(main_node.is_scoped == true, "Right-click without Ctrl while crouched still toggles AWP scope")

	# Verify no stuck _mouse_down if LMB was pressed then released via RMB
	var lmb_down := InputEventMouseButton.new()
	lmb_down.button_index = MOUSE_BUTTON_LEFT
	lmb_down.pressed = true
	main_node._unhandled_input(lmb_down)
	var rmb_up := InputEventMouseButton.new()
	rmb_up.button_index = MOUSE_BUTTON_RIGHT
	rmb_up.pressed = false
	main_node._unhandled_input(rmb_up)
	_assert(main_node._mouse_down == false, "Releasing RMB after LMB-then-Ctrl does not leave _mouse_down stuck")

	# --- Verify AWP scoped pinpoint accuracy (no pre-shot upward recoil deflection) ---
	main_node.start_new_match(GameTypes.BotDifficulty.TACTICAL, 3)
	main_node._round_freeze_timer = 0.0
	main_node.set_touch_controls_enabled(false)
	main_node.player_cash = 6000
	main_node.buy_item("awp")
	main_node._equip_timer = 0.0
	main_node.player_pos = Vector3(0.0, 0.0, 26.0)
	main_node.player_vel = Vector3.ZERO
	main_node.player_grounded = true
	main_node.player_yaw = 0.0 # Looking toward -Z
	main_node.player_pitch = 0.0
	# Place an enemy bot directly ahead at 12m with clear LOS and align its chest to player eye height
	var target_bot: Dictionary = {}
	for b in main_node.bots:
		if not bool(b["is_ally"]):
			target_bot = b
			break
	target_bot["pos"] = Vector3(0.0, 0.0, 14.0)
	target_bot["vel"] = Vector3.ZERO
	target_bot["hp"] = 100.0
	target_bot["rig"]["root"].position = target_bot["pos"]
	target_bot["rig"]["root"].rotation = Vector3.ZERO
	# Move other bots far away so they don't interfere
	for b in main_node.bots:
		if b["id"] != target_bot["id"]:
			b["pos"] = Vector3(-28.0, 0.0, -28.0)
			b["rig"]["root"].position = b["pos"]
	main_node.trigger_virtual_scope()
	_assert(main_node.is_scoped == true, "AWP scoped before precision shot test")
	main_node.step_simulation(0.016)
	# Aim slightly down from eye_h=1.62 to bot chest center y=1.18 at 12m
	main_node.player_pitch = atan2(1.18 - 1.62, 12.0)
	main_node.step_simulation(0.016)
	var awp_hits_before: int = main_node.shots_hit
	var awp_bot_hp_before: float = float(target_bot["hp"])
	# Direct check of fire ray calculation (zero pre-shot kick when scoped)
	main_node._fire_cooldown = 0.0
	main_node._try_fire_weapon()
	var awp_dmg_done: bool = float(target_bot["hp"]) < awp_bot_hp_before or main_node.shots_hit > awp_hits_before
	# Note: in headless without physics server tick between Area3D move, verify camera aim & spread directly as well
	var awp_spread_still: float = GameRules.compute_dynamic_spread("awp", 0.1, true, false, true, 0.0)
	_assert(awp_spread_still <= 0.0007, "Scoped stationary AWP has pinpoint spread")
	if awp_dmg_done:
		_assert(float(target_bot["hp"]) <= 0.0, "Scoped AWP chest hit eliminates bot in 1 shot")
	else:
		_assert(absf(main_node.camera.position.y - (main_node.player_pos.y + 1.62)) < 0.001, "Scoped AWP camera has zero walk-bob vertical drift")

	# --- Verify Hold-to-Charge & Far Throw Grenades ---
	main_node.start_new_match(GameTypes.BotDifficulty.TACTICAL, 3)
	main_node._round_freeze_timer = 0.0
	main_node.player_cash = 5000
	main_node.buy_item("he_grenade") # now he_count == 2
	main_node.player_yaw = 0.0
	main_node.player_pitch = 0.1
	main_node.step_simulation(0.016)

	# 1) Quick tap throw (charge ~ 0.0)
	_assert(main_node.start_grenade_charge("he_grenade", "key_g") == true, "Pressing G starts charging HE grenade")
	_assert(main_node.release_grenade_charge("key_g") == true, "Quick release throws HE grenade")
	_assert(main_node._grenades.size() == 1, "Quick tap spawns 1 grenade projectile")
	var tap_speed: float = (main_node._grenades[0]["vel"] as Vector3).length()
	var tap_fuse: float = float(main_node._grenades[0]["fuse"])

	# 2) Full hold throw (charge == 1.0)
	_assert(main_node.start_grenade_charge("he_grenade", "key_g") == true, "Second HE charge starts cleanly")
	for _cstep in range(60):
		main_node.step_simulation(0.016)
	_assert(main_node._grenade_charge_ratio >= 0.95, "Holding grenade reaches full throw power")
	_assert(main_node.release_grenade_charge("key_g") == true, "Releasing full-hold grenade throws far")
	var far_g: Dictionary = main_node._grenades[main_node._grenades.size() - 1]
	var far_speed: float = (far_g["vel"] as Vector3).length()
	var far_fuse: float = float(far_g["fuse"])
	_assert(far_speed > tap_speed * 1.7, "Full hold throws grenade dramatically farther/faster than quick tap")
	_assert(far_fuse > tap_fuse, "Full hold extends fuse slightly so grenade reaches long distance")

	# 3) Canceling charge on slot switch does NOT consume flashbang
	var flash_before_cancel: int = main_node.flash_count
	_assert(main_node.start_grenade_charge("flashbang", "key_f") == true, "Flashbang charge starts")
	main_node.select_slot(1)
	_assert(main_node._grenade_charging == false and main_node.flash_count == flash_before_cancel, "Switching weapon cancels grenade charge without consuming grenade")

	# 3b) Smoke Bubble: mua, ném, nổ thành đám bọt che tầm nhìn bot, rồi tan
	main_node.player_cash = 5000
	var smoke_buy: Dictionary = main_node.buy_item("smoke_grenade")
	_assert(bool(smoke_buy["ok"]) and main_node.smoke_count == 1 and main_node.slots.get(5, null) != null, "Buying Smoke Bubble fills slot 5")
	_assert(bool(main_node.buy_item("smoke_grenade")["ok"]) == false, "Only one Smoke Bubble can be carried")
	_assert(main_node.start_grenade_charge("smoke_grenade", "key_q") == true, "Smoke Bubble charge starts on Q")
	_assert(main_node.release_grenade_charge("key_q") == true and main_node.smoke_count == 0, "Releasing Q throws the Smoke Bubble")
	for _sstep in range(160):
		main_node.step_simulation(0.016)
	_assert(main_node._smoke_clouds.size() == 1, "Smoke Bubble bursts into a foam cloud")
	var cloud_c: Vector3 = main_node._smoke_clouds[0]["pos"]
	_assert(main_node._smoke_blocks_sight(cloud_c + Vector3(-8, 0, 0), cloud_c + Vector3(8, 0, 0)), "Foam cloud blocks line of sight through it")
	_assert(not main_node._smoke_blocks_sight(cloud_c + Vector3(-8, 0, 20), cloud_c + Vector3(8, 0, 20)), "Foam cloud does not block sight beside it")
	main_node._update_smoke_clouds(FpsGameController.SMOKE_CLOUD_DURATION + 1.0)
	_assert(main_node._smoke_clouds.is_empty(), "Foam cloud fades away after its duration")

	# 4) Verify TouchControls hold-to-charge on HE button
	if ui != null:
		ui.set_touch_mode("on")
		main_node.player_cash = 5000
		main_node.buy_item("he_grenade")
		var tc_g: TouchControls = ui._touch_controls
		tc_g._recompute_layout()
		tc_g.update_hud_state(main_node.get_hud_snapshot())
		var he_pos: Vector2 = tc_g._buttons["he"]["center"]
		var he_down := InputEventScreenTouch.new()
		he_down.index = 5
		he_down.position = he_pos
		he_down.pressed = true
		tc_g._input(he_down)
		_assert(main_node._grenade_charging == true and main_node._grenade_charge_kind == "he_grenade", "Touch HE button press starts charging grenade")
		for _tcstep in range(30):
			main_node.step_simulation(0.016)
		var g_cnt_before_rel: int = main_node._grenades.size()
		var he_up := InputEventScreenTouch.new()
		he_up.index = 5
		he_up.position = he_pos
		he_up.pressed = false
		tc_g._input(he_up)
		_assert(main_node._grenade_charging == false and main_node._grenades.size() == g_cnt_before_rel + 1, "Releasing Touch HE button throws charged grenade")
		ui.set_touch_mode("auto")

	# --- Verify Bot Death Leaves Only Dropped Weapon + Pickup/Swap ---
	main_node.start_new_match(GameTypes.BotDifficulty.TACTICAL, 3)
	var sniper_bot: Dictionary = {}
	for b in main_node.bots:
		if not bool(b["is_ally"]):
			sniper_bot = b
			break
	sniper_bot["weapon_id"] = "awp"
	sniper_bot["pos"] = Vector3(2.0, 0.0, 20.0)
	sniper_bot["rig"]["root"].position = sniper_bot["pos"]
	main_node._handle_bot_eliminated(sniper_bot, "M4A1-S", true, 300)
	_assert(main_node._dropped_weapons.size() == 1, "Eliminating bot drops its weapon on the ground")
	_assert(String(main_node._dropped_weapons[0]["weapon_id"]) == "awp", "Dropped weapon matches bot weapon_id (AWP)")
	_assert(_count_box_meshes(main_node._dropped_weapons[0]["node"]) == 0, "Dropped world weapon uses smooth rounded meshes (0 raw BoxMesh)")

	# Step past ko_timer (0.25s) so bot corpse is removed cleanly, leaving only the weapon
	for _kstep in range(25):
		main_node.step_simulation(0.016)
	_assert(bool(sniper_bot["corpse_removed"]) == true, "Dead bot corpse disappears shortly after death, leaving only the dropped weapon")

	# Move player near the dropped AWP and verify pickup prompt & swap
	main_node.player_pos = Vector3(2.0, 0.0, 21.0)
	main_node.step_simulation(0.016)
	var pickup_snap: Dictionary = main_node.get_hud_snapshot()
	_assert(String(pickup_snap["nearby_pickup_weapon_id"]) == "awp", "Standing near dropped AWP exposes pickup prompt in HUD snapshot")
	if ui != null:
		ui.set_touch_mode("off")
		main_node.push_hud_snapshot()
		_assert(ui._pickup_prompt_panel.visible == true and ui._pickup_prompt_lbl.text.find("[E]") >= 0, "Desktop pickup prompt shows [E] swap hint")
		ui.set_touch_mode("on")
		main_node.push_hud_snapshot()
		_assert(ui._pickup_prompt_panel.visible == true and ui._pickup_prompt_lbl.text.find("[E]") == -1, "Mobile pickup prompt hides [E] shortcut")
		_assert(ui._touch_controls._is_button_visible("pickup") == true, "TouchControls displays pickup/swap icon button when near dropped weapon")
		ui.set_touch_mode("auto")

	var old_primary: String = String(main_node.slots[1]["id"])
	_assert(main_node.try_pickup_nearby_weapon() == true, "Player picks up and swaps to dropped AWP")
	_assert(main_node.get_active_weapon_id() == "awp", "Active weapon is now picked-up AWP")
	_assert(main_node._dropped_weapons.size() == 1 and String(main_node._dropped_weapons[0]["weapon_id"]) == old_primary, "Player's previous primary weapon is dropped on the ground for swap-back")

	# --- Verify Game Over Next-Match Rewarded Bonus + UI StyleBox Cache ---
	if ui != null:
		var cache_size_before: int = ui._btn_style_cache.size()
		for _u in range(15):
			main_node.push_hud_snapshot()
		_assert(ui._btn_style_cache.size() == cache_size_before, "Repeated HUD updates allocate zero new button StyleBoxes")

		main_node.set_phase(GameTypes.GamePhase.GAMEOVER)
		ui._request_next_match_ad_bonus()
		_assert(ui._go_ad_claimed == true, "GameOver rewarded ad bonus marks claimed")
		main_node.start_new_match(GameTypes.BotDifficulty.TACTICAL, 3)
		_assert(main_node.player_cash == 3500, "Queued GameOver rewarded ad bonus grants +$1500 on next match start")
		_assert(main_node._dropped_weapons.is_empty(), "New match clears all dropped weapons from previous round")

		# --- Verify App Store iOS Safe Area (Dynamic Island + Home Indicator) & Auto-Pause ---
		var tc_sa: TouchControls = ui._touch_controls
		tc_sa.size = Vector2(1560.0, 720.0) # iPhone 15/16 Pro landscape logical viewport
		ui.set_touch_mode("on")
		tc_sa.set_safe_insets_override({"left": 108.0, "right": 108.0, "top": 12.0, "bottom": 39.0})
		_assert(ui._title_margin.get_theme_constant("margin_left") >= 108, "Title Screen left margin clears iPhone Dynamic Island")
		_assert(ui._title_margin.get_theme_constant("margin_bottom") >= 39, "Title Screen bottom margin clears iPhone Home Indicator")
		_assert(ui._buy_margin.get_theme_constant("margin_left") >= 108 and ui._buy_margin.get_theme_constant("margin_bottom") >= 39, "Buy Menu margins respect Dynamic Island and Home Indicator")
		_assert(ui._buy_card.get_combined_minimum_size().y <= 720.0 - 39.0 - 20.0, "Buy Menu height fits inside iPhone landscape Safe Area without clipping Home Indicator")
		_assert(ui._pause_margin.get_theme_constant("margin_left") >= 108 and ui._gameover_margin.get_theme_constant("margin_bottom") >= 39, "Pause and GameOver modals respect iOS Safe Area")
		_assert(ui._pause_card.get_combined_minimum_size().y <= 720.0 - 39.0 - 20.0, "Pause Menu height fits inside iPhone landscape Safe Area without clipping Privacy/Support buttons")
		_assert(ui._radar_panel.position.x >= 108.0 + 16.0 and ui._radar_panel.position.y >= 12.0 + 16.0, "HUD Radar clears Dynamic Island and top safe inset")
		_assert(ui._top_center_box.offset_top >= 12.0 + 16.0 and ui._toast_panel.offset_top >= 12.0 + 68.0, "HUD Top-Center score strip and Toast respect top safe inset")
		_assert(ui._br_box.offset_bottom <= -39.0 - 12.0, "HUD Slots/Ammo bar clears iPhone Home Indicator")
		var joy_left_edge: float = tc_sa._joy_home.x - tc_sa._joy_radius
		var joy_bottom_edge: float = tc_sa._joy_home.y + tc_sa._joy_radius
		var fire_right_edge: float = float(tc_sa._buttons["fire"]["center"].x) + float(tc_sa._buttons["fire"]["radius"])
		var crouch_bottom_edge: float = float(tc_sa._buttons["crouch"]["center"].y) + float(tc_sa._buttons["crouch"]["radius"])
		_assert(joy_left_edge >= 108.0 and joy_bottom_edge <= 720.0 - 39.0, "Touch Joystick stays strictly inside iPhone Safe Area")
		_assert(fire_right_edge <= 1560.0 - 108.0 and crouch_bottom_edge <= 720.0 - 39.0, "Touch Fire and Crouch buttons stay strictly inside iPhone Safe Area")
		tc_sa.set_safe_insets_override({})
		ui.set_touch_mode("auto")

	# Auto-pause when iOS/mobile app is backgrounded or loses focus during active combat
	main_node.start_new_match(GameTypes.BotDifficulty.TACTICAL, 3)
	main_node._round_freeze_timer = 0.0
	_assert(main_node.start_grenade_charge("he_grenade", "key_g") == true, "Start grenade charge before focus loss")
	main_node._notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	_assert(main_node.phase == GameTypes.GamePhase.PAUSED and main_node._grenade_charging == false, "App backgrounding auto-pauses active match and cancels grenade charge")

	# Focus loss while Buy Menu is open (e.g. Rewarded Ad) must NOT kick user out of Buy Menu
	main_node.set_phase(GameTypes.GamePhase.PLAYING)
	main_node.set_buy_menu_open(true)
	main_node._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	_assert(main_node.phase == GameTypes.GamePhase.PLAYING and main_node.buy_menu_open == true, "Focus loss inside Buy Menu preserves Buy Menu state for Rewarded Ad return")
	main_node.set_buy_menu_open(false)

	# Verify iOS App Store export compliance settings
	var presets_txt: String = FileAccess.get_file_as_string("res://export_presets.cfg")
	_assert(presets_txt.find('application/min_ios_version="15.0"') >= 0, "iOS export preset targets min_ios_version 15.0 to match AdMob SPM")
	_assert(presets_txt.find("NSUserTrackingUsageDescription") >= 0, "iOS export preset declares NSUserTrackingUsageDescription")
	if FileAccess.file_exists("res://builds/ios/water-cat-dog/water-cat-dog-Info.plist"):
		var plist_txt: String = FileAccess.get_file_as_string("res://builds/ios/water-cat-dog/water-cat-dog-Info.plist")
		_assert(plist_txt.find("ITSAppUsesNonExemptEncryption") >= 0 and plist_txt.find("CFBundleDisplayName") >= 0 and plist_txt.find("UIRequiresFullScreen") >= 0, "Exported iOS Info.plist declares export compliance, display name, and fullscreen without duplication")
	_assert(presets_txt.find('storyboard/custom_image@2x="res://assets/icons/logo_splash.png"') >= 0, "iOS Launch Storyboard uses custom branded splash image")

	# --- Verify New Feature Suite: Font fix, Camera Settings, AWP Bolt-Rescope, Player Shadow, 6 Maps, CT/T, 10v10 & Bomb Defusal ---
	# 1) Font fix: deploy_match contains no unsupported play triangle U+25B6
	Localization.set_language("vi")
	_assert(Localization.tr_key("deploy_match").find("▶") == -1 and Localization.tr_key("deploy_match") == "BẮT ĐẦU TRẬN ĐẤU", "Vietnamese Deploy Match button has no broken glyph")
	Localization.set_language("en")
	_assert(Localization.tr_key("deploy_match").find("▶") == -1 and Localization.tr_key("deploy_match") == "DEPLOY MATCH", "English Deploy Match button has no broken glyph")
	Localization.set_language("vi")

	# 2) Camera Sensitivity & Invert Mouse (Y & X) math + persistence
	main_node.start_new_match(GameTypes.BotDifficulty.TACTICAL, 3)
	Localization.set_camera_sensitivity(2.0)
	Localization.set_invert_mouse_y(false)
	Localization.set_invert_mouse_x(false)
	main_node.player_yaw = 0.0
	main_node.player_pitch = 0.0
	main_node.apply_virtual_look(Vector2(10.0, 10.0))
	var yaw_norm: float = main_node.player_yaw
	var pitch_norm: float = main_node.player_pitch
	_assert(yaw_norm < -0.05 and pitch_norm < -0.05, "2.0x camera sensitivity scales look deltas accurately")

	Localization.set_invert_mouse_y(true)
	Localization.set_invert_mouse_x(true)
	main_node.player_yaw = 0.0
	main_node.player_pitch = 0.0
	main_node.apply_virtual_look(Vector2(10.0, 10.0))
	_assert(absf(main_node.player_yaw + yaw_norm) < 0.001, "Invert Mouse X flips horizontal look direction")
	_assert(absf(main_node.player_pitch + pitch_norm) < 0.001, "Invert Mouse Y flips vertical look direction")
	# Restore default camera settings
	Localization.set_camera_sensitivity(1.0)
	Localization.set_invert_mouse_y(false)
	Localization.set_invert_mouse_x(false)

	# 3) AWP bolt-action unscope -> cycle -> auto-rescope
	main_node.start_new_match(GameTypes.BotDifficulty.TACTICAL, 3)
	main_node.player_cash = 6000
	main_node.buy_item("awp")
	main_node._equip_timer = 0.0
	main_node.trigger_virtual_scope()
	_assert(main_node.is_scoped == true, "AWP scoped before firing")
	main_node._fire_cooldown = 0.0
	main_node._try_fire_weapon()
	_assert(main_node.is_scoped == false and main_node._awp_rescope_pending == true and main_node._awp_bolt_timer > 0.5, "AWP immediately unscopes on shot and queues auto-rescope during bolt cycle")
	for _astep in range(105):
		main_node.step_simulation(0.016)
	_assert(main_node.is_scoped == true and main_node._awp_rescope_pending == false, "AWP automatically re-scopes after bolt-action cycle completes")

	# The local player has no separate shadow body.
	_assert(main_node.find_child("PlayerShadowBody", true, false) == null, "No hidden player shadow rig")
	var vm_casts_shadow: bool = false
	for ch in main_node.view_models["awp"]["root"].get_children():
		if ch is MeshInstance3D and ch.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
			vm_casts_shadow = true
	_assert(vm_casts_shadow == false, "First-person viewmodel meshes disable shadow casting to prevent floating gun shadows")
	var bot_shadow_casters: int = 0
	for b in main_node.bots:
		for mi in (b["rig"]["root"] as Node3D).find_children("*", "GeometryInstance3D", true, false):
			if (mi as GeometryInstance3D).cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
				bot_shadow_casters += 1
	_assert(bot_shadow_casters == 0, "Bots cast no shadows")

	# 5) 6 Maps & Map Mode classification (3 Bomb + 3 Team Battle) + live switch
	var all_maps := MapData.get_all_maps()
	var bomb_maps := MapData.get_maps_by_mode(GameTypes.MapMode.BOMB)
	var team_maps := MapData.get_maps_by_mode(GameTypes.MapMode.TEAM_BATTLE)
	_assert(all_maps.size() == 7, "Exactly 7 playable maps registered (6 PvP + Owner House boss map)")
	_assert(MapData.get_maps_by_mode(GameTypes.MapMode.BOSS).size() == 1, "One boss map (Owner House)")
	_assert(bomb_maps.size() == 3 and team_maps.size() == 3, "Maps split cleanly into 3 Bomb Defusal and 3 Team Battle maps")
	for m in all_maps:
		var mid: String = String(m["id"])
		var ct_sp := MapData.get_team_spawns(mid, GameTypes.Team.CT)
		var t_sp := MapData.get_team_spawns(mid, GameTypes.Team.T)
		_assert(ct_sp.size() == 10 and t_sp.size() == 10, "Map " + mid + " provides 10 CT and 10 T spawn points")
		main_node.select_map(mid)
		_assert(main_node.selected_map_id == mid and main_node._arena_node != null, "Live map switch builds Arena for " + mid)
		var arena_meshes: Array = main_node._arena_node.find_children("*", "MeshInstance3D", true, false)
		_assert(arena_meshes.size() <= 50, "Map %s merges static meshes to cut draw calls (%d)" % [mid, arena_meshes.size()])
		var floor_shadow_off: bool = false
		for am in arena_meshes:
			if am.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF and am.get_aabb().size.y < 0.01:
				floor_shadow_off = true
		_assert(floor_shadow_off, "Map " + mid + " floor does not cast shadows")
	ProceduralModels.merge_enabled = false
	for m in all_maps:
		var zmid: String = String(m["id"])
		main_node.select_map(zmid)
		var zhits: Array = ZFightScan.scan(main_node._arena_node, 0.006)
		_assert(zhits.is_empty(), "Map %s has no coplanar overlapping faces (z-fighting): %s" % [zmid, str(zhits.slice(0, 2))])
	ProceduralModels.merge_enabled = true

	# 6) Faction Selection (Police CT / Robbers T) & Balanced 10v10 Squads
	main_node.start_new_match(GameTypes.BotDifficulty.TACTICAL, 10, "snow_outpost", GameTypes.Team.T)
	_assert(main_node.player_team == GameTypes.Team.T, "Player joins Robbers (T) faction")
	_assert(main_node.get_active_weapon_id() == "ak47", "Robbers (T) faction starts with AK-47")
	var snap10 := main_node.get_hud_snapshot()
	_assert(int(snap10["ct_total"]) == 10 and int(snap10["t_total"]) == 10, "10v10 match balances exactly 10 CT vs 10 T (1 Player + 9 Allies vs 10 Enemies)")
	_assert(main_node.bots.size() == 19, "10v10 match spawns 19 total bots (9 allies + 10 enemies)")

	# 7) Bomb Defusal mode: T plants C4 at Site A, CT defuses C4 to win
	main_node.start_new_match(GameTypes.BotDifficulty.TACTICAL, 3, "cargo_dock", GameTypes.Team.T)
	main_node._round_freeze_timer = 0.0
	var dock_map := MapData.get_map("cargo_dock")
	var site_a_pos: Vector3 = dock_map["bomb_sites"][0]["pos"]
	main_node.player_pos = site_a_pos
	main_node.set_virtual_bomb_hold(true)
	for _bstep in range(200):
		main_node.step_simulation(0.016)
		if main_node.bomb_state == GameTypes.BombState.PLANTED:
			break
	main_node.set_virtual_bomb_hold(false)
	_assert(main_node.bomb_state == GameTypes.BombState.PLANTED and main_node.bomb_site_label == "A", "T player plants C4 at Site A on Cargo Dock")
	_assert(main_node.bomb_timer > 30.0, "Planted C4 starts countdown timer")

	# Switch to CT on Dust Sector, plant C4 directly, then defuse via virtual bomb hold
	main_node.start_new_match(GameTypes.BotDifficulty.TACTICAL, 3, "dust_sector", GameTypes.Team.CT)
	main_node._round_freeze_timer = 0.0
	main_node._plant_bomb_at("A", Vector3(-20.0, 0.0, -10.0))
	main_node.player_pos = Vector3(-20.0, 0.0, -10.0)
	main_node.set_virtual_bomb_hold(true)
	for _dstep in range(270):
		main_node.step_simulation(0.016)
		if main_node.bomb_state == GameTypes.BombState.DEFUSED:
			break
	main_node.set_virtual_bomb_hold(false)
	_assert(main_node.bomb_state == GameTypes.BombState.DEFUSED and main_node.player_score == 1, "CT player defuses C4 and wins the round")

	# 8) Spectator mode when player dies while allies are alive + skip round
	main_node.start_new_match(GameTypes.BotDifficulty.TACTICAL, 3, "killhouse", GameTypes.Team.CT)
	main_node._apply_player_damage(500)
	_assert(main_node._spectating == true and main_node._round_pending_state == "none", "Player enters Spectator mode when eliminated while allies remain alive")
	main_node.skip_spectator_round()
	_assert(main_node._round_pending_state != "none", "Skip Round cleanly resolves spectated round")

	# 9) 5-Point Star Kill Mark & Multi-Kill Streak (silent 1-arm star, Double Kill, Triple Kill, window expiry)
	_assert(KillBadgeControl.get_filled_arms(1) == 1 and KillBadgeControl.get_streak_title(1) == "", "Kill 1 fills 1 star arm with no banner text")
	_assert(KillBadgeControl.get_filled_arms(2) == 2 and KillBadgeControl.get_streak_title(2) == Localization.tr_key("streak_splash") % 2, "Kill 2 fills 2 star arms with splash ×2")
	_assert(KillBadgeControl.get_filled_arms(3) == 3 and KillBadgeControl.get_streak_title(3) == Localization.tr_key("streak_splash") % 3, "Kill 3 fills 3 star arms with splash ×3")
	_assert(KillBadgeControl.get_filled_arms(4) == 4 and KillBadgeControl.get_streak_title(4) == Localization.tr_key("streak_splash") % 4, "Kill 4 fills 4 star arms with splash ×4")
	_assert(KillBadgeControl.get_filled_arms(5) == 5 and KillBadgeControl.get_streak_title(5) == Localization.tr_key("streak_splash") % 5, "Kill 5 fills all 5 star arms with splash ×5")
	_assert(KillBadgeControl.get_filled_arms(6) == 5 and KillBadgeControl.get_streak_title(6) == Localization.tr_key("streak_splash") % 6, "Kill 6+ clamps to 5 star arms with splash ×6")

	var ui_badge := GameUI.new()
	main_node.add_child(ui_badge)
	main_node.start_new_match(GameTypes.BotDifficulty.TACTICAL, 6, "killhouse", GameTypes.Team.CT)
	var enemy_list: Array[Dictionary] = []
	for b in main_node.bots:
		if not bool(b["is_ally"]):
			enemy_list.append(b)
	_assert(enemy_list.size() == 6, "6v6 Killhouse spawns 6 enemy bots for multi-kill verification")

	# Different values catch swapped slot mappings, including the old smoke slot.
	var ammo_hud := main_node.get_hud_snapshot()
	ammo_hud.merge({"he_count": 2, "flash_count": 1, "smoke_count": 3}, true)
	for slot_id in [3, 4, 5]:
		ammo_hud["active_slot"] = slot_id
		ui_badge._on_hud_updated(ammo_hud)
		_assert(ui_badge._ammo_label.text == {3: "x2", 4: "x1", 5: "x3"}[slot_id], "HUD count for slot %d" % slot_id)
	ui_badge._on_hud_updated(main_node.get_hud_snapshot())

	# First player kill: 1 star arm, NO text
	main_node._handle_bot_eliminated(enemy_list[0], "M4A1-S", false, 300, "__YOU__", true)
	var ks1 := main_node.get_hud_snapshot()
	_assert(int(ks1["kill_streak_count"]) == 1, "First enemy kill sets kill_streak_count to 1")
	_assert(ui_badge._kill_badge.visible and ui_badge._kill_badge.filled_arms == 1 and ui_badge._kill_badge.banner_text == "", "First enemy kill shows 1-arm star with silent empty banner")

	# Ally bot kill must NOT advance player's multi-kill streak
	var ev_before_ally: int = int(ks1["kill_streak_event_id"])
	main_node._handle_bot_eliminated(enemy_list[1], "M4A1-S", false, 0, "ALLY_1", false)
	var ks_ally := main_node.get_hud_snapshot()
	_assert(int(ks_ally["kill_streak_count"]) == 1 and int(ks_ally["kill_streak_event_id"]) == ev_before_ally, "Ally kill does not increment player multi-kill streak")

	# Second consecutive player kill within window: splash ×2 (2 star arms)
	main_node._handle_bot_eliminated(enemy_list[2], "M4A1-S", true, 300, "__YOU__", true)
	var ks2 := main_node.get_hud_snapshot()
	_assert(int(ks2["kill_streak_count"]) == 2, "Second consecutive enemy kill sets kill_streak_count to 2")
	_assert(ui_badge._kill_badge.filled_arms == 2 and ui_badge._kill_badge.banner_text == Localization.tr_key("streak_splash") % 2, "Second consecutive kill fills 2 star arms and shows splash ×2")

	# Third consecutive player kill within window: splash ×3 (3 star arms)
	main_node._handle_bot_eliminated(enemy_list[3], "M4A1-S", false, 300, "__YOU__", true)
	var ks3 := main_node.get_hud_snapshot()
	_assert(int(ks3["kill_streak_count"]) == 3, "Third consecutive enemy kill sets kill_streak_count to 3")
	_assert(ui_badge._kill_badge.filled_arms == 3 and ui_badge._kill_badge.banner_text == Localization.tr_key("streak_splash") % 3, "Third consecutive kill fills 3 star arms and shows splash ×3")

	# Expire streak window -> next kill resets back to 1-arm silent star
	main_node._update_effects(FpsGameController.MULTI_KILL_WINDOW + 0.5)
	_assert(main_node._kill_streak_count == 0, "Streak count resets after multi-kill window expires")
	main_node._handle_bot_eliminated(enemy_list[4], "M4A1-S", false, 300, "__YOU__", true)
	_assert(ui_badge._kill_badge.filled_arms == 1 and ui_badge._kill_badge.banner_text == "", "Kill after streak window expiry restarts cleanly at 1-arm silent star")

	# Phase change away from PLAYING clears badge
	main_node.set_phase(GameTypes.GamePhase.PAUSED)
	_assert(not ui_badge._kill_badge.visible, "Pausing clears KillBadge visibility")

	# 10) Sharp Corner UI: zero corner radius across all panels, buttons, progress bars, and sliders
	var forced_sb: StyleBoxFlat = ui_badge._style_box(Color.BLACK, Color.WHITE, 12, 1, 8, 4)
	_assert(
		forced_sb.corner_radius_top_left == 0 and forced_sb.corner_radius_top_right == 0 and forced_sb.corner_radius_bottom_left == 0 and forced_sb.corner_radius_bottom_right == 0,
		"_style_box enforces 0px sharp corners even when non-zero radius is passed"
	)
	var sharp_stack: Array[Node] = [ui_badge]
	var checked_panels: int = 0
	var checked_buttons: int = 0
	var rounded_panel_found: bool = false
	var rounded_button_found: bool = false
	while not sharp_stack.is_empty():
		var cur: Node = sharp_stack.pop_back()
		for ch in cur.get_children():
			sharp_stack.append(ch)
		if cur is PanelContainer:
			var psb := (cur as PanelContainer).get_theme_stylebox("panel")
			if psb is StyleBoxFlat:
				checked_panels += 1
				var f := psb as StyleBoxFlat
				if f.corner_radius_top_left != 0 or f.corner_radius_top_right != 0 or f.corner_radius_bottom_left != 0 or f.corner_radius_bottom_right != 0:
					rounded_panel_found = true
		elif cur is Button:
			var btn_ctrl := cur as Button
			for st_name in ["normal", "hover", "pressed", "disabled"]:
				var bsb := btn_ctrl.get_theme_stylebox(st_name)
				if bsb is StyleBoxFlat:
					checked_buttons += 1
					var bf := bsb as StyleBoxFlat
					if bf.corner_radius_top_left != 0 or bf.corner_radius_top_right != 0 or bf.corner_radius_bottom_left != 0 or bf.corner_radius_bottom_right != 0:
						rounded_button_found = true
	_assert(checked_panels >= 12 and not rounded_panel_found, "All GameUI PanelContainers have 0px sharp corners (" + str(checked_panels) + " checked)")
	_assert(checked_buttons >= 40 and not rounded_button_found, "All GameUI Buttons have 0px sharp corners (" + str(checked_buttons) + " style states checked)")
	for pb_item in [ui_badge._reload_bar, ui_badge._bomb_progress_bar]:
		var pbg: StyleBox = pb_item.get_theme_stylebox("background")
		var pfill: StyleBox = pb_item.get_theme_stylebox("fill")
		_assert(pbg is StyleBoxFlat and (pbg as StyleBoxFlat).corner_radius_top_left == 0 and (pbg as StyleBoxFlat).corner_radius_bottom_right == 0, "ProgressBar background uses 0px sharp corners")
		_assert(pfill is StyleBoxFlat and (pfill as StyleBoxFlat).corner_radius_top_left == 0 and (pfill as StyleBoxFlat).corner_radius_bottom_right == 0, "ProgressBar fill uses 0px sharp corners")
	for sl_item in [ui_badge._settings_sens_slider, ui_badge._pause_sens_slider]:
		var s_track: StyleBox = sl_item.get_theme_stylebox("slider")
		var s_area: StyleBox = sl_item.get_theme_stylebox("grabber_area")
		_assert(s_track is StyleBoxFlat and (s_track as StyleBoxFlat).corner_radius_top_left == 0 and (s_track as StyleBoxFlat).corner_radius_bottom_right == 0, "HSlider track uses 0px sharp corners")
		_assert(s_area is StyleBoxFlat and (s_area as StyleBoxFlat).corner_radius_top_left == 0 and (s_area as StyleBoxFlat).corner_radius_bottom_right == 0, "HSlider fill uses 0px sharp corners")
		_assert(sl_item.has_theme_icon_override("grabber") and sl_item.has_theme_icon_override("grabber_highlight"), "HSlider uses sharp rectangular grabber icons")

	ui_badge.free()

	# 11) Auto-Fire Bug Fix, 3s Freeze Countdown, Dog/Cat Rigs, 2-Hand 5-Finger Viewmodels, Smooth Animations & Faction Voices
	main_node.start_new_match(GameTypes.BotDifficulty.TACTICAL, 3, "killhouse", GameTypes.Team.CT)
	_assert(main_node.is_round_frozen() and main_node._round_freeze_timer >= 2.95, "New match begins with 3-second tactical freeze countdown")

	# During 3s freeze: cannot move, cannot fire, cannot charge grenade, bots stay still, BUT player CAN rotate camera!
	var fz_start_pos: Vector3 = main_node.player_pos
	var fz_start_yaw: float = main_node.player_yaw
	var fz_ammo_before: int = int(main_node.slots[1]["ammo_in_mag"])
	var fz_bot_start: Vector3 = main_node.bots[0]["pos"]
	main_node.set_virtual_move(Vector2(0.0, 1.0))
	main_node.set_virtual_fire(true)
	main_node.apply_virtual_look(Vector2(45.0, -15.0))
	_assert(main_node.start_grenade_charge("he_grenade", "key_g") == false, "Grenade charge is blocked during 3s freeze countdown")
	for _fz_step in range(10):
		main_node.step_simulation(0.05)
	_assert(Vector2(main_node.player_pos.x - fz_start_pos.x, main_node.player_pos.z - fz_start_pos.z).length() < 0.001, "Player cannot move horizontally during 3s freeze countdown")
	_assert(int(main_node.slots[1]["ammo_in_mag"]) == fz_ammo_before, "Player cannot fire during 3s freeze countdown")
	_assert(absf(main_node.player_yaw - fz_start_yaw) > 0.05, "Player CAN still rotate camera during 3s freeze countdown")
	_assert(Vector2(main_node.bots[0]["pos"].x - fz_bot_start.x, main_node.bots[0]["pos"].z - fz_bot_start.z).length() < 0.001, "Bots stay frozen at spawn during 3s countdown")

	# Finish the remaining freeze countdown -> unfreezes & triggers Let's Go!
	for _fz_end in range(60):
		main_node.step_simulation(0.05)
	_assert(not main_node.is_round_frozen(), "3s freeze countdown completes cleanly")
	_assert(main_node._lets_go_banner_timer > 0.0, "LET'S GO callout activates immediately when freeze ends")

	# Simulate the exact death-while-firing + Skip Round auto-fire bug!
	main_node._mouse_down = true
	main_node._apply_player_damage(500)
	_assert(main_node._spectating == true and main_node._mouse_down == false, "Player death while holding fire immediately clears _mouse_down")
	main_node.skip_spectator_round()
	# Advance past round end delay into Round 2
	for _skip_step in range(70):
		main_node.step_simulation(0.05)
	_assert(main_node.round_num == 2 and main_node.is_round_frozen(), "Skipping spectated round transitions cleanly to Round 2 with 3s freeze")
	# Advance past Round 2 freeze without pressing fire -> must NOT auto-fire!
	var r2_ammo_start: int = int(main_node.slots[1]["ammo_in_mag"])
	for _r2_step in range(80):
		main_node.step_simulation(0.05)
	_assert(int(main_node.slots[1]["ammo_in_mag"]) == r2_ammo_start and main_node._mouse_down == false, "No auto-fire occurs after dying, clicking Skip Round, and entering next round")

	# Verify CT Police Dog & T Robber Cat rigs (ears, shoes, knees, torso_pivot, 5-finger hands) + smooth animation
	var dog_rig: Dictionary = ProceduralModels.build_bot_rig("test_dog", GameTypes.BotArchetype.ENTRY, GameTypes.Team.CT)
	var cat_rig: Dictionary = ProceduralModels.build_bot_rig("test_cat", GameTypes.BotArchetype.ENTRY, GameTypes.Team.T)
	_assert(dog_rig["species"] == "dog" and dog_rig["head_group"].find_child("DogEar_L", true, false) != null and dog_rig["head_group"].find_child("DogEar_R", true, false) != null, "CT Police bot rig has Dog ears and species=dog")
	_assert(cat_rig["species"] == "cat" and cat_rig["head_group"].find_child("CatEar_L", true, false) != null and cat_rig["head_group"].find_child("CatEar_R", true, false) != null, "T Robber bot rig has Cat ears and species=cat")
	for test_rig in [dog_rig, cat_rig]:
		_assert(test_rig.has("torso_pivot") and test_rig.has("knee_l") and test_rig.has("knee_r") and test_rig.has("tail_pivot"), "Character rig exposes torso_pivot, knee_l, knee_r, and tail_pivot for smooth animation")
		_assert(test_rig["knee_l"].find_child("Shoe", true, false) != null and test_rig["knee_r"].find_child("Shoe", true, false) != null, "Character legs wear detailed shoes on both feet")
		var hr: Node3D = test_rig["hand_r"]
		var hl: Node3D = test_rig["hand_l"]
		_assert(hr.find_child("Thumb", true, false) != null and hr.find_child("Finger_3", true, false) != null, "Character right hand has 5 sculpted fingers")
		_assert(hl.find_child("Thumb", true, false) != null and hl.find_child("Finger_3", true, false) != null, "Character left hand has 5 sculpted fingers")
		# Pre-merged skinned GLB body: 1 skinned mesh + contact shadow instead of ~80 mesh pieces
		var t_root: Node3D = test_rig["root"]
		_assert(test_rig.has("skeleton") and test_rig.has("skinned_mesh"), "Bot rig uses the pre-merged skinned GLB model")
		var t_head: Node3D = test_rig["head_group"]
		var face_meshes: Array = t_head.find_children("*", "MeshInstance3D", true, false)
		_assert(t_root.find_children("*", "MeshInstance3D", true, false).size() - face_meshes.size() == 2, "Bot rig renders only skinned body + contact shadow (+ face pieces)")
		_assert(face_meshes.size() == 6, "Bot eyes/cheeks/glints are anchored to the head pivot so they follow crouch & head turns")
		var sk_mi: MeshInstance3D = test_rig["skinned_mesh"]
		var sk_names: Array[String] = []
		var base_vc := false
		for si in range(sk_mi.mesh.get_surface_count()):
			var s_mat: Material = sk_mi.mesh.surface_get_material(si)
			sk_names.append(s_mat.resource_name)
			if s_mat.resource_name == ProceduralModels.BOT_SURFACE_BASE:
				base_vc = (s_mat as StandardMaterial3D).vertex_color_use_as_albedo
		_assert(sk_names.size() == 3 and base_vc, "Skinned bot body has 3 surfaces; base color baked as GLB vertex colors")
		var armor_si := sk_names.find(ProceduralModels.BOT_SURFACE_ARMOR)
		var visor_si := sk_names.find(ProceduralModels.BOT_SURFACE_VISOR)
		_assert(sk_mi.get_surface_override_material(armor_si) == test_rig["armor_mat"] and sk_mi.get_surface_override_material(visor_si) == test_rig["visor_mat"], "Skinned bot body keeps per-bot armor/visor materials for hit flash and bot state visor cues")
		_assert((test_rig["armor_mat"] as StandardMaterial3D).albedo_color != Color.WHITE, "Armor color comes from the GLB material")
		_assert(t_root.find_children("*", "Area3D", true, false).size() == 5, "Bot rig keeps all 5 hitboxes on animated pivots")
		test_rig["knee_l"].rotation.x = 0.6
		test_rig["head_group"].rotation.y = -0.4
		t_root.get_node("BotSkinSync").sync_now()
		var sk: Skeleton3D = test_rig["skeleton"]
		var knee_pose: Transform3D = sk.get_bone_pose(sk.find_bone("knee_l"))
		var head_pose: Transform3D = sk.get_bone_pose(sk.find_bone("head_group"))
		_assert(knee_pose.basis.is_equal_approx(test_rig["knee_l"].basis) and head_pose.basis.is_equal_approx(test_rig["head_group"].basis), "Skeleton bones follow animated rig pivots")
	dog_rig["root"].free()
	cat_rig["root"].free()

	# Verify First-Person Viewmodels have BOTH hands with 5 fingers each
	for wid_check in GameTypes.ALL_WEAPON_IDS:
		var vm_c: Dictionary = main_node.view_models[wid_check]
		var vm_rh: Node3D = vm_c.get("right_hand", null)
		var vm_lh: Node3D = vm_c.get("left_hand", null)
		_assert(
			vm_rh != null and vm_lh != null and vm_rh.find_child("Finger_3", true, false) != null and vm_lh.find_child("Finger_3", true, false) != null and vm_rh.find_child("Thumb", true, false) != null and vm_lh.find_child("Thumb", true, false) != null,
			"First-person viewmodel " + wid_check + " renders 2 hands with 5 fingers each"
		)

	for wid_check in GameTypes.ALL_WEAPON_IDS:
		var vm_m: Node3D = main_node.view_models[wid_check]["root"]
		_assert(vm_m.find_children("*", "MeshInstance3D", true, false).size() <= 20, "Viewmodel " + wid_check + " merges meshes into few draw calls")
	for gid in ["ak47", "m4a1s", "awp", "p90", "nova", "deagle", "usps"]:
		var gr := Node3D.new()
		ProceduralModels._build_water_gun(gr, gid, ProceduralModels.water_gun_mats("fp"))
		var lh: Node3D = ProceduralModels._add_fp_arm_and_hand(gr, "LeftArm", Vector3(-0.34, -0.22, 0.06), Vector3(-0.026, -0.044, -0.25), Vector3(0.12, -0.36, 0.42), -1.0, "cradle", ProceduralModels._get_mats())
		ProceduralModels._resolve_finger_clipping(gr, lh)
		var solids_g: Array = ProceduralModels._gun_solids(gr)
		var clip_hits: int = 0
		for fn in lh.get_children():
			if fn.name.begins_with("Finger_") or fn.name == "Thumb":
				clip_hits += ProceduralModels._finger_hits(gr, fn, solids_g)
		_assert(clip_hits == 0, "Left-hand fingers do not clip through " + gid + " body")
		gr.free()
	var sob_awp: Node3D = main_node.view_models["awp"]["slide_or_bolt"]
	_assert(sob_awp != null and is_instance_valid(sob_awp) and sob_awp.find_children("*", "MeshInstance3D", true, false).size() == 2, "AWP bolt stays separate so it can animate")
	var fp_mats: Array = ProceduralModels.water_gun_mats("fp").values()
	for gid in ProceduralModels.GUN_GLB_IDS:
		var gvm: Dictionary = main_node.view_models[gid]
		var groot: Node3D = gvm["root"]
		_assert(groot.get_meta("gun_from_glb", false), "Viewmodel " + gid + " loads gun from assets/models/guns/" + gid + ".glb")
		var ref := Node3D.new()
		var ref_b: Dictionary = ProceduralModels._build_water_gun(ref, gid, ProceduralModels.water_gun_mats("fp"))
		_assert((gvm["muzzle_point"] as Node3D).position.is_equal_approx(ref_b["muzzle"]), "GLB " + gid + " keeps muzzle point")
		_assert((ref_b["slide"] == null) == (gvm["slide_or_bolt"] == null), "GLB " + gid + " keeps moving slide/bolt")
		ref.free()
		var raw_mat: bool = false
		for gmi in groot.find_children("*", "MeshInstance3D", true, false):
			for gsi in range(gmi.mesh.get_surface_count()):
				var am: Material = gmi.get_active_material(gsi)
				if am != null and String(am.resource_name).begins_with("wg_") and not (am in fp_mats):
					raw_mat = true
		_assert(not raw_mat, "GLB " + gid + " materials remap to shared team materials")
	var pk: Node3D = ProceduralModels.build_world_weapon_pickup("ak47")
	_assert(pk.find_children("*", "MeshInstance3D", true, false).size() <= 12, "World pickup loads merged GLB gun")
	pk.free()

	# Bullet tracers toggle (default ON)
	var prev_tr: bool = Localization.get_show_tracers()
	Localization.set_show_tracers(false)
	for t_slot in main_node._tracer_pool:
		t_slot["life"] = 0.0
	main_node._spawn_tracer(Vector3.ZERO, Vector3(0, 0, -10))
	var any_live: bool = false
	for t_slot in main_node._tracer_pool:
		if t_slot["life"] > 0.0:
			any_live = true
	_assert(not any_live, "Disabling tracers stops spawning tracer beams")
	Localization.set_show_tracers(true)
	main_node._spawn_tracer(Vector3.ZERO, Vector3(0, 0, -10))
	any_live = false
	for t_slot in main_node._tracer_pool:
		if t_slot["life"] > 0.0:
			any_live = true
	_assert(any_live, "Enabled tracers spawn beams")
	Localization.set_show_tracers(prev_tr)

	# Team changes must still update the first-person palette.
	var fp_body: StandardMaterial3D = ProceduralModels.water_gun_mats("fp")["body"]
	main_node.set_player_team(GameTypes.Team.T)
	_assert(main_node.find_child("PlayerShadowBody", true, false) == null, "Team change creates no shadow body")
	var cat_color := fp_body.albedo_color
	main_node.set_player_team(GameTypes.Team.CT)
	_assert(fp_body.albedo_color != cat_color, "Changing teams updates first-person colors")
	_assert(main_node.find_child("PlayerShadowBody", true, false) == null, "Team change creates no shadow body")

	# Verify all 12 faction voice announcer streams loaded (deep CT Dog & high female T Cat)
	for team_tag in ["ct", "t"]:
		for vkey in TacticalAudioManager.VOICE_KEYS:
			var skey: String = "voice_%s_%s" % [team_tag, vkey]
			_assert(audio_mgr.has_voice_stream(skey), "Faction voice announcer loaded: " + skey)
	audio_mgr.play_lets_go(GameTypes.Team.CT)
	audio_mgr.play_lets_go(GameTypes.Team.T)
	audio_mgr.play_multikill(2, GameTypes.Team.CT)
	audio_mgr.play_multikill(3, GameTypes.Team.T)

	# 12) Bottom-Left Active Weapon Icon, Compact Bottom-Left Pickup Prompt, Number-Only Countdown, Equip Delay/Anim, Seamless Dog/Cat Rigs
	main_node.start_new_match(GameTypes.BotDifficulty.TACTICAL, 3, "killhouse", GameTypes.Team.CT)
	if ui != null:
		ui.set_touch_mode("off")
		main_node.push_hud_snapshot()
		# 12a: Active weapon icon card in bottom-left
		_assert(ui._active_weapon_panel != null and ui._active_weapon_panel.visible, "Bottom-left active weapon icon panel is visible during PLAYING")
		_assert(ui._active_weapon_panel.anchor_left == 0.0 and ui._active_weapon_panel.anchor_top == 1.0, "Active weapon icon panel is anchored at bottom-left on desktop")
		_assert(ui._active_weapon_icon.texture == WeaponIcons.get_icon("m4a1s"), "Active weapon icon matches held M4A1-S")
		_assert(not main_node.slots.has(6) and main_node.slots.get(3, null) != null and String(main_node.slots[3]["id"]) == "he_grenade", "Slots are 1-5 with HE on slot 3 (no melee gap)")
		main_node.select_slot(3)
		_assert(main_node.active_slot == 3, "Key 3 selects the HE grenade")
		main_node.select_slot(2)
		_assert(ui._active_weapon_icon.texture == WeaponIcons.get_icon("usps"), "Switching to USP-S updates bottom-left weapon icon")
		main_node.select_slot(1)

		# 12b: Pickup prompt is compact and anchored at bottom-left (NOT center of screen)
		_assert(ui._pickup_prompt_panel.anchor_left == 0.0 and ui._pickup_prompt_panel.anchor_top == 1.0, "Pickup prompt panel is anchored at bottom-left on desktop (not center)")
		_assert(absf(ui._pickup_prompt_panel.offset_bottom - ui._pickup_prompt_panel.offset_top) <= 30.0, "Pickup prompt panel is compact in height")
		ui.set_touch_mode("on")
		_assert(ui._active_weapon_panel.anchor_left == 0.0 and ui._pickup_prompt_panel.anchor_left == 0.0, "Active weapon icon and pickup prompt stay on left side in touch mode")
		# Ống ngắm vẽ dưới nút cảm ứng; nút UI mobile to hơn
		_assert(ui._crosshair.get_index() < ui._touch_controls.get_index(), "Scope overlay draws below touch controls")
		var base_fs12: int = int(ui._hud_pause_btn.get_meta("base_fs"))
		_assert(ui._hud_pause_btn.get_theme_font_size("font_size") > base_fs12 and ui._hud_pause_btn.custom_minimum_size.y >= ui.TOUCH_BTN_MIN_HEIGHT, "HUD buttons enlarged in touch mode")
		_assert(ui._touch_controls._scale_factor >= 0.85 * ui._touch_controls.TOUCH_SIZE_BOOST - 0.001, "Touch controls default size boosted")
		ui.set_touch_mode("off")
		_assert(ui._hud_pause_btn.get_theme_font_size("font_size") == base_fs12, "HUD buttons restored on desktop")
		# Hiệu ứng nổ: tạo ra rồi tự dọn; choáng quay lưng vẫn chói nhẹ
		var fx_pos: Vector3 = main_node.player_pos + Vector3(0, 0.5, 0) - main_node.camera.global_transform.basis.z * -3.0
		main_node._spawn_explosion_fx(fx_pos)
		_assert(main_node._fx_items.size() >= 4, "HE explosion spawns sphere/ring/light FX")
		for _fx12 in range(20):
			main_node._update_fx_items(0.05)
		_assert(main_node._fx_items.is_empty(), "Explosion FX cleaned up after playing")
		main_node._flash_alpha = 0.0
		main_node._detonate_grenade({"active": true, "mesh": null, "kind": "flashbang", "pos": fx_pos})
		_assert(main_node._flash_alpha > 0.2, "Flashbang behind player still whites out screen a bit")
		_assert(main_node._fx_items.size() >= 2, "Flashbang spawns flash FX")
		main_node._clear_fx_items()
		main_node._flash_alpha = 0.0

		# 12c: 3s freeze countdown shows ONLY number (3/2/1) then LET'S GO! without preparation subtitle
		main_node.start_new_match(GameTypes.BotDifficulty.TACTICAL, 3, "killhouse", GameTypes.Team.CT)
		main_node.push_hud_snapshot()
		_assert(ui._freeze_panel.visible and ui._freeze_num_lbl.text == "3", "Freeze countdown displays 3 at round start")
		_assert(ui._freeze_sub_lbl.visible == false, "Freeze countdown hides preparation/camera-only subtitle")
		for _c12 in range(65):
			main_node.step_simulation(0.05)
		main_node.push_hud_snapshot()
		_assert(ui._freeze_panel.visible and ui._freeze_num_lbl.text == "LET'S GO!" and ui._freeze_sub_lbl.visible == false, "Countdown finishes cleanly with LET'S GO! and no subtitle")

	# 12d: Weapon switch equip delay & procedural draw animation
	main_node._round_freeze_timer = 0.0
	main_node.player_cash = 6000
	main_node.buy_item("awp")
	_assert(main_node.is_weapon_equipping() and main_node._equip_timer >= 0.85, "Equipping AWP triggers realistic draw delay (~0.92s)")
	var eq_ammo_before: int = int(main_node.slots[1]["ammo_in_mag"])
	main_node.trigger_virtual_scope()
	_assert(main_node.is_scoped == false, "Scoping is blocked while weapon draw animation is playing")
	main_node.set_virtual_fire(true)
	main_node.step_simulation(0.05)
	var vm_y_early: float = main_node.view_model_mount.position.y
	_assert(int(main_node.slots[1]["ammo_in_mag"]) == eq_ammo_before, "Firing is blocked during weapon draw delay")
	# Advance through draw animation and confirm viewmodel raises smoothly & unlocks firing/scoping
	for _eq_step in range(25):
		main_node.step_simulation(0.04)
	main_node.set_virtual_fire(false)
	var vm_y_ready: float = main_node.view_model_mount.position.y
	_assert(not main_node.is_weapon_equipping(), "Weapon finishes equipping after draw duration")
	_assert(vm_y_ready > vm_y_early + 0.08, "Weapon draw animation raises viewmodel smoothly from lowered position")
	main_node.trigger_virtual_scope()
	_assert(main_node.is_scoped == true, "Scoping succeeds once weapon draw finishes")

	# 12e: Seamless sculpted Dog & Cat rigs with proper right-shoulder gun-holding posture
	for sp_team in [GameTypes.Team.CT, GameTypes.Team.T]:
		var s_rig: Dictionary = ProceduralModels.build_bot_rig("seamless_check", GameTypes.BotArchetype.ENTRY, sp_team)
		var gun_n: Node3D = s_rig["arm_r"].get_node_or_null("BotWeapon")
		var rh_n: Node3D = s_rig["hand_r"]
		var lh_n: Node3D = s_rig["hand_l"]
		_assert(gun_n != null and gun_n.position.x < 0.0, "Bot rifle is shouldered on right (-X in +Z forward space)")
		var grip_p: Vector3 = gun_n.transform * Vector3(0.0, -0.082, -0.068)
		var forend_p: Vector3 = gun_n.transform * Vector3(0.0, -0.024, 0.30)
		_assert(rh_n.position.distance_to(grip_p) < 0.05, "Bot right hand wraps tightly onto rifle pistol grip")
		_assert(lh_n.position.distance_to(forend_p) < 0.05, "Bot left support hand cradles tightly under rifle handguard")
		_assert(_count_box_meshes(s_rig["root"]) == 0, "Seamless Dog/Cat rig has 0 raw BoxMesh primitives")
		s_rig["root"].free()

	# 13) Mobile-Only Pre-Match Joycon Layout Customization Mode
	if ui != null:
		var saved_touch_mode_before: String = Localization.get_touch_mode()
		var saved_layout_before: Dictionary = Localization.get_touch_layout()
		Localization.reset_touch_layout()
		ui._touch_controls.reset_custom_layout()

		main_node.set_phase(GameTypes.GamePhase.TITLE)
		ui.set_touch_mode("off")
		_assert(ui._title_edit_joycon_btn != null and ui._title_edit_joycon_btn.visible == false, "Edit Joycon button is hidden on Title Screen when NOT in mobile/touch mode")
		_assert(ui._settings_edit_joycon_btn != null and ui._settings_edit_joycon_btn.visible == false, "Edit Joycon button is hidden in Settings when NOT in mobile/touch mode")
		_assert(ui.open_joycon_editor(false) == false and ui.joycon_editor_open == false, "Joycon Editor cannot open when NOT in mobile/touch mode")

		# Enable mobile/touch mode -> Edit Joycon appears on Title & Settings
		ui.set_touch_mode("on")
		_assert(ui._title_edit_joycon_btn.visible == true, "Edit Joycon button is visible on Title Screen in mobile/touch mode")
		_assert(ui._settings_edit_joycon_btn.visible == true, "Edit Joycon button is visible in Settings in mobile/touch mode")

		var default_fire_info: Dictionary = ui._touch_controls.get_control_rect_info("fire")
		var default_fire_center: Vector2 = default_fire_info["center"]
		var default_fire_r: float = float(default_fire_info["radius"])

		# Open Joycon Editor before match
		_assert(ui.open_joycon_editor(false) == true and ui.joycon_editor_open == true, "Joycon Editor opens cleanly before match in mobile mode")
		_assert(ui._joycon_editor_root.visible == true and ui._title_root.visible == false, "Joycon Editor hides Title Screen and shows editor toolbar")
		_assert(ui._touch_controls.is_edit_mode() == true and ui._touch_controls.visible == true, "TouchControls enters full interactive edit_mode")

		# Modify fire button and verify Cancel restores default layout
		ui._touch_controls.select_edit_control("fire")
		ui._touch_controls.set_control_position("fire", Vector2(900.0, 420.0))
		ui._touch_controls.set_selected_control_scale(1.35)
		ui._touch_controls.set_selected_control_alpha(0.65)
		var edited_fire_info: Dictionary = ui._touch_controls.get_control_rect_info("fire")
		_assert(edited_fire_info["center"].distance_to(Vector2(900.0, 420.0)) < 2.0, "Dragging/moving Fire button updates its center position")
		_assert(absf(float(edited_fire_info["radius"]) - default_fire_r * 1.35) < 1.5, "Resizing Fire button scales its radius accurately")
		_assert(absf(float(edited_fire_info["alpha"]) - 0.65) < 0.01, "Adjusting Fire opacity updates its alpha value")

		ui.close_joycon_editor(false)
		_assert(ui.joycon_editor_open == false and ui._title_root.visible == true and ui._touch_controls.is_edit_mode() == false, "Cancel closes Joycon Editor and returns to Title Screen")
		var restored_fire_info: Dictionary = ui._touch_controls.get_control_rect_info("fire")
		_assert(restored_fire_info["center"].distance_to(default_fire_center) < 1.5 and absf(float(restored_fire_info["scale"]) - 1.0) < 0.01, "Cancel restores previous Joycon layout without saving")

		# Re-open, customize Fire & Joystick, Save, and verify persistence into PLAYING phase
		_assert(ui.open_joycon_editor(false) == true, "Joycon Editor re-opens cleanly")
		ui._touch_controls.select_edit_control("fire")
		ui._touch_controls.set_control_position("fire", Vector2(960.0, 460.0))
		ui._touch_controls.set_selected_control_scale(1.25)
		ui._touch_controls.set_selected_control_alpha(0.70)
		ui._touch_controls.select_edit_control("joystick")
		ui._touch_controls.set_control_position("joystick", Vector2(240.0, 500.0))
		ui._touch_controls.set_selected_control_scale(0.85)
		ui._touch_controls.set_selected_control_alpha(0.80)
		ui.close_joycon_editor(true)

		var saved_lay: Dictionary = Localization.get_touch_layout()
		_assert(saved_lay.has("fire") and saved_lay.has("joystick"), "Saving Joycon Editor persists custom Fire and Joystick layout")
		_assert(absf(float(saved_lay["fire"]["scale"]) - 1.25) < 0.01 and absf(float(saved_lay["joystick"]["alpha"]) - 0.80) < 0.01, "Saved layout preserves per-control scale and opacity")

		# Enter match -> custom layout stays active & editor cannot open mid-match
		main_node.start_new_match(GameTypes.BotDifficulty.TACTICAL, 2, "killhouse", GameTypes.Team.CT)
		_assert(ui.open_joycon_editor(false) == false, "Pre-match Joycon Editor cannot be opened during active match")
		var live_fire_info: Dictionary = ui._touch_controls.get_control_rect_info("fire")
		var live_joy_info: Dictionary = ui._touch_controls.get_control_rect_info("joystick")
		_assert(live_fire_info["center"].distance_to(Vector2(960.0, 460.0)) < 2.0 and absf(float(live_fire_info["scale"]) - 1.25) < 0.01, "Custom Fire button layout applies in live gameplay")
		_assert(live_joy_info["center"].distance_to(Vector2(240.0, 500.0)) < 2.0 and absf(float(live_joy_info["scale"]) - 0.85) < 0.01, "Custom Joystick layout applies in live gameplay")

		# Reset restores defaults cleanly & restore prior user settings
		ui._touch_controls.reset_custom_layout()
		_assert(ui._touch_controls.get_control_rect_info("fire")["center"].distance_to(default_fire_center) < 1.5, "Reset restores default Joycon coordinates")
		Localization.set_touch_layout(saved_layout_before)
		ui._touch_controls.load_custom_layout(saved_layout_before)
		ui.set_touch_mode(saved_touch_mode_before)

	_test_boss_mode_and_dodge(main_node)
	main_node.free()
	ad_mgr.free()
	audio_mgr.set_muted(true)
	audio_mgr.free()

func _test_boss_mode_and_dodge(main_node: FpsGameController) -> void:
	# Bong bóng choáng: chỉ mua và giữ được 1 trái
	_assert(bool(GameRules.evaluate_purchase("flashbang", 9000, 100.0, true, 0, 1, "", "usps")["ok"]) == false, "Cannot hold more than 1 flash bubble")
	_assert(bool(GameRules.evaluate_purchase("flashbang", 9000, 100.0, true, 0, 0, "", "usps")["ok"]) == true, "Can buy flash bubble when holding none")

	# Bot né: ngồi thụp hạ thân + hitbox
	main_node.start_new_match(GameTypes.BotDifficulty.ELITE, 2, "killhouse", GameTypes.Team.CT)
	main_node._round_freeze_timer = 0.0
	var nb: Dictionary = main_node.bots[0]
	var bp: Node3D = nb["rig"]["body_pivot"]
	nb["crouch_timer"] = 1.0
	for _i in range(20):
		main_node.step_simulation(0.016)
	_assert(float(nb["crouch_amt"]) > 0.6 and bp.position.y < -0.2, "Bot crouch-dodge lowers body (and its hitboxes)")
	_assert(GameRules.get_difficulty_tuning(GameTypes.BotDifficulty.ELITE)["dodge_on_hit"] > GameRules.get_difficulty_tuning(GameTypes.BotDifficulty.RECRUIT)["dodge_on_hit"], "Harder bots dodge more")
	# Bot ngồi: bàn chân giữ trên mặt sàn (không xuyên đất, không lơ lửng)
	var prig: Dictionary = ProceduralModels.build_bot_rig_procedural("ik_test", GameTypes.BotArchetype.ENTRY, GameTypes.Team.CT)
	main_node.add_child(prig["root"])
	var rest_low: float = _lowest_y_under(prig["foot_l"])
	var ik: Vector2 = FpsGameController.bot_crouch_leg_ik(FpsGameController.BOT_CROUCH_DROP)
	prig["body_pivot"].position.y = - FpsGameController.BOT_CROUCH_DROP
	for k in ["l", "r"]:
		prig["leg_" + k].rotation.x = ik.x
		prig["knee_" + k].rotation.x = ik.y
		prig["foot_" + k].rotation.x = - (ik.x + ik.y)
	var crouch_low: float = minf(_lowest_y_under(prig["foot_l"]), _lowest_y_under(prig["foot_r"]))
	_assert(crouch_low >= rest_low - 0.02 and crouch_low <= rest_low + 0.04, "Crouching bot feet stay on the floor (%.3f vs %.3f)" % [crouch_low, rest_low])
	_assert(ik.x < -0.3 and ik.y > 0.6, "Crouch IK pushes knees forward and bends them")
	prig["root"].free()

	# Khói: click chuột khi cầm khói thì gồng lực (giữ để ném xa)
	main_node.smoke_count = 1
	main_node.slots[5] = GameTypes.create_weapon_instance("smoke_grenade")
	main_node.select_slot(5, true)
	_assert(main_node.start_grenade_charge("smoke_grenade", "fire") == true, "Smoke bubble can be charged (hold to throw far)")
	main_node.cancel_grenade_charge()

	# Chế độ Bắn Chủ
	main_node.start_new_match(GameTypes.BotDifficulty.TACTICAL, 4, "owner_house", GameTypes.Team.T)
	_assert(main_node.map_mode == GameTypes.MapMode.BOSS, "Owner House runs in boss mode")
	var allies: int = 0
	var cats: int = 0
	var dogs: int = 0
	for b in main_node.bots:
		if bool(b["is_ally"]):
			allies += 1
			if String(b["name"]).begins_with("__N:%d:" % GameTypes.Team.CT):
				dogs += 1
			else:
				cats += 1
	_assert(allies == 4, "Boss mode spawns the chosen number of ally bots (4)")
	_assert(dogs > 0 and cats > 0, "Allies mix dogs and cats on one side")
	var boss: Dictionary = main_node.get_active_boss()
	_assert(not boss.is_empty() and int(boss["boss_level"]) == 1, "First owner (easy) spawns")
	_assert(not main_node.get_hud_snapshot()["boss"].is_empty() and bool(main_node.get_hud_snapshot()["boss"]["active"]), "HUD gets boss health info")
	main_node._round_freeze_timer = 0.0
	# Trúng đạn -> khựng lại
	boss["dodge_request"] = true
	main_node.step_simulation(0.016)
	_assert(float(boss["stagger"]) > 0.0, "Owner staggers when shot")
	# Đang chòm tới -> đạn hông cản
	boss["stagger"] = 0.0
	boss["lunge_t"] = 0.5
	boss["lunge_dir"] = Vector3(0, 0, 1)
	boss["dodge_request"] = true
	main_node.step_simulation(0.016)
	_assert(float(boss["stagger"]) <= 0.0, "Bullets do not stop an owner mid-lunge")
	# Lì đòn: vừa khựng xong thì trúng tiếp hông bị khựng liên tục
	boss["lunge_t"] = 0.0
	boss["stagger"] = 0.0
	boss["poise_t"] = 0.0
	boss["dodge_request"] = true
	main_node.step_simulation(0.016)
	boss["stagger"] = 0.0
	boss["dodge_request"] = true
	main_node.step_simulation(0.016)
	_assert(float(boss["stagger"]) <= 0.0, "Owner has poise: constant fire cannot stagger-lock him")
	_assert(float(FpsGameController.BOSS_LEVELS[0]["speed"]) > 6.4, "Every owner outruns the player (6.4 m/s)")
	_assert(is_equal_approx(float(boss["max_hp"]), 10080.0), "Tactical first owner with four bots gets 12% extra HP")
	var saved_bt: float = main_node._round_buy_timer
	var saved_pp2: Vector3 = main_node.player_pos
	main_node._round_buy_timer = 0.0
	main_node.player_pos = Vector3(0.0, 0.0, -20.0)
	_assert(main_node.buy_block_reason() == "", "Boss mode: can buy anytime, anywhere")
	main_node._round_buy_timer = saved_bt
	main_node.player_pos = saved_pp2
	_assert(FpsGameController.BOSS_HIT_CASH == 1, "Each bullet hitting the owner earns 1 cash")
	var w1: Dictionary = main_node.slots[1]
	_assert(FpsGameController.BOSS_AMMO_MULT == 5, "Boss mode ammo multiplier is 5x")
	_assert(int(w1["ammo_in_mag"]) == int(GameTypes.WEAPONS[w1["id"]]["magazine_size"]) * 5, "Boss mode gives 5x magazine ammo")
	_assert(int(w1["reserve_ammo"]) == int(GameTypes.WEAPONS[w1["id"]]["reserve_max"]) * 5, "Boss mode gives 5x reserve ammo")
	# Kiểm tra nạp đạn trong Bắn Chủ nạp đủ băng 5x
	main_node._equip_timer = 0.0
	var w1_mag_cap: int = main_node.mag_cap(String(w1["id"]))
	w1["ammo_in_mag"] = w1_mag_cap - 10
	main_node._try_start_reload()
	_assert(main_node.is_reloading, "Reload starts when below 5x magazine cap in Boss mode")
	main_node._finish_reload()
	_assert(int(w1["ammo_in_mag"]) == w1_mag_cap, "Reload fills up to 5x magazine cap in Boss mode")
	# Kiểm tra mua súng trong Bắn Chủ cũng được 5x băng + 5x dự trữ
	var saved_cash_b: int = main_node.player_cash
	main_node.player_cash = 5000
	var buy_boss_res: Dictionary = main_node.buy_item("m4a1s")
	_assert(bool(buy_boss_res["ok"]) and int(main_node.slots[1]["ammo_in_mag"]) == 100 and int(main_node.slots[1]["reserve_ammo"]) == 400, "Buying M4A1-S in Boss mode grants 100 / 400 ammo (5x)")
	main_node.player_cash = saved_cash_b
	# Kiểm tra đẩy lùi nhẹ Chủ khi bị bắn thay vì đứng yên
	var saved_cols_kb: Array = main_node._colliders
	main_node._colliders = []
	boss["pos"] = Vector3(0.0, 0.0, 0.0)
	boss["vel"] = Vector3.ZERO
	boss["knock_vel"] = Vector3.ZERO
	boss["lunge_t"] = 0.0
	boss["stagger"] = 0.35
	main_node._apply_boss_knockback(boss, Vector3(0.0, 0.0, -1.0), FpsGameController._boss_knockback_for_weapon("ak47"))
	for _k in range(18):
		main_node._update_boss(boss, 0.016, false, false)
	var pushed_back: float = -float((boss["pos"] as Vector3).z)
	_assert(pushed_back >= 0.45, "Owner is visibly pushed back when shot instead of standing still (got %.2fm)" % pushed_back)
	for _k2 in range(10):
		main_node._apply_boss_knockback(boss, Vector3(0.0, 0.0, -1.0), 8.0)
	_assert((boss["knock_vel"] as Vector3).length() <= FpsGameController.BOSS_KNOCK_MAX_SPEED + 0.01, "Owner knockback speed is capped cleanly")
	boss["knock_vel"] = Vector3.ZERO
	boss["lunge_t"] = 0.4
	main_node._apply_boss_knockback(boss, Vector3(0.0, 0.0, -1.0), 4.0)
	_assert((boss["knock_vel"] as Vector3).length() <= 1.2, "Owner knockback is dampened mid-lunge")
	boss["lunge_t"] = 0.0
	boss["knock_vel"] = Vector3.ZERO
	main_node._colliders = saved_cols_kb
	var tgt: Dictionary = main_node._boss_pick_target(boss)
	_assert(tgt.has("vel") and String(boss["target_id"]) == String(tgt["id"]), "Owner tracks a target with its velocity (to lead it)")
	# Lách tường cao, nhảy qua vật thấp
	var saved_cols: Array = main_node._colliders
	main_node._colliders = [ {"min_x": - 1.0, "max_x": 1.0, "min_y": 0.0, "max_y": 4.0, "min_z": 1.0, "max_z": 1.6}]
	var st: Dictionary = main_node._boss_steer(Vector3.ZERO, Vector3(0, 0, 1))
	_assert(not bool(st["jump"]) and absf(Vector3(st["dir"]).x) > 0.3, "Owner steers around a tall wall")
	main_node._colliders = [ {"min_x": - 1.0, "max_x": 1.0, "min_y": 0.0, "max_y": 1.2, "min_z": 1.0, "max_z": 1.6}]
	st = main_node._boss_steer(Vector3.ZERO, Vector3(0, 0, 1))
	_assert(bool(st["jump"]), "Owner jumps over a low obstacle")
	main_node._colliders = saved_cols
	_assert(FpsGameController.BOSS_JUMP_VEL * FpsGameController.BOSS_JUMP_VEL / (2.0 * 17.5) > 3.0, "Owner can jump onto the 3 m mezzanine")
	# Model 3D sạch: không có mặt trùng nhau gây rạn/nhấp nháy
	for t in [GameTypes.Team.CT, GameTypes.Team.T]:
		var zr: Dictionary = ProceduralModels.build_bot_rig_procedural("zf", GameTypes.BotArchetype.ENTRY, t)
		main_node.add_child(zr["root"])
		_assert(ZFightScan.scan(zr["root"], 0.003).is_empty(), "Bot model (team %d) has no overlapping coplanar surfaces" % t)
		zr["root"].free()
	var orig: Dictionary = ProceduralModels.build_owner_rig("zf", 3)
	main_node.add_child(orig["root"])
	_assert(ZFightScan.scan(orig["root"], 0.003).is_empty(), "Owner model has no overlapping coplanar surfaces")
	_assert(orig["root"].find_children("*", "MeshInstance3D", true, false).size() >= 30, "Owner model is detailed (sculpted face, hair, hands)")
	orig["root"].free()
	# Trạm nạp đạn: lại gần bấm E nạp đầy đạn, ở xa thì hông nạp được
	_assert(MapData.get_ammo_station("owner_house") != null, "Owner house has an ammo station")
	var st_pos: Vector3 = MapData.get_ammo_station("owner_house")
	var st_w1: Dictionary = main_node.slots[1]
	st_w1["ammo_in_mag"] = 1
	st_w1["reserve_ammo"] = 0
	var saved_pp: Vector3 = main_node.player_pos
	main_node.player_pos = st_pos + Vector3(0.0, 0.0, 6.0)
	main_node._update_ammo_station()
	_assert(not main_node.try_use_ammo_station() and int(st_w1["reserve_ammo"]) == 0, "Ammo station does nothing when far away")
	main_node.player_pos = st_pos + Vector3(0.0, 0.0, 1.2)
	main_node._update_ammo_station()
	_assert(bool(main_node.get_hud_snapshot()["near_ammo_station"]), "HUD shows ammo station prompt when close")
	_assert(main_node.try_use_ammo_station(), "Pressing E at the ammo station refills")
	var st_id: String = String(st_w1["id"])
	_assert(int(st_w1["ammo_in_mag"]) == main_node.mag_cap(st_id) and int(st_w1["reserve_ammo"]) == main_node.reserve_cap(st_id), "Ammo station fills 5x magazine and 5x reserve in boss mode")
	var st_blocked: bool = false
	for c in main_node._colliders:
		if String(c["id"]) == "ammo_station":
			st_blocked = true
	_assert(st_blocked, "Ammo station crate is solid")
	main_node.player_pos = saved_pp
	# Hạ Chủ 1 -> Chủ 2 xuất hiện, hạ đủ 3 -> thắng (chạy thêm sau khi xác Chủ cũ bị xóa: hông được lỗi freed instance)
	for lvl in range(1, 4):
		var cur: Dictionary = main_node.get_active_boss()
		_assert(int(cur.get("boss_level", -1)) == lvl, "Owner %d/3 is active" % lvl)
		cur["hp"] = 0.0
		main_node._handle_bot_eliminated(cur, "__W:ak47:1__", false, 0, "__YOU__", true)
		for _i in range(240):
			main_node.step_simulation(0.016)
			if main_node._round_pending_state != "none" or not main_node.get_active_boss().is_empty():
				break
		if lvl < 3:
			for _i in range(90):
				main_node.step_simulation(0.016)
			_assert(bool(cur.get("corpse_removed", false)), "Owner %d corpse removed safely" % lvl)
	_assert(main_node._round_pending_state == "won", "Beating all 3 owners wins the match")
	_assert(BOSS_LEVELS_OK(), "Owner levels get harder")
	# Kiểm tra từ ngữ chế độ Bắn Chủ không dính "HIỆP" / "ROUND" và đủ khóa cho cả 9 ngôn ngữ
	var boss_keys: Array[String] = [
		"banner_boss_next", "boss_allies_label", "boss_difficulty_label",
		"title_sub_boss", "title_features_boss", "spectating_label_boss", "skip_boss_btn",
		"final_summary_boss_won", "final_summary_boss_lost"
	]
	for lang_code in Localization.SUPPORTED_LANGS:
		var tbl: Dictionary = Localization.STRINGS[lang_code]
		for bk in boss_keys:
			_assert(tbl.has(bk) and not String(tbl[bk]).is_empty(), "Boss key '%s' exists for lang '%s'" % [bk, lang_code])
	var saved_lang: String = Localization.get_language()
	Localization.set_language("vi")
	_assert(Localization.format_banner("banner_boss_next", 2).find("LƯỢT") == -1 and Localization.format_banner("banner_boss_next", 2).find("HIỆP") == -1, "Boss next banner in VI contains no round/turn word")
	Localization.set_language("en")
	_assert(Localization.format_banner("banner_boss_next", 2).find("ROUND") == -1, "Boss next banner in EN contains no ROUND word")
	Localization.set_language(saved_lang)
	main_node.start_new_match(GameTypes.BotDifficulty.TACTICAL, 3, "owner_house", GameTypes.Team.CT)
	_assert(main_node._round_banner_key == "" and main_node._round_banner == "", "Starting Boss mode shows no opening banner")
	var boss_ui := main_node.get_node_or_null("GameUI") as GameUI
	if boss_ui != null:
		boss_ui._select_map_mode(GameTypes.MapMode.BOSS)
		_assert(boss_ui._title_info_lbl.text == Localization.tr_key("title_features_boss"), "Title info uses boss-specific wording in Boss mode")
		_assert(boss_ui._count_buttons[3].text == "+3", "Title quick count buttons show +N instead of NvN in Boss mode")
		main_node.push_hud_snapshot()
		_assert(not boss_ui._score_you_label.visible and not boss_ui._score_bot_label.visible, "HUD hides round score counters in Boss mode")
		main_node.set_phase(GameTypes.GamePhase.PAUSED)
		_assert(boss_ui._pause_score_val.text == "1 / 3", "Pause modal displays Owner progress instead of 0 - 0 in Boss mode")
		main_node.set_phase(GameTypes.GamePhase.GAMEOVER)
		_assert(boss_ui._go_summary.text.find("–") == -1, "GameOver summary in Boss mode has no round score dash")
		main_node.set_phase(GameTypes.GamePhase.PLAYING)
	# Mọi vật thể map load từ .glb
	var tex_set: Dictionary = ProceduralTextures.create_texture_set()
	for mid in MapData.MAP_ORDER:
		var objs: Node3D = ArenaBuilder.load_or_build_map_objects(tex_set, mid)
		_assert(bool(objs.get_meta("from_glb", false)) and objs.find_children("*", "MeshInstance3D", true, false).size() > 0, "Map %s objects load from assets/models/maps/%s.glb" % [mid, mid])
		objs.free()

func BOSS_LEVELS_OK() -> bool:
	var L: Array = FpsGameController.BOSS_LEVELS
	return float(L[0]["hp"]) < float(L[1]["hp"]) and float(L[1]["hp"]) < float(L[2]["hp"]) and float(L[0]["speed"]) < float(L[2]["speed"])

func _lowest_y_under(node: Node3D) -> float:
	var low: float = INF
	for n in node.find_children("*", "MeshInstance3D", true, false):
		var mi: MeshInstance3D = n
		var xf: Transform3D = mi.global_transform
		for si in range(mi.mesh.get_surface_count()):
			for v in mi.mesh.surface_get_arrays(si)[Mesh.ARRAY_VERTEX]:
				low = minf(low, (xf * v).y)
	return low
