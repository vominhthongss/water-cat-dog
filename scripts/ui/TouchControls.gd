class_name TouchControls
extends Control

## Multi-touch FPS virtual joycon & vector-icon tactical action overlay for Native Mobile & Mobile Web.
## Uses strict left/right zone separation and per-finger position tracking so movement and camera aim
## never interfere with each other or with synthetic mobile browser mouse events.

signal move_changed(move_vec: Vector2)
signal look_dragged(delta_px: Vector2)
signal fire_changed(pressed: bool)
signal jump_pressed()
signal crouch_toggled(active: bool)
signal reload_pressed()
signal scope_pressed()
signal grenade_pressed(kind: String)
signal grenade_charge_started(kind: String)
signal grenade_charge_released(kind: String)
signal pickup_pressed()
signal bomb_hold_changed(held: bool)
signal touch_input_detected()
signal safe_insets_changed()
signal edit_selection_changed(control_id: String, scale_val: float, alpha_val: float)

const DEADZONE_RATIO: float = 0.12
const BASE_JOYSTICK_RADIUS: float = 108.0
const BASE_KNOB_RADIUS: float = 44.0
const TOUCH_SIZE_BOOST: float = 1.2
const MAX_LOOK_STEP_PX: float = 180.0
const MOUSE_FINGER_ID: int = -100
const MIN_CONTROL_SCALE: float = 0.60
const MAX_CONTROL_SCALE: float = 1.60
const MIN_CONTROL_ALPHA: float = 0.25
const MAX_CONTROL_ALPHA: float = 1.00
const EDIT_ORDER: Array[String] = ["joystick", "fire", "jump", "crouch", "reload", "scope", "pickup", "bomb", "he", "flash", "smoke"]

var _font_bold: Font
var _active: bool = false
var _excluded_controls: Array[Control] = []
var _seen_real_touch: bool = false
var _is_mobile_os: bool = false

# Dynamic HUD state synced from FpsGameController snapshot
var _can_scope: bool = false
var _is_scoped: bool = false
var _is_reloading: bool = false
var _reload_progress: float = 0.0
var _he_count: int = 0
var _flash_count: int = 0
var _smoke_count: int = 0
var _crouch_active: bool = false
var _grenade_charging: bool = false
var _grenade_charge_ratio: float = 0.0
var _grenade_charge_kind: String = ""
var _nearby_pickup_weapon_id: String = ""
var _bomb_prompt_action: String = ""
var _bomb_action_progress: float = 0.0

# Multi-touch tracking state (keyed strictly by finger_id)
var _move_finger: int = -1
var _move_origin: Vector2 = Vector2.ZERO
var _move_knob_offset: Vector2 = Vector2.ZERO
var _move_vector: Vector2 = Vector2.ZERO

var _look_finger: int = -1
var _fire_finger: int = -1
var _finger_last_pos: Dictionary = {} # finger_id -> Vector2
var _button_fingers: Dictionary = {} # finger_id -> button_id
var _pressed_buttons: Dictionary = {} # button_id -> bool

# Computed layout geometry (recomputed on viewport resize)
var _scale_factor: float = 1.0
var _joy_home: Vector2 = Vector2(158.0, 564.0)
var _joy_radius: float = BASE_JOYSTICK_RADIUS
var _knob_radius: float = BASE_KNOB_RADIUS
var _joy_scale_mult: float = 1.0
var _joy_alpha: float = 1.0
var _left_zone_max_x: float = 614.0
var _left_zone_min_y: float = 172.0
var _right_zone_min_x: float = 614.0
var _right_zone_min_y: float = 100.0
var _buttons: Dictionary = {} # id -> {"center": Vector2, "radius": float, "base_radius": float, "scale": float, "alpha": float}
var _custom_layout: Dictionary = {} # id -> {"x": float, "y": float, "scale": float, "alpha": float}
var _edit_mode: bool = false
var _edit_selected_id: String = "fire"
var _edit_drag_finger: int = -1
var _edit_drag_id: String = ""
var _edit_drag_offset: Vector2 = Vector2.ZERO
var _edit_excluded_controls: Array[Control] = []
var _safe_insets_override: Dictionary = {}
var _last_safe_rect: Rect2i = Rect2i()
var _safe_poll_accum: float = 0.0

static func detect_touch_device() -> bool:
	if OS.has_feature("android") or OS.has_feature("ios") or OS.has_feature("mobile"):
		return true
	if OS.has_feature("web_android") or OS.has_feature("web_ios"):
		return true
	if DisplayServer.is_touchscreen_available():
		return true
	if OS.has_feature("web") and Engine.has_singleton("JavaScriptBridge"):
		var js_res = JavaScriptBridge.eval(
			"(function(){try{return (navigator.maxTouchPoints||0)>0||('ontouchstart' in window)||(window.matchMedia&&window.matchMedia('(pointer: coarse)').matches);}catch(e){return false;}})()"
		)
		if bool(js_res):
			return true
	return false

static func compute_stick_vector(delta: Vector2, max_radius: float, deadzone: float = DEADZONE_RATIO) -> Vector2:
	if max_radius <= 0.001:
		return Vector2.ZERO
	var dist: float = delta.length()
	var norm_dist: float = clampf(dist / max_radius, 0.0, 1.0)
	if norm_dist <= deadzone:
		return Vector2.ZERO
	var scaled: float = (norm_dist - deadzone) / maxf(0.001, 1.0 - deadzone)
	var dir: Vector2 = delta / dist
	# Screen +X = strafe right (+X), Screen -Y = move forward (+Y)
	return Vector2(dir.x * scaled, -dir.y * scaled)

static func clamp_knob_offset(delta: Vector2, max_radius: float) -> Vector2:
	if max_radius <= 0.001:
		return Vector2.ZERO
	var dist: float = delta.length()
	if dist <= max_radius:
		return delta
	return (delta / dist) * max_radius

func _ready() -> void:
	_is_mobile_os = (
		OS.has_feature("android")
		or OS.has_feature("ios")
		or OS.has_feature("mobile")
		or OS.has_feature("web_android")
		or OS.has_feature("web_ios")
	)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_custom_layout = Localization.get_touch_layout()
	resized.connect(_recompute_layout)
	set_process(_is_mobile_os and DisplayServer.get_name() != "headless")
	_recompute_layout()

func _process(delta: float) -> void:
	# Detect 180-degree landscape flips (Landscape Left <-> Right) where viewport size does not change
	# but iOS/Android display safe area insets may shift.
	_safe_poll_accum += delta
	if _safe_poll_accum < 0.40:
		return
	_safe_poll_accum = 0.0
	refresh_safe_area(false)

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_WM_WINDOW_FOCUS_OUT or what == NOTIFICATION_APPLICATION_PAUSED:
		reset_state()
	elif what == NOTIFICATION_WM_SIZE_CHANGED or what == NOTIFICATION_APPLICATION_RESUMED or what == NOTIFICATION_APPLICATION_FOCUS_IN:
		refresh_safe_area(true)

func set_safe_insets_override(insets: Dictionary) -> void:
	_safe_insets_override = insets.duplicate()
	_recompute_layout()
	emit_signal("safe_insets_changed")

func refresh_safe_area(force: bool = false) -> void:
	if DisplayServer.get_name() == "headless":
		if force:
			_recompute_layout()
			emit_signal("safe_insets_changed")
		return
	var cur_safe: Rect2i = DisplayServer.get_display_safe_area()
	if force or cur_safe != _last_safe_rect:
		_last_safe_rect = cur_safe
		_recompute_layout()
		emit_signal("safe_insets_changed")

func set_fonts(bold_font: Font) -> void:
	_font_bold = bold_font
	queue_redraw()

