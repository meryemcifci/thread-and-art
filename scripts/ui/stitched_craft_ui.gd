class_name CraftUI
extends RefCounted

## Warm, cozy hand-stitched linen & craft UI toolkit matching the Thread & Art mockup.
## Draws tactile woven linen backgrounds, wood-grain frames, continuous dashed-stitch
## rounded borders, folded ribbon banners, stitched badges, and crisp vector craft icons.


static var _linen_tile_tex: ImageTexture


static func get_linen_tile_texture() -> ImageTexture:
	if _linen_tile_tex != null:
		return _linen_tile_tex
	var sz := 24
	var img := Image.create(sz, sz, false, Image.FORMAT_RGBA8)
	var base := Color("#F4E5CE")
	var hi := Color("#FFFBF2")
	var sh := Color("#DFCAA9")
	for y in range(sz):
		for x in range(sz):
			var c := base
			if y % 12 == 0:
				c = base.lerp(hi, 0.45)
			elif y % 12 == 6:
				c = base.lerp(sh, 0.25)
			if x % 12 == 0:
				c = c.lerp(sh, 0.28)
			elif x % 12 == 6:
				c = c.lerp(hi, 0.25)
			img.set_pixel(x, y, c)
	_linen_tile_tex = ImageTexture.create_from_image(img)
	return _linen_tile_tex


class LinenBackground extends Control:
	func _ready() -> void:
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		draw_texture_rect(CraftUI.get_linen_tile_texture(), Rect2(Vector2.ZERO, size), true)
		# Soft warm top & bottom edge framing
		draw_rect(Rect2(Vector2.ZERO, Vector2(size.x, 38.0)), Color(0.82, 0.70, 0.54, 0.14), true)
		draw_rect(Rect2(Vector2(0, size.y - 44.0), Vector2(size.x, 44.0)), Color(0.76, 0.62, 0.45, 0.14), true)


class StitchedPanel extends PanelContainer:
	var bg_color: Color = Color("#FCF4E4")
	var border_color: Color = Color("#C9B08E")
	var stitch_color: Color = Color("#BA9E7B")
	var corner_radius: int = 28
	var stitch_inset: float = 9.0

	func _ready() -> void:
		_apply_box()

	func configure(bg: Color, border: Color, stitch: Color, rad: int = 28, pad_h: float = 24.0, pad_v: float = 18.0) -> void:
		bg_color = bg
		border_color = border
		stitch_color = stitch
		corner_radius = rad
		_apply_box(pad_h, pad_v)
		queue_redraw()

	func _apply_box(pad_h: float = 24.0, pad_v: float = 18.0) -> void:
		var s := StyleBoxFlat.new()
		s.bg_color = bg_color
		s.border_color = border_color
		s.set_border_width_all(3)
		s.border_width_bottom = 6
		s.set_corner_radius_all(corner_radius)
		s.shadow_color = Color(0.32, 0.22, 0.12, 0.16)
		s.shadow_size = 10
		s.shadow_offset = Vector2(0, 5)
		s.content_margin_left = pad_h
		s.content_margin_right = pad_h
		s.content_margin_top = pad_v
		s.content_margin_bottom = pad_v
		add_theme_stylebox_override("panel", s)

	func _draw() -> void:
		CraftUI.draw_dashed_rounded_rect(self, Rect2(Vector2(stitch_inset, stitch_inset), size - Vector2(stitch_inset * 2.0, stitch_inset * 2.0 + 3.0)), maxf(8.0, float(corner_radius) - stitch_inset), stitch_color, 2.2)


