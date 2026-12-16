class_name YarnBallButton
extends BaseButton

## Detailed 3D yarn ball & wooden yarn spool button for the lower 4x4 fabric board.
## Both front-row (unlocked) and back-row (waiting) items render as tactile 3D wound
## yarn balls or wooden spools with crisp high-contrast white rounded pill counters.

signal spool_tapped(spool_id: String)

var spool_id: String = ""
var color_id: String = ""
var base_color: Color = Color("#FF9F43")
var highlight_color: Color = Color("#FFCA8C")
var shadow_color: Color = Color("#CC6D14")
var remaining: int = 0
var is_unlocked: bool = false
var is_exposed_match: bool = false
var _use_spool_style: bool = true

var _time: float = 0.0
var _pulse_accum: float = 0.0


func _ready() -> void:
	custom_minimum_size = Vector2(168, 134)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	pressed.connect(_on_pressed)
	set_process(false)


func _process(delta: float) -> void:
	_time += delta
	_pulse_accum += delta
	if _pulse_accum >= 0.085:
		_pulse_accum = 0.0
		queue_redraw()


func set_exposed_match(matched: bool) -> void:
	var next := matched and is_unlocked
	if next != is_exposed_match:
		is_exposed_match = next
		set_process(is_exposed_match)
		queue_redraw()


func setup_spool(spool_data: Dictionary, color_info: Dictionary, exposed_match: bool) -> void:
	spool_id = String(spool_data.get("id", ""))
	color_id = String(spool_data.get("color", ""))
	remaining = int(spool_data.get("remaining", 0))
	is_unlocked = bool(spool_data.get("unlocked", false))
	is_exposed_match = exposed_match and is_unlocked
	base_color = Color.html(String(color_info.get("hex", "#FF9F43")))
	highlight_color = Color.html(String(color_info.get("highlight_hex", "#FFCA8C")))
	shadow_color = Color.html(String(color_info.get("shadow_hex", "#CC6D14")))
	# Mix authentic wooden spools and round 3D yarn balls across the board!
	var h := int(spool_id.hash())
	_use_spool_style = (absi(h) % 2 == 0)
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if is_unlocked else Control.CURSOR_ARROW
	set_process(is_exposed_match)
	queue_redraw()


func _on_pressed() -> void:
	if spool_id.is_empty():
		return
	spool_tapped.emit(spool_id)


func _draw() -> void:
	if spool_id.is_empty() or remaining <= 0:
		return

	var cx := size.x * 0.5
	var cy := size.y * 0.52
	var press_off := 4.0 if (button_pressed and is_unlocked) else 0.0

	# Slightly muted warmth for waiting back-row spools/balls while keeping full 3D yarn detail
	var col_base := base_color if is_unlocked else base_color.lerp(Color("#B8A58E"), 0.22)
	var col_light := highlight_color if is_unlocked else highlight_color.lerp(Color("#D8C8B4"), 0.22)
	var col_shadow := shadow_color if is_unlocked else shadow_color.lerp(Color("#7C6852"), 0.22)

	# Cozy pulsing highlight ring when unlocked & matching exposed bottom stitches
	if is_exposed_match:
		var glow_a := 0.22 + 0.16 * (0.5 + 0.5 * sin(_time * 4.8))
		var g_col := base_color
		g_col.a = glow_a
		draw_circle(Vector2(cx, cy + 4.0), 58.0, g_col)

	if _use_spool_style:
		_draw_3d_wooden_spool(Vector2(cx, cy + press_off), col_base, col_light, col_shadow)
	else:
		_draw_3d_yarn_ball(Vector2(cx, cy + press_off), col_base, col_light, col_shadow)

	# Crisp high-contrast white rounded pill label centered on the spool/yarn ball
	_draw_white_pill_counter(str(remaining), Vector2(cx, cy + press_off + 2.0), 25 if is_unlocked else 23)


