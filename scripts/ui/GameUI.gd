class_name GameUI
extends CanvasLayer

## Complete bilingual (VI/EN) tactical UI layer with visual Weapon Icon Buy Menu cards

var game: FpsGameController
var selected_difficulty: GameTypes.BotDifficulty = GameTypes.BotDifficulty.TACTICAL
var selected_bot_count: int = 4
var selected_map_mode: GameTypes.MapMode = GameTypes.MapMode.BOMB
var selected_map_id: String = MapData.DEFAULT_MAP_ID
var selected_team: GameTypes.Team = GameTypes.Team.CT
var _cash_styled_team: int = -1
var buy_open: bool = false
var settings_open: bool = false
var joycon_editor_open: bool = false
var muted: bool = false
var _last_hud: Dictionary = {}
var _joycon_editor_backup_layout: Dictionary = {}
var _joycon_editor_return_settings: bool = false

var _font_regular: Font
var _font_bold: Font

# Top-level containers
var _title_root: Control
var _settings_root: Control
var _hud_root: Control
var _buy_root: Control
var _pause_root: Control
var _gameover_root: Control

# Title controls
var _title_scrim: ColorRect
var _title_margin: MarginContainer
var _title_sub_lbl: Label
var _title_mode_lbl: Label
var _title_map_lbl: Label
var _title_team_lbl: Label
var _title_diff_lbl: Label
var _title_cnt_lbl: Label
var _title_cnt_val_lbl: Label
var _title_lang_lbl: Label
var _title_touch_lbl: Label
var _title_deploy_btn: Button
var _title_settings_btn: Button
var _title_edit_joycon_btn: Button
var _title_info_lbl: Label
var _title_privacy_btn: Button
var _title_support_btn: Button
var _title_ad_privacy_btn: Button
var _title_meta_lbl: Label
var _title_hint_lbl: Label
var _mode_buttons: Dictionary = {}
var _map_buttons: Dictionary = {}
var _map_row: HBoxContainer
var _team_buttons: Dictionary = {}
var _diff_buttons: Dictionary = {}
var _count_buttons: Dictionary = {}
var _lang_buttons_title: Dictionary = {}
var _lang_buttons_pause: Dictionary = {}
var _lang_popup_root: Control
var _lang_popup_title_lbl: Label
var _lang_popup_buttons: Dictionary = {}
var _xhair_color_buttons: Array[Dictionary] = []
var _xhair_style_buttons: Array[Dictionary] = []
var _xhair_color_lbls: Array[Label] = []
var _xhair_style_lbls: Array[Label] = []
var _touch_buttons_title: Dictionary = {}
var _touch_buttons_pause: Dictionary = {}

# Settings controls (shared between Title Settings Modal & Pause Modal)
var _settings_margin: MarginContainer
var _settings_title_lbl: Label
var _settings_sens_lbl: Label
var _settings_sens_val: Label
var _settings_sens_slider: HSlider
var _settings_inv_y_lbl: Label
var _settings_inv_y_btn: Button
var _settings_inv_x_lbl: Label
var _settings_inv_x_btn: Button
var _settings_tracer_lbl: Label
var _settings_tracer_btn: Button
var _settings_edit_joycon_btn: Button
var _settings_close_btn: Button
var _settings_reset_btn: Button
var _settings_reset_confirm_row: Control
var _settings_reset_confirm_lbl: Label
var _settings_reset_yes_btn: Button
var _settings_reset_no_btn: Button

# Pre-match Mobile Joycon Layout Editor controls
var _joycon_editor_root: Control
var _joycon_editor_bar: PanelContainer
var _joycon_editor_title_lbl: Label
var _joycon_editor_hint_lbl: Label
var _joycon_editor_item_lbl: Label
var _joycon_editor_size_lbl: Label
var _joycon_editor_size_slider: HSlider
var _joycon_editor_size_val: Label
var _joycon_editor_alpha_lbl: Label
var _joycon_editor_alpha_slider: HSlider
var _joycon_editor_alpha_val: Label
var _joycon_editor_reset_btn: Button
var _joycon_editor_cancel_btn: Button
var _joycon_editor_save_btn: Button

var _pause_sens_lbl: Label
var _pause_sens_val: Label
var _pause_sens_slider: HSlider
var _pause_inv_y_lbl: Label
var _pause_inv_y_btn: Button
var _pause_inv_x_lbl: Label
var _pause_inv_x_btn: Button
var _syncing_sliders: bool = false

# HUD references
var _crosshair: CrosshairControl
var _touch_controls: TouchControls
var _radar_panel: PanelContainer
var _radar: RadarControl
var _radar_title_lbl: Label
var _bots_label: Label
var _top_center_box: VBoxContainer
var _score_panel: PanelContainer
var _score_you_tag: Label
var _score_you_label: Label
var _round_label: Label
var _score_bot_label: Label
var _score_bot_tag: Label
var _cash_btn: Button
var _banner_panel: PanelContainer
var _boss_panel: PanelContainer
var _boss_name_lbl: Label
var _boss_bar: ProgressBar
var _banner_label: Label
var _top_right_box: VBoxContainer
var _util_row: HBoxContainer
var _hud_buy_btn: Button
var _mute_btn: Button
var _hud_pause_btn: Button
var _killfeed_box: VBoxContainer
var _vit_panel: PanelContainer
var _hp_label: Label
var _hp_tag_label: Label
var _armor_label: Label
var _armor_tag_label: Label
var _active_weapon_panel: PanelContainer
var _active_weapon_icon: TextureRect
var _last_active_weapon_icon_id: String = ""
var _br_box: VBoxContainer
var _slots_row: HBoxContainer
var _ammo_panel: PanelContainer
var _slot_buttons: Dictionary = {}
var _weapon_name_label: Label
var _reload_bar: ProgressBar
var _ammo_label: Label
var _pointer_hint: PanelContainer
var _pointer_hint_lbl: Label
var _pickup_prompt_panel: PanelContainer
var _pickup_prompt_lbl: Label
var _bomb_timer_panel: PanelContainer
var _bomb_timer_lbl: Label
var _bomb_prompt_panel: PanelContainer
var _bomb_prompt_lbl: Label
var _bomb_progress_bar: ProgressBar
var _spectator_panel: PanelContainer
var _spectator_lbl: Label
var _spectator_skip_btn: Button
var _freeze_panel: PanelContainer
var _freeze_num_lbl: Label
var _freeze_sub_lbl: Label
var _kill_badge: KillBadgeControl

var _touch_mode: String = "auto"
var _touch_device_detected: bool = false
var _touch_active: bool = false

# UI performance caches (avoid per-tick StyleBox/Control allocation churn)
var _btn_style_cache: Dictionary = {}
var _killfeed_panel_style: StyleBoxFlat
var _killfeed_self_panel_style: StyleBoxFlat
var _slider_track_style: StyleBoxFlat
var _slider_fill_style: StyleBoxFlat
var _slider_fill_hi_style: StyleBoxFlat
var _slider_grabber_tex: ImageTexture
var _slider_grabber_hi_tex: ImageTexture
var _last_killfeed_version: int = -1
var _last_killfeed_lang: String = ""
var _slot_state_cache: Dictionary = {}
var _last_buy_key: String = ""
var _last_pickup_key: String = ""
var _last_hp_low: bool = false
var _last_kill_streak_event_id: int = 0
var _last_kill_round_num: int = -1

# Buy menu references
var _buy_margin: MarginContainer
var _buy_card: PanelContainer
var _buy_title_lbl: Label
var _buy_sub_lbl: Label
var _buy_cash_label: Label
var _buy_footer_lbl: Label
var _buy_ad_bonus_btn: Button
var _buy_done_btn: Button
var _buy_cards: Dictionary = {}
var _buy_armor_card: Dictionary = {}

# Pause & GameOver references
var _pause_margin: MarginContainer
var _pause_card: PanelContainer
var _gameover_margin: MarginContainer
var _pause_sub_lbl: Label
var _pause_title_lbl: Label
var _pause_lang_lbl: Label
var _pause_touch_lbl: Label
var _pause_score_title: Label
var _pause_kills_title: Label
var _pause_acc_title: Label
var _pause_score_val: Label
var _pause_kills_val: Label
var _pause_acc_val: Label
var _pause_resume_btn: Button
var _pause_restart_btn: Button
var _pause_menu_btn: Button
var _pause_privacy_btn: Button
var _pause_support_btn: Button
var _pause_ad_privacy_btn: Button

var _go_subtitle: Label
var _go_title: Label
var _go_summary: Label
var _go_kills_title: Label
var _go_hs_title: Label
var _go_acc_title: Label
var _go_dmg_title: Label
var _go_kills_val: Label
var _go_hs_val: Label
var _go_acc_val: Label
var _go_dmg_val: Label
var _go_ad_bonus_btn: Button
var _go_ad_claimed: bool = false
var _go_replay_btn: Button
var _go_menu_btn: Button

var _toast_panel: PanelContainer
var _toast_label: Label
var _toast_timer: float = 0.0

func _ready() -> void:
	Localization.ensure_loaded()
	_touch_mode = Localization.get_touch_mode()
	_touch_device_detected = TouchControls.detect_touch_device()
	_load_fonts()
	game = get_parent() as FpsGameController
	_build_title_screen()
	_build_settings_modal()
	_build_hud()
	_build_joycon_editor()
	_build_buy_menu()
	_build_pause_modal()
	_build_gameover_modal()
	_build_lang_popup()
	_build_toast()
	_wire_touch_controls()
	_update_touch_controls_state()
	_apply_localization()

	if get_viewport() != null and not get_viewport().size_changed.is_connected(_apply_hud_layout):
		get_viewport().size_changed.connect(_apply_hud_layout)

	var ad := _ad_manager()
	if ad != null and not ad.status_message.is_connected(_show_toast):
		ad.status_message.connect(_show_toast)

	if game != null:
		game.hud_updated.connect(_on_hud_updated)
		game.phase_changed.connect(_on_phase_changed)
		_on_phase_changed(game.phase)
		_on_hud_updated(game.get_hud_snapshot())

func _process(delta: float) -> void:
	if _toast_timer > 0.0:
		_toast_timer -= delta
		if _toast_timer <= 0.0 and _toast_panel != null:
			_toast_panel.visible = false

func _ad_manager() -> AdManagerNode:
	return get_node_or_null("/root/AdManager") as AdManagerNode

func _build_toast() -> void:
	_toast_panel = PanelContainer.new()
	_toast_panel.anchor_left = 0.5
	_toast_panel.anchor_right = 0.5
	_toast_panel.anchor_top = 0.0
	_toast_panel.anchor_bottom = 0.0
	_toast_panel.offset_left = -260
	_toast_panel.offset_right = 260
	_toast_panel.offset_top = 68
	_toast_panel.offset_bottom = 104
	_toast_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toast_panel.add_theme_stylebox_override("panel", _style_box(Color(0.036, 0.116, 0.182, 0.95), UiPalette.PRIMARY_HI, 0, 1, 16, 8))
	_toast_label = _make_label("", 13, UiPalette.LABEL, true)
	_toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast_panel.add_child(_toast_label)
	_toast_panel.visible = false
	add_child(_toast_panel)

func _show_toast(msg: String) -> void:
	if _toast_panel == null or _toast_label == null or msg.is_empty():
		return
	_toast_label.text = msg
	_toast_panel.visible = true
	_toast_timer = 2.8

func _open_privacy_policy() -> void:
	OS.shell_open(AppInfo.privacy_url())

func _open_support() -> void:
	OS.shell_open(AppInfo.support_url())

func _open_ad_privacy_options() -> void:
	var ad := _ad_manager()
	if ad != null:
		ad.show_privacy_options()

func _request_ad_bonus_cash() -> void:
	var ad := _ad_manager()
	if ad == null:
		_show_toast(Localization.tr_key("ad_not_ready"))
		return
	ad.show_rewarded("buy_bonus_cash", _on_ad_bonus_cash_reward)

func _on_ad_bonus_cash_reward(earned: bool) -> void:
	if not earned or game == null:
		return
	game.grant_ad_bonus_cash(1500)
	_show_toast(Localization.tr_key("ad_bonus_granted"))

func _request_next_match_ad_bonus() -> void:
	if _go_ad_claimed:
		return
	var ad := _ad_manager()
	if ad == null:
		_show_toast(Localization.tr_key("ad_not_ready"))
		return
	ad.show_rewarded("gameover_next_match_bonus", _on_next_match_ad_bonus_reward)

func _on_next_match_ad_bonus_reward(earned: bool) -> void:
	if not earned or game == null:
		return
	_go_ad_claimed = true
	game.queue_next_match_bonus_cash(1500)
	if _go_ad_bonus_btn != null:
		_go_ad_bonus_btn.disabled = true
		_go_ad_bonus_btn.text = Localization.tr_key("ad_next_match_claimed")
	_show_toast(Localization.tr_key("ad_next_match_granted"))

func _load_fonts() -> void:
	if ResourceLoader.exists("res://assets/fonts/ui_font.ttf"):
		_font_regular = load("res://assets/fonts/ui_font.ttf")
	if ResourceLoader.exists("res://assets/fonts/ui_font_bold.ttf"):
		_font_bold = load("res://assets/fonts/ui_font_bold.ttf")
	UiFonts.set_language(Localization.get_language())

func _apply_font(ctrl: Control, bold: bool = false) -> void:
	var f: Font = _font_bold if (bold and _font_bold != null) else _font_regular
	if f != null:
		ctrl.add_theme_font_override("font", f)

func _unhandled_input(event: InputEvent) -> void:
	if game == null:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var kc: Key = event.physical_keycode
		if game.phase == GameTypes.GamePhase.TITLE:
			if joycon_editor_open:
				if kc == KEY_ESCAPE:
					close_joycon_editor(false)
					get_viewport().set_input_as_handled()
				return
			if settings_open and kc == KEY_ESCAPE:
				_set_settings_open(false)
				get_viewport().set_input_as_handled()
				return
			if not settings_open and (kc == KEY_ENTER or kc == KEY_SPACE):
				_start_match()
				get_viewport().set_input_as_handled()
			return

		if kc == KEY_M:
			_toggle_mute()
			get_viewport().set_input_as_handled()
			return

		if game.phase == GameTypes.GamePhase.PLAYING:
			if kc == KEY_B:
				_set_buy_open(not buy_open)
				get_viewport().set_input_as_handled()
				return
			if kc == KEY_ESCAPE or kc == KEY_P:
				if buy_open:
					_set_buy_open(false)
				else:
					game.set_phase(GameTypes.GamePhase.PAUSED)
				get_viewport().set_input_as_handled()
				return
		elif game.phase == GameTypes.GamePhase.PAUSED:
			if kc == KEY_ESCAPE or kc == KEY_P:
				game.set_phase(GameTypes.GamePhase.PLAYING)
				get_viewport().set_input_as_handled()

func _style_box(bg: Color, border: Color, _radius: int = 0, border_w: int = 1, pad_h: int = 10, pad_v: int = 6) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(border_w)
	sb.set_corner_radius_all(0)
	sb.content_margin_left = pad_h
	sb.content_margin_right = pad_h
	sb.content_margin_top = pad_v
	sb.content_margin_bottom = pad_v
	return sb

func _trigger_ui_haptic(duration_ms: int = 12, amplitude: float = 0.25) -> void:
	if DisplayServer.get_name() == "headless":
		return
	if OS.has_feature("mobile") or OS.has_feature("ios") or OS.has_feature("android"):
		Input.vibrate_handheld(duration_ms, amplitude)

func _style_button(btn: Button, bg: Color, hover_bg: Color, border: Color, text_col: Color, bold: bool = true) -> void:
	_apply_font(btn, bold)
	var style_key: String = "%s_%s_%s" % [bg.to_html(true), hover_bg.to_html(true), border.to_html(true)]
	var pair: Dictionary
	if _btn_style_cache.has(style_key):
		pair = _btn_style_cache[style_key]
	else:
		pair = {
			"normal": _style_box(bg, border, 0, 1, 12, 7),
			"hover": _style_box(hover_bg, border.lightened(0.22), 0, 1, 12, 7),
			"pressed": _style_box(hover_bg.darkened(0.1), border, 0, 1, 12, 7),
			"disabled": _style_box(Color(0.036, 0.116, 0.182, 0.65), Color(0.082, 0.262, 0.410, 0.5), 0, 1, 12, 7),
		}
		_btn_style_cache[style_key] = pair
	btn.add_theme_stylebox_override("normal", pair["normal"])
	btn.add_theme_stylebox_override("hover", pair["hover"])
	btn.add_theme_stylebox_override("pressed", pair["pressed"])
	btn.add_theme_stylebox_override("disabled", pair["disabled"])
	btn.add_theme_stylebox_override("focus", pair["hover"])
	btn.add_theme_color_override("font_color", text_col)
	btn.add_theme_color_override("font_hover_color", text_col)
	btn.add_theme_color_override("font_pressed_color", text_col)
	btn.add_theme_color_override("font_disabled_color", UiPalette.TEXT_DIM)
	btn.focus_mode = Control.FOCUS_NONE
	if not btn.pressed.is_connected(_trigger_ui_haptic):
		btn.pressed.connect(_trigger_ui_haptic)

func _style_progress_bar(bar: ProgressBar, fill_col: Color, bg_col: Color = Color(0.029, 0.092, 0.144, 0.92), border_col: Color = Color(0.084, 0.269, 0.420, 0.75)) -> void:
	var bg_sb := _style_box(bg_col, border_col, 0, 1, 0, 0)
	var fill_sb := _style_box(fill_col, fill_col, 0, 0, 0, 0)
	bar.add_theme_stylebox_override("background", bg_sb)
	bar.add_theme_stylebox_override("fill", fill_sb)

func _make_rect_grabber_texture(w: int, h: int, fill_col: Color, border_col: Color) -> ImageTexture:
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	img.fill(fill_col)
	for x in range(w):
		img.set_pixel(x, 0, border_col)
		img.set_pixel(x, h - 1, border_col)
	for y in range(h):
		img.set_pixel(0, y, border_col)
		img.set_pixel(w - 1, y, border_col)
	return ImageTexture.create_from_image(img)

func _style_slider(slider: HSlider) -> void:
	if _slider_track_style == null:
		_slider_track_style = _style_box(Color(0.059, 0.189, 0.296, 0.95), Color(0.084, 0.269, 0.420, 0.75), 0, 1, 0, 4)
		_slider_fill_style = _style_box(UiPalette.PRIMARY, UiPalette.PRIMARY_HI, 0, 1, 0, 4)
		_slider_fill_hi_style = _style_box(UiPalette.PRIMARY_HI, UiPalette.ACCENT, 0, 1, 0, 4)
		_slider_grabber_tex = _make_rect_grabber_texture(10, 18, UiPalette.ACCENT, UiPalette.INK)
		_slider_grabber_hi_tex = _make_rect_grabber_texture(10, 18, UiPalette.ACCENT_PALE, UiPalette.PRIMARY_HI)
	slider.add_theme_stylebox_override("slider", _slider_track_style)
	slider.add_theme_stylebox_override("grabber_area", _slider_fill_style)
	slider.add_theme_stylebox_override("grabber_area_highlight", _slider_fill_hi_style)
	slider.add_theme_icon_override("grabber", _slider_grabber_tex)
	slider.add_theme_icon_override("grabber_highlight", _slider_grabber_hi_tex)
	slider.focus_mode = Control.FOCUS_NONE

