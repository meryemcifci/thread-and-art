class_name BoosterDock
extends PanelContainer

## Plush stitched green-and-cream fabric bottom booster dock with 3 circular wooden-rimmed
## craft power-up buttons: detailed purple wooden spool (Makara), pink shuffle arrows (Karıştır),
## and craft scissors (Makas).

signal spool_booster_pressed()
signal shuffle_booster_pressed()
signal scissors_booster_pressed()

var _btns: Array[_BoosterBtn] = []


func _ready() -> void:
	var s := StyleBoxEmpty.new()
	s.content_margin_left = 40.0
	s.content_margin_right = 40.0
	s.content_margin_top = 12.0
	s.content_margin_bottom = 12.0
	add_theme_stylebox_override("panel", s)

	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 44)
	add_child(row)

	var b1 := _BoosterBtn.new("spool", "Makara", 20)
	b1.pressed.connect(func() -> void: spool_booster_pressed.emit())
	row.add_child(b1)

	var b2 := _BoosterBtn.new("shuffle", "Karıştır", 15)
	b2.pressed.connect(func() -> void: shuffle_booster_pressed.emit())
	row.add_child(b2)

	var b3 := _BoosterBtn.new("scissors", "Makas", 20)
	b3.pressed.connect(func() -> void: scissors_booster_pressed.emit())
	row.add_child(b3)

	_btns = [b1, b2, b3]


func refresh_language() -> void:
	if _btns.size() < 3:
		return
	_btns[0].set_label("Makara" if Loc.lang == "tr" else "Spool")
	_btns[1].set_label("Karıştır" if Loc.lang == "tr" else "Shuffle")
	_btns[2].set_label("Makas" if Loc.lang == "tr" else "Scissors")


func _draw() -> void:
	# Outer stitched cream fabric hem strip across bottom
	var cream_r := Rect2(Vector2(0, 42.0), Vector2(size.x, size.y - 42.0))
	draw_rect(cream_r, Color("#F6E9D2"), true)
	draw_line(Vector2(0, 42.0), Vector2(size.x, 42.0), Color("#C6AD88"), 3.0, true)
	CraftUI._draw_dashed_line(self, Vector2(12.0, 52.0), Vector2(size.x - 12.0, 52.0), Color("#B8986E"), 2.0, 10.0, 7.0)

	# Decorative craft wooden buttons sewn onto left & right cream wings
	for bx: float in [42.0, size.x - 42.0]:
		var bc := Vector2(bx, size.y - 44.0)
		draw_circle(bc + Vector2(0, 2.0), 17.0, Color(0.28, 0.18, 0.08, 0.22))
		draw_circle(bc, 17.0, Color("#D69E60"))
		draw_arc(bc, 17.0, 0.0, TAU, 20, Color("#875425"), 2.4, true)
		draw_arc(bc, 12.0, 0.0, TAU, 16, Color("#F2CFA0"), 1.6, true)
		for hole in [Vector2(-4, -4), Vector2(4, -4), Vector2(-4, 4), Vector2(4, 4)]:
			draw_circle(bc + hole, 2.0, Color("#613615"))

	# Center curved plush stitched green fabric dock
	var dock_margin := 96.0
	var dock_r := Rect2(Vector2(dock_margin, 24.0), Vector2(size.x - dock_margin * 2.0, size.y - 24.0))
	var gs := StyleBoxFlat.new()
	gs.bg_color = Color("#7DA85E")
	gs.border_color = Color("#517837")
	gs.border_width_top = 4
	gs.border_width_left = 4
	gs.border_width_right = 4
	gs.corner_radius_top_left = 36
	gs.corner_radius_top_right = 36
	gs.shadow_color = Color(0.20, 0.16, 0.08, 0.22)
	gs.shadow_size = 10
	gs.shadow_offset = Vector2(0, -3)
	gs.draw(get_canvas_item(), dock_r)

	# Subtle woven felt cross-hatch on green fabric dock
	var y := dock_r.position.y + 12.0
	while y < dock_r.end.y:
		draw_line(Vector2(dock_r.position.x + 14.0, y), Vector2(dock_r.end.x - 14.0, y), Color(1, 1, 1, 0.08), 1.2)
		y += 10.0

	# Dashed cream fabric stitching along the curved green dock rim
	CraftUI.draw_dashed_rounded_rect(self, Rect2(dock_r.position + Vector2(9, 9), dock_r.size - Vector2(18, 6)), 26.0, Color("#E3F5D0"), 2.1)


