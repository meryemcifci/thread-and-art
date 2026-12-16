class_name RoyalUI
extends RefCounted

## Reusable Royal Kingdom / Yarn Sort Craze casual-mobile UI builder.
## Produces chunky 3D beveled puffy buttons with top glossy shine, thick bottom 3D lip,
## press-sink states, and floating arched ribbon card headers — 100% native Godot 4.


static func style_puffy_button(btn: Button, base_col: Color, radius: int = 26, font_size: int = 30) -> void:
	btn.add_theme_font_size_override("font_size", font_size)
	btn.add_theme_color_override("font_color", Color.WHITE)
	btn.add_theme_color_override("font_outline_color", base_col.darkened(0.55))
	btn.add_theme_constant_override("outline_size", 6)

	var normal := _make_bevel_box(base_col, base_col.darkened(0.32), radius, 10, 3)
	var hover := _make_bevel_box(base_col.lightened(0.08), base_col.darkened(0.28), radius, 10, 3)
	var pressed := _make_bevel_box(base_col.darkened(0.06), base_col.darkened(0.36), radius, 4, 3)
	pressed.content_margin_top = 18.0
	pressed.content_margin_bottom = 10.0

	btn.add_theme_stylebox_override("normal", normal)
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("pressed", pressed)
	btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())

	# Add soft top glossy glass sheen overlay (Royal Kingdom signature look!)
	if btn.get_node_or_null("GlossSheen") == null:
		var sheen := _GlossOverlay.new()
		sheen.name = "GlossSheen"
		sheen.corner_radius = maxi(8, radius - 6)
		btn.add_child(sheen)


static func make_royal_card_box(bg_col: Color = Color("#FFF7E8"), border_col: Color = Color("#2D7DD2"), radius: int = 38) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg_col
	s.border_color = border_col
	s.border_width_left = 7
	s.border_width_right = 7
	s.border_width_top = 7
	s.border_width_bottom = 14
	s.set_corner_radius_all(radius)
	s.shadow_color = Color(0.10, 0.08, 0.14, 0.36)
	s.shadow_size = 18
	s.shadow_offset = Vector2(0, 10)
	s.set_content_margin_all(30)
	return s


static func make_ribbon_header(title_text: String, ribbon_col: Color = Color("#2B85F5")) -> PanelContainer:
	var ribbon := PanelContainer.new()
	ribbon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	ribbon.custom_minimum_size = Vector2(460, 88)
	var rs := _make_bevel_box(ribbon_col, ribbon_col.darkened(0.35), 28, 9, 4)
	rs.border_color = ribbon_col.darkened(0.38)
	ribbon.add_theme_stylebox_override("panel", rs)

	var sheen := _GlossOverlay.new()
	sheen.corner_radius = 22
	ribbon.add_child(sheen)

	var lbl := Label.new()
	lbl.text = title_text
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.add_theme_font_size_override("font_size", 40)
	lbl.add_theme_color_override("font_color", Color.WHITE)
	lbl.add_theme_color_override("font_outline_color", ribbon_col.darkened(0.55))
	lbl.add_theme_constant_override("outline_size", 7)
	ribbon.add_child(lbl)
	return ribbon


static func make_hud_pill(txt: String, text_col: Color, bg_col: Color = Color("#FFF6E3")) -> Label:
	var lbl := Label.new()
	lbl.text = "  %s  " % txt
	lbl.add_theme_font_size_override("font_size", 28)
	lbl.add_theme_color_override("font_color", text_col)
	lbl.add_theme_color_override("font_outline_color", Color(1, 1, 1, 0.85))
	lbl.add_theme_constant_override("outline_size", 3)
	var s := _make_bevel_box(bg_col, Color("#C49E72"), 22, 6, 3)
	s.set_content_margin_all(10)
	lbl.add_theme_stylebox_override("normal", s)
	return lbl


static func _make_bevel_box(bg: Color, lip: Color, radius: int, bottom_w: int, side_w: int) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = lip
	s.border_width_left = side_w
	s.border_width_right = side_w
	s.border_width_top = side_w
	s.border_width_bottom = bottom_w
	s.set_corner_radius_all(radius)
	s.shadow_color = Color(0.12, 0.08, 0.06, 0.26)
	s.shadow_size = 8
	s.shadow_offset = Vector2(0, 5)
	s.content_margin_left = 20.0
	s.content_margin_right = 20.0
	s.content_margin_top = 12.0
	s.content_margin_bottom = 16.0
	return s


class _GlossOverlay extends Control:
	var corner_radius: int = 18

	func _ready() -> void:
		set_anchors_preset(Control.PRESET_FULL_RECT)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		if size.x < 20.0 or size.y < 16.0:
			return
		var rect := Rect2(Vector2(10.0, 6.0), Vector2(size.x - 20.0, size.y * 0.38))
		var gs := StyleBoxFlat.new()
		gs.bg_color = Color(1.0, 1.0, 1.0, 0.28)
		gs.set_corner_radius_all(corner_radius)
		gs.draw(get_canvas_item(), rect)