func _make_label(text: String, size_px: int, col: Color, bold: bool = false) -> Label:
	var l := Label.new()
	l.text = text
	_apply_font(l, bold)
	l.add_theme_font_size_override("font_size", size_px)
	l.add_theme_color_override("font_color", col)
	return l

func set_language(lang: String) -> void:
	Localization.set_language(lang)
	UiFonts.set_language(Localization.get_language())
	_apply_localization()
	if not _last_hud.is_empty():
		_on_hud_updated(_last_hud)

func set_touch_mode(mode: String) -> void:
	if not (mode in ["auto", "on", "off"]):
		return
	_touch_mode = mode
	Localization.set_touch_mode(mode)
	_update_touch_controls_state()
	_refresh_title_buttons()
	_apply_localization()
	if not _last_hud.is_empty():
		_on_hud_updated(_last_hud)

func is_touch_controls_active() -> bool:
	return _touch_active

func _wire_touch_controls() -> void:
	if _touch_controls == null:
		return
	_touch_controls.set_fonts(_font_bold if _font_bold != null else _font_regular)
	var excluded: Array[Control] = []
	if _score_panel != null:
		excluded.append(_score_panel)
	if _util_row != null:
		excluded.append(_util_row)
	if _slots_row != null:
		excluded.append(_slots_row)
	_touch_controls.set_excluded_controls(excluded)
	_touch_controls.move_changed.connect(func(v: Vector2):
		if game != null:
			game.set_virtual_move(v)
	)
	_touch_controls.look_dragged.connect(func(delta_px: Vector2):
		if game != null:
			game.apply_virtual_look(delta_px)
	)
	_touch_controls.fire_changed.connect(func(pressed: bool):
		if game != null:
			game.set_virtual_fire(pressed)
	)
	_touch_controls.jump_pressed.connect(func():
		if game != null:
			game.trigger_virtual_jump()
	)
	_touch_controls.crouch_toggled.connect(func(active: bool):
		if game != null:
			game.set_virtual_crouch(active)
	)
	_touch_controls.reload_pressed.connect(func():
		if game != null:
			game.trigger_virtual_reload()
	)
	_touch_controls.scope_pressed.connect(func():
		if game != null:
			game.trigger_virtual_scope()
	)
	_touch_controls.grenade_pressed.connect(func(kind: String):
		if game != null:
			game.trigger_virtual_grenade(kind)
	)
	_touch_controls.grenade_charge_started.connect(func(kind: String):
		if game != null:
			game.start_grenade_charge(kind, "touch_" + kind)
	)
	_touch_controls.grenade_charge_released.connect(func(kind: String):
		if game != null:
			game.release_grenade_charge("touch_" + kind)
	)
	_touch_controls.pickup_pressed.connect(func():
		if game != null:
			game.trigger_virtual_pickup()
	)
	_touch_controls.bomb_hold_changed.connect(func(held: bool):
		if game != null:
			game.set_virtual_bomb_hold(held)
	)
	_touch_controls.touch_input_detected.connect(_on_touch_input_detected)
	_touch_controls.safe_insets_changed.connect(_apply_hud_layout)
	_touch_controls.edit_selection_changed.connect(_on_joycon_edit_selection_changed)
	if _joycon_editor_bar != null:
		var edit_excl: Array[Control] = [_joycon_editor_bar]
		_touch_controls.set_edit_excluded_controls(edit_excl)

func _on_touch_input_detected() -> void:
	if _touch_device_detected:
		return
	_touch_device_detected = true
	if _touch_mode == "auto":
		_update_touch_controls_state()
		_apply_localization()
		if not _last_hud.is_empty():
			_on_hud_updated(_last_hud)

func _update_touch_controls_state() -> void:
	var want_touch: bool = false
	if _touch_mode == "on":
		want_touch = true
	elif _touch_mode == "auto":
		want_touch = _touch_device_detected

	_touch_active = want_touch
	if game != null:
		game.set_touch_controls_enabled(want_touch)

	if _title_edit_joycon_btn != null:
		_title_edit_joycon_btn.visible = want_touch
	if _settings_edit_joycon_btn != null:
		_settings_edit_joycon_btn.visible = want_touch
	# Đảo trục chuột chỉ có ý nghĩa trên máy tính -> ẩn khi chơi cảm ứng
	for inv_lbl in [_settings_inv_y_lbl, _settings_inv_x_lbl, _pause_inv_y_lbl]:
		if inv_lbl != null:
			inv_lbl.get_parent().visible = not want_touch
	if not want_touch and joycon_editor_open:
		close_joycon_editor(false)

	var show_overlay: bool = (
		want_touch
		and not joycon_editor_open
		and game != null
		and game.phase == GameTypes.GamePhase.PLAYING
		and not buy_open
	)
	if _touch_controls != null:
		_touch_controls.set_controls_active(show_overlay)
	_apply_touch_button_sizing()
	_apply_hud_layout()

const TOUCH_BTN_FONT_SCALE: float = 1.35
const TOUCH_BTN_MIN_HEIGHT: float = 64.0
const TOUCH_BTN_MIN_WIDTH: float = 72.0

## Mobile: phóng to chữ và chiều cao mọi nút UI cho dễ bấm; PC trả lại kích thước gốc.
func _apply_touch_button_sizing(root: Node = self) -> void:
	for child in root.get_children():
		if child == _touch_controls:
			continue
		if child is Button:
			var btn: Button = child
			if not btn.has_meta("base_fs"):
				btn.set_meta("base_fs", btn.get_theme_font_size("font_size"))
				btn.set_meta("base_min_h", btn.custom_minimum_size.y)
				btn.set_meta("base_min_w", btn.custom_minimum_size.x)
			var base_fs: int = int(btn.get_meta("base_fs"))
			var base_h: float = float(btn.get_meta("base_min_h"))
			var base_w: float = float(btn.get_meta("base_min_w"))
			if _touch_active:
				var min_h: float = float(btn.get_meta("touch_min_h", TOUCH_BTN_MIN_HEIGHT))
				var fs_scale: float = float(btn.get_meta("touch_fs_scale", TOUCH_BTN_FONT_SCALE))
				btn.add_theme_font_size_override("font_size", int(round(base_fs * fs_scale)))
				btn.custom_minimum_size.y = maxf(base_h, min_h)
				btn.custom_minimum_size.x = maxf(base_w, TOUCH_BTN_MIN_WIDTH)
			else:
				btn.add_theme_font_size_override("font_size", base_fs)
				btn.custom_minimum_size.y = base_h
				btn.custom_minimum_size.x = base_w
		_apply_touch_button_sizing(child)

func _apply_hud_layout() -> void:
	if _vit_panel == null or _br_box == null or _radar_panel == null or _top_right_box == null:
		return
	var insets: Dictionary = _touch_controls.get_safe_insets() if _touch_controls != null else {"left": 0.0, "right": 0.0, "top": 0.0, "bottom": 0.0}
	var safe_l: float = float(insets["left"])
	var safe_r: float = float(insets["right"])
	var safe_t: float = float(insets["top"])
	var safe_b: float = float(insets["bottom"])

	# Extra breathing margin so HUD never hugs screen edges, Dynamic Island, notch, or Home Indicator
	var edge_x: float = 32.0 if _touch_active else 24.0
	var edge_t: float = 22.0
	var edge_b: float = 22.0

	# Safe Area for Title Screen (prevents Dynamic Island & Home Indicator overlap on iPhone landscape)
	if _title_margin != null:
		_title_margin.add_theme_constant_override("margin_left", int(round(maxf(52.0, safe_l + 32.0))))
		_title_margin.add_theme_constant_override("margin_right", int(round(maxf(52.0, safe_r + 32.0))))
		# Mobile: nút to hơn nên bớt lề trên/dưới cho màn hình chính vừa chiều cao
		var title_tb: float = 14.0 if _touch_active else 0.0
		_title_margin.add_theme_constant_override("margin_top", int(round(maxf(32.0 - title_tb, safe_t + 20.0 - title_tb))))
		_title_margin.add_theme_constant_override("margin_bottom", int(round(maxf(28.0 - title_tb, safe_b + 20.0 - title_tb))))

	# Safe Area for modal overlays (Settings, Buy Menu, Pause, Game Over)
	var modal_l: int = int(round(maxf(24.0, safe_l + 20.0)))
	var modal_r: int = int(round(maxf(24.0, safe_r + 20.0)))
	var modal_t: int = int(round(maxf(18.0, safe_t + 16.0)))
	var modal_b: int = int(round(maxf(18.0, safe_b + 18.0)))
	for m_cont in [_settings_margin, _buy_margin, _pause_margin, _gameover_margin]:
		if m_cont != null:
			m_cont.add_theme_constant_override("margin_left", modal_l)
			m_cont.add_theme_constant_override("margin_right", modal_r)
			m_cont.add_theme_constant_override("margin_top", modal_t)
			m_cont.add_theme_constant_override("margin_bottom", modal_b)

	_radar_panel.position = Vector2(edge_x + safe_l, edge_t + safe_t)
	if _top_center_box != null:
		_top_center_box.offset_top = edge_t + safe_t
	if _toast_panel != null:
		_toast_panel.offset_top = edge_t + 52.0 + safe_t
		_toast_panel.offset_bottom = edge_t + 88.0 + safe_t
	if _joycon_editor_bar != null:
		_joycon_editor_bar.offset_top = edge_t + safe_t
		_joycon_editor_bar.offset_bottom = edge_t + 100.0 + safe_t
	_top_right_box.offset_left = -(edge_x + 324.0) - safe_r
	_top_right_box.offset_right = -edge_x - safe_r
	_top_right_box.offset_top = edge_t + safe_t

	var beside_radar_x: float = edge_x + safe_l + _radar_panel.get_combined_minimum_size().x + 10.0
	if _touch_active:
		# Move HP/Armor under Radar (top-left) so bottom-left stays completely clear for the Joycon.
		_vit_panel.anchor_left = 0.0
		_vit_panel.anchor_right = 0.0
		_vit_panel.anchor_top = 0.0
		_vit_panel.anchor_bottom = 0.0
		_vit_panel.offset_left = edge_x + safe_l
		_vit_panel.offset_right = edge_x + 200.0 + safe_l
		_vit_panel.offset_top = edge_t + 172.0 + safe_t
		_vit_panel.offset_bottom = edge_t + 224.0 + safe_t

		# Icon súng + gợi ý nhặt súng nằm bên phải radar để cột trái hông đụng nút bong bóng.
		if _active_weapon_panel != null:
			_active_weapon_panel.anchor_left = 0.0
			_active_weapon_panel.anchor_right = 0.0
			_active_weapon_panel.anchor_top = 0.0
			_active_weapon_panel.anchor_bottom = 0.0
			_active_weapon_panel.offset_left = beside_radar_x
			_active_weapon_panel.offset_right = beside_radar_x + 130.0
			_active_weapon_panel.offset_top = edge_t + safe_t
			_active_weapon_panel.offset_bottom = edge_t + 52.0 + safe_t

		# Move weapon slots & ammo to bottom-center so bottom-right stays clear for Fire/Jump/Crouch/Reload.
		_br_box.anchor_left = 0.5
		_br_box.anchor_right = 0.5
		_br_box.anchor_top = 1.0
		_br_box.anchor_bottom = 1.0
		_br_box.offset_left = -215.0
		_br_box.offset_right = 215.0
		_br_box.offset_top = -(edge_b + 98.0) - safe_b
		_br_box.offset_bottom = -edge_b - safe_b
		if _slots_row != null:
			_slots_row.alignment = BoxContainer.ALIGNMENT_CENTER
			_slots_row.add_theme_constant_override("separation", 4)
		if _ammo_panel != null:
			_ammo_panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	else:
		# Desktop default HUD anchors
		_vit_panel.anchor_left = 0.0
		_vit_panel.anchor_right = 0.0
		_vit_panel.anchor_top = 1.0
		_vit_panel.anchor_bottom = 1.0
		_vit_panel.offset_left = edge_x + safe_l
		_vit_panel.offset_right = edge_x + 200.0 + safe_l
		_vit_panel.offset_top = -(edge_b + 56.0) - safe_b
		_vit_panel.offset_bottom = -edge_b - safe_b

		if _active_weapon_panel != null:
			_active_weapon_panel.anchor_left = 0.0
			_active_weapon_panel.anchor_right = 0.0
			_active_weapon_panel.anchor_top = 1.0
			_active_weapon_panel.anchor_bottom = 1.0
			_active_weapon_panel.offset_left = edge_x + safe_l
			_active_weapon_panel.offset_right = edge_x + 130.0 + safe_l
			_active_weapon_panel.offset_top = -(edge_b + 118.0) - safe_b
			_active_weapon_panel.offset_bottom = -(edge_b + 62.0) - safe_b

		_br_box.anchor_left = 1.0
		_br_box.anchor_right = 1.0
		_br_box.anchor_top = 1.0
		_br_box.anchor_bottom = 1.0
		_br_box.offset_left = -(edge_x + 444.0) - safe_r
		_br_box.offset_right = -edge_x - safe_r
		_br_box.offset_top = -(edge_b + 98.0) - safe_b
		_br_box.offset_bottom = -edge_b - safe_b
		if _slots_row != null:
			_slots_row.alignment = BoxContainer.ALIGNMENT_END
			_slots_row.add_theme_constant_override("separation", 6)
		if _ammo_panel != null:
			_ammo_panel.size_flags_horizontal = Control.SIZE_SHRINK_END

	for s in _slot_buttons.keys():
		var sb: Button = _slot_buttons[s]
		sb.custom_minimum_size = Vector2(0, 32) if _touch_active else Vector2.ZERO
		sb.add_theme_font_size_override("font_size", 10 if _touch_active else 11)

	if _pickup_prompt_panel != null:
		_pickup_prompt_panel.anchor_left = 0.0
		_pickup_prompt_panel.anchor_right = 0.0
		if _touch_active:
			_pickup_prompt_panel.anchor_top = 0.0
			_pickup_prompt_panel.anchor_bottom = 0.0
			_pickup_prompt_panel.offset_left = beside_radar_x
			_pickup_prompt_panel.offset_right = beside_radar_x + 190.0
			_pickup_prompt_panel.offset_top = edge_t + 58.0 + safe_t
			_pickup_prompt_panel.offset_bottom = edge_t + 82.0 + safe_t
		else:
			_pickup_prompt_panel.anchor_top = 1.0
			_pickup_prompt_panel.anchor_bottom = 1.0
			_pickup_prompt_panel.offset_left = edge_x + safe_l
			_pickup_prompt_panel.offset_right = edge_x + 200.0 + safe_l
			_pickup_prompt_panel.offset_top = -(edge_b + 146.0) - safe_b
			_pickup_prompt_panel.offset_bottom = -(edge_b + 122.0) - safe_b
	if _bomb_prompt_panel != null:
		_bomb_prompt_panel.offset_top = (-(edge_b + 212.0) - safe_b) if _touch_active else (-(edge_b + 176.0) - safe_b)
		_bomb_prompt_panel.offset_bottom = (-(edge_b + 158.0) - safe_b) if _touch_active else (-(edge_b + 124.0) - safe_b)
	if _spectator_panel != null:
		_spectator_panel.offset_top = -(edge_b + 62.0) - safe_b
		_spectator_panel.offset_bottom = -(edge_b + 12.0) - safe_b
	if _kill_badge != null:
		_kill_badge.offset_top = (-(edge_b + 210.0) - safe_b) if _touch_active else (-(edge_b + 138.0) - safe_b)
		_kill_badge.offset_bottom = (-(edge_b + 102.0) - safe_b) if _touch_active else (-(edge_b + 30.0) - safe_b)

func _set_settings_open(open_state: bool) -> void:
	settings_open = open_state
	_set_reset_confirm_visible(false)
	if _settings_root != null:
		_settings_root.visible = open_state

func open_joycon_editor(from_settings: bool = false) -> bool:
	# Strictly available only in mobile/touch mode and before entering a match (TITLE phase).
	if not _touch_active or _touch_controls == null:
		return false
	if game != null and game.phase != GameTypes.GamePhase.TITLE:
		return false
	_joycon_editor_return_settings = from_settings
	_joycon_editor_backup_layout = _touch_controls.get_custom_layout()
	joycon_editor_open = true
	if _title_root != null:
		_title_root.visible = false
	if _settings_root != null:
		_settings_root.visible = false
	if _joycon_editor_root != null:
		_joycon_editor_root.visible = true
	_touch_controls.set_edit_mode(true)
	_apply_hud_layout()
	return true

func close_joycon_editor(save_changes: bool) -> void:
	if not joycon_editor_open:
		return
	joycon_editor_open = false
	if _touch_controls != null:
		if save_changes:
			Localization.set_touch_layout(_touch_controls.get_custom_layout())
		else:
			_touch_controls.load_custom_layout(_joycon_editor_backup_layout)
		_touch_controls.set_edit_mode(false)
	if _joycon_editor_root != null:
		_joycon_editor_root.visible = false
	var on_title: bool = (game == null or game.phase == GameTypes.GamePhase.TITLE)
	if _title_root != null:
		_title_root.visible = on_title
	if _settings_root != null:
		settings_open = _joycon_editor_return_settings and on_title
		_settings_root.visible = settings_open
	_joycon_editor_return_settings = false
	if save_changes:
		_show_toast(Localization.tr_key("joycon_saved_toast"))

func _on_joycon_edit_selection_changed(control_id: String, scale_val: float, alpha_val: float) -> void:
	if _joycon_editor_item_lbl != null:
		_joycon_editor_item_lbl.text = Localization.tr_key("joycon_item_" + control_id)
	_syncing_sliders = true
	if _joycon_editor_size_slider != null:
		_joycon_editor_size_slider.value = scale_val
	if _joycon_editor_size_val != null:
		_joycon_editor_size_val.text = "%d%%" % int(round(scale_val * 100.0))
	if _joycon_editor_alpha_slider != null:
		_joycon_editor_alpha_slider.value = alpha_val
	if _joycon_editor_alpha_val != null:
		_joycon_editor_alpha_val.text = "%d%%" % int(round(alpha_val * 100.0))
	_syncing_sliders = false

func _set_camera_sensitivity_ui(val: float) -> void:
	Localization.set_camera_sensitivity(val)
	_sync_settings_controls()

func _toggle_invert_mouse_y() -> void:
	Localization.set_invert_mouse_y(not Localization.get_invert_mouse_y())
	_sync_settings_controls()

func _toggle_invert_mouse_x() -> void:
	Localization.set_invert_mouse_x(not Localization.get_invert_mouse_x())
	_sync_settings_controls()

func _toggle_tracers() -> void:
	Localization.set_show_tracers(not Localization.get_show_tracers())
	_sync_settings_controls()