class StitchedWoodTray extends PanelContainer:
	## Textured wooden holding tray with inner cream stitched bed and a dangling golden key badge.
	var key_count: int = 1

	func _ready() -> void:
		var s := StyleBoxEmpty.new()
		s.content_margin_left = 22.0
		s.content_margin_right = 22.0
		s.content_margin_top = 14.0
		s.content_margin_bottom = 26.0
		add_theme_stylebox_override("panel", s)

	func set_key_count(cnt: int) -> void:
		key_count = maxi(0, cnt)
		queue_redraw()

	func _draw() -> void:
		var tray_h := size.y - 16.0
		var outer_r := Rect2(Vector2(0, 0), Vector2(size.x, tray_h))
		# Outer wooden frame with rich grain and drop shadow
		var wood := StyleBoxFlat.new()
		wood.bg_color = Color("#BD8A54")
		wood.border_color = Color("#7A4B23")
		wood.set_border_width_all(4)
		wood.border_width_bottom = 8
		wood.set_corner_radius_all(28)
		wood.shadow_color = Color(0.24, 0.14, 0.06, 0.24)
		wood.shadow_size = 10
		wood.shadow_offset = Vector2(0, 5)
		wood.draw(get_canvas_item(), outer_r)

		CraftUI.draw_wood_grain(self, Rect2(outer_r.position + Vector2(10, 8), outer_r.size - Vector2(20, 18)), Color(0.45, 0.25, 0.10, 0.22), Color(1.0, 0.90, 0.72, 0.24))
		CraftUI.draw_dashed_rounded_rect(self, Rect2(outer_r.position + Vector2(7, 7), outer_r.size - Vector2(14, 17)), 22.0, Color("#EAD0AA"), 2.0)

		# Inner padded cream stitched pocket bed
		var bed_r := Rect2(Vector2(14.0, 11.0), Vector2(size.x - 28.0, tray_h - 24.0))
		var bed := StyleBoxFlat.new()
		bed.bg_color = Color("#F8EEDB")
		bed.border_color = Color("#A87948")
		bed.set_border_width_all(2)
		bed.set_corner_radius_all(20)
		bed.draw(get_canvas_item(), bed_r)
		CraftUI.draw_dashed_rounded_rect(self, Rect2(bed_r.position + Vector2(5, 5), bed_r.size - Vector2(10, 10)), 16.0, Color("#C6AD88"), 1.8)

		# Dangling stitched golden key badge centered right below the tray!
		var badge_w := 124.0
		var badge_h := 44.0
		var bx := (size.x - badge_w) * 0.5
		var by := tray_h - 14.0
		var br := Rect2(Vector2(bx, by), Vector2(badge_w, badge_h))
		var bs := StyleBoxFlat.new()
		bs.bg_color = Color("#F5C854")
		bs.border_color = Color("#A66F18")
		bs.set_border_width_all(3)
		bs.border_width_bottom = 5
		bs.set_corner_radius_all(16)
		bs.shadow_color = Color(0.24, 0.14, 0.05, 0.24)
		bs.shadow_size = 6
		bs.shadow_offset = Vector2(0, 3)
		bs.draw(get_canvas_item(), br)
		CraftUI.draw_dashed_rounded_rect(self, Rect2(br.position + Vector2(5, 5), br.size - Vector2(10, 12)), 11.0, Color("#FFF0B8"), 1.6)

		CraftUI.draw_key_icon(self, Vector2(bx + 36.0, by + badge_h * 0.48), 1.0)
		var font := ThemeDB.fallback_font
		var ktxt := str(key_count)
		var ksz := font.get_string_size(ktxt, HORIZONTAL_ALIGNMENT_CENTER, -1, 26)
		var kp := Vector2(bx + 76.0 - ksz.x * 0.5, by + badge_h * 0.67)
		draw_string(font, kp + Vector2(0, 2), ktxt, HORIZONTAL_ALIGNMENT_LEFT, -1, 26, Color("#7A4A0B"))
		draw_string(font, kp, ktxt, HORIZONTAL_ALIGNMENT_LEFT, -1, 26, Color.WHITE)


class StitchedFabricBoard extends PanelContainer:
	## Padded, woven beige fabric board with visible linen cross-weave and dashed stitching.
	func _ready() -> void:
		var s := StyleBoxEmpty.new()
		s.content_margin_left = 26.0
		s.content_margin_right = 26.0
		s.content_margin_top = 18.0
		s.content_margin_bottom = 20.0
		add_theme_stylebox_override("panel", s)

	func _draw() -> void:
		var r := Rect2(Vector2.ZERO, size)
		var box := StyleBoxFlat.new()
		box.bg_color = Color("#FBF2E1")
		box.border_color = Color("#C8AF8C")
		box.set_border_width_all(4)
		box.border_width_bottom = 8
		box.set_corner_radius_all(32)
		box.shadow_color = Color(0.28, 0.18, 0.08, 0.20)
		box.shadow_size = 12
		box.shadow_offset = Vector2(0, 6)
		box.draw(get_canvas_item(), r)

		# Single-call tiled linen weave inside the padded board
		var weave_r := Rect2(Vector2(14.0, 14.0), size - Vector2(28.0, 30.0))
		draw_texture_rect(CraftUI.get_linen_tile_texture(), weave_r, true, Color(1.0, 0.98, 0.94, 0.55))

		# Soft top pillow highlight & bottom inner shade
		draw_rect(Rect2(Vector2(24.0, 6.0), Vector2(size.x - 48.0, 6.0)), Color(1, 1, 1, 0.45), true)
		CraftUI.draw_dashed_rounded_rect(self, Rect2(Vector2(10.0, 10.0), size - Vector2(20.0, 24.0)), 22.0, Color("#B89B75"), 2.4)


class StitchedCoinBadge extends Control:
	## Stitched cream pill-shaped coin badge matching the HeartsBar pill.
	var coins: int = 0

	func _ready() -> void:
		custom_minimum_size = Vector2(184, 74)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func set_coins(val: int) -> void:
		coins = maxi(0, val)
		var digits := str(coins).length()
		custom_minimum_size = Vector2(maxf(174.0, 118.0 + float(digits) * 20.0), 74.0)
		queue_redraw()

	func _draw() -> void:
		var r := Rect2(Vector2(0, 3), Vector2(size.x, size.y - 6))
		var s := StyleBoxFlat.new()
		s.bg_color = Color("#FCF4E4")
		s.border_color = Color("#C9B08E")
		s.set_border_width_all(3)
		s.border_width_bottom = 5
		s.set_corner_radius_all(32)
		s.shadow_color = Color(0.28, 0.18, 0.08, 0.18)
		s.shadow_size = 7
		s.shadow_offset = Vector2(0, 3)
		s.draw(get_canvas_item(), r)
		CraftUI.draw_dashed_rounded_rect(self, Rect2(r.position + Vector2(6, 6), r.size - Vector2(12, 14)), 26.0, Color("#BA9E7B"), 1.9)

		var cy := r.position.y + r.size.y * 0.48
		CraftUI.draw_coin_icon(self, Vector2(38.0, cy), 20.0)
		var font := ThemeDB.fallback_font
		var txt := str(coins)
		var sz := font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 33)
		draw_string(font, Vector2(72.0, cy + sz.y * 0.30), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 33, Color("#523118"))


