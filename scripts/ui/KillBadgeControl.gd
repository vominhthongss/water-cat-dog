class_name KillBadgeControl
extends Control

## Tactical 5-point star Kill Mark & Multi-Kill streak indicator rendered at bottom-center HUD.
## Kill 1: fills 1 arm of the 5-point star with no text or announcement.
## Show a localized splash streak from the second hit onward.

const DISPLAY_DURATION: float = 2.65
const FADE_DURATION: float = 0.55
const POP_DURATION: float = 0.22

var streak_count: int = 0
var filled_arms: int = 0
var banner_text: String = ""
var is_headshot_kill: bool = false

var _display_timer: float = 0.0
var _anim_age: float = 0.0
var _badge_font: Font = null

static func get_streak_title(count: int) -> String:
	if count <= 1:
		return ""
	return Localization.tr_key("streak_splash") % count

static func get_filled_arms(count: int) -> int:
	return clampi(count, 0, 5)

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false

func set_badge_font(font: Font) -> void:
	_badge_font = font

func trigger_kill(streak: int, headshot: bool = false) -> void:
	if streak <= 0:
		clear_badge()
		return
	streak_count = streak
	filled_arms = get_filled_arms(streak)
	banner_text = get_streak_title(streak)
	is_headshot_kill = headshot
	_display_timer = DISPLAY_DURATION
	_anim_age = 0.0
	visible = true
	queue_redraw()

func clear_badge() -> void:
	streak_count = 0
	filled_arms = 0
	banner_text = ""
	is_headshot_kill = false
	_display_timer = 0.0
	_anim_age = 0.0
	visible = false

func _process(delta: float) -> void:
	if not visible or _display_timer <= 0.0:
		return
	_display_timer -= delta
	_anim_age += delta
	if _display_timer <= 0.0:
		_display_timer = 0.0
		visible = false
		return
	queue_redraw()

func _get_palette(streak: int) -> Dictionary:
	if streak <= 1:
		return {
			"light": Color("#fde047"),
			"dark": Color("#d97706"),
			"glow": Color(0.98, 0.78, 0.20, 0.28),
			"rim": Color("#fef08a"),
			"text": Color("#fde68a"),
		}
	elif streak == 2:
		return {
			"light": Color("#fbbf24"),
			"dark": Color("#ea580c"),
			"glow": Color(0.98, 0.56, 0.12, 0.36),
			"rim": Color("#fde68a"),
			"text": Color("#fbbf24"),
		}
	elif streak == 3:
		return {
			"light": Color("#fb923c"),
			"dark": Color("#dc2626"),
			"glow": Color(0.96, 0.34, 0.14, 0.42),
			"rim": Color("#fed7aa"),
			"text": Color("#fb923c"),
		}
	elif streak == 4:
		return {
			"light": Color("#f87171"),
			"dark": Color("#b91c1c"),
			"glow": Color(0.94, 0.22, 0.22, 0.48),
			"rim": Color("#fecaca"),
			"text": Color("#f87171"),
		}
	else:
		return {
			"light": Color("#fef08a"),
			"dark": Color("#dc2626"),
			"glow": Color(1.0, 0.45, 0.15, 0.56),
			"rim": Color("#ffffff"),
			"text": Color("#fef08a"),
		}