func _set_reset_confirm_visible(want: bool) -> void:
	if _settings_reset_confirm_row != null:
		_settings_reset_confirm_row.visible = want
	if _settings_reset_btn != null:
		_settings_reset_btn.visible = not want

func _confirm_reset_settings() -> void:
	Localization.reset_settings()
	if _touch_controls != null:
		_touch_controls.reset_custom_layout()
	_set_reset_confirm_visible(false)
	_sync_settings_controls()
	_refresh_title_buttons()
	_show_toast(Localization.tr_key("settings_reset_toast"))

func _sync_settings_controls() -> void:
	var sens: float = Localization.get_camera_sensitivity()
	var inv_y: bool = Localization.get_invert_mouse_y()
	var inv_x: bool = Localization.get_invert_mouse_x()
	var sens_str: String = "%.2fx" % sens
	var on_str: String = Localization.tr_key("state_on")
	var off_str: String = Localization.tr_key("state_off")
	_syncing_sliders = true
	if _settings_sens_slider != null:
		_settings_sens_slider.value = sens
	if _settings_sens_val != null:
		_settings_sens_val.text = sens_str
	if _pause_sens_slider != null:
		_pause_sens_slider.value = sens
	if _pause_sens_val != null:
		_pause_sens_val.text = sens_str
	_syncing_sliders = false
	for btn_y in [_settings_inv_y_btn, _pause_inv_y_btn]:
		if btn_y != null:
			btn_y.text = on_str if inv_y else off_str
			if inv_y:
				_style_button(btn_y, UiPalette.PRIMARY, UiPalette.PRIMARY_HI, UiPalette.ACCENT, UiPalette.INK)
			else:
				_style_button(btn_y, UiPalette.BTN_BG, UiPalette.BTN_HOVER, UiPalette.BORDER, UiPalette.TEXT_BODY)
	if _settings_tracer_btn != null:
		var tr_on: bool = Localization.get_show_tracers()
		_settings_tracer_btn.text = on_str if tr_on else off_str
		if tr_on:
			_style_button(_settings_tracer_btn, UiPalette.PRIMARY, UiPalette.PRIMARY_HI, UiPalette.ACCENT, UiPalette.INK)
		else:
			_style_button(_settings_tracer_btn, UiPalette.BTN_BG, UiPalette.BTN_HOVER, UiPalette.BORDER, UiPalette.TEXT_BODY)
	for btn_x in [_settings_inv_x_btn, _pause_inv_x_btn]:
		if btn_x != null:
			btn_x.text = on_str if inv_x else off_str
			if inv_x:
				_style_button(btn_x, UiPalette.PRIMARY, UiPalette.PRIMARY_HI, UiPalette.ACCENT, UiPalette.INK)
			else:
				_style_button(btn_x, UiPalette.BTN_BG, UiPalette.BTN_HOVER, UiPalette.BORDER, UiPalette.TEXT_BODY)

func _select_map_mode(mode: GameTypes.MapMode) -> void:
	selected_map_mode = mode
	var maps_in_mode: Array[Dictionary] = MapData.get_maps_by_mode(mode)
	var keep_current: bool = false
	for m in maps_in_mode:
		if String(m["id"]) == selected_map_id:
			keep_current = true
			break
	if not keep_current and not maps_in_mode.is_empty():
		selected_map_id = String(maps_in_mode[0]["id"])
		if game != null:
			game.select_map(selected_map_id)
	_rebuild_map_picker_buttons()
	_refresh_title_buttons()

func _select_map(map_id: String) -> void:
	selected_map_id = map_id
	var m: Dictionary = MapData.get_map(map_id)
	selected_map_mode = m["mode"]
	if game != null:
		game.select_map(map_id)
	_refresh_title_buttons()

func _select_team(team: GameTypes.Team) -> void:
	selected_team = team
	Localization.currency_team = team
	if game != null:
		game.set_player_team(team)
	_refresh_title_buttons()

func _rebuild_map_picker_buttons() -> void:
	if _map_row == null:
		return
	for child in _map_row.get_children():
		child.queue_free()
	_map_buttons.clear()
	var maps_in_mode: Array[Dictionary] = MapData.get_maps_by_mode(selected_map_mode)
	for m in maps_in_mode:
		var mid: String = String(m["id"])
		var btn := Button.new()
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.add_theme_font_size_override("font_size", 12)
		btn.pressed.connect(func(): _select_map(mid))
		_map_row.add_child(btn)
		_map_buttons[mid] = btn
	_apply_touch_button_sizing(_map_row)

func _build_title_screen() -> void:
	_title_root = Control.new()
	_title_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_title_root)

	_title_scrim = ColorRect.new()
	_title_scrim.color = Color(UiPalette.BRAND_DEEP.darkened(0.55), 0.78)
	_title_scrim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_title_root.add_child(_title_scrim)

	_title_margin = MarginContainer.new()
	_title_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_title_margin.add_theme_constant_override("margin_left", 48)
	_title_margin.add_theme_constant_override("margin_top", 24)
	_title_margin.add_theme_constant_override("margin_right", 48)
	_title_margin.add_theme_constant_override("margin_bottom", 20)
	_title_root.add_child(_title_margin)

	var outer := VBoxContainer.new()
	outer.alignment = BoxContainer.ALIGNMENT_CENTER
	outer.add_theme_constant_override("separation", 8)
	_title_margin.add_child(outer)

	var header_box := VBoxContainer.new()
	header_box.add_theme_constant_override("separation", 4)
	outer.add_child(header_box)

	var title_lbl := _make_label(AppInfo.game_name(), 40, UiPalette.WHITE, true)
	title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	header_box.add_child(title_lbl)

	var accent_bar := ColorRect.new()
	accent_bar.color = UiPalette.PRIMARY
	accent_bar.custom_minimum_size = Vector2(210, 4)
	accent_bar.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	header_box.add_child(accent_bar)

	_title_sub_lbl = _make_label("", 12, UiPalette.TEXT_SOFT)
	_title_sub_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	header_box.add_child(_title_sub_lbl)

	var setup_panel := PanelContainer.new()
	setup_panel.custom_minimum_size.x = 640
	setup_panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	setup_panel.add_theme_stylebox_override("panel", _style_box(Color(0.036, 0.116, 0.182, 0.92), Color(0.949, 0.420, 0.165, 0.35), 0, 1, 16, 12))
	outer.add_child(setup_panel)

	var setup_v := VBoxContainer.new()
	setup_v.add_theme_constant_override("separation", 8)
	setup_panel.add_child(setup_v)

	# 1. Map Mode row (Bomb Defusal / Team Battle)
	var mode_row := HBoxContainer.new()
	mode_row.add_theme_constant_override("separation", 8)
	setup_v.add_child(mode_row)
	_title_mode_lbl = _make_label("", 12, UiPalette.LABEL, true)
	_title_mode_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mode_row.add_child(_title_mode_lbl)
	for m_val in [GameTypes.MapMode.BOMB, GameTypes.MapMode.TEAM_BATTLE, GameTypes.MapMode.BOSS]:
		var mbtn := Button.new()
		mbtn.add_theme_font_size_override("font_size", 12)
		var mv: GameTypes.MapMode = m_val
		mbtn.pressed.connect(func(): _select_map_mode(mv))
		mode_row.add_child(mbtn)
		_mode_buttons[mv] = mbtn

	# 2. Map selector row (3 maps per category)
	var map_box := VBoxContainer.new()
	map_box.add_theme_constant_override("separation", 4)
	setup_v.add_child(map_box)
	_title_map_lbl = _make_label("", 12, UiPalette.LABEL, true)
	map_box.add_child(_title_map_lbl)
	_map_row = HBoxContainer.new()
	_map_row.add_theme_constant_override("separation", 6)
	map_box.add_child(_map_row)
	_rebuild_map_picker_buttons()

	# 3. Faction selector row (Police CT / Robbers T)
	var team_row := HBoxContainer.new()
	team_row.add_theme_constant_override("separation", 8)
	setup_v.add_child(team_row)
	_title_team_lbl = _make_label("", 12, UiPalette.LABEL, true)
	_title_team_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	team_row.add_child(_title_team_lbl)
	for t_val in [GameTypes.Team.CT, GameTypes.Team.T]:
		var tbtn := Button.new()
		tbtn.add_theme_font_size_override("font_size", 12)
		var tv: GameTypes.Team = t_val
		tbtn.pressed.connect(func(): _select_team(tv))
		team_row.add_child(tbtn)
		_team_buttons[tv] = tbtn

	# 4. Bot difficulty row
	var diff_row := HBoxContainer.new()
	diff_row.add_theme_constant_override("separation", 6)
	setup_v.add_child(diff_row)
	_title_diff_lbl = _make_label("", 12, UiPalette.LABEL, true)
	_title_diff_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	diff_row.add_child(_title_diff_lbl)
	for d_val in [GameTypes.BotDifficulty.RECRUIT, GameTypes.BotDifficulty.TACTICAL, GameTypes.BotDifficulty.ELITE]:
		var btn := Button.new()
		btn.add_theme_font_size_override("font_size", 12)
		var dv: GameTypes.BotDifficulty = d_val
		btn.pressed.connect(func():
			selected_difficulty = dv
			_refresh_title_buttons()
		)
		diff_row.add_child(btn)
		_diff_buttons[dv] = btn

	# 5. Balanced Team Size row (1v1 .. 10v10 with -/+ and quick presets)
	var cnt_row := HBoxContainer.new()
	cnt_row.add_theme_constant_override("separation", 6)
	setup_v.add_child(cnt_row)
	_title_cnt_lbl = _make_label("", 12, UiPalette.LABEL, true)
	_title_cnt_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cnt_row.add_child(_title_cnt_lbl)

	var minus_btn := Button.new()
	minus_btn.text = "-"
	minus_btn.custom_minimum_size = Vector2(30, 0)
	_style_button(minus_btn, UiPalette.BTN_BG, UiPalette.BTN_HOVER, UiPalette.BORDER, UiPalette.TEXT)
	minus_btn.pressed.connect(func():
		selected_bot_count = clampi(selected_bot_count - 1, 1, FpsGameController.MAX_TEAM_SIZE)
		_refresh_title_buttons()
	)
	cnt_row.add_child(minus_btn)

	_title_cnt_val_lbl = _make_label("4 v 4", 13, Color("#34d399"), true)
	_title_cnt_val_lbl.custom_minimum_size = Vector2(54, 0)
	_title_cnt_val_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cnt_row.add_child(_title_cnt_val_lbl)

	var plus_btn := Button.new()
	plus_btn.text = "+"
	plus_btn.custom_minimum_size = Vector2(30, 0)
	_style_button(plus_btn, UiPalette.BTN_BG, UiPalette.BTN_HOVER, UiPalette.BORDER, UiPalette.TEXT)
	plus_btn.pressed.connect(func():
		selected_bot_count = clampi(selected_bot_count + 1, 1, FpsGameController.MAX_TEAM_SIZE)
		_refresh_title_buttons()
	)
	cnt_row.add_child(plus_btn)

	for cnt in [3, 5, 8, 10]:
		var btn := Button.new()
		btn.add_theme_font_size_override("font_size", 11)
		var c_val: int = cnt
		btn.pressed.connect(func():
			selected_bot_count = c_val
			_refresh_title_buttons()
		)
		cnt_row.add_child(btn)
		_count_buttons[c_val] = btn

	# Primary action buttons row: DEPLOY MATCH + SETTINGS
	var action_row := HBoxContainer.new()
	action_row.alignment = BoxContainer.ALIGNMENT_CENTER
	action_row.add_theme_constant_override("separation", 10)
	outer.add_child(action_row)

	_title_deploy_btn = Button.new()
	_title_deploy_btn.custom_minimum_size = Vector2(260, 46)
	_title_deploy_btn.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_title_deploy_btn.add_theme_font_size_override("font_size", 16)
	_style_button(_title_deploy_btn, UiPalette.PRIMARY, UiPalette.PRIMARY_HI, UiPalette.ACCENT, UiPalette.INK)
	_title_deploy_btn.pressed.connect(_start_match)
	action_row.add_child(_title_deploy_btn)

	_title_settings_btn = Button.new()
	_title_settings_btn.custom_minimum_size = Vector2(140, 46)
	_title_settings_btn.add_theme_font_size_override("font_size", 14)
	_style_button(_title_settings_btn, UiPalette.BTN_BG, UiPalette.BTN_HOVER, UiPalette.BORDER_HI, UiPalette.LABEL)
	_title_settings_btn.pressed.connect(func(): _set_settings_open(true))
	action_row.add_child(_title_settings_btn)

	_title_edit_joycon_btn = Button.new()
	_title_edit_joycon_btn.custom_minimum_size = Vector2(144, 46)
	_title_edit_joycon_btn.add_theme_font_size_override("font_size", 13)
	_style_button(_title_edit_joycon_btn, Color(0.06, 0.24, 0.34, 0.95), Color(0.08, 0.34, 0.46, 0.98), Color("#38bdf8"), Color("#e0f2fe"))
	_title_edit_joycon_btn.pressed.connect(func(): open_joycon_editor(false))
	_title_edit_joycon_btn.visible = false
	action_row.add_child(_title_edit_joycon_btn)

	_title_info_lbl = _make_label("", 12, UiPalette.TEXT_BODY)
	_title_info_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	outer.add_child(_title_info_lbl)

	var legal_row := HBoxContainer.new()
	legal_row.alignment = BoxContainer.ALIGNMENT_CENTER
	legal_row.add_theme_constant_override("separation", 8)
	outer.add_child(legal_row)

	_title_privacy_btn = Button.new()
	_title_privacy_btn.add_theme_font_size_override("font_size", 11)
	_style_button(_title_privacy_btn, UiPalette.BTN_BG, UiPalette.BTN_HOVER, UiPalette.BORDER, UiPalette.TEXT_BODY, false)
	_title_privacy_btn.pressed.connect(_open_privacy_policy)
	legal_row.add_child(_title_privacy_btn)

	_title_support_btn = Button.new()
	_title_support_btn.add_theme_font_size_override("font_size", 11)
	_style_button(_title_support_btn, UiPalette.BTN_BG, UiPalette.BTN_HOVER, UiPalette.BORDER, UiPalette.TEXT_BODY, false)
	_title_support_btn.pressed.connect(_open_support)
	legal_row.add_child(_title_support_btn)

	_title_ad_privacy_btn = Button.new()
	_title_ad_privacy_btn.add_theme_font_size_override("font_size", 11)
	_style_button(_title_ad_privacy_btn, UiPalette.BTN_BG, UiPalette.BTN_HOVER, UiPalette.BORDER, UiPalette.LABEL, false)
	_title_ad_privacy_btn.pressed.connect(_open_ad_privacy_options)
	_title_ad_privacy_btn.visible = false
	legal_row.add_child(_title_ad_privacy_btn)

	_title_meta_lbl = _make_label("v%s · %s" % [AppInfo.version(), AppInfo.developer()], 11, UiPalette.TEXT_MUTED)
	legal_row.add_child(_title_meta_lbl)

	_title_hint_lbl = _make_label("", 12, UiPalette.TEXT_LIGHT)
	_title_hint_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title_hint_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	outer.add_child(_title_hint_lbl)

	# Giữ toàn bộ màn hình chính (kể cả Privacy/Support và dòng gợi ý dưới cùng) vừa khít chiều cao 720px trên iPhone
	for tb in _mode_buttons.values():
		tb.set_meta("touch_min_h", 50.0)
	for tb in _map_buttons.values():
		tb.set_meta("touch_min_h", 50.0)
	for tb in _team_buttons.values():
		tb.set_meta("touch_min_h", 50.0)
	for tb in _diff_buttons.values():
		tb.set_meta("touch_min_h", 50.0)
	for tb in _count_buttons.values():
		tb.set_meta("touch_min_h", 50.0)
	minus_btn.set_meta("touch_min_h", 50.0)
	plus_btn.set_meta("touch_min_h", 50.0)
	for tb in [_title_deploy_btn, _title_settings_btn, _title_edit_joycon_btn]:
		tb.set_meta("touch_min_h", 54.0)
	for tb in [_title_privacy_btn, _title_support_btn, _title_ad_privacy_btn]:
		tb.set_meta("touch_min_h", 40.0)
		tb.set_meta("touch_fs_scale", 1.15)

