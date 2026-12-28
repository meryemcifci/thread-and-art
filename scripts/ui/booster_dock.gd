class_name BoosterDock
extends PanelContainer

## Royal Match / Candy Crush style puffy 3D bottom booster dock.
## Features 3 vibrant, glossy, thick-lipped 3D buttons (Makara, Karıştır, Makas)
## with white top specular highlights, deep 3D bottom lips, and springy scale-bounce animations!

signal spool_booster_pressed()
signal shuffle_booster_pressed()
signal scissors_booster_pressed()

var _btns: Array[_BoosterBtn] = []


func _ready() -> void:
	var s := StyleBoxEmpty.new()
	s.content_margin_left = 24.0
	s.content_margin_right = 24.0
	s.content_margin_top = 12.0
	s.content_margin_bottom = 14.0
	add_theme_stylebox_override("panel", s)

	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 22)
	add_child(row)

	var b1 := _BoosterBtn.new("spool", "Makara", 20, Color("#9C52F2"), Color("#561B9E"))
	b1.pressed.connect(func() -> void: spool_booster_pressed.emit())
	row.add_child(b1)

	var b2 := _BoosterBtn.new("shuffle", "Karıştır", 15, Color("#FF4F8E"), Color("#A8174D"))
	b2.pressed.connect(func() -> void: shuffle_booster_pressed.emit())
	row.add_child(b2)

	var b3 := _BoosterBtn.new("scissors", "Makas", 20, Color("#FF7D2E"), Color("#B03D08"))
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
	# Sleek curved glossy pastel-white dock tray at bottom
	var dock_r := Rect2(Vector2(14.0, 22.0), Vector2(size.x - 28.0, size.y - 22.0))
	var ds := StyleBoxFlat.new()
	ds.bg_color = Color(0.96, 0.99, 1.0, 0.92)
	ds.border_color = Color("#7CC0F2")
	ds.border_width_top = 5
	ds.border_width_left = 4
	ds.border_width_right = 4
	ds.corner_radius_top_left = 36
	ds.corner_radius_top_right = 36
	ds.shadow_color = Color(0.14, 0.24, 0.44, 0.22)
	ds.shadow_size = 12
	ds.shadow_offset = Vector2(0, -4)
	ds.draw(get_canvas_item(), dock_r)

	# White glossy reflection strip along top edge of dock
	draw_rect(Rect2(Vector2(44.0, 28.0), Vector2(size.x - 88.0, 6.0)), Color(1, 1, 1, 0.72), true)