func set_excluded_controls(controls: Array[Control]) -> void:
	_excluded_controls = controls

func set_edit_excluded_controls(controls: Array[Control]) -> void:
	_edit_excluded_controls = controls

func load_custom_layout(layout: Dictionary) -> void:
	_custom_layout = {}
	for cid in layout.keys():
		if cid in EDIT_ORDER and layout[cid] is Dictionary:
			var e: Dictionary = layout[cid]
			_custom_layout[cid] = {
				"x": clampf(float(e.get("x", 0.5)), 0.0, 1.0),
				"y": clampf(float(e.get("y", 0.5)), 0.0, 1.0),
				"scale": clampf(float(e.get("scale", 1.0)), MIN_CONTROL_SCALE, MAX_CONTROL_SCALE),
				"alpha": clampf(float(e.get("alpha", 1.0)), MIN_CONTROL_ALPHA, MAX_CONTROL_ALPHA),
			}
	_recompute_layout()
	if _edit_mode:
		_emit_edit_selection()

func get_custom_layout() -> Dictionary:
	return _custom_layout.duplicate(true)

func reset_custom_layout() -> void:
	_custom_layout.clear()
	_recompute_layout()
	if _edit_mode:
		_emit_edit_selection()

func set_edit_mode(enabled: bool) -> void:
	if _edit_mode == enabled:
		visible = _edit_mode or _active
		return
	_edit_mode = enabled
	_edit_drag_finger = -1
	_edit_drag_id = ""
	if enabled:
		reset_state()
		visible = true
		if not (_edit_selected_id in EDIT_ORDER):
			_edit_selected_id = "fire"
		_recompute_layout()
		_emit_edit_selection()
		queue_redraw()
	else:
		visible = _active
		queue_redraw()

func is_edit_mode() -> bool:
	return _edit_mode

func get_selected_edit_control() -> String:
	return _edit_selected_id

func select_edit_control(control_id: String) -> void:
	if not (control_id in EDIT_ORDER):
		return
	_edit_selected_id = control_id
	_emit_edit_selection()
	queue_redraw()

func set_selected_control_scale(scale_val: float) -> void:
	if not (_edit_selected_id in EDIT_ORDER):
		return
	var entry: Dictionary = _ensure_custom_entry(_edit_selected_id)
	entry["scale"] = clampf(scale_val, MIN_CONTROL_SCALE, MAX_CONTROL_SCALE)
	_custom_layout[_edit_selected_id] = entry
	_recompute_layout()
	_emit_edit_selection()

func set_selected_control_alpha(alpha_val: float) -> void:
	if not (_edit_selected_id in EDIT_ORDER):
		return
	var entry: Dictionary = _ensure_custom_entry(_edit_selected_id)
	entry["alpha"] = clampf(alpha_val, MIN_CONTROL_ALPHA, MAX_CONTROL_ALPHA)
	_custom_layout[_edit_selected_id] = entry
	_recompute_layout()
	_emit_edit_selection()

func set_control_position(control_id: String, screen_pos: Vector2) -> void:
	if not (control_id in EDIT_ORDER):
		return
	var entry: Dictionary = _ensure_custom_entry(control_id)
	var radius: float = _joy_radius if control_id == "joystick" else float(_buttons.get(control_id, {}).get("radius", 44.0 * _scale_factor))
	var clamped: Vector2 = _clamp_control_center(screen_pos, radius)
	var norm: Vector2 = _pos_to_norm(clamped)
	entry["x"] = norm.x
	entry["y"] = norm.y
	_custom_layout[control_id] = entry
	_recompute_layout()

func get_control_rect_info(control_id: String) -> Dictionary:
	if control_id == "joystick":
		return {
			"center": _joy_home,
			"radius": _joy_radius,
			"scale": _joy_scale_mult,
			"alpha": _joy_alpha,
		}
	if _buttons.has(control_id):
		var b: Dictionary = _buttons[control_id]
		return {
			"center": b["center"],
			"radius": float(b["radius"]),
			"scale": float(b.get("scale", 1.0)),
			"alpha": float(b.get("alpha", 1.0)),
		}
	return {}

func _ensure_custom_entry(control_id: String) -> Dictionary:
	if _custom_layout.has(control_id):
		return (_custom_layout[control_id] as Dictionary).duplicate()
	var info: Dictionary = get_control_rect_info(control_id)
	var c: Vector2 = info.get("center", Vector2(640.0, 360.0))
	var norm: Vector2 = _pos_to_norm(c)
	return {
		"x": norm.x,
		"y": norm.y,
		"scale": float(info.get("scale", 1.0)),
		"alpha": float(info.get("alpha", 1.0)),
	}

func _emit_edit_selection() -> void:
	var info: Dictionary = get_control_rect_info(_edit_selected_id)
	emit_signal(
		"edit_selection_changed",
		_edit_selected_id,
		float(info.get("scale", 1.0)),
		float(info.get("alpha", 1.0))
	)

func set_controls_active(active: bool) -> void:
	if _active == active:
		visible = active or _edit_mode
		return
	_active = active
	visible = active or _edit_mode
	if not active:
		reset_state()
	else:
		_recompute_layout()
		queue_redraw()

func reset_state() -> void:
	var had_move: bool = _move_vector != Vector2.ZERO
	var had_fire: bool = (_fire_finger != -1) or bool(_pressed_buttons.get("fire", false))
	var had_crouch: bool = _crouch_active
	var had_bomb: bool = bool(_pressed_buttons.get("bomb", false))
	_move_finger = -1
	_move_origin = _joy_home
	_move_knob_offset = Vector2.ZERO
	_move_vector = Vector2.ZERO
	_look_finger = -1
	_fire_finger = -1
	_finger_last_pos.clear()
	_button_fingers.clear()
	_pressed_buttons.clear()
	_crouch_active = false
	if had_move:
		emit_signal("move_changed", Vector2.ZERO)
	if had_fire:
		emit_signal("fire_changed", false)
	if had_crouch:
		emit_signal("crouch_toggled", false)
	if had_bomb:
		emit_signal("bomb_hold_changed", false)
	queue_redraw()

func update_hud_state(hud: Dictionary) -> void:
	var active_id: String = String(hud.get("active_weapon_id", "m4a1s"))
	var spec: Dictionary = GameTypes.WEAPONS.get(active_id, {})
	var next_can_scope: bool = bool(spec.get("can_scope", false))
	var next_scoped: bool = bool(hud.get("is_scoped", false))
	var next_reloading: bool = bool(hud.get("is_reloading", false))
	var next_reload_prog: float = float(hud.get("reload_progress", 0.0))
	var next_he: int = int(hud.get("he_count", 0))
	var next_flash: int = int(hud.get("flash_count", 0))
	var next_smoke: int = int(hud.get("smoke_count", 0))
	var next_crouch: bool = bool(hud.get("is_crouching", _crouch_active))
	var next_gchg: bool = bool(hud.get("grenade_charging", false))
	var next_gratio: float = float(hud.get("grenade_charge_ratio", 0.0))
	var next_gkind: String = String(hud.get("grenade_charge_kind", ""))
	var next_pickup: String = "__AMMO__" if bool(hud.get("near_ammo_station", false)) else String(hud.get("nearby_pickup_weapon_id", ""))
	var next_bomb_act: String = String(hud.get("bomb_prompt_action", ""))
	var next_bomb_prog: float = float(hud.get("bomb_action_progress", 0.0))

	var changed: bool = (
		next_can_scope != _can_scope
		or next_scoped != _is_scoped
		or next_reloading != _is_reloading
		or absf(next_reload_prog - _reload_progress) > 0.01
		or next_he != _he_count
		or next_flash != _flash_count
		or next_smoke != _smoke_count
		or next_crouch != _crouch_active
		or next_gchg != _grenade_charging
		or absf(next_gratio - _grenade_charge_ratio) > 0.01
		or next_gkind != _grenade_charge_kind
		or next_pickup != _nearby_pickup_weapon_id
		or next_bomb_act != _bomb_prompt_action
		or absf(next_bomb_prog - _bomb_action_progress) > 0.01
	)
	_can_scope = next_can_scope
	_is_scoped = next_scoped
	_is_reloading = next_reloading
	_reload_progress = next_reload_prog
	_he_count = next_he
	_flash_count = next_flash
	_smoke_count = next_smoke
	_crouch_active = next_crouch
	_grenade_charging = next_gchg
	_grenade_charge_ratio = next_gratio
	_grenade_charge_kind = next_gkind
	_nearby_pickup_weapon_id = next_pickup
	_bomb_prompt_action = next_bomb_act
	_bomb_action_progress = next_bomb_prog
	if changed and _active:
		queue_redraw()