func _build_settings_modal() -> void:
	_settings_root = ColorRect.new()
	_settings_root.color = Color(0.021, 0.068, 0.106, 0.82)
	_settings_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_settings_root.visible = false
	add_child(_settings_root)

	_settings_margin = MarginContainer.new()
	_settings_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_settings_margin.add_theme_constant_override("margin_left", 16)
	_settings_margin.add_theme_constant_override("margin_right", 16)
	_settings_margin.add_theme_constant_override("margin_top", 12)
	_settings_margin.add_theme_constant_override("margin_bottom", 12)
	_settings_root.add_child(_settings_margin)

	var center := CenterContainer.new()
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_settings_margin.add_child(center)

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(490, 0)
	card.add_theme_stylebox_override("panel", _style_box(Color(0.036, 0.116, 0.182, 0.97), Color(0.949, 0.420, 0.165, 0.5), 0, 1, 22, 18))
	center.add_child(card)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	card.add_child(v)

	_settings_title_lbl = _make_label("", 20, UiPalette.TEXT, true)
	v.add_child(_settings_title_lbl)

	# Language row
	var lang_row := HBoxContainer.new()
	lang_row.add_theme_constant_override("separation", 8)
	v.add_child(lang_row)
	_title_lang_lbl = _make_label("", 12, UiPalette.LABEL, true)
	_title_lang_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lang_row.add_child(_title_lang_lbl)
	var lang_pick_btn := Button.new()
	lang_pick_btn.custom_minimum_size = Vector2(150, 0)
	lang_pick_btn.pressed.connect(_open_lang_popup)
	lang_row.add_child(lang_pick_btn)
	_lang_buttons_title["picker"] = lang_pick_btn

	_build_crosshair_rows(v)

	# Touch Joycon row
	var touch_row := HBoxContainer.new()
	touch_row.add_theme_constant_override("separation", 6)
	v.add_child(touch_row)
	_title_touch_lbl = _make_label("", 12, UiPalette.LABEL, true)
	_title_touch_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	touch_row.add_child(_title_touch_lbl)
	for m in ["auto", "on", "off"]:
		var tbtn := Button.new()
		var mode_val: String = m
		tbtn.pressed.connect(func(): set_touch_mode(mode_val))
		touch_row.add_child(tbtn)
		_touch_buttons_title[mode_val] = tbtn

	# Camera Sensitivity Slider row
	var sens_row := HBoxContainer.new()
	sens_row.add_theme_constant_override("separation", 10)
	v.add_child(sens_row)
	_settings_sens_lbl = _make_label("", 12, UiPalette.LABEL, true)
	_settings_sens_lbl.custom_minimum_size = Vector2(155, 0)
	sens_row.add_child(_settings_sens_lbl)
	_settings_sens_slider = HSlider.new()
	_settings_sens_slider.min_value = 0.25
	_settings_sens_slider.max_value = 3.0
	_settings_sens_slider.step = 0.05
	_settings_sens_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_style_slider(_settings_sens_slider)
	_settings_sens_slider.value_changed.connect(func(val: float):
		if not _syncing_sliders:
			_set_camera_sensitivity_ui(val)
	)
	sens_row.add_child(_settings_sens_slider)
	_settings_sens_val = _make_label("1.00x", 12, Color("#34d399"), true)
	_settings_sens_val.custom_minimum_size = Vector2(48, 0)
	_settings_sens_val.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	sens_row.add_child(_settings_sens_val)

	# Invert Mouse Y row
	var inv_y_row := HBoxContainer.new()
	inv_y_row.add_theme_constant_override("separation", 8)
	v.add_child(inv_y_row)
	_settings_inv_y_lbl = _make_label("", 12, UiPalette.LABEL, true)
	_settings_inv_y_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	inv_y_row.add_child(_settings_inv_y_lbl)
	_settings_inv_y_btn = Button.new()
	_settings_inv_y_btn.custom_minimum_size = Vector2(88, 0)
	_settings_inv_y_btn.pressed.connect(_toggle_invert_mouse_y)
	inv_y_row.add_child(_settings_inv_y_btn)

	# Invert Mouse X row
	var inv_x_row := HBoxContainer.new()
	inv_x_row.add_theme_constant_override("separation", 8)
	v.add_child(inv_x_row)
	_settings_inv_x_lbl = _make_label("", 12, UiPalette.LABEL, true)
	_settings_inv_x_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	inv_x_row.add_child(_settings_inv_x_lbl)
	_settings_inv_x_btn = Button.new()
	_settings_inv_x_btn.custom_minimum_size = Vector2(88, 0)
	_settings_inv_x_btn.pressed.connect(_toggle_invert_mouse_x)
	inv_x_row.add_child(_settings_inv_x_btn)

	var tracer_row := HBoxContainer.new()
	tracer_row.add_theme_constant_override("separation", 8)
	v.add_child(tracer_row)
	_settings_tracer_lbl = _make_label("", 12, UiPalette.LABEL, true)
	_settings_tracer_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tracer_row.add_child(_settings_tracer_lbl)
	_settings_tracer_btn = Button.new()
	_settings_tracer_btn.custom_minimum_size = Vector2(88, 0)
	_settings_tracer_btn.pressed.connect(_toggle_tracers)
	tracer_row.add_child(_settings_tracer_btn)

	_settings_edit_joycon_btn = Button.new()
	_settings_edit_joycon_btn.custom_minimum_size.y = 38
	_style_button(_settings_edit_joycon_btn, Color(0.06, 0.24, 0.34, 0.95), Color(0.08, 0.34, 0.46, 0.98), Color("#38bdf8"), Color("#e0f2fe"))
	_settings_edit_joycon_btn.pressed.connect(func(): open_joycon_editor(true))
	_settings_edit_joycon_btn.visible = false
	v.add_child(_settings_edit_joycon_btn)

	_settings_reset_btn = Button.new()
	_settings_reset_btn.custom_minimum_size.y = 38
	_style_button(_settings_reset_btn, UiPalette.BTN_BG, UiPalette.BTN_HOVER, UiPalette.BORDER_HI, UiPalette.LABEL)
	_settings_reset_btn.pressed.connect(func(): _set_reset_confirm_visible(true))
	v.add_child(_settings_reset_btn)

	var confirm_box := VBoxContainer.new()
	confirm_box.add_theme_constant_override("separation", 6)
	confirm_box.visible = false
	v.add_child(confirm_box)
	_settings_reset_confirm_row = confirm_box
	_settings_reset_confirm_lbl = _make_label("", 13, UiPalette.TEXT, true)
	_settings_reset_confirm_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_settings_reset_confirm_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	confirm_box.add_child(_settings_reset_confirm_lbl)
	var confirm_btns := HBoxContainer.new()
	confirm_btns.add_theme_constant_override("separation", 8)
	confirm_box.add_child(confirm_btns)
	_settings_reset_no_btn = Button.new()
	_settings_reset_no_btn.custom_minimum_size.y = 38
	_settings_reset_no_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_style_button(_settings_reset_no_btn, UiPalette.BTN_BG, UiPalette.BTN_HOVER, UiPalette.BORDER, UiPalette.TEXT_BODY)
	_settings_reset_no_btn.pressed.connect(func(): _set_reset_confirm_visible(false))
	confirm_btns.add_child(_settings_reset_no_btn)
	_settings_reset_yes_btn = Button.new()
	_settings_reset_yes_btn.custom_minimum_size.y = 38
	_settings_reset_yes_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_style_button(_settings_reset_yes_btn, UiPalette.PRIMARY, UiPalette.PRIMARY_HI, UiPalette.ACCENT, UiPalette.INK)
	_settings_reset_yes_btn.pressed.connect(_confirm_reset_settings)
	confirm_btns.add_child(_settings_reset_yes_btn)

	_settings_close_btn = Button.new()
	_settings_close_btn.custom_minimum_size.y = 40
	_style_button(_settings_close_btn, UiPalette.PRIMARY, UiPalette.PRIMARY_HI, UiPalette.ACCENT, UiPalette.INK)
	_settings_close_btn.pressed.connect(func(): _set_settings_open(false))
	v.add_child(_settings_close_btn)

func _build_crosshair_rows(parent: VBoxContainer) -> void:
	var color_row := HBoxContainer.new()
	color_row.add_theme_constant_override("separation", 6)
	parent.add_child(color_row)
	var color_lbl := _make_label("", 12, UiPalette.LABEL, true)
	color_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	color_row.add_child(color_lbl)
	_xhair_color_lbls.append(color_lbl)
	var color_group: Dictionary = {}
	for c in ["green", "red", "yellow"]:
		var cbtn := Button.new()
		cbtn.custom_minimum_size = Vector2(72, 0)
		var c_val: String = c
		cbtn.pressed.connect(func():
			Localization.set_crosshair_color(c_val)
			_refresh_title_buttons()
		)
		color_row.add_child(cbtn)
		color_group[c_val] = cbtn
	_xhair_color_buttons.append(color_group)

	var style_row := HBoxContainer.new()
	style_row.add_theme_constant_override("separation", 6)
	parent.add_child(style_row)
	var style_lbl := _make_label("", 12, UiPalette.LABEL, true)
	style_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	style_row.add_child(style_lbl)
	_xhair_style_lbls.append(style_lbl)
	var style_group: Dictionary = {}
	for st in Localization.CROSSHAIR_STYLES:
		var sbtn := Button.new()
		sbtn.custom_minimum_size = Vector2(90, 0)
		var s_val: String = st
		sbtn.pressed.connect(func():
			Localization.set_crosshair_style(s_val)
			_refresh_title_buttons()
		)
		style_row.add_child(sbtn)
		style_group[s_val] = sbtn
	_xhair_style_buttons.append(style_group)

func _build_lang_popup() -> void:
	_lang_popup_root = ColorRect.new()
	(_lang_popup_root as ColorRect).color = Color(UiPalette.INK, 0.82)
	_lang_popup_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_lang_popup_root.visible = false
	_lang_popup_root.gui_input.connect(func(ev: InputEvent):
		if ev is InputEventMouseButton and ev.pressed:
			_lang_popup_root.visible = false
	)
	add_child(_lang_popup_root)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_lang_popup_root.add_child(center)

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(300, 0)
	card.add_theme_stylebox_override("panel", _style_box(Color(0.036, 0.116, 0.182, 0.97), UiPalette.ACCENT, 0, 1, 18, 14))
	center.add_child(card)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	card.add_child(v)
	_lang_popup_title_lbl = _make_label("", 16, UiPalette.TEXT, true)
	_lang_popup_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(_lang_popup_title_lbl)
	for code in Localization.SUPPORTED_LANGS:
		var btn := Button.new()
		btn.custom_minimum_size.y = 38
		btn.text = Localization.native_name(code)
		var c_val: String = code
		btn.pressed.connect(func():
			_lang_popup_root.visible = false
			set_language(c_val)
		)
		v.add_child(btn)
		_lang_popup_buttons[c_val] = btn

func _open_lang_popup() -> void:
	if _lang_popup_root == null:
		return
	_refresh_title_buttons()
	_lang_popup_root.visible = true
	_lang_popup_root.move_to_front()

func _refresh_title_buttons() -> void:
	var lang: String = Localization.get_language()
	for btn in _lang_buttons_title.values() + _lang_buttons_pause.values():
		btn.text = Localization.native_name(lang) + "  ▼"
		_style_button(btn, UiPalette.BTN_BG, UiPalette.BTN_HOVER, UiPalette.ACCENT, UiPalette.LABEL)
	for code in _lang_popup_buttons.keys():
		var btn: Button = _lang_popup_buttons[code]
		if code == lang:
			_style_button(btn, UiPalette.PRIMARY, UiPalette.PRIMARY_HI, UiPalette.ACCENT, UiPalette.INK)
		else:
			_style_button(btn, UiPalette.BTN_BG, UiPalette.BTN_HOVER, UiPalette.BORDER, UiPalette.TEXT_BODY)
	if _lang_popup_title_lbl != null:
		_lang_popup_title_lbl.text = Localization.tr_key("choose_language_title")
	var xc: String = Localization.get_crosshair_color()
	var xs: String = Localization.get_crosshair_style()
	for l in _xhair_color_lbls:
		l.text = Localization.tr_key("crosshair_color_label")
	for l in _xhair_style_lbls:
		l.text = Localization.tr_key("crosshair_style_label")
	for group in _xhair_color_buttons:
		for code in group.keys():
			var btn: Button = group[code]
			btn.text = Localization.tr_key("xhair_" + code)
			var swatch: Color = Localization.CROSSHAIR_COLORS[code]
			if code == xc:
				_style_button(btn, swatch.darkened(0.35), swatch.darkened(0.2), swatch, UiPalette.WHITE)
			else:
				_style_button(btn, UiPalette.BTN_BG, UiPalette.BTN_HOVER, swatch.darkened(0.3), swatch)
	for group in _xhair_style_buttons:
		for code in group.keys():
			var btn: Button = group[code]
			btn.text = Localization.tr_key("xhair_" + code)
			if code == xs:
				_style_button(btn, UiPalette.PRIMARY, UiPalette.PRIMARY_HI, UiPalette.ACCENT, UiPalette.INK)
			else:
				_style_button(btn, UiPalette.BTN_BG, UiPalette.BTN_HOVER, UiPalette.BORDER, UiPalette.TEXT_BODY)
	for mv in _mode_buttons.keys():
		var btn: Button = _mode_buttons[mv]
		btn.text = Localization.map_mode_label(mv)
		if mv == selected_map_mode:
			_style_button(btn, UiPalette.PRIMARY, UiPalette.PRIMARY_HI, UiPalette.ACCENT, UiPalette.INK)
		else:
			_style_button(btn, UiPalette.BTN_BG, UiPalette.BTN_HOVER, UiPalette.BORDER, UiPalette.TEXT_BODY)
	for mid in _map_buttons.keys():
		var btn: Button = _map_buttons[mid]
		var m_spec: Dictionary = MapData.get_map(mid)
		btn.text = Localization.tr_key(String(m_spec["name_key"]))
		if mid == selected_map_id:
			_style_button(btn, UiPalette.PRIMARY, UiPalette.PRIMARY_HI, UiPalette.ACCENT, UiPalette.INK)
		else:
			_style_button(btn, UiPalette.BTN_BG, UiPalette.BTN_HOVER, UiPalette.BORDER, UiPalette.TEXT_BODY)
	for tv in _team_buttons.keys():
		var btn: Button = _team_buttons[tv]
		btn.text = Localization.team_label(tv)
		if tv == selected_team:
			if tv == GameTypes.Team.CT:
				_style_button(btn, Color("#1d4ed8"), Color("#2563eb"), Color("#60a5fa"), Color("#eff6ff"))
			else:
				_style_button(btn, Color("#b91c1c"), Color("#dc2626"), Color("#f87171"), Color("#fef2f2"))
		else:
			_style_button(btn, UiPalette.BTN_BG, UiPalette.BTN_HOVER, UiPalette.BORDER, UiPalette.TEXT_BODY)
	for d in _diff_buttons.keys():
		var btn: Button = _diff_buttons[d]
		btn.text = Localization.difficulty_label(d)
		if d == selected_difficulty:
			_style_button(btn, UiPalette.PRIMARY, UiPalette.PRIMARY_HI, UiPalette.ACCENT, UiPalette.INK)
		else:
			_style_button(btn, UiPalette.BTN_BG, UiPalette.BTN_HOVER, UiPalette.BORDER, UiPalette.TEXT_BODY)
	var is_boss_sel: bool = (selected_map_mode == GameTypes.MapMode.BOSS)
	if _title_sub_lbl != null:
		_title_sub_lbl.text = Localization.tr_key("title_sub_boss" if is_boss_sel else "title_sub")
	if _title_diff_lbl != null:
		_title_diff_lbl.text = Localization.tr_key("boss_difficulty_label" if is_boss_sel else "bot_ai_tier")
	if _title_cnt_lbl != null:
		_title_cnt_lbl.text = Localization.tr_key("boss_allies_label" if is_boss_sel else "hostile_squad")
	if _title_info_lbl != null:
		_title_info_lbl.text = Localization.tr_key("title_features_boss" if is_boss_sel else "title_features")
	if _title_cnt_val_lbl != null:
		if is_boss_sel:
			_title_cnt_val_lbl.text = Localization.tr_key("squad_boss_fmt") % selected_bot_count
		else:
			_title_cnt_val_lbl.text = Localization.tr_key("squad_size_fmt") % [selected_bot_count, selected_bot_count]
	for c in _count_buttons.keys():
		var btn: Button = _count_buttons[c]
		btn.text = ("+%d" % c) if is_boss_sel else ("%dv%d" % [c, c])
		if c == selected_bot_count:
			_style_button(btn, UiPalette.PRIMARY, UiPalette.PRIMARY_HI, UiPalette.ACCENT, UiPalette.INK)
		else:
			_style_button(btn, UiPalette.BTN_BG, UiPalette.BTN_HOVER, UiPalette.BORDER, UiPalette.TEXT_BODY)
	var touch_label_keys: Dictionary = {
		"auto": "touch_mode_auto",
		"on": "touch_mode_on",
		"off": "touch_mode_off",
	}
	for m in _touch_buttons_title.keys():
		var btn: Button = _touch_buttons_title[m]
		btn.text = Localization.tr_key(String(touch_label_keys[m]))
		if m == _touch_mode:
			_style_button(btn, UiPalette.PRIMARY, UiPalette.PRIMARY_HI, UiPalette.ACCENT, UiPalette.INK)
		else:
			_style_button(btn, UiPalette.BTN_BG, UiPalette.BTN_HOVER, UiPalette.BORDER, UiPalette.TEXT_BODY)
	for m in _touch_buttons_pause.keys():
		var btn: Button = _touch_buttons_pause[m]
		btn.text = Localization.tr_key(String(touch_label_keys[m]))
		if m == _touch_mode:
			_style_button(btn, UiPalette.PRIMARY, UiPalette.PRIMARY_HI, UiPalette.ACCENT, UiPalette.INK)
		else:
			_style_button(btn, UiPalette.BTN_BG, UiPalette.BTN_HOVER, UiPalette.BORDER, UiPalette.TEXT_BODY)
	_sync_settings_controls()