func _draw() -> void:
	if not visible or filled_arms <= 0:
		return

	var alpha: float = clampf(_display_timer / FADE_DURATION, 0.0, 1.0)
	var pop_t: float = clampf(_anim_age / POP_DURATION, 0.0, 1.0)
	var scale_factor: float = 1.0
	if pop_t < 1.0:
		# Smooth pop overshoot: 1.38 -> 0.96 -> 1.0
		var inv: float = 1.0 - pop_t
		scale_factor = 1.0 + 0.38 * inv * inv * cos(pop_t * PI * 1.15)

	var pal: Dictionary = _get_palette(streak_count)
	var center := Vector2(size.x * 0.5, 42.0)
	var outer_r: float = 30.0 * scale_factor
	var inner_r: float = outer_r * 0.41

	# Outer tactical backing ring & pulse halo
	var glow_col: Color = pal["glow"]
	glow_col.a *= alpha
	draw_circle(center, outer_r * 1.18, Color(glow_col.r, glow_col.g, glow_col.b, glow_col.a * 0.42))
	draw_circle(center, outer_r * 0.86, Color(0.05, 0.05, 0.06, 0.62 * alpha))

	if _anim_age < 0.36:
		var pulse_t: float = _anim_age / 0.36
		var ring_r: float = outer_r * (0.85 + pulse_t * 0.72)
		var ring_col: Color = pal["rim"]
		ring_col.a = (1.0 - pulse_t) * 0.65 * alpha
		draw_arc(center, ring_r, 0.0, TAU, 36, ring_col, 2.2, true)

	# Dark subtle octagon/ring border behind star
	draw_arc(center, outer_r * 0.88, 0.0, TAU, 32, Color(0.75, 0.72, 0.66, 0.30 * alpha), 1.4, true)

	# Compute 5-pointed star vertices (index 0 at top -90 deg, clockwise)
	var tips: Array[Vector2] = []
	var valleys: Array[Vector2] = []
	for k in range(5):
		var a_tip: float = -PI * 0.5 + float(k) * (TAU / 5.0)
		var a_val: float = a_tip + PI / 5.0
		tips.append(center + Vector2(cos(a_tip), sin(a_tip)) * outer_r)
		valleys.append(center + Vector2(cos(a_val), sin(a_val)) * inner_r)

	var unlit_light := Color(0.24, 0.25, 0.28, 0.88 * alpha)
	var unlit_dark := Color(0.13, 0.14, 0.16, 0.90 * alpha)
	var lit_light: Color = pal["light"]
	lit_light.a = alpha
	var lit_dark: Color = pal["dark"]
	lit_dark.a = alpha

	var flash_strength: float = clampf(1.0 - _anim_age / 0.24, 0.0, 1.0)
	var newest_arm_idx: int = filled_arms - 1

	# Draw each of the 5 arms with 2-facet metallic bevel
	for k in range(5):
		var p_tip: Vector2 = tips[k]
		var v_left: Vector2 = valleys[(k + 4) % 5]
		var v_right: Vector2 = valleys[k]
		var is_lit: bool = k < filled_arms

		var c_left: Color = lit_light if is_lit else unlit_light
		var c_right: Color = lit_dark if is_lit else unlit_dark

		if is_lit and k == newest_arm_idx and flash_strength > 0.0:
			c_left = c_left.lerp(Color(1.0, 1.0, 1.0, alpha), flash_strength * 0.65)
			c_right = c_right.lerp(Color(1.0, 0.96, 0.78, alpha), flash_strength * 0.45)

		draw_colored_polygon(PackedVector2Array([center, v_left, p_tip]), c_left)
		draw_colored_polygon(PackedVector2Array([center, p_tip, v_right]), c_right)

		# Crisp edge outlines for each arm
		var edge_col: Color = pal["rim"] if is_lit else Color(0.42, 0.40, 0.38, 0.75)
		edge_col.a *= alpha
		draw_line(v_left, p_tip, edge_col, 1.7 if is_lit else 1.1, true)
		draw_line(p_tip, v_right, edge_col, 1.7 if is_lit else 1.1, true)
		draw_line(center, p_tip, Color(1.0, 1.0, 1.0, (0.38 if is_lit else 0.12) * alpha), 1.0, true)

	# Small center medallion dot (gold/crimson for headshot accent)
	var core_col: Color = Color("#ef4444") if is_headshot_kill else Color("#fef3c7")
	core_col.a = 0.92 * alpha
	draw_circle(center, 3.6 * scale_factor, Color(0.08, 0.07, 0.06, 0.85 * alpha))
	draw_circle(center, 2.3 * scale_factor, core_col)

	# Multi-kill text ONLY from 2+ consecutive kills (kill 1 stays silent with no text)
	if not banner_text.is_empty():
		var font: Font = _badge_font if _badge_font != null else ThemeDB.fallback_font
		var font_size: int = 19 if streak_count >= 3 else 17
		var text_size: Vector2 = font.get_string_size(banner_text, HORIZONTAL_ALIGNMENT_CENTER, -1, font_size)
		var tx: float = (size.x - text_size.x) * 0.5
		var ty: float = center.y + outer_r + 22.0

		# Soft dark backing pill behind multi-kill text for legibility over bright desert/snow floors
		var pill_rect := Rect2(tx - 14.0, ty - text_size.y + 1.0, text_size.x + 28.0, text_size.y + 8.0)
		draw_rect(pill_rect, Color(0.05, 0.04, 0.04, 0.68 * alpha), true)
		var border_col: Color = pal["text"]
		border_col.a = 0.65 * alpha
		draw_rect(pill_rect, border_col, false, 1.2)

		# Shadow + main bold text
		draw_string(font, Vector2(tx + 1.5, ty + 1.5), banner_text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, Color(0.0, 0.0, 0.0, 0.88 * alpha))
		var txt_col: Color = pal["text"]
		txt_col.a = alpha
		draw_string(font, Vector2(tx, ty), banner_text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, txt_col)