class StitchedGearButton extends BaseButton:
	## Circular blue hand-stitched settings button with crisp vector gear icon.
	func _ready() -> void:
		custom_minimum_size = Vector2(88, 88)
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	func _draw() -> void:
		var py := 3.0 if button_pressed else 0.0
		var c := Vector2(size.x * 0.5, size.y * 0.5 + py)
		var r := minf(size.x, size.y) * 0.45
		draw_circle(c + Vector2(0, 4.0), r, Color(0.20, 0.15, 0.08, 0.22))
		draw_circle(c, r, Color("#5B9BD5"))
		draw_arc(c, r, 0.0, TAU, 32, Color("#356CA3"), 3.8, true)
		# Glossy top crescent
		draw_arc(c + Vector2(0, -4), r * 0.72, PI * 1.15, PI * 1.85, 16, Color(1, 1, 1, 0.30), 4.0, true)
		# Dashed circular stitching inside rim
		var stitches := 16
		for i in range(stitches):
			var a0 := (TAU * float(i)) / float(stitches)
			var a1 := a0 + (TAU / float(stitches)) * 0.55
			draw_arc(c, r - 6.5, a0, a1, 4, Color("#D6EBFF"), 2.0, true)
		# Crisp white 8-tooth gear icon
		for i in range(8):
			var a := TAU * float(i) / 8.0
			draw_circle(c + Vector2(cos(a), sin(a)) * (r * 0.42), r * 0.15, Color("#F4FAFF"))
		draw_circle(c, r * 0.38, Color("#F4FAFF"))
		draw_circle(c, r * 0.18, Color("#4D8BC6"))


class StitchedAddSlotButton extends BaseButton:
	## Green stitched "+" square button on the right of the wooden dock tray.
	var cost_text: String = "25"
	var use_key: bool = false

	func _ready() -> void:
		custom_minimum_size = Vector2(102, 108)
		size_flags_vertical = Control.SIZE_SHRINK_CENTER
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	func configure(p_cost_text: String, p_use_key: bool = false) -> void:
		cost_text = p_cost_text
		use_key = p_use_key
		queue_redraw()

	func _draw() -> void:
		var py := 3.0 if button_pressed else 0.0
		var r := Rect2(Vector2(4, 6 + py), Vector2(size.x - 8, size.y - 12 - py))
		var s := StyleBoxFlat.new()
		s.bg_color = Color("#65C438")
		s.border_color = Color("#3A7D18")
		s.set_border_width_all(3)
		s.border_width_bottom = 3 if button_pressed else 6
		s.set_corner_radius_all(22)
		s.shadow_color = Color(0.20, 0.14, 0.06, 0.22)
		s.shadow_size = 6
		s.shadow_offset = Vector2(0, 3)
		s.draw(get_canvas_item(), r)

		# Top glossy highlight
		var hi := StyleBoxFlat.new()
		hi.bg_color = Color(1, 1, 1, 0.25)
		hi.set_corner_radius_all(16)
		hi.draw(get_canvas_item(), Rect2(r.position + Vector2(8, 5), Vector2(r.size.x - 16, r.size.y * 0.34)))

		CraftUI.draw_dashed_rounded_rect(self, Rect2(r.position + Vector2(6, 6), r.size - Vector2(12, 15)), 16.0, Color("#D6F7B8"), 2.0)

		# Bold white "+" symbol
		var cx := r.position.x + r.size.x * 0.5
		var cy := r.position.y + r.size.y * 0.39
		draw_rect(Rect2(Vector2(cx - 17, cy - 5), Vector2(34, 10)), Color("#2D6610"), true)
		draw_rect(Rect2(Vector2(cx - 5, cy - 17), Vector2(10, 34)), Color("#2D6610"), true)
		draw_rect(Rect2(Vector2(cx - 15, cy - 4), Vector2(30, 8)), Color.WHITE, true)
		draw_rect(Rect2(Vector2(cx - 4, cy - 15), Vector2(8, 30)), Color.WHITE, true)

		# Bottom price/key label cleanly inside stitched border
		var font := ThemeDB.fallback_font
		var txt := ("1" if use_key else cost_text)
		var sz := font.get_string_size(txt, HORIZONTAL_ALIGNMENT_CENTER, -1, 18)
		draw_string(font, Vector2(cx - sz.x * 0.5, r.end.y - 16.0), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color("#EFFFE0"))