func get_safe_insets() -> Dictionary:
	var vp_size: Vector2 = size
	if vp_size.x <= 1.0 or vp_size.y <= 1.0:
		vp_size = get_viewport_rect().size
	if vp_size.x <= 1.0 or vp_size.y <= 1.0:
		vp_size = Vector2(1280.0, 720.0)

	var left_in: float = 0.0
	var right_in: float = 0.0
	var top_in: float = 0.0
	var bottom_in: float = 0.0

	if not _safe_insets_override.is_empty():
		left_in = maxf(0.0, float(_safe_insets_override.get("left", 0.0)))
		right_in = maxf(0.0, float(_safe_insets_override.get("right", 0.0)))
		top_in = maxf(0.0, float(_safe_insets_override.get("top", 0.0)))
		bottom_in = maxf(0.0, float(_safe_insets_override.get("bottom", 0.0)))
	elif DisplayServer.get_name() != "headless":
		var win_size: Vector2i = DisplayServer.window_get_size()
		var safe: Rect2i = DisplayServer.get_display_safe_area()
		_last_safe_rect = safe
		if win_size.x > 0 and win_size.y > 0 and safe.size.x > 0 and safe.size.y > 0:
			var sx: float = vp_size.x / float(win_size.x)
			var sy: float = vp_size.y / float(win_size.y)
			left_in = maxf(0.0, float(safe.position.x) * sx)
			top_in = maxf(0.0, float(safe.position.y) * sy)
			right_in = maxf(0.0, float(win_size.x - safe.end.x) * sx)
			bottom_in = maxf(0.0, float(win_size.y - safe.end.y) * sy)
		if _is_mobile_os:
			var horiz_in: float = maxf(left_in, right_in)
			var aspect: float = vp_size.x / maxf(1.0, vp_size.y)
			if aspect >= 1.90:
				# Guarantee clearance for Dynamic Island / notch & Home Indicator on tall mobile screens
				horiz_in = maxf(horiz_in, 56.0)
				bottom_in = maxf(bottom_in, 20.0)
			left_in = horiz_in
			right_in = horiz_in

	return {
		"left": clampf(left_in, 0.0, vp_size.x * 0.16),
		"right": clampf(right_in, 0.0, vp_size.x * 0.16),
		"top": clampf(top_in, 0.0, vp_size.y * 0.14),
		"bottom": clampf(bottom_in, 0.0, vp_size.y * 0.14),
	}

func _get_viewport_size_safe() -> Vector2:
	var vp: Vector2 = size
	if vp.x <= 1.0 or vp.y <= 1.0:
		vp = get_viewport_rect().size
	if vp.x <= 1.0 or vp.y <= 1.0:
		vp = Vector2(1280.0, 720.0)
	return vp

func _get_usable_rect() -> Rect2:
	var vp: Vector2 = _get_viewport_size_safe()
	var insets: Dictionary = get_safe_insets()
	var safe_l: float = float(insets["left"])
	var safe_r: float = float(insets["right"])
	var safe_t: float = float(insets["top"])
	var safe_b: float = float(insets["bottom"])
	return Rect2(
		Vector2(safe_l, safe_t),
		Vector2(maxf(1.0, vp.x - safe_l - safe_r), maxf(1.0, vp.y - safe_t - safe_b))
	)

func _pos_to_norm(pos: Vector2) -> Vector2:
	var rect: Rect2 = _get_usable_rect()
	return Vector2(
		clampf((pos.x - rect.position.x) / rect.size.x, 0.0, 1.0),
		clampf((pos.y - rect.position.y) / rect.size.y, 0.0, 1.0)
	)

func _norm_to_pos(nx: float, ny: float) -> Vector2:
	var rect: Rect2 = _get_usable_rect()
	return Vector2(
		rect.position.x + clampf(nx, 0.0, 1.0) * rect.size.x,
		rect.position.y + clampf(ny, 0.0, 1.0) * rect.size.y
	)

func _clamp_control_center(pos: Vector2, radius: float) -> Vector2:
	var rect: Rect2 = _get_usable_rect()
	var pad_x: float = minf(radius + 8.0 * _scale_factor, rect.size.x * 0.45)
	var pad_y: float = minf(radius + 8.0 * _scale_factor, rect.size.y * 0.45)
	return Vector2(
		clampf(pos.x, rect.position.x + pad_x, rect.end.x - pad_x),
		clampf(pos.y, rect.position.y + pad_y, rect.end.y - pad_y)
	)