func _draw_3d_wooden_spool(center: Vector2, c_base: Color, c_light: Color, c_shadow: Color) -> void:
	var top_y := center.y - 30.0
	var bot_y := center.y + 30.0
	var rx := 46.0
	var ry := 15.0
	var barrel_w := 37.0
	var wood_top := Color("#E8BA84")
	var wood_mid := Color("#C48A50")
	var wood_dark := Color("#875425")
	var outline := Color("#4A2A12")

	# Soft contact drop shadow on the padded linen board
	_draw_ellipse(Vector2(center.x + 2.0, bot_y + 8.0), rx + 5.0, ry + 3.0, Color(0.24, 0.15, 0.08, 0.24))

	# Bottom turned wooden flange
	_draw_ellipse(Vector2(center.x, bot_y + 4.5), rx, ry, wood_dark)
	_draw_ellipse(Vector2(center.x, bot_y), rx, ry, wood_mid)
	_draw_ellipse(Vector2(center.x - 8.0, bot_y - 2.0), rx * 0.55, ry * 0.45, wood_top * Color(1, 1, 1, 0.6))
	_draw_ellipse_outline(Vector2(center.x, bot_y), rx, ry, outline, 2.8)

	# Cylindrical wound yarn body with 3D cylindrical shading
	var barrel_h := bot_y - top_y
	draw_rect(Rect2(Vector2(center.x - barrel_w, top_y), Vector2(barrel_w * 2.0, barrel_h)), c_base, true)
	draw_rect(Rect2(Vector2(center.x - barrel_w, top_y), Vector2(barrel_w * 0.52, barrel_h)), c_light * Color(1, 1, 1, 0.42), true)
	draw_rect(Rect2(Vector2(center.x + barrel_w * 0.35, top_y), Vector2(barrel_w * 0.65, barrel_h)), c_shadow * Color(1, 1, 1, 0.52), true)

	# Curved wound thread coils wrapping around the wooden spool
	for i in range(6):
		var cy_coil := lerpf(top_y + 8.0, bot_y - 4.0, float(i) / 5.0)
		_draw_arc_curve(Vector2(center.x, cy_coil + 2.0), barrel_w - 1.0, 7.5, c_shadow, 2.8)
		_draw_arc_curve(Vector2(center.x, cy_coil), barrel_w - 1.5, 7.0, c_base, 2.6)
		_draw_arc_curve(Vector2(center.x - barrel_w * 0.20, cy_coil - 1.2), barrel_w * 0.44, 4.5, c_light * Color(1, 1, 1, 0.65), 1.8)

	draw_line(Vector2(center.x - barrel_w, top_y), Vector2(center.x - barrel_w, bot_y), outline, 2.8, true)
	draw_line(Vector2(center.x + barrel_w, top_y), Vector2(center.x + barrel_w, bot_y), outline, 2.8, true)

	# Top turned wooden flange with center spindle hole
	_draw_ellipse(Vector2(center.x, top_y + 4.0), rx, ry, wood_dark)
	_draw_ellipse(Vector2(center.x, top_y), rx, ry, wood_top)
	_draw_ellipse(Vector2(center.x - 10.0, top_y - 2.5), rx * 0.48, ry * 0.40, Color(1.0, 0.94, 0.82, 0.65))
	_draw_ellipse(Vector2(center.x, top_y), rx * 0.24, ry * 0.28, wood_dark)
	_draw_ellipse_outline(Vector2(center.x, top_y), rx, ry, outline, 2.8)