class StitchedPillButton extends BaseButton:
	var bg_color: Color = Color("#F8C952")
	var border_color: Color = Color("#C89020")
	var stitch_color: Color = Color("#D9A030")
	var text_color: Color = Color("#5A3718")
	var label_text: String = "+30"
	var show_coin: bool = false
	var corner_radius: int = 22
	var font_size: int = 28

	func _ready() -> void:
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	func configure(txt: String, bg: Color, border: Color, stitch: Color, txt_col: Color, with_coin: bool = false, fsize: int = 28) -> void:
		label_text = txt
		bg_color = bg
		border_color = border
		stitch_color = stitch
		text_color = txt_col
		show_coin = with_coin
		font_size = fsize
		queue_redraw()

	func _draw() -> void:
		var press_y := 3.0 if (button_pressed and not disabled) else 0.0
		var r := Rect2(Vector2(0, press_y), Vector2(size.x, size.y - press_y))
		var s := StyleBoxFlat.new()
		s.bg_color = bg_color
		s.border_color = border_color
		s.set_border_width_all(3)
		s.border_width_bottom = 3 if (button_pressed and not disabled) else 6
		s.set_corner_radius_all(corner_radius)
		s.shadow_color = Color(0.28, 0.18, 0.08, 0.16)
		s.shadow_size = 5
		s.shadow_offset = Vector2(0, 3)
		s.draw(get_canvas_item(), r)

		if show_coin:
			var hi := StyleBoxFlat.new()
			hi.bg_color = Color(1, 1, 1, 0.28)
			hi.set_corner_radius_all(corner_radius - 6)
			hi.draw(get_canvas_item(), Rect2(r.position + Vector2(10, 5), Vector2(r.size.x - 20, r.size.y * 0.36)))

		CraftUI.draw_dashed_rounded_rect(self, Rect2(r.position + Vector2(7, 7), r.size - Vector2(14, 17)), maxf(8.0, float(corner_radius) - 6.0), stitch_color, 2.0)

		var font := ThemeDB.fallback_font
		var sz := font.get_string_size(label_text, HORIZONTAL_ALIGNMENT_CENTER, -1, font_size)
		var cy := r.position.y + r.size.y * 0.50
		if show_coin:
			var total_w := 38.0 + sz.x
			var start_x := (r.size.x - total_w) * 0.5
			CraftUI.draw_coin_icon(self, Vector2(start_x + 15.0, cy - 1.0), 15.0)
			draw_string(font, Vector2(start_x + 38.0, cy + sz.y * 0.30), label_text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, text_color)
		else:
			draw_string(font, Vector2((r.size.x - sz.x) * 0.5, cy + sz.y * 0.30), label_text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, text_color)


class EmbroideredRibbonBanner extends Control:
	var title_text: String = "Görevler & Coin Ödülleri"
	var icon_kind: String = "trophy"

	func _ready() -> void:
		custom_minimum_size = Vector2(0, 112)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func set_title(txt: String, p_icon: String = "trophy") -> void:
		title_text = txt
		icon_kind = p_icon
		queue_redraw()

	func _draw() -> void:
		var w := size.x
		var h := size.y
		var box_w := minf(w - 108.0, 740.0)
		var box_h := 84.0
		var bx := (w - box_w) * 0.5
		var by := (h - box_h) * 0.5

		for side: float in [-1.0, 1.0]:
			var sx := bx if side < 0.0 else (bx + box_w)
			var tail := PackedVector2Array([
				Vector2(sx, by + 16.0),
				Vector2(sx + side * 52.0, by + 16.0),
				Vector2(sx + side * 34.0, by + 48.0),
				Vector2(sx + side * 52.0, by + 80.0),
				Vector2(sx, by + 80.0)
			])
			draw_colored_polygon(tail, Color("#E7D2B3"))
			var closed := PackedVector2Array(tail)
			closed.append(tail[0])
			draw_polyline(closed, Color("#B99B74"), 2.8, true)

		var r := Rect2(Vector2(bx, by), Vector2(box_w, box_h))
		var s := StyleBoxFlat.new()
		s.bg_color = Color("#FCF4E4")
		s.border_color = Color("#C2A580")
		s.set_border_width_all(3)
		s.border_width_bottom = 6
		s.set_corner_radius_all(22)
		s.shadow_color = Color(0.28, 0.18, 0.08, 0.18)
		s.shadow_size = 8
		s.shadow_offset = Vector2(0, 4)
		s.draw(get_canvas_item(), r)

		CraftUI.draw_dashed_rounded_rect(self, Rect2(r.position + Vector2(8, 8), r.size - Vector2(16, 19)), 14.0, Color("#B89B75"), 2.2)

		var font := ThemeDB.fallback_font
		var fsize := 34
		var sz := font.get_string_size(title_text, HORIZONTAL_ALIGNMENT_CENTER, -1, fsize)
		var total_w := 56.0 + sz.x
		var start_x := bx + (box_w - total_w) * 0.5
		if icon_kind == "palette":
			CraftUI.draw_palette_icon(self, Vector2(start_x + 22.0, by + box_h * 0.50), 21.0)
		else:
			CraftUI.draw_trophy_icon(self, Vector2(start_x + 20.0, by + box_h * 0.48), 21.0)
		draw_string(font, Vector2(start_x + 56.0, by + box_h * 0.62), title_text, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize, Color("#57361C"))