class _BoosterBtn extends BaseButton:
	var kind: String = "spool"
	var title_text: String = "Makara"
	var cost: int = 20

	func _init(p_kind: String, p_title: String, p_cost: int) -> void:
		kind = p_kind
		title_text = p_title
		cost = p_cost
		custom_minimum_size = Vector2(186, 152)
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	func set_label(t: String) -> void:
		title_text = t
		queue_redraw()

	func _draw() -> void:
		var py := 4.0 if button_pressed else 0.0
		var c := Vector2(size.x * 0.5, 56.0 + py)
		var r := 52.0

		# Drop shadow
		draw_circle(c + Vector2(0, 5), r, Color(0.15, 0.12, 0.06, 0.26))

		# Turned wooden circular rim
		draw_circle(c, r, Color("#C48A52"))
		draw_arc(c, r, 0.0, TAU, 32, Color("#6B3E1C"), 3.6, true)

		# Inner cream/pink disc
		var inner_c := Color("#FF8CA8") if kind == "shuffle" else Color("#FCF4E4")
		draw_circle(c, r - 7.5, inner_c)
		draw_arc(c, r - 7.5, 0.0, TAU, 28, Color("#A87344"), 2.2, true)

		if kind == "spool":
			_draw_detailed_purple_spool(c)
		elif kind == "shuffle":
			draw_polyline(PackedVector2Array([c + Vector2(-22, 12), c + Vector2(-4, 12), c + Vector2(6, -12), c + Vector2(22, -12)]), Color("#FFF4E4"), 6.8, true)
			draw_polyline(PackedVector2Array([c + Vector2(-22, -12), c + Vector2(-4, -12), c + Vector2(6, 12), c + Vector2(22, 12)]), Color("#FFF4E4"), 6.8, true)
			draw_colored_polygon(PackedVector2Array([c + Vector2(18, -22), c + Vector2(29, -12), c + Vector2(18, -2)]), Color("#FFF4E4"))
			draw_colored_polygon(PackedVector2Array([c + Vector2(18, 2), c + Vector2(29, 12), c + Vector2(18, 22)]), Color("#FFF4E4"))
		elif kind == "scissors":
			# Detailed steel craft scissors with warm orange-coral handles
			draw_line(c + Vector2(-14, 10), c + Vector2(20, -20), Color("#7D8894"), 7.0, true)
			draw_line(c + Vector2(-14, 10), c + Vector2(20, -20), Color("#E2E8F0"), 3.5, true)
			draw_line(c + Vector2(-2, 16), c + Vector2(20, -20), Color("#7D8894"), 6.5, true)
			draw_line(c + Vector2(-2, 16), c + Vector2(20, -20), Color("#CBD5E1"), 3.2, true)
			draw_circle(c + Vector2(4, -2), 3.8, Color("#4A5568"))
			draw_arc(c + Vector2(-18, 16), 9.5, 0.0, TAU, 18, Color("#A6341C"), 6.2, true)
			draw_arc(c + Vector2(-18, 16), 9.5, 0.0, TAU, 18, Color("#EB6344"), 3.6, true)
			draw_arc(c + Vector2(2, 22), 9.5, 0.0, TAU, 18, Color("#A6341C"), 6.2, true)
			draw_arc(c + Vector2(2, 22), 9.5, 0.0, TAU, 18, Color("#EB6344"), 3.6, true)

		# Small green "+" / cost badge on bottom-right of circle
		var badge_c := c + Vector2(36.0, 32.0)
		draw_circle(badge_c + Vector2(0, 2), 18.0, Color(0.15, 0.12, 0.06, 0.24))
		draw_circle(badge_c, 18.0, Color("#56CC0A"))
		draw_arc(badge_c, 18.0, 0.0, TAU, 20, Color("#2A6E04"), 2.5, true)
		var font := ThemeDB.fallback_font
		var c_txt := str(cost)
		var c_sz := font.get_string_size(c_txt, HORIZONTAL_ALIGNMENT_CENTER, -1, 18)
		draw_string(font, badge_c + Vector2(-c_sz.x * 0.5, 6.0), c_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color.WHITE)

		# Crisp white label below circle
		var t_sz := font.get_string_size(title_text, HORIZONTAL_ALIGNMENT_CENTER, -1, 24)
		var t_pos := Vector2((size.x - t_sz.x) * 0.5, size.y - 10.0)
		draw_string(font, t_pos + Vector2(0, 2), title_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color("#2E4D1C"))
		draw_string(font, t_pos, title_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color.WHITE)

	func _draw_detailed_purple_spool(c: Vector2) -> void:
		## Detailed tilted 3D wooden yarn spool with wound purple thread coils & dangling yarn tail!
		var outline := Color("#4A2A12")
		var wood_light := Color("#E8BA84")
		var wood_mid := Color("#C48A50")
		var wood_dark := Color("#875425")
		var p_base := Color("#9B6BD6")
		var p_light := Color("#C9A6F5")
		var p_dark := Color("#653B9E")

		# Curly loose purple yarn tail below spool
		var tail := PackedVector2Array([
			c + Vector2(10, 18),
			c + Vector2(22, 24),
			c + Vector2(12, 30),
			c + Vector2(-8, 28)
		])
		draw_polyline(tail, p_dark, 5.2, true)
		draw_polyline(tail, p_base, 3.0, true)

		# Bottom wooden flange ellipse
		_draw_small_ellipse(c + Vector2(0, 17), 24.0, 9.5, wood_dark)
		_draw_small_ellipse(c + Vector2(0, 14), 24.0, 9.5, wood_mid)
		_draw_small_ellipse_outline(c + Vector2(0, 14), 24.0, 9.5, outline, 2.2)

		# Cylindrical purple wound thread barrel
		draw_rect(Rect2(c + Vector2(-17, -15), Vector2(34, 29)), p_base, true)
		draw_rect(Rect2(c + Vector2(-17, -15), Vector2(10, 29)), p_light * Color(1, 1, 1, 0.50), true)
		draw_rect(Rect2(c + Vector2(6, -15), Vector2(11, 29)), p_dark * Color(1, 1, 1, 0.55), true)
		# Wound thread coil arcs across the barrel
		for i in range(5):
			var yy := lerpf(c.y - 10.0, c.y + 11.0, float(i) / 4.0)
			draw_line(Vector2(c.x - 16.0, yy), Vector2(c.x + 16.0, yy + 2.0), p_dark, 2.2, true)
			draw_line(Vector2(c.x - 14.0, yy - 1.5), Vector2(c.x + 4.0, yy), p_light * Color(1, 1, 1, 0.65), 1.5, true)
		draw_line(c + Vector2(-17, -15), c + Vector2(-17, 14), outline, 2.2, true)
		draw_line(c + Vector2(17, -15), c + Vector2(17, 14), outline, 2.2, true)

		# Top wooden flange ellipse with spindle hole
		_draw_small_ellipse(c + Vector2(0, -13), 24.0, 9.5, wood_dark)
		_draw_small_ellipse(c + Vector2(0, -16), 24.0, 9.5, wood_light)
		_draw_small_ellipse(c + Vector2(0, -16), 6.5, 3.0, wood_dark)
		_draw_small_ellipse_outline(c + Vector2(0, -16), 24.0, 9.5, outline, 2.2)

	func _draw_small_ellipse(center: Vector2, rx: float, ry: float, col: Color) -> void:
		var pts := PackedVector2Array()
		for i in range(20):
			var a := (TAU * float(i)) / 20.0
			pts.append(center + Vector2(cos(a) * rx, sin(a) * ry))
		draw_colored_polygon(pts, col)

	func _draw_small_ellipse_outline(center: Vector2, rx: float, ry: float, col: Color, width: float) -> void:
		var pts := PackedVector2Array()
		for i in range(21):
			var a := (TAU * float(i % 20)) / 20.0
			pts.append(center + Vector2(cos(a) * rx, sin(a) * ry))
		draw_polyline(pts, col, width, true)