func _recompute_layout() -> void:
	var vp: Vector2 = _get_viewport_size_safe()
	var insets: Dictionary = get_safe_insets()
	var safe_l: float = float(insets["left"])
	var safe_r: float = float(insets["right"])
	var safe_b: float = float(insets["bottom"])

	# Nút cảm ứng mặc định to hơn ~20% cho vừa ngón tay trên điện thoại.
	var s: float = clampf(minf(vp.x / 1280.0, vp.y / 720.0), 0.85, 1.45) * TOUCH_SIZE_BOOST
	_scale_factor = s

	var joy_scale: float = 1.0
	var joy_alpha: float = 1.0
	if _custom_layout.has("joystick") and _custom_layout["joystick"] is Dictionary:
		var je: Dictionary = _custom_layout["joystick"]
		joy_scale = clampf(float(je.get("scale", 1.0)), MIN_CONTROL_SCALE, MAX_CONTROL_SCALE)
		joy_alpha = clampf(float(je.get("alpha", 1.0)), MIN_CONTROL_ALPHA, MAX_CONTROL_ALPHA)
	_joy_scale_mult = joy_scale
	_joy_alpha = joy_alpha
	_joy_radius = BASE_JOYSTICK_RADIUS * s * joy_scale
	_knob_radius = BASE_KNOB_RADIUS * s * joy_scale

	var default_joy_home := Vector2(safe_l + 158.0 * s, vp.y - safe_b - 156.0 * s)
	if _custom_layout.has("joystick") and _custom_layout["joystick"] is Dictionary:
		var je_pos: Dictionary = _custom_layout["joystick"]
		var raw_joy: Vector2 = _norm_to_pos(float(je_pos.get("x", 0.14)), float(je_pos.get("y", 0.78)))
		_joy_home = _clamp_control_center(raw_joy, _joy_radius)
	else:
		_joy_home = default_joy_home
	if _move_finger == -1:
		_move_origin = _joy_home

	# Strict non-overlapping split: left half exclusively for movement, right half exclusively for aim/actions.
	_left_zone_max_x = vp.x * 0.48
	_left_zone_min_y = vp.y * 0.24
	_right_zone_min_x = vp.x * 0.48
	_right_zone_min_y = 0.0

	var fire_center := Vector2(vp.x - safe_r - 134.0 * s, vp.y - safe_b - 172.0 * s)
	var default_buttons: Dictionary = {
		"fire": {"center": fire_center, "base_radius": 72.0 * s},
		"jump": {"center": fire_center + Vector2(36.0 * s, -148.0 * s), "base_radius": 46.0 * s},
		"scope": {"center": fire_center + Vector2(-84.0 * s, -138.0 * s), "base_radius": 44.0 * s},
		"reload": {"center": fire_center + Vector2(-150.0 * s, -40.0 * s), "base_radius": 44.0 * s},
		"crouch": {"center": fire_center + Vector2(-132.0 * s, 74.0 * s), "base_radius": 44.0 * s},
		"pickup": {"center": fire_center + Vector2(-194.0 * s, -144.0 * s), "base_radius": 42.0 * s},
		"bomb": {"center": fire_center + Vector2(-248.0 * s, -38.0 * s), "base_radius": 46.0 * s},
		"he": {"center": Vector2(safe_l + 68.0 * s, vp.y - safe_b - 310.0 * s), "base_radius": 36.0 * s},
		"flash": {"center": Vector2(safe_l + 162.0 * s, vp.y - safe_b - 310.0 * s), "base_radius": 36.0 * s},
		"smoke": {"center": Vector2(safe_l + 256.0 * s, vp.y - safe_b - 310.0 * s), "base_radius": 36.0 * s},
	}
	_buttons = {}
	for btn_id in default_buttons.keys():
		var def_b: Dictionary = default_buttons[btn_id]
		var base_r: float = float(def_b["base_radius"])
		var b_scale: float = 1.0
		var b_alpha: float = 1.0
		var b_center: Vector2 = def_b["center"]
		if _custom_layout.has(btn_id) and _custom_layout[btn_id] is Dictionary:
			var ce: Dictionary = _custom_layout[btn_id]
			b_scale = clampf(float(ce.get("scale", 1.0)), MIN_CONTROL_SCALE, MAX_CONTROL_SCALE)
			b_alpha = clampf(float(ce.get("alpha", 1.0)), MIN_CONTROL_ALPHA, MAX_CONTROL_ALPHA)
			b_center = _clamp_control_center(_norm_to_pos(float(ce.get("x", 0.5)), float(ce.get("y", 0.5))), base_r * b_scale)
		_buttons[btn_id] = {
			"center": b_center,
			"radius": base_r * b_scale,
			"base_radius": base_r,
			"scale": b_scale,
			"alpha": b_alpha,
		}
	queue_redraw()

func _is_button_visible(btn_id: String) -> bool:
	if btn_id == "scope":
		return _can_scope
	if btn_id == "pickup":
		return not _nearby_pickup_weapon_id.is_empty()
	if btn_id == "bomb":
		return not _bomb_prompt_action.is_empty()
	if btn_id == "he":
		return _he_count > 0
	if btn_id == "flash":
		return _flash_count > 0
	if btn_id == "smoke":
		return _smoke_count > 0
	return true

func _hit_test_button(pos: Vector2) -> String:
	var best_id: String = ""
	var best_dist: float = 1e9
	for btn_id in _buttons.keys():
		if not _is_button_visible(btn_id):
			continue
		var b: Dictionary = _buttons[btn_id]
		var hit_r: float = float(b["radius"]) * 1.10
		var d: float = pos.distance_to(b["center"])
		if d <= hit_r and d < best_dist:
			best_dist = d
			best_id = btn_id
	return best_id

func _is_over_excluded_hud(pos: Vector2) -> bool:
	for ctrl in _excluded_controls:
		if ctrl != null and is_instance_valid(ctrl) and ctrl.is_visible_in_tree():
			if ctrl.get_global_rect().grow(6.0).has_point(pos):
				return true
	return false

func _is_over_edit_excluded(pos: Vector2) -> bool:
	for ctrl in _edit_excluded_controls:
		if ctrl != null and is_instance_valid(ctrl) and ctrl.is_visible_in_tree():
			if ctrl.get_global_rect().grow(4.0).has_point(pos):
				return true
	return false

func _hit_test_edit_control(pos: Vector2) -> String:
	var best_id: String = ""
	var best_dist: float = 1e9
	for btn_id in _buttons.keys():
		var b: Dictionary = _buttons[btn_id]
		var hit_r: float = float(b["radius"]) * 1.15
		var d: float = pos.distance_to(b["center"])
		if d <= hit_r and d < best_dist:
			best_dist = d
			best_id = btn_id
	var joy_d: float = pos.distance_to(_joy_home)
	if joy_d <= _joy_radius * 1.10 and (best_id.is_empty() or joy_d < best_dist):
		best_id = "joystick"
	return best_id

func _handle_edit_touch(finger_id: int, pos: Vector2, pressed: bool) -> bool:
	if pressed:
		if _is_over_edit_excluded(pos):
			return false
		if _edit_drag_finger != -1 and _edit_drag_finger != finger_id:
			return true
		var hit_id: String = _hit_test_edit_control(pos)
		if not hit_id.is_empty():
			_edit_selected_id = hit_id
			_edit_drag_finger = finger_id
			_edit_drag_id = hit_id
			var info: Dictionary = get_control_rect_info(hit_id)
			var c: Vector2 = info.get("center", pos)
			_edit_drag_offset = c - pos
			_emit_edit_selection()
			queue_redraw()
			return true
		return true
	else:
		if finger_id == _edit_drag_finger:
			_edit_drag_finger = -1
			_edit_drag_id = ""
			queue_redraw()
			return true
		return false

func _handle_edit_drag(finger_id: int, pos: Vector2) -> bool:
	if finger_id != _edit_drag_finger or _edit_drag_id.is_empty():
		return false
	set_control_position(_edit_drag_id, pos + _edit_drag_offset)
	return true

func _to_local_pos(event_pos: Vector2) -> Vector2:
	if is_inside_tree():
		return get_global_transform().affine_inverse() * event_pos
	return event_pos