class CraftProgressBar extends Control:
	var ratio: float = 0.0

	func _ready() -> void:
		custom_minimum_size = Vector2(0, 22)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func set_ratio(r: float) -> void:
		ratio = clampf(r, 0.0, 1.0)
		queue_redraw()

	func _draw() -> void:
		var rect := Rect2(Vector2(0, 2), Vector2(size.x, size.y - 4))
		var bg := StyleBoxFlat.new()
		bg.bg_color = Color("#EDE0CA")
		bg.border_color = Color("#D4C0A1")
		bg.set_border_width_all(2)
		bg.set_corner_radius_all(10)
		bg.draw(get_canvas_item(), rect)

		var fw := rect.size.x * ratio
		if fw > 4.0:
			var fill := StyleBoxFlat.new()
			fill.bg_color = Color("#E8C47E")
			fill.border_color = Color("#C99B4E")
			fill.set_border_width_all(2)
			fill.set_corner_radius_all(10)
			fill.draw(get_canvas_item(), Rect2(rect.position, Vector2(maxf(20.0, fw), rect.size.y)))


class CraftIcon extends Control:
	var kind: String = "coins_small"

	func _init(p_kind: String = "coins_small") -> void:
		kind = p_kind
		custom_minimum_size = Vector2(96, 96)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var c := size * 0.5
		if kind == "coins_small":
			CraftUI.draw_coin_icon(self, c + Vector2(10, -14), 20.0)
			CraftUI.draw_coin_icon(self, c + Vector2(10, -4), 20.0)
			CraftUI.draw_coin_icon(self, c + Vector2(-14, 6), 21.0)
			CraftUI.draw_coin_icon(self, c + Vector2(16, 16), 19.0)
		elif kind == "coins_big":
			for i in range(4):
				CraftUI.draw_coin_icon(self, c + Vector2(-18, 16 - i * 8), 18.0)
			for i in range(3):
				CraftUI.draw_coin_icon(self, c + Vector2(14, 10 - i * 8), 18.0)
			CraftUI.draw_coin_icon(self, c + Vector2(-2, 18), 19.0)
		elif kind == "framed_cat":
			draw_line(c + Vector2(-22, -26), c + Vector2(0, -40), Color("#8C6239"), 2.5, true)
			draw_line(c + Vector2(22, -26), c + Vector2(0, -40), Color("#8C6239"), 2.5, true)
			draw_circle(c + Vector2(0, -40), 4.0, Color("#8C6239"))
			var fr := Rect2(c + Vector2(-34, -26), Vector2(68, 62))
			draw_rect(fr, Color("#A87042"), true)
			draw_rect(fr, Color("#6B3E26"), false, 3.0)
			draw_rect(Rect2(fr.position + Vector2(7, 7), fr.size - Vector2(14, 14)), Color("#FFF4E2"), true)
			draw_colored_polygon(PackedVector2Array([c + Vector2(-16, -2), c + Vector2(-18, -16), c + Vector2(-6, -8)]), Color("#FF9234"))
			draw_colored_polygon(PackedVector2Array([c + Vector2(16, -2), c + Vector2(18, -16), c + Vector2(6, -8)]), Color("#FF9234"))
			draw_circle(c + Vector2(0, 6), 17.0, Color("#FF9234"))
			draw_circle(c + Vector2(0, 12), 11.0, Color("#FFF6E6"))
			draw_circle(c + Vector2(-6, 4), 2.8, Color("#3B2112"))
			draw_circle(c + Vector2(6, 4), 2.8, Color("#3B2112"))
			draw_circle(c + Vector2(0, 9), 2.5, Color("#FF6B8B"))
		elif kind == "spools":
			# 3 rich 3D cylindrical wooden yarn spools (green back, pink front-left, blue front-right)
			_draw_3d_quest_spool(c + Vector2(10, -14), Color("#6DB87B"), Color("#A5E0AE"), Color("#3E7E4A"), 0.88)
			_draw_3d_quest_spool(c + Vector2(-18, 6), Color("#E8748D"), Color("#FFB3C3"), Color("#A63F56"), 0.96)
			_draw_3d_quest_spool(c + Vector2(16, 16), Color("#4E94D4"), Color("#9AD0FF"), Color("#245E94"), 0.92)
		elif kind == "canvases":
			# 3 overlapping miniature wooden-framed embroidered art canvases with cast shadows
			_draw_3d_quest_canvas(c + Vector2(0, -16), "sky")
			_draw_3d_quest_canvas(c + Vector2(-18, 12), "flower")
			_draw_3d_quest_canvas(c + Vector2(18, 14), "needle")
		elif kind == "trophy":
			CraftUI.draw_trophy_icon(self, c, 24.0)
		elif kind == "home":
			var body := Rect2(c + Vector2(-20, -4), Vector2(40, 30))
			draw_rect(body, Color("#F5DFC4"), true)
			draw_rect(body, Color("#7A4E2D"), false, 3.0)
			draw_colored_polygon(PackedVector2Array([c + Vector2(-28, -2), c + Vector2(0, -28), c + Vector2(28, -2)]), Color("#E07A5F"))
			draw_polyline(PackedVector2Array([c + Vector2(-28, -2), c + Vector2(0, -28), c + Vector2(28, -2), c + Vector2(-28, -2)]), Color("#7A4E2D"), 3.0, true)
			draw_rect(Rect2(c + Vector2(-7, 8), Vector2(14, 18)), Color("#B87B4B"), true)
		elif kind == "palette":
			CraftUI.draw_palette_icon(self, c, 25.0)
		elif kind == "gear":
			draw_circle(c, 36.0, Color("#5B9BD5"))
			draw_arc(c, 36.0, 0.0, TAU, 28, Color("#356CA3"), 3.5, true)
			draw_arc(c, 29.0, 0.0, TAU, 24, Color(1, 1, 1, 0.45), 2.0, true)
			for i in range(8):
				var a := TAU * float(i) / 8.0
				draw_circle(c + Vector2(cos(a), sin(a)) * 16.0, 5.5, Color("#EEF6FF"))
			draw_circle(c, 14.0, Color("#EEF6FF"))
			draw_circle(c, 7.0, Color("#5B9BD5"))

	func _draw_3d_quest_spool(p: Vector2, col: Color, light: Color, dark: Color, sc: float) -> void:
		var rx := 20.0 * sc
		var ry := 7.0 * sc
		var bw := 15.0 * sc
		var top_y := p.y - 16.0 * sc
		var bot_y := p.y + 15.0 * sc
		var outline := Color("#4D2B12")
		# Soft contact shadow + cute curly yarn tail
		_draw_ell(Vector2(p.x + 1.5, bot_y + 4.5), rx + 2.0, ry + 1.0, Color(0.24, 0.14, 0.06, 0.22))
		draw_polyline(PackedVector2Array([Vector2(p.x + bw * 0.6, bot_y + 1.0), Vector2(p.x + rx + 6.0, bot_y + 7.0), Vector2(p.x + rx + 12.0, bot_y + 3.0)]), dark, 2.4, true)
		# Bottom turned wooden flange
		_draw_ell(Vector2(p.x, bot_y + 2.5), rx, ry, Color("#875425"))
		_draw_ell(Vector2(p.x, bot_y), rx, ry, Color("#C68E52"))
		_draw_ell_out(Vector2(p.x, bot_y), rx, ry, outline, 1.8)
		# Cylindrical wound yarn barrel with left-to-right 3D shading + wound coils
		var bh := bot_y - top_y
		draw_rect(Rect2(Vector2(p.x - bw, top_y), Vector2(bw * 2.0, bh)), col, true)
		draw_rect(Rect2(Vector2(p.x - bw, top_y), Vector2(bw * 0.55, bh)), light * Color(1, 1, 1, 0.45), true)
		draw_rect(Rect2(Vector2(p.x + bw * 0.35, top_y), Vector2(bw * 0.65, bh)), dark * Color(1, 1, 1, 0.50), true)
		for i in range(4):
			var yy := lerpf(top_y + 5.0 * sc, bot_y - 3.0 * sc, float(i) / 3.0)
			draw_line(Vector2(p.x - bw + 1.0, yy), Vector2(p.x + bw - 1.0, yy + 1.5), dark, 1.8, true)
			draw_line(Vector2(p.x - bw + 2.0, yy - 1.2), Vector2(p.x + 2.0, yy), light * Color(1, 1, 1, 0.60), 1.2, true)
		draw_line(Vector2(p.x - bw, top_y), Vector2(p.x - bw, bot_y), outline, 1.8, true)
		draw_line(Vector2(p.x + bw, top_y), Vector2(p.x + bw, bot_y), outline, 1.8, true)
		# Top turned wooden flange with spindle hole
		_draw_ell(Vector2(p.x, top_y + 2.5), rx, ry, Color("#875425"))
		_draw_ell(Vector2(p.x, top_y), rx, ry, Color("#E8BA84"))
		_draw_ell(Vector2(p.x, top_y), rx * 0.28, ry * 0.32, Color("#7A491E"))
		_draw_ell_out(Vector2(p.x, top_y), rx, ry, outline, 1.8)

	func _draw_3d_quest_canvas(p: Vector2, motif: String) -> void:
		var r := Rect2(p + Vector2(-22, -25), Vector2(44, 50))
		# Drop shadow + warm wood frame + stitched cream inner canvas
		draw_rect(Rect2(r.position + Vector2(3, 4), r.size), Color(0.24, 0.14, 0.06, 0.22), true)
		draw_rect(r, Color("#B87F49"), true)
		draw_rect(r, Color("#6B3E1C"), false, 2.4)
		var inn := Rect2(r.position + Vector2(5, 5), r.size - Vector2(10, 10))
		draw_rect(inn, Color("#D6F0FA") if motif == "sky" else Color("#FFF6E6"), true)
		draw_rect(inn, Color("#C9B08E"), false, 1.4)
		if motif == "sky":
			# Mini sunny rolling hills & sky embroidered canvas
			draw_circle(p + Vector2(8, -11), 5.0, Color("#FFD447"))
			draw_colored_polygon(PackedVector2Array([inn.position + Vector2(0, inn.size.y), inn.position + Vector2(0, 22), inn.position + Vector2(16, 15), inn.position + Vector2(inn.size.x, 24), inn.end]), Color("#65B868"))
		elif motif == "flower":
			# Mini knitted pink blossom with stem & leaf
			draw_line(p + Vector2(0, 2), p + Vector2(0, 15), Color("#4E9E54"), 2.8, true)
			draw_circle(p + Vector2(-6, 9), 3.8, Color("#65B868"))
			for a_i in range(5):
				var a := TAU * float(a_i) / 5.0
				draw_circle(p + Vector2(cos(a) * 6.0, -4.0 + sin(a) * 6.0), 4.8, Color("#F26D85"))
			draw_circle(p + Vector2(0, -4), 4.0, Color("#FFD447"))
		else:
			# Mini blue cross-stitch embroidery with diagonal silver needle
			for row in range(3):
				for col in range(3):
					var sp := p + Vector2((float(col) - 1.0) * 7.5, (float(row) - 1.0) * 7.5 + 3.0)
					draw_circle(sp, 2.4, Color("#4E94D4"))
			draw_line(p + Vector2(-10, 10), p + Vector2(12, -13), Color("#7D8894"), 3.2, true)
			draw_line(p + Vector2(-10, 10), p + Vector2(12, -13), Color("#E8EFF5"), 1.6, true)

	func _draw_ell(center: Vector2, rx: float, ry: float, col: Color) -> void:
		var pts := PackedVector2Array()
		for i in range(18):
			var a := (TAU * float(i)) / 18.0
			pts.append(center + Vector2(cos(a) * rx, sin(a) * ry))
		draw_colored_polygon(pts, col)

	func _draw_ell_out(center: Vector2, rx: float, ry: float, col: Color, width: float) -> void:
		var pts := PackedVector2Array()
		for i in range(19):
			var a := (TAU * float(i % 18)) / 18.0
			pts.append(center + Vector2(cos(a) * rx, sin(a) * ry))
		draw_polyline(pts, col, width, true)