func _build_hud() -> void:
	# Lớp tâm ngắm/ống ngắm nằm dưới nút cảm ứng để lúc ngắm vẫn thấy và bấm được nút.
	_crosshair = CrosshairControl.new()
	add_child(_crosshair)

	_touch_controls = TouchControls.new()
	add_child(_touch_controls)

	_hud_root = Control.new()
	_hud_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_hud_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_hud_root)

	# TOP-LEFT: Radar
	_radar_panel = PanelContainer.new()
	_radar_panel.position = Vector2(16, 16)
	_radar_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_radar_panel.add_theme_stylebox_override("panel", _style_box(Color(0.033, 0.104, 0.163, 0.85), Color(0.949, 0.420, 0.165, 0.4), 0, 1, 6, 6))
	_hud_root.add_child(_radar_panel)

	var radar_v := VBoxContainer.new()
	radar_v.add_theme_constant_override("separation", 4)
	_radar_panel.add_child(radar_v)
	_radar = RadarControl.new()
	radar_v.add_child(_radar)
	var radar_foot := HBoxContainer.new()
	radar_v.add_child(radar_foot)
	_radar_title_lbl = _make_label("", 10, UiPalette.LABEL, true)
	_radar_title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	radar_foot.add_child(_radar_title_lbl)
	_bots_label = _make_label("", 10, UiPalette.LABEL, true)
	radar_foot.add_child(_bots_label)

	# TOP-CENTER: Score Strip + Round Banner
	_top_center_box = VBoxContainer.new()
	_top_center_box.anchor_left = 0.5
	_top_center_box.anchor_right = 0.5
	_top_center_box.offset_left = -250
	_top_center_box.offset_right = 250
	_top_center_box.offset_top = 16
	_top_center_box.alignment = BoxContainer.ALIGNMENT_CENTER
	_top_center_box.add_theme_constant_override("separation", 8)
	_top_center_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hud_root.add_child(_top_center_box)

	_score_panel = PanelContainer.new()
	_score_panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_score_panel.add_theme_stylebox_override("panel", _style_box(Color(0.033, 0.104, 0.163, 0.88), Color(0.949, 0.420, 0.165, 0.4), 0, 1, 16, 6))
	_top_center_box.add_child(_score_panel)

	var score_h := HBoxContainer.new()
	score_h.add_theme_constant_override("separation", 14)
	_score_panel.add_child(score_h)
	_score_you_tag = _make_label("", 12, Color("#34d399"), true)
	score_h.add_child(_score_you_tag)
	_score_you_label = _make_label("0", 22, UiPalette.TEXT, true)
	score_h.add_child(_score_you_label)
	_round_label = _make_label("", 13, UiPalette.ACCENT, true)
	score_h.add_child(_round_label)
	_score_bot_label = _make_label("0", 22, UiPalette.TEXT, true)
	score_h.add_child(_score_bot_label)
	_score_bot_tag = _make_label("", 12, Color("#fb7185"), true)
	score_h.add_child(_score_bot_tag)
	_cash_btn = Button.new()
	_cash_btn.text = "%s [B]" % Localization.money(2000)
	_style_button(_cash_btn, UiPalette.BTN_BG, UiPalette.BTN_HOVER, Color("#34d399"), Color("#34d399"))
	_cash_btn.pressed.connect(func(): _set_buy_open(true))
	score_h.add_child(_cash_btn)

	# Thanh máu Chủ (chỉ hiện ở chế độ Bắn Chủ)
	_boss_panel = PanelContainer.new()
	_boss_panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_boss_panel.add_theme_stylebox_override("panel", _style_box(Color(0.16, 0.05, 0.05, 0.88), Color("#ef4444"), 0, 1, 12, 5))
	var boss_v := VBoxContainer.new()
	boss_v.add_theme_constant_override("separation", 3)
	_boss_panel.add_child(boss_v)
	_boss_name_lbl = _make_label("", 12, Color("#fecaca"), true)
	_boss_name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	boss_v.add_child(_boss_name_lbl)
	_boss_bar = ProgressBar.new()
	_boss_bar.custom_minimum_size = Vector2(320, 14)
	_boss_bar.show_percentage = false
	_boss_bar.add_theme_stylebox_override("background", _style_box(Color(0.1, 0.02, 0.02, 0.9), Color(0, 0, 0, 0), 0, 0, 0, 0))
	_boss_bar.add_theme_stylebox_override("fill", _style_box(Color("#ef4444"), Color(0, 0, 0, 0), 0, 0, 0, 0))
	boss_v.add_child(_boss_bar)
	_boss_panel.visible = false
	_top_center_box.add_child(_boss_panel)

	_banner_panel = PanelContainer.new()
	_banner_panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_banner_panel.add_theme_stylebox_override("panel", _style_box(Color(0.033, 0.104, 0.163, 0.92), Color(1.000, 0.831, 0.231, 0.65), 0, 1, 18, 6))
	_banner_label = _make_label("", 13, UiPalette.LABEL, true)
	_banner_panel.add_child(_banner_label)
	_banner_panel.visible = false
	_top_center_box.add_child(_banner_panel)

	_bomb_timer_panel = PanelContainer.new()
	_bomb_timer_panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_bomb_timer_panel.add_theme_stylebox_override("panel", _style_box(Color(0.28, 0.04, 0.04, 0.94), Color("#ef4444"), 0, 1, 14, 5))
	_bomb_timer_lbl = _make_label("", 13, Color("#fecaca"), true)
	_bomb_timer_panel.add_child(_bomb_timer_lbl)
	_bomb_timer_panel.visible = false
	_top_center_box.add_child(_bomb_timer_panel)

	# TOP-RIGHT: Utility buttons + Killfeed
	_top_right_box = VBoxContainer.new()
	_top_right_box.anchor_left = 1.0
	_top_right_box.anchor_right = 1.0
	_top_right_box.offset_left = -340
	_top_right_box.offset_right = -16
	_top_right_box.offset_top = 16
	_top_right_box.add_theme_constant_override("separation", 8)
	_top_right_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hud_root.add_child(_top_right_box)

	_util_row = HBoxContainer.new()
	_util_row.alignment = BoxContainer.ALIGNMENT_END
	_util_row.add_theme_constant_override("separation", 6)
	_top_right_box.add_child(_util_row)

	_hud_buy_btn = Button.new()
	_style_button(_hud_buy_btn, Color(0.033, 0.104, 0.163, 0.88), UiPalette.BTN_HOVER, Color(0.949, 0.420, 0.165, 0.4), UiPalette.LABEL)
	_hud_buy_btn.pressed.connect(func(): _set_buy_open(true))
	_util_row.add_child(_hud_buy_btn)

	_mute_btn = Button.new()
	_style_button(_mute_btn, Color(0.033, 0.104, 0.163, 0.88), UiPalette.BTN_HOVER, Color(0.949, 0.420, 0.165, 0.4), UiPalette.LABEL)
	_mute_btn.pressed.connect(_toggle_mute)
	_util_row.add_child(_mute_btn)

	_hud_pause_btn = Button.new()
	_style_button(_hud_pause_btn, Color(0.033, 0.104, 0.163, 0.88), UiPalette.BTN_HOVER, Color(0.949, 0.420, 0.165, 0.4), UiPalette.LABEL)
	_hud_pause_btn.pressed.connect(func(): game.set_phase(GameTypes.GamePhase.PAUSED))
	_util_row.add_child(_hud_pause_btn)

	_killfeed_box = VBoxContainer.new()
	_killfeed_box.alignment = BoxContainer.ALIGNMENT_BEGIN
	_killfeed_box.add_theme_constant_override("separation", 4)
	_killfeed_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_top_right_box.add_child(_killfeed_box)

	# BOTTOM-LEFT: Active Weapon Icon Card (above HP & Armor)
	_active_weapon_panel = PanelContainer.new()
	_active_weapon_panel.name = "ActiveWeaponIconPanel"
	_active_weapon_panel.anchor_left = 0.0
	_active_weapon_panel.anchor_right = 0.0
	_active_weapon_panel.anchor_top = 1.0
	_active_weapon_panel.anchor_bottom = 1.0
	_active_weapon_panel.offset_left = 16
	_active_weapon_panel.offset_right = 146
	_active_weapon_panel.offset_top = -134
	_active_weapon_panel.offset_bottom = -78
	_active_weapon_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_active_weapon_panel.add_theme_stylebox_override("panel", _style_box(Color(0.033, 0.104, 0.163, 0.86), Color(0.949, 0.420, 0.165, 0.42), 0, 1, 10, 5))
	_hud_root.add_child(_active_weapon_panel)

	var aw_h := HBoxContainer.new()
	aw_h.add_theme_constant_override("separation", 8)
	aw_h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_active_weapon_panel.add_child(aw_h)

	_active_weapon_icon = TextureRect.new()
	_active_weapon_icon.custom_minimum_size = Vector2(106, 40)
	_active_weapon_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_active_weapon_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_active_weapon_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	aw_h.add_child(_active_weapon_icon)

	# BOTTOM-LEFT: HP & Armor
	_vit_panel = PanelContainer.new()
	_vit_panel.anchor_top = 1.0
	_vit_panel.anchor_bottom = 1.0
	_vit_panel.offset_left = 16
	_vit_panel.offset_top = -72
	_vit_panel.offset_bottom = -16
	_vit_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_vit_panel.add_theme_stylebox_override("panel", _style_box(Color(0.033, 0.104, 0.163, 0.88), Color(0.949, 0.420, 0.165, 0.4), 0, 1, 16, 8))
	_hud_root.add_child(_vit_panel)

	var vit_h := HBoxContainer.new()
	vit_h.add_theme_constant_override("separation", 12)
	_vit_panel.add_child(vit_h)
	_hp_label = _make_label("100", 28, UiPalette.TEXT, true)
	vit_h.add_child(_hp_label)
	_hp_tag_label = _make_label("", 12, UiPalette.TEXT_MUTED, true)
	vit_h.add_child(_hp_tag_label)
	var sep := VSeparator.new()
	vit_h.add_child(sep)
	_armor_label = _make_label("100", 24, Color("#7dd3fc"), true)
	vit_h.add_child(_armor_label)
	_armor_tag_label = _make_label("", 12, UiPalette.TEXT_MUTED, true)
	vit_h.add_child(_armor_tag_label)

	# BOTTOM-RIGHT: Slots & Ammo
	_br_box = VBoxContainer.new()
	_br_box.anchor_left = 1.0
	_br_box.anchor_right = 1.0
	_br_box.anchor_top = 1.0
	_br_box.anchor_bottom = 1.0
	_br_box.offset_left = -460
	_br_box.offset_right = -16
	_br_box.offset_top = -114
	_br_box.offset_bottom = -16
	_br_box.alignment = BoxContainer.ALIGNMENT_END
	_br_box.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_br_box.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_br_box.add_theme_constant_override("separation", 6)
	_br_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hud_root.add_child(_br_box)

	_slots_row = HBoxContainer.new()
	_slots_row.alignment = BoxContainer.ALIGNMENT_END
	_slots_row.add_theme_constant_override("separation", 6)
	_br_box.add_child(_slots_row)
	for s in [1, 2, 3, 4, 5]:
		var sb := Button.new()
		sb.text = "[%d]" % s
		sb.add_theme_font_size_override("font_size", 11)
		_style_button(sb, Color(0.033, 0.104, 0.163, 0.85), UiPalette.BTN_HOVER, UiPalette.BORDER, UiPalette.TEXT_BODY)
		var slot_idx: int = s
		sb.pressed.connect(func(): game.select_slot(slot_idx))
		_slots_row.add_child(sb)
		_slot_buttons[s] = sb

	_ammo_panel = PanelContainer.new()
	_ammo_panel.size_flags_horizontal = Control.SIZE_SHRINK_END
	_ammo_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ammo_panel.add_theme_stylebox_override("panel", _style_box(Color(0.033, 0.104, 0.163, 0.88), Color(0.949, 0.420, 0.165, 0.4), 0, 1, 16, 8))
	_br_box.add_child(_ammo_panel)

	var ammo_h := HBoxContainer.new()
	ammo_h.add_theme_constant_override("separation", 16)
	_ammo_panel.add_child(ammo_h)

	var w_info := VBoxContainer.new()
	w_info.alignment = BoxContainer.ALIGNMENT_CENTER
	ammo_h.add_child(w_info)
	_weapon_name_label = _make_label(Localization.weapon_display_name("m4a1s"), 13, UiPalette.ACCENT_SOFT, true)
	w_info.add_child(_weapon_name_label)
	_reload_bar = ProgressBar.new()
	_reload_bar.min_value = 0.0
	_reload_bar.max_value = 100.0
	_reload_bar.show_percentage = false
	_reload_bar.custom_minimum_size = Vector2(110, 6)
	_style_progress_bar(_reload_bar, UiPalette.ACCENT, Color(0.029, 0.092, 0.144, 0.92), Color(0.949, 0.420, 0.165, 0.55))
	_reload_bar.visible = false
	w_info.add_child(_reload_bar)

	_ammo_label = _make_label("20 / 80", 26, UiPalette.TEXT, true)
	ammo_h.add_child(_ammo_label)

	# BOTTOM-CENTER: Pointer lock hint
	_pointer_hint = PanelContainer.new()
	_pointer_hint.anchor_left = 0.5
	_pointer_hint.anchor_right = 0.5
	_pointer_hint.anchor_top = 1.0
	_pointer_hint.anchor_bottom = 1.0
	_pointer_hint.offset_left = -260
	_pointer_hint.offset_right = 260
	_pointer_hint.offset_top = -44
	_pointer_hint.offset_bottom = -16
	_pointer_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pointer_hint.add_theme_stylebox_override("panel", _style_box(Color(0.033, 0.104, 0.163, 0.82), UiPalette.BORDER, 0, 1, 12, 4))
	_pointer_hint_lbl = _make_label("", 11, UiPalette.TEXT_BODY)
	_pointer_hint_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_pointer_hint.add_child(_pointer_hint_lbl)
	_hud_root.add_child(_pointer_hint)

	# BOTTOM-LEFT (compact badge): Nearby dropped weapon swap prompt
	_pickup_prompt_panel = PanelContainer.new()
	_pickup_prompt_panel.anchor_left = 0.0
	_pickup_prompt_panel.anchor_right = 0.0
	_pickup_prompt_panel.anchor_top = 1.0
	_pickup_prompt_panel.anchor_bottom = 1.0
	_pickup_prompt_panel.offset_left = 16
	_pickup_prompt_panel.offset_right = 216
	_pickup_prompt_panel.offset_top = -162
	_pickup_prompt_panel.offset_bottom = -138
	_pickup_prompt_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pickup_prompt_panel.add_theme_stylebox_override("panel", _style_box(Color(0.05, 0.14, 0.10, 0.88), Color("#34d399"), 0, 1, 8, 3))
	_pickup_prompt_lbl = _make_label("", 10, Color("#d1fae5"), true)
	_pickup_prompt_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_pickup_prompt_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_pickup_prompt_panel.add_child(_pickup_prompt_lbl)
	_pickup_prompt_panel.visible = false
	_hud_root.add_child(_pickup_prompt_panel)

	# BOTTOM-CENTER: Bomb Plant/Defuse Prompt & Progress Bar
	_bomb_prompt_panel = PanelContainer.new()
	_bomb_prompt_panel.anchor_left = 0.5
	_bomb_prompt_panel.anchor_right = 0.5
	_bomb_prompt_panel.anchor_top = 1.0
	_bomb_prompt_panel.anchor_bottom = 1.0
	_bomb_prompt_panel.offset_left = -180
	_bomb_prompt_panel.offset_right = 180
	_bomb_prompt_panel.offset_top = -192
	_bomb_prompt_panel.offset_bottom = -140
	_bomb_prompt_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bomb_prompt_panel.add_theme_stylebox_override("panel", _style_box(Color(0.18, 0.05, 0.04, 0.92), Color("#f87171"), 0, 1, 14, 6))
	var bomb_pv := VBoxContainer.new()
	bomb_pv.add_theme_constant_override("separation", 4)
	_bomb_prompt_lbl = _make_label("", 13, Color("#fecaca"), true)
	_bomb_prompt_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bomb_pv.add_child(_bomb_prompt_lbl)
	_bomb_progress_bar = ProgressBar.new()
	_bomb_progress_bar.min_value = 0.0
	_bomb_progress_bar.max_value = 100.0
	_bomb_progress_bar.show_percentage = false
	_bomb_progress_bar.custom_minimum_size = Vector2(220, 8)
	_style_progress_bar(_bomb_progress_bar, Color("#ef4444"), Color(0.10, 0.03, 0.03, 0.94), Color("#f87171"))
	_bomb_progress_bar.visible = false
	bomb_pv.add_child(_bomb_progress_bar)
	_bomb_prompt_panel.add_child(bomb_pv)
	_bomb_prompt_panel.visible = false
	_hud_root.add_child(_bomb_prompt_panel)

	# BOTTOM-CENTER: Spectator bar when player died while allies are still fighting
	_spectator_panel = PanelContainer.new()
	_spectator_panel.anchor_left = 0.5
	_spectator_panel.anchor_right = 0.5
	_spectator_panel.anchor_top = 1.0
	_spectator_panel.anchor_bottom = 1.0
	_spectator_panel.offset_left = -260
	_spectator_panel.offset_right = 260
	_spectator_panel.offset_top = -78
	_spectator_panel.offset_bottom = -28
	_spectator_panel.add_theme_stylebox_override("panel", _style_box(Color(0.06, 0.09, 0.14, 0.92), Color("#38bdf8"), 0, 1, 14, 6))
	var spec_h := HBoxContainer.new()
	spec_h.add_theme_constant_override("separation", 12)
	spec_h.alignment = BoxContainer.ALIGNMENT_CENTER
	_spectator_lbl = _make_label("", 13, Color("#e0f2fe"), true)
	spec_h.add_child(_spectator_lbl)
	_spectator_skip_btn = Button.new()
	_spectator_skip_btn.add_theme_font_size_override("font_size", 12)
	_style_button(_spectator_skip_btn, UiPalette.PRIMARY, UiPalette.PRIMARY_HI, UiPalette.ACCENT, UiPalette.INK)
	_spectator_skip_btn.pressed.connect(func():
		if game != null:
			game.skip_spectator_round()
	)
	spec_h.add_child(_spectator_skip_btn)
	_spectator_panel.add_child(spec_h)
	_spectator_panel.visible = false
	_hud_root.add_child(_spectator_panel)

	# CENTER-TOP: 3-Second Round Start Freeze Countdown & "LET'S GO!" Callout (sharp 0px, number-only)
	_freeze_panel = PanelContainer.new()
	_freeze_panel.name = "FreezeCountdownPanel"
	_freeze_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_freeze_panel.anchor_left = 0.5
	_freeze_panel.anchor_right = 0.5
	_freeze_panel.anchor_top = 0.30
	_freeze_panel.anchor_bottom = 0.30
	_freeze_panel.offset_left = -130
	_freeze_panel.offset_right = 130
	_freeze_panel.offset_top = -42
	_freeze_panel.offset_bottom = 42
	_freeze_panel.add_theme_stylebox_override("panel", _style_box(Color(0.033, 0.104, 0.163, 0.88), Color(1.000, 0.831, 0.231, 0.85), 0, 2, 18, 8))
	var fz_v := VBoxContainer.new()
	fz_v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fz_v.alignment = BoxContainer.ALIGNMENT_CENTER
	fz_v.add_theme_constant_override("separation", 0)
	_freeze_num_lbl = _make_label("3", 44, Color("#fde047"), true)
	_freeze_num_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_freeze_num_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fz_v.add_child(_freeze_num_lbl)
	_freeze_sub_lbl = _make_label("", 12, UiPalette.TEXT_LIGHT, true)
	_freeze_sub_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_freeze_sub_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_freeze_sub_lbl.visible = false
	fz_v.add_child(_freeze_sub_lbl)
	_freeze_panel.add_child(fz_v)
	_freeze_panel.visible = false
	_hud_root.add_child(_freeze_panel)

	# BOTTOM-CENTER: 5-Point Star Kill Mark & Multi-Kill Badge
	_kill_badge = KillBadgeControl.new()
	_kill_badge.name = "KillBadge"
	_kill_badge.anchor_left = 0.5
	_kill_badge.anchor_right = 0.5
	_kill_badge.anchor_top = 1.0
	_kill_badge.anchor_bottom = 1.0
	_kill_badge.offset_left = -140
	_kill_badge.offset_right = 140
	_kill_badge.offset_top = -154
	_kill_badge.offset_bottom = -46
	_kill_badge.set_badge_font(_font_bold if _font_bold != null else _font_regular)
	_hud_root.add_child(_kill_badge)

	_killfeed_panel_style = _style_box(Color(0.033, 0.104, 0.163, 0.86), UiPalette.BORDER, 0, 1, 8, 3)
	_killfeed_self_panel_style = _style_box(Color(0.033, 0.104, 0.163, 0.92), UiPalette.ACCENT, 0, 2, 8, 3)