func _clamp_joystick_origin(pos: Vector2) -> Vector2:
	var vp: Vector2 = size if size.x > 1.0 else Vector2(1280.0, 720.0)
	var insets: Dictionary = get_safe_insets()
	var margin: float = _joy_radius + 14.0 * _scale_factor
	return Vector2(
		clampf(pos.x, float(insets["left"]) + margin, _left_zone_max_x - _joy_radius * 0.55),
		clampf(pos.y, _left_zone_min_y + _joy_radius * 0.45, vp.y - float(insets["bottom"]) - margin)
	)

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		_seen_real_touch = true
		if event.pressed:
			emit_signal("touch_input_detected")
		if _edit_mode and is_visible_in_tree():
			var is_pressed_ed: bool = event.pressed and not event.canceled
			if _handle_edit_touch(event.index, _to_local_pos(event.position), is_pressed_ed):
				get_viewport().set_input_as_handled()
			return
		if not _active or not is_visible_in_tree():
			return
		var is_pressed: bool = event.pressed and not event.canceled
		var handled: bool = _handle_pointer_touch(event.index, _to_local_pos(event.position), is_pressed, false)
		if handled:
			get_viewport().set_input_as_handled()
		return

	if event is InputEventScreenDrag:
		_seen_real_touch = true
		if _edit_mode and is_visible_in_tree():
			if _handle_edit_drag(event.index, _to_local_pos(event.position)):
				get_viewport().set_input_as_handled()
			return
		if not _active or not is_visible_in_tree():
			return
		var handled: bool = _handle_pointer_drag(event.index, _to_local_pos(event.position))
		if handled:
			get_viewport().set_input_as_handled()
		return

	if _edit_mode and is_visible_in_tree():
		if _seen_real_touch or _is_mobile_os:
			return
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
			if event.device == InputEvent.DEVICE_ID_EMULATION:
				return
			if _handle_edit_touch(MOUSE_FINGER_ID, _to_local_pos(event.position), event.pressed):
				get_viewport().set_input_as_handled()
		elif event is InputEventMouseMotion:
			if event.device == InputEvent.DEVICE_ID_EMULATION:
				return
			if _edit_drag_finger == MOUSE_FINGER_ID:
				if _handle_edit_drag(MOUSE_FINGER_ID, _to_local_pos(event.position)):
					get_viewport().set_input_as_handled()
		return

	if not _active or not is_visible_in_tree():
		return

	# Never accept synthetic/browser compatibility mouse events on mobile or once real touch is seen.
	if _seen_real_touch or _is_mobile_os:
		return

	if event is InputEventMouseButton and (event.button_index == MOUSE_BUTTON_LEFT or (event.button_index == MOUSE_BUTTON_RIGHT and event.ctrl_pressed)):
		if event.device == InputEvent.DEVICE_ID_EMULATION:
			return
		var handled: bool = _handle_pointer_touch(MOUSE_FINGER_ID, _to_local_pos(event.position), event.pressed, true)
		if handled:
			get_viewport().set_input_as_handled()
	elif event is InputEventMouseMotion:
		if event.device == InputEvent.DEVICE_ID_EMULATION:
			return
		if _move_finger == MOUSE_FINGER_ID or _fire_finger == MOUSE_FINGER_ID or _look_finger == MOUSE_FINGER_ID:
			if _handle_pointer_drag(MOUSE_FINGER_ID, _to_local_pos(event.position)):
				get_viewport().set_input_as_handled()

func _release_finger(finger_id: int) -> bool:
	var consumed: bool = false
	if _finger_last_pos.has(finger_id):
		_finger_last_pos.erase(finger_id)
	if finger_id == _move_finger:
		_move_finger = -1
		_move_origin = _joy_home
		_move_knob_offset = Vector2.ZERO
		_move_vector = Vector2.ZERO
		emit_signal("move_changed", Vector2.ZERO)
		consumed = true
	if finger_id == _fire_finger:
		_fire_finger = -1
		emit_signal("fire_changed", false)
		consumed = true
	if finger_id == _look_finger:
		_look_finger = -1
		consumed = true
	if _button_fingers.has(finger_id):
		var bid: String = String(_button_fingers[finger_id])
		_button_fingers.erase(finger_id)
		_pressed_buttons[bid] = false
		if bid == "he":
			emit_signal("grenade_charge_released", "he_grenade")
		elif bid == "flash":
			emit_signal("grenade_charge_released", "flashbang")
		elif bid == "smoke":
			emit_signal("grenade_charge_released", "smoke_grenade")
		elif bid == "bomb":
			emit_signal("bomb_hold_changed", false)
		consumed = true
	return consumed

func _trigger_touch_haptic(duration_ms: int = 12, amplitude: float = 0.28) -> void:
	if not _is_mobile_os or DisplayServer.get_name() == "headless":
		return
	Input.vibrate_handheld(duration_ms, amplitude)

func _handle_pointer_touch(finger_id: int, pos: Vector2, pressed: bool, widgets_only: bool) -> bool:
	if pressed:
		# Clear any stale state if the browser/OS reused a finger index without delivering an end event.
		if finger_id == _move_finger or finger_id == _look_finger or finger_id == _fire_finger or _button_fingers.has(finger_id):
			_release_finger(finger_id)

		if _is_over_excluded_hud(pos):
			return false

		_finger_last_pos[finger_id] = pos

		var btn_id: String = _hit_test_button(pos)
		if not btn_id.is_empty():
			_button_fingers[finger_id] = btn_id
			_pressed_buttons[btn_id] = true
			if btn_id == "fire":
				_fire_finger = finger_id
				_trigger_touch_haptic(18, 0.45)
				emit_signal("fire_changed", true)
			elif btn_id == "jump":
				_trigger_touch_haptic()
				emit_signal("jump_pressed")
			elif btn_id == "crouch":
				_crouch_active = not _crouch_active
				_trigger_touch_haptic()
				emit_signal("crouch_toggled", _crouch_active)
			elif btn_id == "reload":
				_trigger_touch_haptic()
				emit_signal("reload_pressed")
			elif btn_id == "scope":
				_trigger_touch_haptic()
				emit_signal("scope_pressed")
			elif btn_id == "pickup":
				_trigger_touch_haptic()
				emit_signal("pickup_pressed")
			elif btn_id == "bomb":
				_trigger_touch_haptic(16, 0.38)
				emit_signal("bomb_hold_changed", true)
			elif btn_id == "he":
				_trigger_touch_haptic()
				emit_signal("grenade_charge_started", "he_grenade")
			elif btn_id == "flash":
				_trigger_touch_haptic()
				emit_signal("grenade_charge_started", "flashbang")
			elif btn_id == "smoke":
				_trigger_touch_haptic()
				emit_signal("grenade_charge_started", "smoke_grenade")
			queue_redraw()
			return true

		# Direct hit on Joystick (supports custom user-repositioned joystick anywhere on screen)
		# or Left zone floating movement joystick (never falls through to look pad).
		var direct_joy_hit: bool = pos.distance_to(_joy_home) <= _joy_radius * 1.18
		var in_left_zone: bool = (
			direct_joy_hit
			if widgets_only
			else (direct_joy_hit or (pos.x < _left_zone_max_x and pos.y >= _left_zone_min_y))
		)
		if in_left_zone:
			if _move_finger == -1:
				_move_finger = finger_id
				_move_origin = _joy_home if (widgets_only or direct_joy_hit) else _clamp_joystick_origin(pos)
				_update_joystick(pos)
				queue_redraw()
				return true
			_finger_last_pos.erase(finger_id)
			return true

		# Right zone: strictly reserved for Camera Look drag pad (real touch only).
		if not widgets_only and pos.x >= _right_zone_min_x and pos.y >= _right_zone_min_y:
			if _look_finger == -1:
				_look_finger = finger_id
				return true
			_finger_last_pos.erase(finger_id)
			return true

		_finger_last_pos.erase(finger_id)
		return false
	else:
		var consumed: bool = _release_finger(finger_id)
		if consumed:
			queue_redraw()
		return consumed

func _handle_pointer_drag(finger_id: int, pos: Vector2) -> bool:
	if finger_id == _move_finger:
		_finger_last_pos[finger_id] = pos
		_update_joystick(pos)
		queue_redraw()
		return true

	# Allow smooth camera look from dedicated look finger, or from fire finger when no separate look finger is active.
	var drives_look: bool = (finger_id == _look_finger) or (finger_id == _fire_finger and _look_finger == -1)
	if drives_look:
		var prev_pos: Vector2 = _finger_last_pos.get(finger_id, pos)
		var delta: Vector2 = pos - prev_pos
		_finger_last_pos[finger_id] = pos
		if delta.length() > MAX_LOOK_STEP_PX * _scale_factor:
			# Discard anomalous touch-index teleport spikes reported by mobile browsers.
			return true
		if delta.length_squared() > 0.01:
			var vp_h: float = size.y if size.y > 1.0 else 720.0
			var norm_delta: Vector2 = delta * (720.0 / vp_h)
			emit_signal("look_dragged", norm_delta)
		return true

	if _button_fingers.has(finger_id):
		_finger_last_pos[finger_id] = pos
		return true

	return false