func _draw_3d_yarn_ball(center: Vector2, c_base: Color, c_light: Color, c_shadow: Color) -> void:
	var r := 47.0
	var deep := c_shadow.darkened(0.26)
	var outline := Color("#4A2A12")

	# Cute dangling curly yarn tail extending to the right
	var tail := PackedVector2Array([
		center + Vector2(r * 0.55, r * 0.68),
		center + Vector2(r * 0.88, r * 0.86),
		center + Vector2(r * 1.12, r * 0.78)
	])
	draw_polyline(tail, outline, 6.2, true)
	draw_polyline(tail, c_base, 3.6, true)

	# Ground drop shadow
	draw_circle(center + Vector2(2.0, 6.0), r * 0.96, Color(0.24, 0.15, 0.08, 0.24))

	# Base plush sphere
	draw_circle(center, r, deep)
	draw_circle(center + Vector2(-1.8, -1.8), r * 0.94, c_base)

	# Layered criss-crossing wound yarn bundles wrapping around the sphere
	for i in range(-2, 3):
		var off := float(i) * 12.5
		var chord := sqrt(maxf(8.0, r * r - off * off)) * 0.84
		_draw_curved_strand(center + Vector2(off * 0.36, off * 0.68), chord, 0.44, c_shadow, 3.4)
		_draw_curved_strand(center + Vector2(off * 0.36, off * 0.68 - 1.8), chord * 0.94, 0.44, c_light * Color(1, 1, 1, 0.55), 2.0)

	for i in range(-2, 3):
		var off := float(i) * 13.0
		var chord := sqrt(maxf(8.0, r * r - off * off)) * 0.78
		_draw_curved_strand(center + Vector2(-off * 0.54, off * 0.48), chord, -0.68, c_shadow * Color(1, 1, 1, 0.72), 3.0)
		_draw_curved_strand(center + Vector2(-off * 0.54, off * 0.48 - 1.6), chord * 0.90, -0.68, c_light * Color(1, 1, 1, 0.50), 1.8)

	# Soft top-left plush specular sheen + crisp outline
	draw_circle(center + Vector2(-15.0, -16.0), 12.0, c_light * Color(1, 1, 1, 0.46))
	draw_arc(center, r, 0.0, TAU, 30, outline, 2.8, true)


func _draw_curved_strand(mid: Vector2, half_len: float, angle: float, col: Color, width: float) -> void:
	var dir := Vector2(cos(angle), sin(angle))
	var perp := Vector2(-dir.y, dir.x)
	var pts := PackedVector2Array()
	for i in range(8):
		var t := lerpf(-1.0, 1.0, float(i) / 7.0)
		var bend := (1.0 - t * t) * half_len * 0.24
		pts.append(mid + dir * (t * half_len) + perp * bend)
	draw_polyline(pts, col, width, true)


func _draw_white_pill_counter(txt: String, center_pos: Vector2, font_size: int) -> void:
	var font := ThemeDB.fallback_font
	var sz := font.get_string_size(txt, HORIZONTAL_ALIGNMENT_CENTER, -1, font_size)
	var pw := maxf(58.0, sz.x + 22.0)
	var ph := float(font_size) + 12.0
	var pr := Rect2(center_pos - Vector2(pw * 0.5, ph * 0.5), Vector2(pw, ph))
	var s := StyleBoxFlat.new()
	s.bg_color = Color(1.0, 0.99, 0.96, 0.96) if is_unlocked else Color(0.96, 0.93, 0.87, 0.90)
	s.border_color = Color("#5A381C")
	s.set_border_width_all(2)
	s.border_width_bottom = 3
	s.set_corner_radius_all(14)
	s.shadow_color = Color(0.20, 0.12, 0.05, 0.18)
	s.shadow_size = 4
	s.shadow_offset = Vector2(0, 2)
	s.draw(get_canvas_item(), pr)
	var txt_col := Color("#3A2010") if is_unlocked else Color("#6D533C")
	draw_string(font, Vector2(center_pos.x - sz.x * 0.5, center_pos.y + sz.y * 0.28), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, txt_col)


func _draw_arc_curve(center: Vector2, rx: float, ry: float, col: Color, width: float) -> void:
	var pts := PackedVector2Array()
	for i in range(13):
		var a := lerpf(0.12, PI - 0.12, float(i) / 12.0)
		pts.append(center + Vector2(cos(a) * rx, sin(a) * ry))
	draw_polyline(pts, col, width, true)


func _draw_ellipse(center: Vector2, rx: float, ry: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for i in range(28):
		var a := (TAU * float(i)) / 28.0
		pts.append(center + Vector2(cos(a) * rx, sin(a) * ry))
	draw_colored_polygon(pts, col)


func _draw_ellipse_outline(center: Vector2, rx: float, ry: float, col: Color, width: float) -> void:
	var pts := PackedVector2Array()
	for i in range(29):
		var a := (TAU * float(i % 28)) / 28.0
		pts.append(center + Vector2(cos(a) * rx, sin(a) * ry))
	draw_polyline(pts, col, width, true)