func _build_joycon_editor() -> void:
	_joycon_editor_root = Control.new()
	_joycon_editor_root.name = "JoyconEditorRoot"
	_joycon_editor_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_joycon_editor_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_joycon_editor_root.visible = false
	add_child(_joycon_editor_root)

	_joycon_editor_bar = PanelContainer.new()
	_joycon_editor_bar.anchor_left = 0.5
	_joycon_editor_bar.anchor_right = 0.5
	_joycon_editor_bar.anchor_top = 0.0
	_joycon_editor_bar.anchor_bottom = 0.0
	_joycon_editor_bar.offset_left = -310
	_joycon_editor_bar.offset_right = 310
	_joycon_editor_bar.offset_top = 12
	_joycon_editor_bar.offset_bottom = 112
	_joycon_editor_bar.add_theme_stylebox_override("panel", _style_box(Color(0.033, 0.104, 0.163, 0.94), Color("#38bdf8"), 0, 1, 12, 8))
	_joycon_editor_root.add_child(_joycon_editor_bar)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	_joycon_editor_bar.add_child(v)

	# Row 1: Title + Selected Item Badge + Reset / Cancel / Save
	var top_row := HBoxContainer.new()
	top_row.add_theme_constant_override("separation", 6)
	v.add_child(top_row)

	_joycon_editor_title_lbl = _make_label("", 12, UiPalette.LABEL, true)
	top_row.add_child(_joycon_editor_title_lbl)

	var sep_dot := _make_label("·", 12, UiPalette.TEXT_DIM, true)
	top_row.add_child(sep_dot)

	_joycon_editor_item_lbl = _make_label("FIRE", 12, Color("#38bdf8"), true)
	_joycon_editor_item_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_row.add_child(_joycon_editor_item_lbl)

	_joycon_editor_reset_btn = Button.new()
	_joycon_editor_reset_btn.add_theme_font_size_override("font_size", 11)
	_style_button(_joycon_editor_reset_btn, UiPalette.BTN_BG, UiPalette.BTN_HOVER, UiPalette.BORDER_HI, UiPalette.LABEL)
	_joycon_editor_reset_btn.pressed.connect(func():
		if _touch_controls != null:
			_touch_controls.reset_custom_layout()
			_show_toast(Localization.tr_key("joycon_reset_toast"))
	)
	top_row.add_child(_joycon_editor_reset_btn)

	_joycon_editor_cancel_btn = Button.new()
	_joycon_editor_cancel_btn.add_theme_font_size_override("font_size", 11)
	_style_button(_joycon_editor_cancel_btn, UiPalette.BTN_BG, UiPalette.BTN_HOVER, UiPalette.BORDER, UiPalette.TEXT_BODY)
	_joycon_editor_cancel_btn.pressed.connect(func(): close_joycon_editor(false))
	top_row.add_child(_joycon_editor_cancel_btn)

	_joycon_editor_save_btn = Button.new()
	_joycon_editor_save_btn.add_theme_font_size_override("font_size", 11)
	_style_button(_joycon_editor_save_btn, UiPalette.PRIMARY, UiPalette.PRIMARY_HI, UiPalette.ACCENT, UiPalette.INK)
	_joycon_editor_save_btn.pressed.connect(func(): close_joycon_editor(true))
	top_row.add_child(_joycon_editor_save_btn)

	# Row 2: Size Slider + Opacity Slider
	var sliders_row := HBoxContainer.new()
	sliders_row.add_theme_constant_override("separation", 8)
	v.add_child(sliders_row)

	_joycon_editor_size_lbl = _make_label("", 11, UiPalette.TEXT_LIGHT, true)
	sliders_row.add_child(_joycon_editor_size_lbl)

	_joycon_editor_size_slider = HSlider.new()
	_joycon_editor_size_slider.min_value = TouchControls.MIN_CONTROL_SCALE
	_joycon_editor_size_slider.max_value = TouchControls.MAX_CONTROL_SCALE
	_joycon_editor_size_slider.step = 0.05
	_joycon_editor_size_slider.value = 1.0
	_joycon_editor_size_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_style_slider(_joycon_editor_size_slider)
	_joycon_editor_size_slider.value_changed.connect(func(val: float):
		if not _syncing_sliders and _touch_controls != null:
			_touch_controls.set_selected_control_scale(val)
	)
	sliders_row.add_child(_joycon_editor_size_slider)

	_joycon_editor_size_val = _make_label("100%", 11, Color("#34d399"), true)
	_joycon_editor_size_val.custom_minimum_size = Vector2(40, 0)
	_joycon_editor_size_val.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	sliders_row.add_child(_joycon_editor_size_val)

	_joycon_editor_alpha_lbl = _make_label("", 11, UiPalette.TEXT_LIGHT, true)
	sliders_row.add_child(_joycon_editor_alpha_lbl)

	_joycon_editor_alpha_slider = HSlider.new()
	_joycon_editor_alpha_slider.min_value = TouchControls.MIN_CONTROL_ALPHA
	_joycon_editor_alpha_slider.max_value = TouchControls.MAX_CONTROL_ALPHA
	_joycon_editor_alpha_slider.step = 0.05
	_joycon_editor_alpha_slider.value = 1.0
	_joycon_editor_alpha_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_style_slider(_joycon_editor_alpha_slider)
	_joycon_editor_alpha_slider.value_changed.connect(func(val: float):
		if not _syncing_sliders and _touch_controls != null:
			_touch_controls.set_selected_control_alpha(val)
	)
	sliders_row.add_child(_joycon_editor_alpha_slider)

	_joycon_editor_alpha_val = _make_label("100%", 11, Color("#38bdf8"), true)
	_joycon_editor_alpha_val.custom_minimum_size = Vector2(40, 0)
	_joycon_editor_alpha_val.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	sliders_row.add_child(_joycon_editor_alpha_val)

	# Row 3: Hint
	_joycon_editor_hint_lbl = _make_label("", 10, UiPalette.TEXT_MUTED)
	_joycon_editor_hint_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(_joycon_editor_hint_lbl)

func _create_buy_card(item_id: String, on_click: Callable) -> Dictionary:
	var btn := Button.new()
	btn.custom_minimum_size = Vector2(256, 114)
	_style_button(btn, UiPalette.BTN_BG, UiPalette.BTN_HOVER, UiPalette.BORDER, UiPalette.TEXT)
	btn.pressed.connect(on_click)
	btn.focus_mode = Control.FOCUS_NONE

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_theme_constant_override("margin_left", 9)
	margin.add_theme_constant_override("margin_right", 9)
	margin.add_theme_constant_override("margin_top", 6)
	margin.add_theme_constant_override("margin_bottom", 6)
	btn.add_child(margin)

	var vbox := VBoxContainer.new()
	vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_theme_constant_override("separation", 3)
	margin.add_child(vbox)

	# Header: Weapon Name + Price/Status
	var head := HBoxContainer.new()
	head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(head)

	var name_lbl := _make_label(item_id.to_upper(), 12, UiPalette.TEXT, true)
	name_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	head.add_child(name_lbl)

	var price_lbl := _make_label(Localization.money(0), 12, Localization.currency_color(), true)
	price_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	head.add_child(price_lbl)

	# Weapon Thumbnail showcase strip
	var icon_bg := PanelContainer.new()
	icon_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon_bg.add_theme_stylebox_override("panel", _style_box(Color(0.025, 0.080, 0.125, 0.72), Color(0.084, 0.269, 0.420, 0.55), 0, 1, 5, 3))
	vbox.add_child(icon_bg)

	var tex_rect := TextureRect.new()
	tex_rect.texture = WeaponIcons.get_icon(item_id)
	tex_rect.custom_minimum_size = Vector2(0, 44)
	tex_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tex_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tex_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon_bg.add_child(tex_rect)

	# Hint & Stats
	var hint_lbl := _make_label("", 10, UiPalette.TEXT_BODY)
	hint_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	hint_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(hint_lbl)

	var stat_lbl := _make_label("", 10, UiPalette.ACCENT, true)
	stat_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(stat_lbl)

	return {
		"button": btn,
		"name_lbl": name_lbl,
		"price_lbl": price_lbl,
		"icon_rect": tex_rect,
		"hint_lbl": hint_lbl,
		"stat_lbl": stat_lbl,
	}

func _build_buy_menu() -> void:
	_buy_root = ColorRect.new()
	_buy_root.color = Color(0.021, 0.068, 0.106, 0.82)
	_buy_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_buy_root.visible = false
	add_child(_buy_root)

	_buy_margin = MarginContainer.new()
	_buy_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_buy_margin.add_theme_constant_override("margin_left", 16)
	_buy_margin.add_theme_constant_override("margin_right", 16)
	_buy_margin.add_theme_constant_override("margin_top", 12)
	_buy_margin.add_theme_constant_override("margin_bottom", 12)
	_buy_root.add_child(_buy_margin)

	var center := CenterContainer.new()
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_buy_margin.add_child(center)

	_buy_card = PanelContainer.new()
	_buy_card.custom_minimum_size = Vector2(820, 0)
	_buy_card.add_theme_stylebox_override("panel", _style_box(Color(0.040, 0.129, 0.201, 0.97), Color(0.949, 0.420, 0.165, 0.5), 0, 1, 16, 12))
	center.add_child(_buy_card)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	_buy_card.add_child(v)

	var top := HBoxContainer.new()
	v.add_child(top)
	var title_v := VBoxContainer.new()
	title_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_buy_title_lbl = _make_label("", 20, UiPalette.TEXT, true)
	title_v.add_child(_buy_title_lbl)
	_buy_sub_lbl = _make_label("", 11, UiPalette.TEXT_MUTED)
	title_v.add_child(_buy_sub_lbl)
	top.add_child(title_v)
	_buy_cash_label = _make_label(Localization.money(2000), 22, Localization.currency_color(), true)
	top.add_child(_buy_cash_label)

	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	v.add_child(grid)

	for wid in GameTypes.BUYABLE_WEAPON_IDS:
		var item_id: String = wid
		var cdict := _create_buy_card(item_id, func(): game.buy_item(item_id))
		grid.add_child(cdict["button"])
		_buy_cards[item_id] = cdict

	_buy_armor_card = _create_buy_card("kevlar_helmet", func(): game.buy_item("kevlar_helmet"))
	grid.add_child(_buy_armor_card["button"])

	var foot := HBoxContainer.new()
	foot.add_theme_constant_override("separation", 10)
	v.add_child(foot)
	_buy_footer_lbl = _make_label("", 12, UiPalette.TEXT_MUTED)
	_buy_footer_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	foot.add_child(_buy_footer_lbl)

	_buy_ad_bonus_btn = Button.new()
	_style_button(_buy_ad_bonus_btn, Color(0.06, 0.25, 0.16, 0.95), Color(0.08, 0.34, 0.22, 0.98), Color("#34d399"), Color("#d1fae5"))
	_buy_ad_bonus_btn.pressed.connect(_request_ad_bonus_cash)
	foot.add_child(_buy_ad_bonus_btn)

	_buy_done_btn = Button.new()
	_style_button(_buy_done_btn, UiPalette.PRIMARY, UiPalette.PRIMARY_HI, UiPalette.ACCENT, UiPalette.INK)
	_buy_done_btn.pressed.connect(func(): _set_buy_open(false))
	foot.add_child(_buy_done_btn)

func _build_pause_modal() -> void:
	_pause_root = ColorRect.new()
	_pause_root.color = Color(0.021, 0.068, 0.106, 0.8)
	_pause_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_pause_root.visible = false
	add_child(_pause_root)

	_pause_margin = MarginContainer.new()
	_pause_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_pause_margin.add_theme_constant_override("margin_left", 16)
	_pause_margin.add_theme_constant_override("margin_right", 16)
	_pause_margin.add_theme_constant_override("margin_top", 12)
	_pause_margin.add_theme_constant_override("margin_bottom", 12)
	_pause_root.add_child(_pause_margin)

	var center := CenterContainer.new()
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_pause_margin.add_child(center)

	_pause_card = PanelContainer.new()
	_pause_card.custom_minimum_size = Vector2(760, 0)
	_pause_card.add_theme_stylebox_override("panel", _style_box(Color(0.036, 0.116, 0.182, 0.97), Color(0.949, 0.420, 0.165, 0.5), 0, 1, 18, 12))
	center.add_child(_pause_card)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	_pause_card.add_child(v)

	# Header gọn 1 dòng để tiết kiệm chiều cao
	var hdr_row := HBoxContainer.new()
	hdr_row.add_theme_constant_override("separation", 10)
	hdr_row.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(hdr_row)
	_pause_title_lbl = _make_label("", 20, UiPalette.TEXT, true)
	_pause_title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr_row.add_child(_pause_title_lbl)
	_pause_sub_lbl = _make_label("", 11, UiPalette.ACCENT, true)
	_pause_sub_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	hdr_row.add_child(_pause_sub_lbl)

	# Bố cục 2 cột ngang: trái là cài đặt, phải là thông số + nút hành động (luôn chừa đủ chỗ cho footer Privacy/Support)
	var body_row := HBoxContainer.new()
	body_row.add_theme_constant_override("separation", 16)
	v.add_child(body_row)

	var left_col := VBoxContainer.new()
	left_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_col.size_flags_stretch_ratio = 1.25
	left_col.add_theme_constant_override("separation", 6)
	body_row.add_child(left_col)

	var lang_row := HBoxContainer.new()
	lang_row.add_theme_constant_override("separation", 8)
	left_col.add_child(lang_row)
	_pause_lang_lbl = _make_label("", 12, UiPalette.LABEL, true)
	_pause_lang_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lang_row.add_child(_pause_lang_lbl)
	var pause_lang_pick_btn := Button.new()
	pause_lang_pick_btn.custom_minimum_size = Vector2(150, 0)
	pause_lang_pick_btn.pressed.connect(_open_lang_popup)
	lang_row.add_child(pause_lang_pick_btn)
	_lang_buttons_pause["picker"] = pause_lang_pick_btn

	_build_crosshair_rows(left_col)

	var pause_touch_row := HBoxContainer.new()
	pause_touch_row.add_theme_constant_override("separation", 6)
	left_col.add_child(pause_touch_row)
	_pause_touch_lbl = _make_label("", 12, UiPalette.LABEL, true)
	_pause_touch_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pause_touch_row.add_child(_pause_touch_lbl)
	for m in ["auto", "on", "off"]:
		var ptbtn := Button.new()
		var mode_val: String = m
		ptbtn.pressed.connect(func(): set_touch_mode(mode_val))
		pause_touch_row.add_child(ptbtn)
		_touch_buttons_pause[mode_val] = ptbtn

	# Camera Sensitivity slider in Pause Menu
	var psens_row := HBoxContainer.new()
	psens_row.add_theme_constant_override("separation", 8)
	left_col.add_child(psens_row)
	_pause_sens_lbl = _make_label("", 12, UiPalette.LABEL, true)
	_pause_sens_lbl.custom_minimum_size = Vector2(130, 0)
	psens_row.add_child(_pause_sens_lbl)
	_pause_sens_slider = HSlider.new()
	_pause_sens_slider.min_value = 0.25
	_pause_sens_slider.max_value = 3.0
	_pause_sens_slider.step = 0.05
	_pause_sens_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_style_slider(_pause_sens_slider)
	_pause_sens_slider.value_changed.connect(func(val: float):
		if not _syncing_sliders:
			_set_camera_sensitivity_ui(val)
	)
	psens_row.add_child(_pause_sens_slider)
	_pause_sens_val = _make_label("1.00x", 12, Color("#34d399"), true)
	_pause_sens_val.custom_minimum_size = Vector2(46, 0)
	_pause_sens_val.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	psens_row.add_child(_pause_sens_val)

	# Invert Mouse Y & X row in Pause Menu
	var pinv_row := HBoxContainer.new()
	pinv_row.add_theme_constant_override("separation", 6)
	left_col.add_child(pinv_row)
	_pause_inv_y_lbl = _make_label("", 11, UiPalette.LABEL, true)
	pinv_row.add_child(_pause_inv_y_lbl)
	_pause_inv_y_btn = Button.new()
	_pause_inv_y_btn.add_theme_font_size_override("font_size", 11)
	_pause_inv_y_btn.pressed.connect(_toggle_invert_mouse_y)
	pinv_row.add_child(_pause_inv_y_btn)
	var pspacer := Control.new()
	pspacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pinv_row.add_child(pspacer)
	_pause_inv_x_lbl = _make_label("", 11, UiPalette.LABEL, true)
	pinv_row.add_child(_pause_inv_x_lbl)
	_pause_inv_x_btn = Button.new()
	_pause_inv_x_btn.add_theme_font_size_override("font_size", 11)
	_pause_inv_x_btn.pressed.connect(_toggle_invert_mouse_x)
	pinv_row.add_child(_pause_inv_x_btn)

	var right_col := VBoxContainer.new()
	right_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_col.size_flags_stretch_ratio = 1.0
	right_col.alignment = BoxContainer.ALIGNMENT_CENTER
	right_col.add_theme_constant_override("separation", 8)
	body_row.add_child(right_col)

	var stats := HBoxContainer.new()
	stats.add_theme_constant_override("separation", 8)
	right_col.add_child(stats)
	var sb_score := _add_stat_box(stats, "", "0 - 0", UiPalette.TEXT)
	_pause_score_title = sb_score["title"]
	_pause_score_val = sb_score["val"]
	var sb_kills := _add_stat_box(stats, "", "0", Color("#34d399"))
	_pause_kills_title = sb_kills["title"]
	_pause_kills_val = sb_kills["val"]
	var sb_acc := _add_stat_box(stats, "", "0%", UiPalette.ACCENT_SOFT)
	_pause_acc_title = sb_acc["title"]
	_pause_acc_val = sb_acc["val"]

	_pause_resume_btn = Button.new()
	_pause_resume_btn.custom_minimum_size.y = 40
	_style_button(_pause_resume_btn, UiPalette.PRIMARY, UiPalette.PRIMARY_HI, UiPalette.ACCENT, UiPalette.INK)
	_pause_resume_btn.pressed.connect(func(): game.set_phase(GameTypes.GamePhase.PLAYING))
	right_col.add_child(_pause_resume_btn)

	_pause_restart_btn = Button.new()
	_pause_restart_btn.custom_minimum_size.y = 36
	_style_button(_pause_restart_btn, UiPalette.BTN_BG, UiPalette.BTN_HOVER, UiPalette.BORDER, UiPalette.TEXT_LIGHT)
	_pause_restart_btn.pressed.connect(_start_match)
	right_col.add_child(_pause_restart_btn)

	_pause_menu_btn = Button.new()
	_pause_menu_btn.custom_minimum_size.y = 36
	_style_button(_pause_menu_btn, UiPalette.INK, UiPalette.BTN_BG, UiPalette.BTN_HOVER, UiPalette.TEXT_MUTED)
	_pause_menu_btn.pressed.connect(func(): game.set_phase(GameTypes.GamePhase.TITLE))
	right_col.add_child(_pause_menu_btn)

	var pause_legal := HBoxContainer.new()
	pause_legal.add_theme_constant_override("separation", 8)
	v.add_child(pause_legal)

	_pause_privacy_btn = Button.new()
	_pause_privacy_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_pause_privacy_btn.add_theme_font_size_override("font_size", 11)
	_style_button(_pause_privacy_btn, UiPalette.BTN_BG, UiPalette.BTN_HOVER, UiPalette.BORDER, UiPalette.TEXT_BODY, false)
	_pause_privacy_btn.pressed.connect(_open_privacy_policy)
	pause_legal.add_child(_pause_privacy_btn)

	_pause_support_btn = Button.new()
	_pause_support_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_pause_support_btn.add_theme_font_size_override("font_size", 11)
	_style_button(_pause_support_btn, UiPalette.BTN_BG, UiPalette.BTN_HOVER, UiPalette.BORDER, UiPalette.TEXT_BODY, false)
	_pause_support_btn.pressed.connect(_open_support)
	pause_legal.add_child(_pause_support_btn)

	_pause_ad_privacy_btn = Button.new()
	_pause_ad_privacy_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_pause_ad_privacy_btn.add_theme_font_size_override("font_size", 11)
	_style_button(_pause_ad_privacy_btn, UiPalette.BTN_BG, UiPalette.BTN_HOVER, UiPalette.BORDER, UiPalette.LABEL, false)
	_pause_ad_privacy_btn.pressed.connect(_open_ad_privacy_options)
	_pause_ad_privacy_btn.visible = false
	pause_legal.add_child(_pause_ad_privacy_btn)