func _update_joystick(pos: Vector2) -> void:
	var delta: Vector2 = pos - _move_origin
	_move_knob_offset = clamp_knob_offset(delta, _joy_radius)
	var next_vec: Vector2 = compute_stick_vector(delta, _joy_radius, DEADZONE_RATIO)
	if next_vec.distance_squared_to(_move_vector) > 0.0001:
		_move_vector = next_vec
		emit_signal("move_changed", _move_vector)

func _draw() -> void:
	if not _active and not _edit_mode:
		return

	var s: float = _scale_factor
	if _edit_mode:
		_draw_edit_backdrop()

	# 1. Left Analog Joystick
	var joy_center: Vector2 = _joy_home if _edit_mode else (_move_origin if _move_finger != -1 else _joy_home)
	var ja: float = _joy_alpha
	var ring_alpha: float = (0.78 if _move_finger != -1 else 0.48) * ja
	draw_circle(joy_center, _joy_radius, Color(0.06, 0.055, 0.048, (0.44 if _move_finger != -1 else 0.28) * ja))
	draw_arc(joy_center, _joy_radius, 0.0, TAU, 56, Color(0.949, 0.420, 0.165, ring_alpha), 2.8 * s, true)
	draw_arc(joy_center, _joy_radius * 0.48, 0.0, TAU, 36, Color(0.949, 0.420, 0.165, 0.20 * ja), 1.4 * s, true)

	# 4-way subtle directional chevrons inside joystick ring
	var chev_dist: float = _joy_radius - 17.0 * s * _joy_scale_mult
	var chev_size: float = 7.0 * s * _joy_scale_mult
	var chev_col := Color(1.000, 0.831, 0.231, 0.50 * ja)
	for angle in [0.0, PI * 0.5, PI, PI * 1.5]:
		var fwd := Vector2(cos(angle), sin(angle))
		var perp := Vector2(-fwd.y, fwd.x)
		var tip: Vector2 = joy_center + fwd * (chev_dist + chev_size * 0.55)
		var base: Vector2 = joy_center + fwd * (chev_dist - chev_size * 0.45)
		draw_polyline(
			PackedVector2Array([base - perp * chev_size, tip, base + perp * chev_size]),
			chev_col,
			2.2 * s,
			true
		)

	# Thumb knob
	var knob_pos: Vector2 = joy_center if _edit_mode else (joy_center + _move_knob_offset)
	var knob_col: Color = Color(0.949, 0.420, 0.165, 0.90 * ja) if _move_finger != -1 else Color(0.850, 0.360, 0.120, 0.62 * ja)
	draw_circle(knob_pos, _knob_radius, knob_col)
	draw_arc(knob_pos, _knob_radius, 0.0, TAU, 36, Color(0.99, 0.90, 0.54, 0.92 * ja), 2.4 * s, true)
	draw_arc(knob_pos, _knob_radius * 0.56, 0.0, TAU, 28, Color(1.0, 0.96, 0.85, 0.35 * ja), 1.4 * s, true)

	if _edit_mode:
		_draw_edit_control_chrome("joystick", joy_center, _joy_radius)

	# 2. Vector-Icon Tactical Action Buttons (no text words during gameplay; tagged in edit mode)
	_draw_action_button("fire", Color(0.84, 0.24, 0.10, 0.58), Color(0.949, 0.420, 0.165, 0.94), true, -1)
	_draw_action_button("jump", Color(0.036, 0.116, 0.182, 0.58), Color(0.949, 0.420, 0.165, 0.78), false, -1)
	_draw_action_button(
		"crouch",
		Color(0.949, 0.420, 0.165, 0.72) if (_crouch_active and not _edit_mode) else Color(0.036, 0.116, 0.182, 0.58),
		Color(1.000, 0.831, 0.231, 0.96) if (_crouch_active and not _edit_mode) else Color(0.949, 0.420, 0.165, 0.78),
		_crouch_active and not _edit_mode,
		-1
	)
	_draw_action_button("reload", Color(0.036, 0.116, 0.182, 0.58), Color(0.949, 0.420, 0.165, 0.78), false, -1)
	if not _edit_mode and _is_reloading and _buttons.has("reload"):
		var rb: Dictionary = _buttons["reload"]
		draw_arc(
			rb["center"],
			float(rb["radius"]) + 5.0 * s,
			-PI * 0.5,
			-PI * 0.5 + TAU * clampf(_reload_progress, 0.0, 1.0),
			36,
			Color("#38bdf8"),
			3.6 * s,
			true
		)

	if _can_scope or _edit_mode:
		_draw_action_button(
			"scope",
			Color(0.06, 0.36, 0.46, 0.76) if (_is_scoped and not _edit_mode) else Color(0.036, 0.116, 0.182, 0.58),
			Color("#38bdf8") if (_is_scoped and not _edit_mode) else Color(0.49, 0.83, 0.99, 0.84),
			_is_scoped and not _edit_mode,
			-1
		)

	if not _nearby_pickup_weapon_id.is_empty() or _edit_mode:
		_draw_action_button("pickup", Color(0.06, 0.30, 0.20, 0.78), Color("#34d399"), true, -1)

	if not _bomb_prompt_action.is_empty() or _edit_mode:
		var is_def: bool = (_bomb_prompt_action == "defuse") and not _edit_mode
		var b_fill: Color = Color(0.06, 0.28, 0.42, 0.84) if is_def else Color(0.42, 0.10, 0.08, 0.84)
		var b_edge: Color = Color("#38bdf8") if is_def else Color("#f87171")
		_draw_action_button("bomb", b_fill, b_edge, true, -1)
		if not _edit_mode and _bomb_action_progress > 0.01 and _buttons.has("bomb"):
			var bb: Dictionary = _buttons["bomb"]
			draw_arc(
				bb["center"],
				float(bb["radius"]) + 6.0 * s,
				-PI * 0.5,
				-PI * 0.5 + TAU * clampf(_bomb_action_progress, 0.0, 1.0),
				36,
				b_edge,
				4.2 * s,
				true
			)

	if _he_count > 0 or _edit_mode:
		var he_badge: int = 1 if _edit_mode else _he_count
		_draw_action_button("he", Color(0.32, 0.14, 0.06, 0.64), UiPalette.PRIMARY_HI, (not _edit_mode) and _grenade_charging and _grenade_charge_kind == "he_grenade", he_badge)
	if _flash_count > 0 or _edit_mode:
		var fl_badge: int = 1 if _edit_mode else _flash_count
		_draw_action_button("flash", Color(0.06, 0.20, 0.30, 0.64), Color("#38bdf8"), (not _edit_mode) and _grenade_charging and _grenade_charge_kind == "flashbang", fl_badge)
	if _smoke_count > 0 or _edit_mode:
		var sm_badge: int = 1 if _edit_mode else _smoke_count
		_draw_action_button("smoke", Color(0.16, 0.20, 0.24, 0.64), Color("#e2e8f0"), (not _edit_mode) and _grenade_charging and _grenade_charge_kind == "smoke_grenade", sm_badge)

	if not _edit_mode and _grenade_charging:
		var chg_btn_id: String = "he" if _grenade_charge_kind == "he_grenade" else ("smoke" if _grenade_charge_kind == "smoke_grenade" else "flash")
		if bool(_pressed_buttons.get("fire", false)):
			chg_btn_id = "fire"
		if _buttons.has(chg_btn_id):
			var gb: Dictionary = _buttons[chg_btn_id]
			var arc_col: Color = Color("#38bdf8") if _grenade_charge_kind == "flashbang" else (Color("#e2e8f0") if _grenade_charge_kind == "smoke_grenade" else UiPalette.ACCENT.lerp(Color("#ef4444"), _grenade_charge_ratio))
			draw_arc(
				gb["center"],
				float(gb["radius"]) + 6.0 * s,
				-PI * 0.5,
				-PI * 0.5 + TAU * clampf(_grenade_charge_ratio, 0.0, 1.0),
				36,
				arc_col,
				4.2 * s,
				true
			)

