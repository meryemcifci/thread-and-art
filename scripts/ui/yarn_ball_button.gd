class_name YarnBallButton
extends BaseButton

## Juicy 3D Toy-Like Cylindrical Yarn Spool & Glossy Yarn Ball button.
## Features glossy horizontal/cylindrical specular highlights, soft ground drop-shadows,
## wound yarn grooves, crisp bold rounded pill counters, and springy scale-bounce on tap/hover!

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
	custom_minimum_size = Vector2(154, 130)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	pressed.connect(_on_pressed)
	CraftUI.attach_bounce(self)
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

	var col_base := base_color if is_unlocked else base_color.lerp(Color("#B8C8D8"), 0.24)
	var col_light := highlight_color.lightened(0.14) if is_unlocked else highlight_color.lerp(Color("#DCE6F0"), 0.24)
	var col_shadow := shadow_color if is_unlocked else shadow_color.lerp(Color("#7C8FA4"), 0.24)

	# Vibrant pulsing glow halo when unlocked & matching exposed bottom stitches
	if is_exposed_match:
		var glow_a := 0.28 + 0.18 * (0.5 + 0.5 * sin(_time * 5.2))
		var g_col := base_color.lightened(0.20)
		g_col.a = glow_a
		draw_circle(Vector2(cx, cy + 4.0), 60.0, g_col)

	if _use_spool_style:
		_draw_glossy_3d_spool(Vector2(cx, cy + press_off), col_base, col_light, col_shadow)
	else:
		_draw_glossy_3d_yarn_ball(Vector2(cx, cy + press_off), col_base, col_light, col_shadow)

	_draw_white_pill_counter(str(remaining), Vector2(cx, cy + press_off + 2.0), 25 if is_unlocked else 23)


func _draw_glossy_3d_spool(center: Vector2, c_base: Color, c_light: Color, c_shadow: Color) -> void:
	var yarn_tex := CraftUI.get_tex("res://assets/ui/toy_spool_yarn.png")
	var wood_tex := CraftUI.get_tex("res://assets/ui/toy_spool_wood.png")
	if yarn_tex != null and wood_tex != null:
		# Soft ground drop shadow beneath the 3D wooden spool
		_draw_ellipse(Vector2(center.x + 2.0, center.y + 42.0), 46.0, 14.0, Color(0.12, 0.20, 0.36, 0.24))
		var sp_sz := 124.0
		var sp_rect := Rect2(center - Vector2(sp_sz * 0.5, sp_sz * 0.52), Vector2(sp_sz, sp_sz))
		var yarn_tint := c_base.lightened(0.08) if is_unlocked else c_base.lerp(Color("#C2CEDB"), 0.28)
		var wood_tint := Color.WHITE if is_unlocked else Color(0.86, 0.88, 0.92, 0.92)
		draw_texture_rect(yarn_tex, sp_rect, false, yarn_tint)
		draw_texture_rect(wood_tex, sp_rect, false, wood_tint)
		return
	var top_y := center.y - 30.0
	var bot_y := center.y + 30.0
	var rx := 46.0
	var ry := 15.0
	var barrel_w := 38.0
	var wood_top := Color("#FAD090")
	var wood_mid := Color("#E09644")
	var wood_dark := Color("#914D12")
	var outline := Color("#4D2608")

	# Soft ground drop shadow
	_draw_ellipse(Vector2(center.x + 2.0, bot_y + 9.0), rx + 6.0, ry + 4.0, Color(0.12, 0.22, 0.38, 0.24))

	# Bottom glossy 3D wooden flange
	_draw_ellipse(Vector2(center.x, bot_y + 5.0), rx, ry, wood_dark)
	_draw_ellipse(Vector2(center.x, bot_y), rx, ry, wood_mid)
	_draw_ellipse(Vector2(center.x - 10.0, bot_y - 2.5), rx * 0.52, ry * 0.42, Color(1, 0.96, 0.86, 0.55))
	_draw_ellipse_outline(Vector2(center.x, bot_y), rx, ry, outline, 2.8)

	# Cylindrical 3D wound yarn barrel with glossy specular vertical band
	var barrel_h := bot_y - top_y
	draw_rect(Rect2(Vector2(center.x - barrel_w, top_y), Vector2(barrel_w * 2.0, barrel_h)), c_base, true)
	draw_rect(Rect2(Vector2(center.x - barrel_w + 4.0, top_y), Vector2(barrel_w * 0.56, barrel_h)), c_light * Color(1, 1, 1, 0.55), true)
	draw_rect(Rect2(Vector2(center.x - barrel_w + 10.0, top_y), Vector2(barrel_w * 0.22, barrel_h)), Color(1, 1, 1, 0.32), true)
	draw_rect(Rect2(Vector2(center.x + barrel_w * 0.34, top_y), Vector2(barrel_w * 0.66, barrel_h)), c_shadow * Color(1, 1, 1, 0.52), true)

	# Curved wound thread texture grooves
	for i in range(6):
		var cy_coil := lerpf(top_y + 8.0, bot_y - 4.0, float(i) / 5.0)
		_draw_arc_curve(Vector2(center.x, cy_coil + 2.0), barrel_w - 1.0, 7.5, c_shadow, 2.8)
		_draw_arc_curve(Vector2(center.x, cy_coil), barrel_w - 1.5, 7.0, c_base, 2.6)
		_draw_arc_curve(Vector2(center.x - barrel_w * 0.20, cy_coil - 1.3), barrel_w * 0.46, 4.5, Color(1, 1, 1, 0.48), 2.0)

	draw_line(Vector2(center.x - barrel_w, top_y), Vector2(center.x - barrel_w, bot_y), outline, 2.8, true)
	draw_line(Vector2(center.x + barrel_w, top_y), Vector2(center.x + barrel_w, bot_y), outline, 2.8, true)

	# Top glossy 3D wooden flange with specular reflection & spindle hole
	_draw_ellipse(Vector2(center.x, top_y + 4.5), rx, ry, wood_dark)
	_draw_ellipse(Vector2(center.x, top_y), rx, ry, wood_top)
	_draw_ellipse(Vector2(center.x - 12.0, top_y - 3.0), rx * 0.46, ry * 0.38, Color(1.0, 1.0, 1.0, 0.68))
	_draw_ellipse(Vector2(center.x, top_y), rx * 0.24, ry * 0.28, wood_dark)
	_draw_ellipse_outline(Vector2(center.x, top_y), rx, ry, outline, 2.8)