func _build_gameover_modal() -> void:
	_gameover_root = ColorRect.new()
	_gameover_root.color = Color(0.021, 0.068, 0.106, 0.82)
	_gameover_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_gameover_root.visible = false
	add_child(_gameover_root)

	_gameover_margin = MarginContainer.new()
	_gameover_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_gameover_margin.add_theme_constant_override("margin_left", 16)
	_gameover_margin.add_theme_constant_override("margin_right", 16)
	_gameover_margin.add_theme_constant_override("margin_top", 12)
	_gameover_margin.add_theme_constant_override("margin_bottom", 12)
	_gameover_root.add_child(_gameover_margin)

	var center := CenterContainer.new()
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_gameover_margin.add_child(center)

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(450, 390)
	card.add_theme_stylebox_override("panel", _style_box(Color(0.036, 0.116, 0.182, 0.97), Color(0.949, 0.420, 0.165, 0.5), 0, 1, 24, 22))
	center.add_child(card)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	card.add_child(v)

	_go_subtitle = _make_label("", 12, Color("#34d399"), true)
	v.add_child(_go_subtitle)
	_go_title = _make_label("", 28, UiPalette.TEXT, true)
	v.add_child(_go_title)
	_go_summary = _make_label("", 12, UiPalette.TEXT_MUTED)
	v.add_child(_go_summary)

	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	v.add_child(grid)
	var b1 := _add_stat_box(grid, "", "0", UiPalette.TEXT)
	_go_kills_title = b1["title"]
	_go_kills_val = b1["val"]
	var b2 := _add_stat_box(grid, "", "0%", UiPalette.ACCENT)
	_go_hs_title = b2["title"]
	_go_hs_val = b2["val"]
	var b3 := _add_stat_box(grid, "", "0%", Color("#7dd3fc"))
	_go_acc_title = b3["title"]
	_go_acc_val = b3["val"]
	var b4 := _add_stat_box(grid, "", "0", Color("#34d399"))
	_go_dmg_title = b4["title"]
	_go_dmg_val = b4["val"]

	_go_ad_bonus_btn = Button.new()
	_go_ad_bonus_btn.custom_minimum_size.y = 38
	_style_button(_go_ad_bonus_btn, Color(0.06, 0.25, 0.16, 0.95), Color(0.08, 0.34, 0.22, 0.98), Color("#34d399"), Color("#d1fae5"))
	_go_ad_bonus_btn.pressed.connect(_request_next_match_ad_bonus)
	v.add_child(_go_ad_bonus_btn)

	_go_replay_btn = Button.new()
	_go_replay_btn.custom_minimum_size.y = 42
	_style_button(_go_replay_btn, UiPalette.PRIMARY, UiPalette.PRIMARY_HI, UiPalette.ACCENT, UiPalette.INK)
	_go_replay_btn.pressed.connect(func():
		var ad := _ad_manager()
		if ad != null:
			ad.maybe_show_interstitial("match_replay")
		_start_match()
	)
	v.add_child(_go_replay_btn)

	_go_menu_btn = Button.new()
	_go_menu_btn.custom_minimum_size.y = 38
	_style_button(_go_menu_btn, UiPalette.BTN_BG, UiPalette.BTN_HOVER, UiPalette.BORDER, UiPalette.TEXT_BODY)
	_go_menu_btn.pressed.connect(func():
		var ad := _ad_manager()
		if ad != null:
			ad.maybe_show_interstitial("match_menu")
		game.set_phase(GameTypes.GamePhase.TITLE)
	)
	v.add_child(_go_menu_btn)

func _add_stat_box(parent: Control, title: String, val: String, val_col: Color) -> Dictionary:
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.add_theme_stylebox_override("panel", _style_box(UiPalette.BTN_BG, UiPalette.BTN_HOVER, 0, 1, 10, 8))
	var v := VBoxContainer.new()
	var tl := _make_label(title, 10, UiPalette.TEXT_MUTED, true)
	v.add_child(tl)
	var vl := _make_label(val, 20, val_col, true)
	v.add_child(vl)
	panel.add_child(v)
	parent.add_child(panel)
	return {"title": tl, "val": vl}

func _apply_localization() -> void:
	_title_sub_lbl.text = Localization.tr_key("title_sub")
	_title_mode_lbl.text = Localization.tr_key("map_mode_label")
	_title_map_lbl.text = Localization.tr_key("map_select_label")
	_title_team_lbl.text = Localization.tr_key("faction_label")
	_title_lang_lbl.text = Localization.tr_key("language_label")
	_title_diff_lbl.text = Localization.tr_key("bot_ai_tier")
	_title_cnt_lbl.text = Localization.tr_key("hostile_squad")
	_title_touch_lbl.text = Localization.tr_key("touch_controls_label")
	_title_deploy_btn.text = Localization.tr_key("deploy_match")
	_title_settings_btn.text = Localization.tr_key("settings_btn")
	if _title_edit_joycon_btn != null:
		_title_edit_joycon_btn.text = Localization.tr_key("edit_joycon_btn")
	_title_info_lbl.text = Localization.tr_key("title_features")
	_title_privacy_btn.text = Localization.tr_key("privacy_policy_btn")
	_title_support_btn.text = Localization.tr_key("support_btn")
	_title_ad_privacy_btn.text = Localization.tr_key("ad_privacy_btn")
	_title_hint_lbl.text = Localization.tr_key("controls_hint_touch") if _touch_active else Localization.tr_key("controls_hint")

	_settings_title_lbl.text = Localization.tr_key("settings_title")
	_settings_sens_lbl.text = Localization.tr_key("camera_sens_label")
	_settings_inv_y_lbl.text = Localization.tr_key("invert_y_label")
	_settings_inv_x_lbl.text = Localization.tr_key("invert_x_label")
	_settings_tracer_lbl.text = Localization.tr_key("tracers_label")
	if _settings_edit_joycon_btn != null:
		_settings_edit_joycon_btn.text = Localization.tr_key("edit_joycon_btn")
	_settings_close_btn.text = Localization.tr_key("settings_close")
	_settings_reset_btn.text = Localization.tr_key("settings_reset_btn")
	_settings_reset_confirm_lbl.text = Localization.tr_key("settings_reset_confirm")
	_settings_reset_yes_btn.text = Localization.tr_key("settings_reset_yes")
	_settings_reset_no_btn.text = Localization.tr_key("settings_reset_no")

	if _joycon_editor_title_lbl != null:
		_joycon_editor_title_lbl.text = Localization.tr_key("joycon_editor_title")
		_joycon_editor_hint_lbl.text = Localization.tr_key("joycon_editor_hint")
		_joycon_editor_size_lbl.text = Localization.tr_key("joycon_size_label")
		_joycon_editor_alpha_lbl.text = Localization.tr_key("joycon_alpha_label")
		_joycon_editor_reset_btn.text = Localization.tr_key("joycon_reset_btn")
		_joycon_editor_cancel_btn.text = Localization.tr_key("joycon_cancel_btn")
		_joycon_editor_save_btn.text = Localization.tr_key("joycon_save_btn")
		if _touch_controls != null:
			_joycon_editor_item_lbl.text = Localization.tr_key("joycon_item_" + _touch_controls.get_selected_edit_control())

	if _touch_controls != null:
		_touch_controls.set_labels(
			Localization.tr_key("touch_fire"),
			Localization.tr_key("touch_jump"),
			Localization.tr_key("touch_crouch"),
			Localization.tr_key("touch_reload"),
			Localization.tr_key("touch_scope"),
			Localization.tr_key("touch_he"),
			Localization.tr_key("touch_flash")
		)

	_radar_title_lbl.text = Localization.tr_key("radar")
	var enemy_t: GameTypes.Team = GameTypes.opposite_team(selected_team)
	_score_you_tag.text = Localization.team_short_label(selected_team)
	_score_bot_tag.text = Localization.team_short_label(enemy_t)
	_hud_buy_btn.text = Localization.tr_key("buy_btn_touch") if _touch_active else Localization.tr_key("buy_btn")
	_mute_btn.text = Localization.tr_key("muted") if muted else Localization.tr_key("sfx_on")
	_hud_pause_btn.text = Localization.tr_key("pause_btn")
	_hp_tag_label.text = Localization.tr_key("hp")
	_pointer_hint_lbl.text = Localization.tr_key("pointer_hint")
	if _spectator_skip_btn != null:
		_spectator_skip_btn.text = Localization.tr_key("skip_round_btn")

	_buy_title_lbl.text = Localization.tr_key("armory_title")
	_buy_sub_lbl.text = Localization.tr_key("armory_sub")
	_buy_footer_lbl.text = Localization.tr_key("armory_footer_touch") if _touch_active else Localization.tr_key("armory_footer")
	_buy_ad_bonus_btn.text = Localization.tr_key("ad_bonus_cash_btn")
	_buy_done_btn.text = Localization.tr_key("done")

	_pause_sub_lbl.text = Localization.tr_key("pause_sub")
	_pause_title_lbl.text = Localization.tr_key("pause_title")
	_pause_lang_lbl.text = Localization.tr_key("language_label")
	_pause_touch_lbl.text = Localization.tr_key("touch_controls_label")
	_pause_sens_lbl.text = Localization.tr_key("camera_sens_label")
	_pause_inv_y_lbl.text = Localization.tr_key("invert_y_label")
	_pause_inv_x_lbl.text = Localization.tr_key("invert_x_label")
	_pause_score_title.text = Localization.tr_key("score")
	_pause_kills_title.text = Localization.tr_key("kills")
	_pause_acc_title.text = Localization.tr_key("accuracy")
	_pause_resume_btn.text = Localization.tr_key("resume_match")
	_pause_restart_btn.text = Localization.tr_key("restart_match")
	_pause_menu_btn.text = Localization.tr_key("main_menu")
	_pause_privacy_btn.text = Localization.tr_key("privacy_policy_btn")
	_pause_support_btn.text = Localization.tr_key("support_btn")
	_pause_ad_privacy_btn.text = Localization.tr_key("ad_privacy_btn")

	_go_kills_title.text = Localization.tr_key("eliminations")
	_go_hs_title.text = Localization.tr_key("headshots")
	_go_acc_title.text = Localization.tr_key("accuracy")
	_go_dmg_title.text = Localization.tr_key("total_damage")
	if _go_ad_bonus_btn != null:
		_go_ad_bonus_btn.text = Localization.tr_key("ad_next_match_claimed") if _go_ad_claimed else Localization.tr_key("ad_next_match_btn")
	_go_menu_btn.text = Localization.tr_key("main_menu")

	_last_killfeed_version = -1
	_slot_state_cache.clear()
	_last_buy_key = ""
	_last_pickup_key = ""
	_refresh_title_buttons()

func _localize_token(tok: String) -> String:
	if tok.begins_with("__W:") and tok.ends_with("__"):
		var parts: PackedStringArray = tok.substr(4, tok.length() - 6).split(":")
		var team_id: int = int(parts[1]) if parts.size() > 1 else -1
		return Localization.weapon_short_name(parts[0], team_id)
	if tok.begins_with("__N:") and tok.ends_with("__"):
		var n_parts: PackedStringArray = tok.substr(4, tok.length() - 6).split(":")
		if n_parts.size() == 2:
			return Localization.bot_name(int(n_parts[0]), int(n_parts[1]))
	match tok:
		"__YOU__":
			return Localization.tr_key("you")
		"__BOSS__":
			return Localization.tr_key("boss_name")
		"__BROOM__":
			return Localization.tr_key("weapon_broom")
		"__BOT_SQUAD__":
			return Localization.tr_key("bot_squad")
		"__RIFLE__":
			return Localization.tr_key("weapon_rifle")
		"__HE_FRAG__":
			return Localization.tr_key("weapon_he_frag")
		"__HE__":
			return Localization.tr_key("slot_he")
		"__FLASH__":
			return Localization.tr_key("slot_flash")
		"__SMOKE__":
			return Localization.tr_key("slot_smoke")
	return tok

func _start_match() -> void:
	if joycon_editor_open:
		close_joycon_editor(false)
	buy_open = false
	settings_open = false
	_buy_root.visible = false
	if _settings_root != null:
		_settings_root.visible = false
	if _kill_badge != null:
		_kill_badge.clear_badge()
	_last_kill_round_num = 1
	game.start_new_match(selected_difficulty, selected_bot_count, selected_map_id, selected_team)

func _set_buy_open(open_state: bool) -> void:
	if open_state and game != null:
		var block: String = game.buy_block_reason()
		if block != "":
			_show_toast(Localization.tr_key(block))
			return
	buy_open = open_state
	_buy_root.visible = open_state and game.phase == GameTypes.GamePhase.PLAYING
	game.set_buy_menu_open(open_state)
	_update_touch_controls_state()
	if open_state and not _last_hud.is_empty():
		_refresh_buy_menu(_last_hud)

func _toggle_mute() -> void:
	muted = not muted
	var audio := get_node_or_null("/root/TacticalAudio") as TacticalAudioManager
	if audio != null:
		audio.set_muted(muted)
	_mute_btn.text = Localization.tr_key("muted") if muted else Localization.tr_key("sfx_on")

func _on_phase_changed(p: GameTypes.GamePhase) -> void:
	if p != GameTypes.GamePhase.TITLE and joycon_editor_open:
		close_joycon_editor(false)
	_title_root.visible = (p == GameTypes.GamePhase.TITLE) and not joycon_editor_open
	if p != GameTypes.GamePhase.TITLE:
		settings_open = false
		if _settings_root != null:
			_settings_root.visible = false
	_hud_root.visible = (p == GameTypes.GamePhase.PLAYING)
	_crosshair.visible = _hud_root.visible
	_pause_root.visible = (p == GameTypes.GamePhase.PAUSED)
	_gameover_root.visible = (p == GameTypes.GamePhase.GAMEOVER)
	if p != GameTypes.GamePhase.PLAYING:
		buy_open = false
		_buy_root.visible = false
		if _kill_badge != null:
			_kill_badge.clear_badge()
	if p == GameTypes.GamePhase.GAMEOVER:
		_go_ad_claimed = false
		if _go_ad_bonus_btn != null:
			_go_ad_bonus_btn.disabled = false
			_go_ad_bonus_btn.text = Localization.tr_key("ad_next_match_btn")
	_update_touch_controls_state()
	if not _last_hud.is_empty():
		_refresh_phase_modals(_last_hud)

	var ad := _ad_manager()
	if ad != null:
		var show_gdpr: bool = ad.privacy_options_required()
		if _title_ad_privacy_btn != null:
			_title_ad_privacy_btn.visible = show_gdpr
		if _pause_ad_privacy_btn != null:
			_pause_ad_privacy_btn.visible = show_gdpr