static func draw_wood_grain(canvas: CanvasItem, rect: Rect2, dark_col: Color, light_col: Color) -> void:
	if rect.size.x < 16.0 or rect.size.y < 10.0:
		return
	var rows := maxi(2, int(rect.size.y / 16.0))
	for i in range(rows):
		var y := rect.position.y + float(i) * (rect.size.y / float(rows)) + 4.0
		var col := dark_col if i % 2 == 0 else light_col
		canvas.draw_line(Vector2(rect.position.x, y), Vector2(rect.end.x, y), col, 2.2, true)


static func draw_key_icon(canvas: CanvasItem, center: Vector2, sc: float = 1.0) -> void:
	var gold := Color("#FFE066")
	var dark := Color("#8C540A")
	var bow_c := center + Vector2(-11.0 * sc, 0.0)
	canvas.draw_circle(bow_c, 9.5 * sc, gold)
	canvas.draw_arc(bow_c, 9.5 * sc, 0.0, TAU, 18, dark, 2.5 * sc, true)
	canvas.draw_circle(bow_c, 3.8 * sc, dark)
	# Shaft + teeth
	var shaft := Rect2(center + Vector2(-2.0 * sc, -2.5 * sc), Vector2(20.0 * sc, 5.0 * sc))
	canvas.draw_rect(shaft, gold, true)
	canvas.draw_rect(shaft, dark, false, 1.8 * sc)
	canvas.draw_rect(Rect2(center + Vector2(8.0 * sc, 2.0 * sc), Vector2(4.0 * sc, 6.0 * sc)), gold, true)
	canvas.draw_rect(Rect2(center + Vector2(14.0 * sc, 2.0 * sc), Vector2(4.0 * sc, 7.5 * sc)), gold, true)
	canvas.draw_rect(Rect2(center + Vector2(8.0 * sc, 2.0 * sc), Vector2(4.0 * sc, 6.0 * sc)), dark, false, 1.5 * sc)
	canvas.draw_rect(Rect2(center + Vector2(14.0 * sc, 2.0 * sc), Vector2(4.0 * sc, 7.5 * sc)), dark, false, 1.5 * sc)