class _BoosterBtn extends BaseButton:
	var kind: String = "spool"
	var title_text: String = "Makara"
	var cost: int = 20
	var base_col: Color = Color("#9C52F2")
	var lip_col: Color = Color("#561B9E")

	func _init(p_kind: String, p_title: String, p_cost: int, p_base: Color, p_lip: Color) -> void:
		kind = p_kind
		title_text = p_title
		cost = p_cost
		base_col = p_base
		lip_col = p_lip
		custom_minimum_size = Vector2(218, 134)
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		CraftUI.attach_bounce(self)

	func set_label(t: String) -> void:
		title_text = t
		queue_redraw()

	func _draw() -> void:
		var py := 5.0 if button_pressed else 0.0
		var r := Rect2(Vector2(4, 6 + py), Vector2(size.x - 8, size.y - 14 - py))

		# Juicy puffy 3D Candy Crush / Royal Match button body with thick 3D bottom lip!
		var s := StyleBoxFlat.new()
		s.bg_color = base_col
		s.border_color = lip_col
		s.set_border_width_all(4)
		s.border_width_bottom = 5 if button_pressed else 12
		s.set_corner_radius_all(30)
		s.shadow_color = Color(0.10, 0.16, 0.30, 0.28)
		s.shadow_size = 10
		s.shadow_offset = Vector2(0, 5)
		s.draw(get_canvas_item(), r)

		# Bright white glossy top specular highlight pill
		var hi := StyleBoxFlat.new()
		hi.bg_color = Color(1, 1, 1, 0.34)
		hi.set_corner_radius_all(20)
		hi.draw(get_canvas_item(), Rect2(r.position + Vector2(14, 6), Vector2(r.size.x - 28, r.size.y * 0.34)))

		# Crisp custom booster icon centered in upper half
		var c := Vector2(r.position.x + r.size.x * 0.5, r.position.y + r.size.y * 0.39)
		if kind == "spool":
			_draw_3d_purple_spool(c)
		elif kind == "shuffle":
			draw_polyline(PackedVector2Array([c + Vector2(-24, 12), c + Vector2(-4, 12), c + Vector2(6, -12), c + Vector2(24, -12)]), lip_col, 9.0, true)
			draw_polyline(PackedVector2Array([c + Vector2(-24, -12), c + Vector2(-4, -12), c + Vector2(6, 12), c + Vector2(24, 12)]), lip_col, 9.0, true)
			draw_polyline(PackedVector2Array([c + Vector2(-24, 12), c + Vector2(-4, 12), c + Vector2(6, -12), c + Vector2(24, -12)]), Color.WHITE, 6.2, true)
			draw_polyline(PackedVector2Array([c + Vector2(-24, -12), c + Vector2(-4, -12), c + Vector2(6, 12), c + Vector2(24, 12)]), Color.WHITE, 6.2, true)
			draw_colored_polygon(PackedVector2Array([c + Vector2(20, -22), c + Vector2(32, -12), c + Vector2(20, -2)]), Color.WHITE)
			draw_colored_polygon(PackedVector2Array([c + Vector2(20, 2), c + Vector2(32, 12), c + Vector2(20, 22)]), Color.WHITE)
		elif kind == "scissors":
			draw_line(c + Vector2(-14, 10), c + Vector2(22, -20), Color("#E2ECF5"), 7.5, true)
			draw_line(c + Vector2(-2, 16), c + Vector2(22, -20), Color.WHITE, 6.0, true)
			draw_circle(c + Vector2(4, -2), 4.0, Color("#4A5568"))
			draw_arc(c + Vector2(-18, 16), 9.5, 0.0, TAU, 18, Color("#8F2608"), 6.2, true)
			draw_arc(c + Vector2(-18, 16), 9.5, 0.0, TAU, 18, Color("#FFE066"), 3.6, true)
			draw_arc(c + Vector2(2, 22), 9.5, 0.0, TAU, 18, Color("#8F2608"), 6.2, true)
			draw_arc(c + Vector2(2, 22), 9.5, 0.0, TAU, 18, Color("#FFE066"), 3.6, true)

		# Glossy candy-green cost badge perched at top-right corner
		var badge_c := Vector2(r.end.x - 16.0, r.position.y + 14.0)
		draw_circle(badge_c + Vector2(0, 3), 20.0, Color(0.10, 0.20, 0.08, 0.28))
		draw_circle(badge_c, 20.0, Color("#45D12A"))
		draw_arc(badge_c, 20.0, 0.0, TAU, 22, Color("#1D750B"), 2.8, true)
		var font := CraftUI.get_game_font()
		var c_txt := str(cost)
		var c_sz := font.get_string_size(c_txt, HORIZONTAL_ALIGNMENT_CENTER, -1, 19)
		draw_string(font, badge_c + Vector2(-c_sz.x * 0.5, 6.5), c_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 19, Color.WHITE)

		# Bold white outlined label in lower half of button
		var t_sz := font.get_string_size(title_text, HORIZONTAL_ALIGNMENT_CENTER, -1, 25)
		var t_pos := Vector2(r.position.x + (r.size.x - t_sz.x) * 0.5, r.end.y - 20.0)
		for off in [Vector2(-2, 0), Vector2(2, 0), Vector2(0, -2), Vector2(0, 2), Vector2(0, 3)]:
			draw_string(font, t_pos + off, title_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 25, lip_col)
		draw_string(font, t_pos, title_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 25, Color.WHITE)

	func _draw_3d_purple_spool(c: Vector2) -> void:
		var outline := Color("#4A1B7A")
		var wood_light := Color("#FFE2A6")
		var wood_mid := Color("#E59F4E")
		var wood_dark := Color("#8F4E12")
		_draw_small_ellipse(c + Vector2(0, 17), 24.0, 9.0, wood_dark)
		_draw_small_ellipse(c + Vector2(0, 14), 24.0, 9.0, wood_mid)
		_draw_small_ellipse_outline(c + Vector2(0, 14), 24.0, 9.0, outline, 2.2)
		draw_rect(Rect2(c + Vector2(-17, -15), Vector2(34, 29)), Color("#F6C9FF"), true)
		draw_rect(Rect2(c + Vector2(-17, -15), Vector2(12, 29)), Color.WHITE * Color(1, 1, 1, 0.55), true)
		for i in range(4):
			var yy := lerpf(c.y - 9.0, c.y + 10.0, float(i) / 3.0)
			draw_line(Vector2(c.x - 16.0, yy), Vector2(c.x + 16.0, yy + 2.0), Color("#B870E8"), 2.2, true)
		draw_line(c + Vector2(-17, -15), c + Vector2(-17, 14), outline, 2.2, true)
		draw_line(c + Vector2(17, -15), c + Vector2(17, 14), outline, 2.2, true)
		_draw_small_ellipse(c + Vector2(0, -13), 24.0, 9.0, wood_dark)
		_draw_small_ellipse(c + Vector2(0, -16), 24.0, 9.0, wood_light)
		_draw_small_ellipse(c + Vector2(0, -16), 6.5, 3.0, wood_dark)
		_draw_small_ellipse_outline(c + Vector2(0, -16), 24.0, 9.0, outline, 2.2)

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