func _draw_edit_backdrop() -> void:
	var vp: Vector2 = _get_viewport_size_safe()
	var usable: Rect2 = _get_usable_rect()
	draw_rect(Rect2(Vector2.ZERO, vp), Color(0.017, 0.056, 0.087, 0.56), true)
	var step: float = 64.0 * _scale_factor
	var grid_col := Color(0.949, 0.420, 0.165, 0.09)
	var x: float = usable.position.x + step
	while x < usable.end.x:
		draw_line(Vector2(x, usable.position.y), Vector2(x, usable.end.y), grid_col, 1.0)
		x += step
	var y: float = usable.position.y + step
	while y < usable.end.y:
		draw_line(Vector2(usable.position.x, y), Vector2(usable.end.x, y), grid_col, 1.0)
		y += step
	# Center vertical guide & safe area border
	var mid_x: float = usable.position.x + usable.size.x * 0.5
	draw_line(Vector2(mid_x, usable.position.y), Vector2(mid_x, usable.end.y), Color(0.949, 0.420, 0.165, 0.22), 1.5)
	draw_rect(usable, Color(0.949, 0.420, 0.165, 0.35), false, 1.5)

func _draw_edit_control_chrome(ctrl_id: String, center: Vector2, radius: float) -> void:
	var is_sel: bool = (ctrl_id == _edit_selected_id)
	var s: float = _scale_factor
	if is_sel:
		var sel_col := Color("#38bdf8")
		var outer_r: float = radius + 7.0 * s
		draw_arc(center, outer_r, 0.0, TAU, 48, sel_col, 2.8 * s, true)
		var b_half: float = outer_r + 4.0 * s
		var tick: float = 10.0 * s
		var corners: Array[Vector2] = [
			Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)
		]
		for cdir in corners:
			var cp: Vector2 = center + Vector2(cdir.x * b_half, cdir.y * b_half)
			draw_line(cp, cp + Vector2(-cdir.x * tick, 0.0), Color("#fde047"), 2.4 * s)
			draw_line(cp, cp + Vector2(0.0, -cdir.y * tick), Color("#fde047"), 2.4 * s)

	var font: Font = _font_bold if _font_bold != null else ThemeDB.fallback_font
	if font != null:
		var lbl: String = Localization.tr_key("joycon_item_" + ctrl_id)
		var fsize: int = maxi(10, int(round(11.0 * s)))
		var tsize: Vector2 = font.get_string_size(lbl, HORIZONTAL_ALIGNMENT_CENTER, -1, fsize)
		var tag_y: float = center.y + radius + 16.0 * s
		var tag_rect := Rect2(center.x - tsize.x * 0.5 - 5.0, tag_y - tsize.y * 0.78 - 2.0, tsize.x + 10.0, tsize.y + 4.0)
		draw_rect(tag_rect, Color(0.025, 0.080, 0.125, 0.88), true)
		draw_rect(tag_rect, Color("#38bdf8") if is_sel else Color(0.949, 0.420, 0.165, 0.45), false, 1.0)
		draw_string(
			font,
			Vector2(center.x - tsize.x * 0.5, tag_y),
			lbl,
			HORIZONTAL_ALIGNMENT_LEFT,
			-1,
			fsize,
			Color("#e0f2fe") if is_sel else UiPalette.LABEL
		)

func _draw_action_button(btn_id: String, fill_col: Color, border_col: Color, emphasized: bool, badge_count: int) -> void:
	if not _buttons.has(btn_id):
		return
	var b: Dictionary = _buttons[btn_id]
	var center: Vector2 = b["center"]
	var r: float = float(b["radius"])
	var b_alpha: float = float(b.get("alpha", 1.0))
	var is_down: bool = (not _edit_mode) and bool(_pressed_buttons.get(btn_id, false))
	var draw_fill: Color = fill_col.lightened(0.22) if is_down else fill_col
	if is_down:
		draw_fill.a = minf(0.92, draw_fill.a + 0.24)
	draw_fill.a *= b_alpha
	var draw_border: Color = border_col.lightened(0.18) if is_down else border_col
	draw_border.a *= b_alpha

	draw_circle(center, r, draw_fill)
	draw_arc(center, r, 0.0, TAU, 44, draw_border, (3.4 if (emphasized or is_down) else 2.4) * _scale_factor, true)

	var icon_col := Color(0.98, 0.96, 0.92, b_alpha)
	_draw_button_icon(btn_id, center, r, icon_col, draw_border)

	if badge_count > 0:
		var b_scale: float = float(b.get("scale", 1.0))
		var badge_r: float = 12.0 * _scale_factor * clampf(b_scale, 0.75, 1.35)
		var badge_pos := center + Vector2(r * 0.68, r * 0.64)
		draw_circle(badge_pos, badge_r, Color(0.033, 0.104, 0.163, 0.94 * b_alpha))
		draw_arc(badge_pos, badge_r, 0.0, TAU, 24, draw_border, 1.8 * _scale_factor, true)
		var font: Font = _font_bold if _font_bold != null else ThemeDB.fallback_font
		if font != null:
			var fsize: int = maxi(10, int(round(13.0 * _scale_factor)))
			var btxt: String = str(badge_count)
			var tsize: Vector2 = font.get_string_size(btxt, HORIZONTAL_ALIGNMENT_CENTER, -1, fsize)
			draw_string(font, Vector2(badge_pos.x - tsize.x * 0.5, badge_pos.y + tsize.y * 0.28), btxt, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize, icon_col)

	if _edit_mode:
		_draw_edit_control_chrome(btn_id, center, r)