static func draw_coin_icon(canvas: CanvasItem, center: Vector2, r: float) -> void:
	canvas.draw_circle(center + Vector2(0, 2.0), r, Color(0.45, 0.28, 0.05, 0.25))
	canvas.draw_circle(center, r, Color("#F6C138"))
	canvas.draw_arc(center, r, 0.0, TAU, 24, Color("#B87B14"), 2.8, true)
	canvas.draw_arc(center, r * 0.72, 0.0, TAU, 20, Color("#FFE68A"), 2.2, true)
	canvas.draw_line(center + Vector2(-r * 0.28, r * 0.28), center + Vector2(r * 0.28, -r * 0.28), Color("#C98B1A"), 2.5, true)


static func draw_palette_icon(canvas: CanvasItem, center: Vector2, r: float) -> void:
	canvas.draw_circle(center, r, Color("#E4B684"))
	canvas.draw_arc(center, r, 0.0, TAU, 24, Color("#7A4E2D"), 2.8, true)
	canvas.draw_circle(center + Vector2(-r * 0.40, -r * 0.32), r * 0.22, Color("#FF6B8B"))
	canvas.draw_circle(center + Vector2(r * 0.16, -r * 0.44), r * 0.22, Color("#FFD93D"))
	canvas.draw_circle(center + Vector2(r * 0.50, 0.0), r * 0.22, Color("#4E94D4"))
	canvas.draw_circle(center + Vector2(-r * 0.42, r * 0.30), r * 0.22, Color("#56CC0A"))
	canvas.draw_circle(center + Vector2(r * 0.24, r * 0.42), r * 0.19, Color("#FCF4E4"))