func _on_hud_updated(hud: Dictionary) -> void:
	_last_hud = hud
	_crosshair.update_state(hud)
	if _touch_controls != null:
		_touch_controls.update_hud_state(hud)
	if _kill_badge != null:
		var cur_round: int = int(hud.get("round", 1))
		if _last_kill_round_num != -1 and cur_round != _last_kill_round_num:
			_kill_badge.clear_badge()
		_last_kill_round_num = cur_round
		var ks_ev_id: int = int(hud.get("kill_streak_event_id", 0))
		var ks_count: int = int(hud.get("kill_streak_count", 0))
		if ks_ev_id != _last_kill_streak_event_id:
			_last_kill_streak_event_id = ks_ev_id
			if ks_count > 0 and game != null and game.phase == GameTypes.GamePhase.PLAYING:
				_kill_badge.trigger_kill(ks_count, bool(hud.get("kill_streak_headshot", false)))
	var b_state: GameTypes.BombState = hud.get("bomb_state", GameTypes.BombState.IDLE)
	var bomb_is_planted: bool = (b_state == GameTypes.BombState.PLANTED or b_state == GameTypes.BombState.DEFUSING)
	var is_spec: bool = bool(hud.get("spectating", false))
	_radar.update_state(
		hud["radar_blips"],
		float(hud["player_x"]),
		float(hud["player_z"]),
		float(hud["player_yaw"]),
		String(hud.get("map_id", MapData.DEFAULT_MAP_ID)),
		int(hud["hp"]) > 0 and not is_spec,
		bomb_is_planted,
		float(hud.get("bomb_pos_x", 0.0)),
		float(hud.get("bomb_pos_z", 0.0))
	)

	var boss_info: Dictionary = hud.get("boss", {})
	_boss_panel.visible = bool(boss_info.get("active", false))
	if _boss_panel.visible:
		var lvl: int = int(boss_info.get("level", 1))
		var name_txt: String = (Localization.tr_key("boss_level_fmt") % lvl) + " · " + Localization.tr_key("boss_diff_%d" % clampi(lvl, 1, 3))
		if bool(boss_info.get("lunging", false)):
			name_txt += " · " + Localization.tr_key("boss_lunge")
		_boss_name_lbl.text = name_txt
		_boss_bar.max_value = maxf(1.0, float(boss_info.get("max_hp", 1.0)))
		_boss_bar.value = float(boss_info.get("hp", 0.0))
	var p_team: GameTypes.Team = hud.get("player_team", selected_team)
	var e_team: GameTypes.Team = GameTypes.opposite_team(p_team)
	_score_you_tag.text = Localization.team_short_label(p_team)
	_score_bot_tag.text = Localization.team_short_label(e_team)
	_bots_label.text = Localization.tr_key("teams_alive_fmt") % [
		int(hud.get("ct_alive", 0)),
		int(hud.get("ct_total", 0)),
		int(hud.get("t_alive", 0)),
		int(hud.get("t_total", 0)),
	]
	var is_boss_mode: bool = not boss_info.is_empty()
	_score_you_tag.visible = not is_boss_mode
	_score_you_label.visible = not is_boss_mode
	_score_bot_label.visible = not is_boss_mode
	_score_bot_tag.visible = not is_boss_mode
	_score_you_label.text = str(int(hud["player_score"]))
	_round_label.text = Localization.tr_key("round_short") % [int(hud["round"]), int(hud["max_rounds"])]
	if is_boss_mode:
		# Bắn Chủ: không có hiệp hay tỉ số hiệp, chỉ hiện tiến độ Chủ và quân số phe mình
		_round_label.text = Localization.tr_key("boss_level_fmt") % maxi(1, int(boss_info.get("level", 1)))
		var own_alive: int = int(hud.get("ct_alive", 0)) if p_team == GameTypes.Team.CT else int(hud.get("t_alive", 0))
		var own_total: int = int(hud.get("ct_total", 0)) if p_team == GameTypes.Team.CT else int(hud.get("t_total", 0))
		_bots_label.text = "%d/%d · %s" % [own_alive, own_total, Localization.tr_key("boss_name")]
	_score_bot_label.text = str(int(hud["bot_score"]))
	Localization.currency_team = p_team
	var buy_block: String = String(hud.get("buy_block", ""))
	_hud_buy_btn.visible = buy_block != "buy_time_over"
	_hud_buy_btn.modulate.a = 1.0 if buy_block == "" else 0.45
	if buy_open and buy_block != "" and game != null and game.phase == GameTypes.GamePhase.PLAYING:
		_set_buy_open(false)
		_show_toast(Localization.tr_key(buy_block))
	var cash_txt: String = Localization.money(int(hud["cash"]))
	_cash_btn.text = cash_txt if _touch_active else (cash_txt + " [B]")
	if _cash_styled_team != int(p_team):
		_cash_styled_team = int(p_team)
		var cc: Color = Localization.currency_color()
		_style_button(_cash_btn, UiPalette.BTN_BG, UiPalette.BTN_HOVER, cc, cc)
		_buy_cash_label.add_theme_color_override("font_color", cc)
		_buy_ad_bonus_btn.text = Localization.tr_key("ad_bonus_cash_btn")
		if _go_ad_bonus_btn != null:
			_go_ad_bonus_btn.text = Localization.tr_key("ad_next_match_claimed") if _go_ad_claimed else Localization.tr_key("ad_next_match_btn")

	var banner_key: String = String(hud.get("round_banner_key", ""))
	var banner_arg = hud.get("round_banner_arg", 0)
	var banner: String = String(hud.get("round_banner", ""))
	if not banner_key.is_empty() and banner_key != "banner_bomb_planted":
		banner = Localization.format_banner(banner_key, banner_arg)
	elif banner_key == "banner_bomb_planted":
		banner = Localization.format_banner(banner_key, String(hud.get("bomb_site_label", "A")))
	_banner_panel.visible = not banner.is_empty()
	_banner_label.text = banner

	if _freeze_panel != null:
		var fz_t: float = float(hud.get("freeze_timer", 0.0))
		var go_t: float = float(hud.get("lets_go_timer", 0.0))
		_freeze_sub_lbl.visible = false
		if fz_t > 0.0 and not buy_open and not is_spec:
			_freeze_panel.visible = true
			var sec_left: int = maxi(1, int(ceil(fz_t)))
			_freeze_num_lbl.text = str(sec_left)
			_freeze_num_lbl.add_theme_color_override("font_color", Color("#f87171") if sec_left == 1 else Color("#fde047"))
		elif go_t > 0.0 and not buy_open and not is_spec:
			_freeze_panel.visible = true
			_freeze_num_lbl.text = Localization.tr_key("lets_go_banner")
			_freeze_num_lbl.add_theme_color_override("font_color", Color("#34d399"))
		else:
			_freeze_panel.visible = false

	if _bomb_timer_panel != null:
		_bomb_timer_panel.visible = bomb_is_planted
		if bomb_is_planted:
			_bomb_timer_lbl.text = Localization.tr_key("bomb_planted_hud") % [
				String(hud.get("bomb_site_label", "A")),
				float(hud.get("bomb_timer", 0.0)),
			]

	if _bomb_prompt_panel != null:
		var bp_act: String = String(hud.get("bomb_prompt_action", ""))
		var bp_site: String = String(hud.get("bomb_prompt_site", ""))
		var bp_prog: float = float(hud.get("bomb_action_progress", 0.0))
		if bp_act.is_empty() or buy_open or is_spec:
			_bomb_prompt_panel.visible = false
		else:
			_bomb_prompt_panel.visible = true
			if bp_prog > 0.01:
				var p_key: String = "bomb_planting_prog" if bp_act == "plant" else "bomb_defusing_prog"
				_bomb_prompt_lbl.text = Localization.tr_key(p_key) % int(round(bp_prog * 100.0))
				_bomb_progress_bar.visible = true
				_bomb_progress_bar.value = bp_prog * 100.0
			else:
				_bomb_progress_bar.visible = false
				if bp_act == "plant":
					var fmt_p: String = Localization.tr_key("bomb_plant_prompt_touch") if _touch_active else Localization.tr_key("bomb_plant_prompt")
					_bomb_prompt_lbl.text = fmt_p % bp_site
				else:
					_bomb_prompt_lbl.text = Localization.tr_key("bomb_defuse_prompt_touch") if _touch_active else Localization.tr_key("bomb_defuse_prompt")

	if _spectator_panel != null:
		_spectator_panel.visible = is_spec and not buy_open
		if is_spec:
			var ally_name: String = _localize_token(String(hud.get("spectate_ally_name", "BOT")))
			var s_key: String = "spectating_label_touch" if _touch_active else ("spectating_label_boss" if is_boss_mode else "spectating_label")
			_spectator_lbl.text = Localization.tr_key(s_key) % ally_name
			if _spectator_skip_btn != null:
				_spectator_skip_btn.text = Localization.tr_key("skip_boss_btn" if is_boss_mode else "skip_round_btn")

	# Killfeed (dirty-checked: only rebuild when a new kill event occurred or language changed)
	var kf_ver: int = int(hud.get("killfeed_version", 0))
	var cur_lang: String = Localization.get_language()
	if kf_ver != _last_killfeed_version or cur_lang != _last_killfeed_lang:
		_last_killfeed_version = kf_ver
		_last_killfeed_lang = cur_lang
		for child in _killfeed_box.get_children():
			child.queue_free()
		for k in hud["killfeed"]:
			var killer_tok: String = String(k["killer"])
			var victim_tok: String = String(k["victim"])
			var involves_me: bool = killer_tok == "__YOU__" or victim_tok == "__YOU__"
			var kp := PanelContainer.new()
			kp.size_flags_horizontal = Control.SIZE_SHRINK_END
			kp.add_theme_stylebox_override("panel", _killfeed_self_panel_style if involves_me else _killfeed_panel_style)
			var row := HBoxContainer.new()
			row.add_theme_constant_override("separation", 6)
			row.mouse_filter = Control.MOUSE_FILTER_IGNORE
			var hs_tag: String = " [HS]" if bool(k["headshot"]) else ""
			var weap_str: String = _localize_token(String(k["weapon"]))
			row.add_child(_make_label(_localize_token(killer_tok), 11, UiPalette.ACCENT if killer_tok == "__YOU__" else UiPalette.TEXT_LIGHT, killer_tok == "__YOU__"))
			row.add_child(_make_label("[%s]%s" % [weap_str, hs_tag], 11, UiPalette.TEXT_MUTED))
			row.add_child(_make_label(_localize_token(victim_tok), 11, UiPalette.ACCENT if victim_tok == "__YOU__" else UiPalette.TEXT_LIGHT, victim_tok == "__YOU__"))
			kp.add_child(row)
			_killfeed_box.add_child(kp)

	var hp_val: int = int(hud["hp"])
	_hp_label.text = str(hp_val)
	var hp_low: bool = (hp_val <= 25)
	if hp_low != _last_hp_low:
		_last_hp_low = hp_low
		_hp_label.add_theme_color_override("font_color", Color("#fb7185") if hp_low else UiPalette.TEXT)
	_armor_label.text = str(int(hud["armor"]))
	_armor_tag_label.text = Localization.tr_key("kevlar_plus") if bool(hud["has_helmet"]) else Localization.tr_key("armor")

	var active_s: int = int(hud["active_slot"])
	var hud_slots: Dictionary = hud["slots"]
	for s in [1, 2, 3, 4, 5]:
		var btn: Button = _slot_buttons[s]
		var item = hud_slots.get(s, null)
		var is_active_slot: bool = (s == active_s)
		var item_name_tok: String = String(item["name"]) if item != null else ""
		var state_sig: String = "%s|%s|%s|%s" % [str(is_active_slot), item_name_tok, str(_touch_active), cur_lang]
		if _slot_state_cache.get(s, "") != state_sig:
			_slot_state_cache[s] = state_sig
			btn.disabled = (item == null)
			var s_name: String = _localize_token(item_name_tok) if item != null else "—"
			btn.text = s_name if _touch_active else ("[%d] %s" % [s, s_name])
			if is_active_slot:
				_style_button(btn, UiPalette.PRIMARY, UiPalette.PRIMARY_HI, UiPalette.ACCENT_SOFT, UiPalette.INK)
			else:
				_style_button(btn, Color(0.033, 0.104, 0.163, 0.85), UiPalette.BTN_HOVER, UiPalette.BORDER, UiPalette.TEXT_LIGHT)

	var active_wid: String = String(hud["active_weapon_id"])
	var active_wname: String = Localization.weapon_display_name(active_wid, int(hud.get("player_team", selected_team))).to_upper()
	_weapon_name_label.text = active_wname
	if _active_weapon_panel != null:
		_active_weapon_panel.visible = (not is_spec and hp_val > 0)
		var icon_sig: String = "%s|%s|%s" % [active_wid, cur_lang, hud.get("player_team", selected_team)]
		if _last_active_weapon_icon_id != icon_sig:
			_last_active_weapon_icon_id = icon_sig
			if _active_weapon_icon != null:
				_active_weapon_icon.texture = WeaponIcons.get_icon(active_wid, hud.get("player_team", selected_team))
	_reload_bar.visible = bool(hud["is_reloading"])
	_reload_bar.value = float(hud["reload_progress"]) * 100.0

	if active_s <= 2:
		_ammo_label.text = "%d / %d" % [int(hud["ammo_in_mag"]), int(hud["reserve_ammo"])]
	elif active_s == 4:
		_ammo_label.text = "x%d" % int(hud["he_count"])
	elif active_s == 6:
		_ammo_label.text = "x%d" % int(hud.get("smoke_count", 0))
	else:
		_ammo_label.text = "x%d" % int(hud["flash_count"])

	_pointer_hint.visible = not bool(hud["pointer_locked"]) and not buy_open and not _touch_active

	# Dropped weapon pickup prompt (dirty-checked)
	var nearby_wid: String = "__AMMO__" if bool(hud.get("near_ammo_station", false)) else String(hud.get("nearby_pickup_weapon_id", ""))
	var pickup_sig: String = "%s|%s|%s|%s" % [nearby_wid, str(_touch_active), str(buy_open), cur_lang]
	if pickup_sig != _last_pickup_key and _pickup_prompt_panel != null:
		_last_pickup_key = pickup_sig
		if nearby_wid.is_empty() or buy_open:
			_pickup_prompt_panel.visible = false
		else:
			if nearby_wid == "__AMMO__":
				var a_txt: String = Localization.tr_key("ammo_station")
				_pickup_prompt_lbl.text = a_txt if _touch_active else ("[E] %s" % a_txt)
			else:
				var w_disp: String = Localization.weapon_display_name(nearby_wid).to_upper()
				var fmt: String = Localization.tr_key("pickup_prompt_touch") if _touch_active else Localization.tr_key("pickup_prompt_desktop")
				_pickup_prompt_lbl.text = fmt % w_disp
			_pickup_prompt_panel.visible = true

	if buy_open:
		var s1_id: String = String(hud_slots[1]["id"]) if hud_slots.get(1, null) != null else ""
		var s2_id: String = String(hud_slots[2]["id"]) if hud_slots.get(2, null) != null else ""
		var buy_sig: String = "%d|%d|%s|%s|%s|%d|%d|%s|%s" % [
			int(hud["cash"]), int(hud["armor"]), str(bool(hud["has_helmet"])),
			s1_id, s2_id, int(hud["he_count"]), int(hud["flash_count"]), str(_touch_active), cur_lang
		]
		if buy_sig != _last_buy_key:
			_last_buy_key = buy_sig
			_refresh_buy_menu(hud)

	if game != null and (game.phase == GameTypes.GamePhase.PAUSED or game.phase == GameTypes.GamePhase.GAMEOVER):
		_refresh_phase_modals(hud)

func _refresh_phase_modals(hud: Dictionary) -> void:
	# Update Pause & GameOver stats only when visible
	var shots_f: int = int(hud["shots_fired"])
	var shots_h: int = int(hud["shots_hit"])
	var k_cnt: int = int(hud["kills"])
	var hs_cnt: int = int(hud["headshots"])
	var acc: int = int(round((float(shots_h) / float(shots_f)) * 100.0)) if shots_f > 0 else 0
	var hs_rate: int = int(round((float(hs_cnt) / float(k_cnt)) * 100.0)) if k_cnt > 0 else 0

	var boss_info: Dictionary = hud.get("boss", {})
	var is_boss_mode: bool = not boss_info.is_empty()
	if is_boss_mode:
		_pause_score_title.text = Localization.tr_key("boss_name")
		_pause_score_val.text = "%d / %d" % [maxi(1, int(boss_info.get("level", 1))), int(boss_info.get("total", 3))]
	else:
		_pause_score_title.text = Localization.tr_key("score")
		_pause_score_val.text = "%d - %d" % [int(hud["player_score"]), int(hud["bot_score"])]
	_pause_kills_val.text = str(k_cnt)
	_pause_acc_val.text = "%d%%" % acc

	var victory: bool = bool(hud["is_victory"])
	if is_boss_mode:
		var boss_lvl: int = maxi(1, int(boss_info.get("level", 1)))
		var boss_tot: int = int(boss_info.get("total", 3))
		_go_subtitle.text = Localization.tr_key("banner_boss_won" if victory else "banner_boss_lost")
		_go_summary.text = Localization.tr_key("final_summary_boss_won" if victory else "final_summary_boss_lost") % [
			boss_tot if victory else boss_lvl,
			boss_tot,
			Localization.difficulty_label(hud["difficulty"]),
		]
	else:
		_go_subtitle.text = Localization.tr_key("mission_accomplished") if victory else Localization.tr_key("squad_eliminated")
		_go_summary.text = Localization.tr_key("final_summary") % [
			int(hud["player_score"]),
			int(hud["bot_score"]),
			Localization.difficulty_label(hud["difficulty"]),
		]
	_go_subtitle.add_theme_color_override("font_color", Color("#34d399") if victory else Color("#fb7185"))
	_go_title.text = Localization.tr_key("match_victory") if victory else Localization.tr_key("defeat")
	_go_kills_val.text = str(k_cnt)
	_go_hs_val.text = "%d%%" % hs_rate
	_go_acc_val.text = "%d%%" % acc
	_go_dmg_val.text = str(int(hud["damage_dealt"]))
	_go_replay_btn.text = Localization.tr_key("play_again") if victory else Localization.tr_key("try_again")

func _refresh_buy_menu(hud: Dictionary) -> void:
	var cash: int = int(hud["cash"])
	_buy_cash_label.text = Localization.money(cash)
	var hud_slots: Dictionary = hud["slots"]

	for wid in GameTypes.BUYABLE_WEAPON_IDS:
		var spec: Dictionary = GameTypes.WEAPONS[wid]
		var cdict: Dictionary = _buy_cards[wid]
		var btn: Button = cdict["button"]
		var name_lbl: Label = cdict["name_lbl"]
		var price_lbl: Label = cdict["price_lbl"]
		var icon_rect: TextureRect = cdict["icon_rect"]
		var hint_lbl: Label = cdict["hint_lbl"]
		var stat_lbl: Label = cdict["stat_lbl"]

		var s_idx: int = int(spec["slot"])
		var owned: bool = (
			(s_idx == 1 and hud_slots.get(1, null) != null and hud_slots[1]["id"] == wid)
			or (s_idx == 2 and hud_slots.get(2, null) != null and hud_slots[2]["id"] == wid)
		)
		var price: int = int(spec["price"])
		var can_afford: bool = cash >= price
		btn.disabled = owned or not can_afford

		name_lbl.text = Localization.weapon_display_name(wid).to_upper()
		icon_rect.texture = WeaponIcons.get_icon(wid, hud.get("player_team", selected_team))
		price_lbl.text = Localization.tr_key("equipped") if owned else Localization.money(price)
		hint_lbl.text = Localization.tr_key("hint_awp_touch") if (_touch_active and wid == "awp") else Localization.weapon_role_hint(wid)
		if spec["category"] == GameTypes.WeaponCategory.GRENADE:
			stat_lbl.text = Localization.tr_key("stat_grenade") % int(round(float(spec["range"])))
		else:
			var mag_val: int = game.mag_cap(wid) if game != null else int(spec["magazine_size"])
			stat_lbl.text = Localization.tr_key("stat_dmg_mag") % [int(spec["damage"]), maxi(1, mag_val)]

		if owned:
			_style_button(btn, Color(0.03, 0.17, 0.11, 0.90), Color(0.03, 0.17, 0.11, 0.90), Color("#10b981"), Color("#d1fae5"))
			name_lbl.add_theme_color_override("font_color", Color("#d1fae5"))
			price_lbl.add_theme_color_override("font_color", Localization.currency_color())
			icon_rect.modulate = Color(1, 1, 1, 1.0)
		elif can_afford:
			_style_button(btn, UiPalette.SURFACE_DEEP, UiPalette.BTN_HOVER, UiPalette.BORDER_HI, UiPalette.TEXT)
			name_lbl.add_theme_color_override("font_color", UiPalette.TEXT)
			price_lbl.add_theme_color_override("font_color", Localization.currency_color())
			icon_rect.modulate = Color(1, 1, 1, 1.0)
		else:
			_style_button(btn, UiPalette.INK, UiPalette.INK, UiPalette.BTN_HOVER, UiPalette.TEXT_DIM)
			name_lbl.add_theme_color_override("font_color", UiPalette.TEXT_DIM)
			price_lbl.add_theme_color_override("font_color", UiPalette.TEXT_DIM)
			icon_rect.modulate = Color(0.55, 0.55, 0.55, 0.65)

	# Kevlar + Helmet card
	var armor_val: int = int(hud["armor"])
	var has_h: bool = bool(hud["has_helmet"])
	var armor_cost: int = 0 if (armor_val >= 100 and has_h) else (350 if armor_val > 0 else 1000)
	var abtn: Button = _buy_armor_card["button"]
	var aname: Label = _buy_armor_card["name_lbl"]
	var aprice: Label = _buy_armor_card["price_lbl"]
	var aicon: TextureRect = _buy_armor_card["icon_rect"]
	var ahint: Label = _buy_armor_card["hint_lbl"]
	var astat: Label = _buy_armor_card["stat_lbl"]

	abtn.disabled = (armor_cost == 0 or cash < armor_cost)
	aname.text = Localization.tr_key("kevlar_helmet_title")
	aprice.text = Localization.tr_key("full") if armor_cost == 0 else Localization.money(armor_cost)
	ahint.text = Localization.tr_key("kevlar_helmet_desc")
	astat.text = "%s: %d / 100" % [Localization.tr_key("kevlar_plus") if has_h else Localization.tr_key("armor"), armor_val]

	if armor_cost == 0:
		_style_button(abtn, Color(0.05, 0.14, 0.22, 0.88), Color(0.05, 0.14, 0.22, 0.88), Color("#38bdf8"), Color("#e0f2fe"))
		aname.add_theme_color_override("font_color", Color("#e0f2fe"))
		aprice.add_theme_color_override("font_color", Color("#7dd3fc"))
		aicon.modulate = Color(1, 1, 1, 1.0)
	elif cash >= armor_cost:
		_style_button(abtn, UiPalette.SURFACE_DEEP, UiPalette.BTN_HOVER, Color("#38bdf8"), UiPalette.TEXT)
		aname.add_theme_color_override("font_color", UiPalette.TEXT)
		aprice.add_theme_color_override("font_color", Color("#7dd3fc"))
		aicon.modulate = Color(1, 1, 1, 1.0)
	else:
		_style_button(abtn, UiPalette.INK, UiPalette.INK, UiPalette.BTN_HOVER, UiPalette.TEXT_DIM)
		aname.add_theme_color_override("font_color", UiPalette.TEXT_DIM)
		aprice.add_theme_color_override("font_color", UiPalette.TEXT_DIM)
		aicon.modulate = Color(0.55, 0.55, 0.55, 0.65)