func _draw_button_icon(btn_id: String, c: Vector2, r: float, col: Color, accent: Color) -> void:
	var lw: float = maxf(2.0, 2.8 * _scale_factor)
	match btn_id:
		"fire":
			# Inner reticle ring + 4 tactical notches + stylized diagonal bullet silhouette
			draw_arc(c, r * 0.72, 0.0, TAU, 36, Color(1.0, 0.92, 0.75, 0.34 * col.a), 1.6 * _scale_factor, true)
			for angle in [0.0, PI * 0.5, PI, PI * 1.5]:
				var dir := Vector2(cos(angle), sin(angle))
				draw_line(c + dir * (r * 0.58), c + dir * (r * 0.80), Color(1.0, 0.92, 0.75, 0.68 * col.a), 2.2 * _scale_factor, true)
			# Angled bullet (top-right nose, bottom-left casing)
			var u := Vector2(0.7071, -0.7071)
			var v := Vector2(0.7071, 0.7071)
			var tip: Vector2 = c + u * (r * 0.44)
			var sh_l: Vector2 = c + u * (r * 0.14) - v * (r * 0.16)
			var sh_r: Vector2 = c + u * (r * 0.14) + v * (r * 0.16)
			var mid_l: Vector2 = c - u * (r * 0.24) - v * (r * 0.16)
			var mid_r: Vector2 = c - u * (r * 0.24) + v * (r * 0.16)
			var rim_l: Vector2 = c - u * (r * 0.36) - v * (r * 0.18)
			var rim_r: Vector2 = c - u * (r * 0.36) + v * (r * 0.18)
			draw_colored_polygon(PackedVector2Array([tip, sh_r, mid_r, mid_l, sh_l]), col)
			draw_line(c + u * (r * 0.10) - v * (r * 0.15), c + u * (r * 0.10) + v * (r * 0.15), Color(0.84, 0.24, 0.10, 0.85), 2.2 * _scale_factor, true)
			draw_line(rim_l, rim_r, col, 3.6 * _scale_factor, true)
		"jump":
			# Upward double chevron + ground bar
			var w: float = r * 0.36
			var base_y: float = c.y + r * 0.34
			draw_line(Vector2(c.x - w, base_y), Vector2(c.x + w, base_y), accent, lw * 1.15, true)
			var top1 := Vector2(c.x, c.y - r * 0.36)
			draw_polyline(
				PackedVector2Array([Vector2(c.x - w * 0.88, c.y - r * 0.04), top1, Vector2(c.x + w * 0.88, c.y - r * 0.04)]),
				col,
				lw * 1.25,
				true
			)
			var top2 := Vector2(c.x, c.y - r * 0.08)
			draw_polyline(
				PackedVector2Array([Vector2(c.x - w * 0.70, c.y + r * 0.18), top2, Vector2(c.x + w * 0.70, c.y + r * 0.18)]),
				col.darkened(0.08),
				lw,
				true
			)
		"crouch":
			# Downward double chevron pointing toward ground bar
			var w: float = r * 0.36
			var base_y: float = c.y + r * 0.36
			draw_line(Vector2(c.x - w, base_y), Vector2(c.x + w, base_y), accent, lw * 1.2, true)
			var tip1 := Vector2(c.x, c.y + r * 0.18)
			draw_polyline(
				PackedVector2Array([Vector2(c.x - w * 0.88, c.y - r * 0.12), tip1, Vector2(c.x + w * 0.88, c.y - r * 0.12)]),
				col,
				lw * 1.25,
				true
			)
			var tip2 := Vector2(c.x, c.y - r * 0.10)
			draw_polyline(
				PackedVector2Array([Vector2(c.x - w * 0.70, c.y - r * 0.36), tip2, Vector2(c.x + w * 0.70, c.y - r * 0.36)]),
				col.darkened(0.08),
				lw,
				true
			)
		"reload":
			# Dual circular reload arrows
			var ar: float = r * 0.42
			var head: float = r * 0.18
			draw_arc(c, ar, -PI * 0.82, -PI * 0.10, 20, col, lw * 1.1, true)
			draw_arc(c, ar, PI * 0.18, PI * 0.90, 20, col, lw * 1.1, true)
			var tip_a: Vector2 = c + Vector2(cos(-PI * 0.10), sin(-PI * 0.10)) * ar
			draw_colored_polygon(PackedVector2Array([
				tip_a + Vector2(head * 0.15, head * 0.55),
				tip_a + Vector2(head * 0.55, -head * 0.65),
				tip_a + Vector2(-head * 0.70, -head * 0.25),
			]), col)
			var tip_b: Vector2 = c + Vector2(cos(PI * 0.90), sin(PI * 0.90)) * ar
			draw_colored_polygon(PackedVector2Array([
				tip_b + Vector2(-head * 0.15, -head * 0.55),
				tip_b + Vector2(-head * 0.55, head * 0.65),
				tip_b + Vector2(head * 0.70, head * 0.25),
			]), col)
		"scope":
			# Precision sniper optic reticle
			var sr: float = r * 0.44
			draw_arc(c, sr, 0.0, TAU, 32, col, lw, true)
			for angle in [0.0, PI * 0.5, PI, PI * 1.5]:
				var dir := Vector2(cos(angle), sin(angle))
				draw_line(c + dir * (sr * 0.42), c + dir * (sr * 1.28), col, lw * 0.9, true)
			draw_circle(c, maxf(2.4, 3.0 * _scale_factor), accent)
		"pickup":
			# Dual horizontal swap arrows (weapon swap / pickup icon)
			var aw: float = r * 0.44
			var ay_top: float = c.y - r * 0.16
			var ay_bot: float = c.y + r * 0.16
			var ah: float = r * 0.18
			# Top arrow pointing right
			draw_line(Vector2(c.x - aw, ay_top), Vector2(c.x + aw * 0.65, ay_top), col, lw * 1.15, true)
			draw_colored_polygon(PackedVector2Array([
				Vector2(c.x + aw, ay_top),
				Vector2(c.x + aw - ah * 1.2, ay_top - ah),
				Vector2(c.x + aw - ah * 1.2, ay_top + ah),
			]), accent)
			# Bottom arrow pointing left
			draw_line(Vector2(c.x + aw, ay_bot), Vector2(c.x - aw * 0.65, ay_bot), col, lw * 1.15, true)
			draw_colored_polygon(PackedVector2Array([
				Vector2(c.x - aw, ay_bot),
				Vector2(c.x - aw + ah * 1.2, ay_bot - ah),
				Vector2(c.x - aw + ah * 1.2, ay_bot + ah),
			]), col)
		"bomb":
			# Giant watering can (body + spout + handle)
			var bw: float = r * 0.52
			var bh: float = r * 0.44
			var body := Rect2(c.x - bw * 0.62, c.y - bh * 0.30, bw, bh)
			draw_rect(body, col, false, lw)
			draw_line(Vector2(body.end.x, body.position.y + bh * 0.55), Vector2(c.x + r * 0.52, c.y - r * 0.30), col, lw, true)
			draw_circle(Vector2(c.x + r * 0.54, c.y - r * 0.32), r * 0.08, accent)
			draw_arc(Vector2(body.position.x + bw * 0.5, body.position.y), bw * 0.34, PI, TAU, 16, col, lw * 0.9, true)
			draw_circle(Vector2(body.position.x + bw * 0.5, body.position.y + bh * 0.55), r * 0.08, UiPalette.WHITE)
		"he":
			# Water balloon (round body + tied knot + highlight)
			var gr: float = r * 0.34
			var body_c := c + Vector2(0.0, -r * 0.04)
			draw_circle(body_c, gr, col)
			draw_colored_polygon(PackedVector2Array([
				body_c + Vector2(-gr * 0.22, gr * 0.92),
				body_c + Vector2(gr * 0.22, gr * 0.92),
				body_c + Vector2(0.0, gr * 1.30),
			]), col)
			draw_circle(body_c + Vector2(-gr * 0.38, -gr * 0.38), gr * 0.20, Color(1, 1, 1, 0.75))
			draw_arc(body_c + Vector2(0.0, gr * 1.34), r * 0.08, 0.0, PI, 10, accent, lw * 0.8, true)
		"flash":
			# Stun bubble: bubble ring with sparkle rays
			var inner_r: float = r * 0.22
			for i in range(8):
				var ang: float = float(i) * (TAU / 8.0)
				var outer_r: float = r * (0.50 if (i % 2 == 0) else 0.40)
				var dir := Vector2(cos(ang), sin(ang))
				draw_line(c + dir * (inner_r * 1.35), c + dir * outer_r, col, lw * 0.8, true)
			draw_arc(c, inner_r, 0.0, TAU, 24, col, lw, true)
			draw_circle(c + Vector2(-inner_r * 0.35, -inner_r * 0.35), inner_r * 0.22, accent)
		"smoke":
			# Smoke bubble: cluster of foam bubbles
			draw_circle(c + Vector2(-r * 0.16, r * 0.06), r * 0.22, col)
			draw_circle(c + Vector2(r * 0.18, r * 0.08), r * 0.19, col)
			draw_circle(c + Vector2(0.0, -r * 0.16), r * 0.21, col)
			draw_arc(c + Vector2(r * 0.34, -r * 0.30), r * 0.09, 0.0, TAU, 12, accent, lw * 0.7, true)
			draw_arc(c + Vector2(-r * 0.36, -r * 0.30), r * 0.06, 0.0, TAU, 12, accent, lw * 0.7, true)