static func draw_trophy_icon(canvas: CanvasItem, center: Vector2, r: float) -> void:
	var gold := Color("#F4B936")
	var dark := Color("#A86E10")
	canvas.draw_arc(center + Vector2(-r * 0.62, -r * 0.22), r * 0.34, PI * 0.5, PI * 1.5, 10, dark, 3.2, true)
	canvas.draw_arc(center + Vector2(r * 0.62, -r * 0.22), r * 0.34, -PI * 0.5, PI * 0.5, 10, dark, 3.2, true)
	var cup := PackedVector2Array([
		center + Vector2(-r * 0.62, -r * 0.68),
		center + Vector2(r * 0.62, -r * 0.68),
		center + Vector2(r * 0.40, r * 0.12),
		center + Vector2(-r * 0.40, r * 0.12)
	])
	canvas.draw_colored_polygon(cup, gold)
	var closed := PackedVector2Array(cup)
	closed.append(cup[0])
	canvas.draw_polyline(closed, dark, 2.6, true)
	canvas.draw_rect(Rect2(center + Vector2(-r * 0.14, r * 0.12), Vector2(r * 0.28, r * 0.42)), gold, true)
	canvas.draw_rect(Rect2(center + Vector2(-r * 0.48, r * 0.50), Vector2(r * 0.96, r * 0.24)), dark, true)


static func draw_dashed_rounded_rect(canvas: CanvasItem, rect: Rect2, radius: float, col: Color, width: float = 2.0) -> void:
	if rect.size.x < 20.0 or rect.size.y < 20.0:
		return
	var r := minf(radius, minf(rect.size.x, rect.size.y) * 0.48)
	var dash := 10.0
	var gap := 6.5
	# Top & bottom horizontal dashed lines
	_draw_dashed_line(canvas, Vector2(rect.position.x + r, rect.position.y), Vector2(rect.end.x - r, rect.position.y), col, width, dash, gap)
	_draw_dashed_line(canvas, Vector2(rect.position.x + r, rect.end.y), Vector2(rect.end.x - r, rect.end.y), col, width, dash, gap)
	# Left & right vertical dashed lines
	_draw_dashed_line(canvas, Vector2(rect.position.x, rect.position.y + r), Vector2(rect.position.x, rect.end.y - r), col, width, dash, gap)
	_draw_dashed_line(canvas, Vector2(rect.end.x, rect.position.y + r), Vector2(rect.end.x, rect.end.y - r), col, width, dash, gap)
	# Corner dashed stitches along all 4 rounded arcs
	if r >= 6.0:
		var corners := [
			[Vector2(rect.position.x + r, rect.position.y + r), PI, PI * 1.5],
			[Vector2(rect.end.x - r, rect.position.y + r), -PI * 0.5, 0.0],
			[Vector2(rect.end.x - r, rect.end.y - r), 0.0, PI * 0.5],
			[Vector2(rect.position.x + r, rect.end.y - r), PI * 0.5, PI]
		]
		for c_info in corners:
			var cc: Vector2 = c_info[0]
			var a0: float = c_info[1]
			var a1: float = c_info[2]
			var mid := (a0 + a1) * 0.5
			canvas.draw_arc(cc, r, a0 + 0.14, mid - 0.10, 4, col, width, true)
			canvas.draw_arc(cc, r, mid + 0.10, a1 - 0.14, 4, col, width, true)


static func _draw_dashed_line(canvas: CanvasItem, a: Vector2, b: Vector2, col: Color, width: float, dash: float, gap: float) -> void:
	var dist := a.distance_to(b)
	if dist <= 1.0:
		return
	var dir := (b - a) / dist
	var pos := 0.0
	while pos < dist:
		var end_p := minf(dist, pos + dash)
		canvas.draw_line(a + dir * pos, a + dir * end_p, col, width, true)
		pos += dash + gap