func _draw_glossy_3d_yarn_ball(center: Vector2, c_base: Color, c_light: Color, c_shadow: Color) -> void:
	var ball_tex := CraftUI.get_tex("res://assets/ui/toy_ball_white.png")
	if ball_tex != null:
		_draw_ellipse(Vector2(center.x + 2.0, center.y + 40.0), 44.0, 13.0, Color(0.12, 0.20, 0.36, 0.24))
		var b_sz := 130.0
		var b_rect := Rect2(center - Vector2(b_sz * 0.5, b_sz * 0.52), Vector2(b_sz, b_sz))
		var tint := c_base.lightened(0.08) if is_unlocked else c_base.lerp(Color("#C2CEDB"), 0.28)
		draw_texture_rect(ball_tex, b_rect, false, tint)
		return
	var r := 47.0
	var deep := c_shadow.darkened(0.26)
	var outline := Color("#3D2414")

	# Playful curly yarn tail
	var tail := PackedVector2Array([
		center + Vector2(r * 0.55, r * 0.68),
		center + Vector2(r * 0.88, r * 0.86),
		center + Vector2(r * 1.10, r * 0.76)
	])
	draw_polyline(tail, outline, 6.2, true)
	draw_polyline(tail, c_base, 3.6, true)

	# Soft ground drop shadow
	draw_circle(center + Vector2(2.0, 7.0), r * 0.96, Color(0.12, 0.22, 0.38, 0.24))

	# Plump 3D shaded sphere
	draw_circle(center, r, deep)
	draw_circle(center + Vector2(-2.0, -2.0), r * 0.93, c_base)

	# Layered criss-crossing wound yarn strands
	for i in range(-2, 3):
		var off := float(i) * 12.5
		var chord := sqrt(maxf(8.0, r * r - off * off)) * 0.84
		_draw_curved_strand(center + Vector2(off * 0.36, off * 0.68), chord, 0.44, c_shadow, 3.4)
		_draw_curved_strand(center + Vector2(off * 0.36, off * 0.68 - 1.8), chord * 0.94, 0.44, c_light * Color(1, 1, 1, 0.60), 2.1)

	for i in range(-2, 3):
		var off := float(i) * 13.0
		var chord := sqrt(maxf(8.0, r * r - off * off)) * 0.78
		_draw_curved_strand(center + Vector2(-off * 0.54, off * 0.48), chord, -0.68, c_shadow * Color(1, 1, 1, 0.70), 3.0)
		_draw_curved_strand(center + Vector2(-off * 0.54, off * 0.48 - 1.6), chord * 0.90, -0.68, c_light * Color(1, 1, 1, 0.52), 1.9)

	# Juicy white toy-like glossy specular highlight blobs on upper-left
	draw_circle(center + Vector2(-16.0, -17.0), 13.5, Color(1, 1, 1, 0.45))
	draw_circle(center + Vector2(-6.0, -26.0), 5.5, Color(1, 1, 1, 0.55))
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
	var font := CraftUI.get_game_font()
	var sz := font.get_string_size(txt, HORIZONTAL_ALIGNMENT_CENTER, -1, font_size)
	var pw := maxf(58.0, sz.x + 22.0)
	var ph := float(font_size) + 12.0
	var pr := Rect2(center_pos - Vector2(pw * 0.5, ph * 0.5), Vector2(pw, ph))
	var s := StyleBoxFlat.new()
	s.bg_color = Color(1.0, 1.0, 1.0, 0.97) if is_unlocked else Color(0.95, 0.97, 1.0, 0.90)
	s.border_color = Color("#2B4870")
	s.set_border_width_all(2)
	s.border_width_bottom = 4
	s.set_corner_radius_all(15)
	s.shadow_color = Color(0.12, 0.20, 0.34, 0.20)
	s.shadow_size = 5
	s.shadow_offset = Vector2(0, 2)
	s.draw(get_canvas_item(), pr)
	var txt_col := Color("#1E3454") if is_unlocked else Color("#5C6F88")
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
