class_name CraftUI
extends RefCounted

## Juicy Toy-Like 3D Casual Mobile Game UI Toolkit (Royal Match / Candy Crush aesthetic).
## Features vibrant pastel sky-blue/turquoise/lavender gradient backgrounds, glossy 3D
## capsule HUD badges, beveled 3D toy shelves & trays, bouncy hover/press micro-interactions,
## and bold playful game typography — keeping 100% compatibility with all existing screens.

static var _bg_grad_tex: ImageTexture
static var _game_font: FontVariation
static var _tex_cache: Dictionary = {}


static func get_tex(path: String) -> Texture2D:
	if _tex_cache.has(path):
		return _tex_cache[path] as Texture2D
	var t := ResourceLoader.load(path) as Texture2D
	_tex_cache[path] = t
	return t


static func get_game_font() -> Font:
	if _game_font != null:
		return _game_font
	var fv := FontVariation.new()
	var fredoka := ResourceLoader.load("res://assets/fonts/Fredoka.ttf") as Font
	if fredoka != null:
		fv.base_font = fredoka
		fv.variation_opentype = { 2003265652: 700 } # "wght" = 700 Bold
	else:
		fv.base_font = ThemeDB.fallback_font
		fv.variation_embolden = 0.52
	_game_font = fv
	return _game_font


static func get_linen_tile_texture() -> ImageTexture:
	## Returns a smooth pastel sky-blue -> turquoise -> soft lavender gradient texture (1 GPU draw call).
	if _bg_grad_tex != null:
		return _bg_grad_tex
	var h := 256
	var img := Image.create(4, h, false, Image.FORMAT_RGBA8)
	var c_top := Color("#74D8FA")      # Vibrant pastel sky blue
	var c_mid := Color("#A8EEFB")      # Soft glowing turquoise
	var c_bot := Color("#D8C6FF")      # Warm soft pastel lavender
	for y in range(h):
		var t := float(y) / float(h - 1)
		var c := c_top.lerp(c_mid, t * 2.0) if t < 0.5 else c_mid.lerp(c_bot, (t - 0.5) * 2.0)
		for x in range(4):
			img.set_pixel(x, y, c)
	_bg_grad_tex = ImageTexture.create_from_image(img)
	return _bg_grad_tex


static func attach_bounce(btn: BaseButton) -> void:
	## Adds juicy springy scale-bounce micro-interaction on hover & press!
	btn.resized.connect(func() -> void: btn.pivot_offset = btn.size * 0.5)
	btn.button_down.connect(func() -> void:
		btn.pivot_offset = btn.size * 0.5
		var tw := btn.create_tween()
		tw.tween_property(btn, "scale", Vector2(0.92, 0.92), 0.06).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	)
	btn.button_up.connect(func() -> void:
		btn.pivot_offset = btn.size * 0.5
		var tw := btn.create_tween()
		tw.tween_property(btn, "scale", Vector2(1.06, 1.06), 0.08).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.tween_property(btn, "scale", Vector2.ONE, 0.10).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	)
	btn.mouse_entered.connect(func() -> void:
		if not btn.button_pressed:
			btn.pivot_offset = btn.size * 0.5
			var tw := btn.create_tween()
			tw.tween_property(btn, "scale", Vector2(1.04, 1.04), 0.09).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	)
	btn.mouse_exited.connect(func() -> void:
		btn.pivot_offset = btn.size * 0.5
		var tw := btn.create_tween()
		tw.tween_property(btn, "scale", Vector2.ONE, 0.09).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	)


class LinenBackground extends Control:
	## Pixar / Royal Match style 3D sunlit pastel sky-blue -> cream -> lavender cloud backdrop.
	func _ready() -> void:
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var bg := CraftUI.get_tex("res://assets/ui/bg_toy_3d.png")
		if bg != null:
			draw_texture_rect(bg, Rect2(Vector2.ZERO, size), false)
		else:
			draw_texture_rect(CraftUI.get_linen_tile_texture(), Rect2(Vector2.ZERO, size), false)


class StitchedPanel extends PanelContainer:
	var bg_color: Color = Color("#FFFFFF")
	var border_color: Color = Color("#86C5F4")
	var stitch_color: Color = Color("#B8E0FF")
	var corner_radius: int = 30
	var stitch_inset: float = 8.0

	func _ready() -> void:
		_apply_box()

	func configure(bg: Color, border: Color, stitch: Color, rad: int = 30, pad_h: float = 24.0, pad_v: float = 18.0) -> void:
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
		s.set_border_width_all(4)
		s.border_width_bottom = 9
		s.set_corner_radius_all(corner_radius)
		s.shadow_color = Color(0.14, 0.24, 0.42, 0.18)
		s.shadow_size = 12
		s.shadow_offset = Vector2(0, 6)
		s.content_margin_left = pad_h
		s.content_margin_right = pad_h
		s.content_margin_top = pad_v
		s.content_margin_bottom = pad_v
		add_theme_stylebox_override("panel", s)

	func _draw() -> void:
		# Glossy top highlight strip
		var hi := StyleBoxFlat.new()
		hi.bg_color = Color(1, 1, 1, 0.38)
		hi.set_corner_radius_all(maxi(8, corner_radius - 10))
		hi.draw(get_canvas_item(), Rect2(Vector2(14, 6), Vector2(maxf(20.0, size.x - 28.0), 12.0)))


class StitchedWoodTray extends PanelContainer:
	## Glossy 3D toy shelf / holding tray with thick beveled rim, deep inset pocket bed,
	## white specular top highlight, and a shiny 3D golden key badge below.
	var key_count: int = 1

	func _ready() -> void:
		var s := StyleBoxEmpty.new()
		s.content_margin_left = 18.0
		s.content_margin_right = 18.0
		s.content_margin_top = 12.0
		s.content_margin_bottom = 26.0
		add_theme_stylebox_override("panel", s)

	func set_key_count(cnt: int) -> void:
		key_count = maxi(0, cnt)
		queue_redraw()

	func _draw() -> void:
		var tray_h := size.y - 16.0
		var outer_r := Rect2(Vector2(0, 0), Vector2(size.x, tray_h))

		# Thick glossy 3D toy caramel-wood outer rim
		var wood := StyleBoxFlat.new()
		wood.bg_color = Color("#E89B46")
		wood.border_color = Color("#8F4C14")
		wood.set_border_width_all(4)
		wood.border_width_bottom = 10
		wood.set_corner_radius_all(30)
		wood.shadow_color = Color(0.14, 0.22, 0.38, 0.24)
		wood.shadow_size = 12
		wood.shadow_offset = Vector2(0, 6)
		wood.draw(get_canvas_item(), outer_r)

		# Bright white specular highlight along top of 3D tray rim
		var rim_hi := StyleBoxFlat.new()
		rim_hi.bg_color = Color(1.0, 0.96, 0.86, 0.42)
		rim_hi.set_corner_radius_all(18)
		rim_hi.draw(get_canvas_item(), Rect2(Vector2(18.0, 5.0), Vector2(maxf(20.0, size.x - 36.0), 8.0)))

		# Deep inset glossy pastel bed inside the 3D tray
		var bed_r := Rect2(Vector2(12.0, 11.0), Vector2(size.x - 24.0, tray_h - 26.0))
		var bed := StyleBoxFlat.new()
		bed.bg_color = Color("#EEF7FF")
		bed.border_color = Color("#A86524")
		bed.set_border_width_all(3)
		bed.set_corner_radius_all(22)
		bed.draw(get_canvas_item(), bed_r)

		# Subtle inner top shadow inside the tray bed for recessed 3D depth
		draw_rect(Rect2(bed_r.position + Vector2(8, 3), Vector2(bed_r.size.x - 16, 8.0)), Color(0.22, 0.38, 0.58, 0.14), true)

		# Glossy 3D golden key capsule badge centered below tray
		var badge_w := 128.0
		var badge_h := 46.0
		var bx := (size.x - badge_w) * 0.5
		var by := tray_h - 14.0
		var br := Rect2(Vector2(bx, by), Vector2(badge_w, badge_h))
		var bs := StyleBoxFlat.new()
		bs.bg_color = Color("#FFB81C")
		bs.border_color = Color("#A65E00")
		bs.set_border_width_all(3)
		bs.border_width_bottom = 6
		bs.set_corner_radius_all(20)
		bs.shadow_color = Color(0.18, 0.14, 0.08, 0.28)
		bs.shadow_size = 7
		bs.shadow_offset = Vector2(0, 3)
		bs.draw(get_canvas_item(), br)
		var bhi := StyleBoxFlat.new()
		bhi.bg_color = Color(1, 1, 1, 0.36)
		bhi.set_corner_radius_all(12)
		bhi.draw(get_canvas_item(), Rect2(br.position + Vector2(10, 4), Vector2(br.size.x - 20, 10.0)))

		CraftUI.draw_key_icon(self, Vector2(bx + 36.0, by + badge_h * 0.48), 1.05)
		var font := CraftUI.get_game_font()
		var ktxt := str(key_count)
		var ksz := font.get_string_size(ktxt, HORIZONTAL_ALIGNMENT_CENTER, -1, 27)
		var kp := Vector2(bx + 80.0 - ksz.x * 0.5, by + badge_h * 0.67)
		for off in [Vector2(-2, 0), Vector2(2, 0), Vector2(0, -2), Vector2(0, 2)]:
			draw_string(font, kp + off, ktxt, HORIZONTAL_ALIGNMENT_LEFT, -1, 27, Color("#6E3800"))
		draw_string(font, kp, ktxt, HORIZONTAL_ALIGNMENT_LEFT, -1, 27, Color.WHITE)


class StitchedFabricBoard extends PanelContainer:
	## Compact, glossy 3D pastel-frosted toy board holding the 4x4 cylindrical yarn spools.
	func _ready() -> void:
		var s := StyleBoxEmpty.new()
		s.content_margin_left = 18.0
		s.content_margin_right = 18.0
		s.content_margin_top = 14.0
		s.content_margin_bottom = 18.0
		add_theme_stylebox_override("panel", s)

	func _draw() -> void:
		var r := Rect2(Vector2.ZERO, size)
		var box := StyleBoxFlat.new()
		box.bg_color = Color(0.97, 0.99, 1.0, 0.92)
		box.border_color = Color("#7CBCEB")
		box.set_border_width_all(5)
		box.border_width_bottom = 11
		box.set_corner_radius_all(34)
		box.shadow_color = Color(0.14, 0.26, 0.46, 0.22)
		box.shadow_size = 14
		box.shadow_offset = Vector2(0, 7)
		box.draw(get_canvas_item(), r)

		# Inner bright glossy highlight bar at top of board
		var hi := StyleBoxFlat.new()
		hi.bg_color = Color(1, 1, 1, 0.65)
		hi.set_corner_radius_all(18)
		hi.draw(get_canvas_item(), Rect2(Vector2(20.0, 6.0), Vector2(maxf(20.0, size.x - 40.0), 10.0)))

		# Subtle inner pastel rim for crisp toy-box depth
		var inner_rim := StyleBoxFlat.new()
		inner_rim.bg_color = Color(0, 0, 0, 0)
		inner_rim.border_color = Color("#D4ECFF")
		inner_rim.set_border_width_all(3)
		inner_rim.set_corner_radius_all(26)
		inner_rim.draw(get_canvas_item(), Rect2(Vector2(8.0, 8.0), size - Vector2(16.0, 22.0)))


class StitchedCoinBadge extends Control:
	## Glossy 3D capsule coin HUD badge matching the candy/toy game style.
	var coins: int = 0

	func _ready() -> void:
		custom_minimum_size = Vector2(188, 76)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func set_coins(val: int) -> void:
		coins = maxi(0, val)
		var digits := str(coins).length()
		custom_minimum_size = Vector2(maxf(178.0, 122.0 + float(digits) * 20.0), 76.0)
		queue_redraw()

	func _draw() -> void:
		var r := Rect2(Vector2(0, 3), Vector2(size.x, size.y - 6))
		var s := StyleBoxFlat.new()
		s.bg_color = Color("#FFF9E6")
		s.border_color = Color("#D99114")
		s.set_border_width_all(4)
		s.border_width_bottom = 8
		s.set_corner_radius_all(34)
		s.shadow_color = Color(0.14, 0.24, 0.42, 0.22)
		s.shadow_size = 8
		s.shadow_offset = Vector2(0, 4)
		s.draw(get_canvas_item(), r)

		# Glossy white top highlight pill
		var hi := StyleBoxFlat.new()
		hi.bg_color = Color(1, 1, 1, 0.55)
		hi.set_corner_radius_all(20)
		hi.draw(get_canvas_item(), Rect2(r.position + Vector2(16, 5), Vector2(r.size.x - 32, 12.0)))

		var cy := r.position.y + r.size.y * 0.47
		CraftUI.draw_coin_icon(self, Vector2(38.0, cy), 22.0)
		var font := CraftUI.get_game_font()
		var txt := str(coins)
		var sz := font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 33)
		var tp := Vector2(72.0, cy + sz.y * 0.30)
		draw_string(font, tp + Vector2(0, 2), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 33, Color(1, 1, 1, 0.85))
		draw_string(font, tp, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 33, Color("#7A4408"))


class StitchedGearButton extends BaseButton:
	## Juicy 3D glossy candy-blue circular settings gear button with springy bounce!
	func _ready() -> void:
		custom_minimum_size = Vector2(90, 90)
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		CraftUI.attach_bounce(self)

	func _draw() -> void:
		var py := 4.0 if button_pressed else 0.0
		var c := Vector2(size.x * 0.5, size.y * 0.5 + py)
		var r := minf(size.x, size.y) * 0.44
		# 3D bottom lip & soft drop shadow
		draw_circle(c + Vector2(0, 7.0), r, Color(0.10, 0.22, 0.42, 0.26))
		draw_circle(c + Vector2(0, 4.5), r, Color("#1857A8"))
		draw_circle(c, r, Color("#339CFF"))
		draw_arc(c, r, 0.0, TAU, 32, Color("#1857A8"), 3.6, true)
		# Bright top white specular gloss crescent
		draw_arc(c + Vector2(0, -5), r * 0.72, PI * 1.15, PI * 1.85, 16, Color(1, 1, 1, 0.52), 6.0, true)
		# Crisp white 8-tooth gear icon with soft shadow
		for i in range(8):
			var a := TAU * float(i) / 8.0
			draw_circle(c + Vector2(cos(a), sin(a)) * (r * 0.42) + Vector2(0, 2), r * 0.15, Color("#1857A8"))
		draw_circle(c + Vector2(0, 2), r * 0.38, Color("#1857A8"))
		for i in range(8):
			var a := TAU * float(i) / 8.0
			draw_circle(c + Vector2(cos(a), sin(a)) * (r * 0.42), r * 0.15, Color.WHITE)
		draw_circle(c, r * 0.38, Color.WHITE)
		draw_circle(c, r * 0.18, Color("#2988E6"))


class StitchedAddSlotButton extends BaseButton:
	## Juicy candy-green 3D "+" unlock button on the right of the holding tray.
	var cost_text: String = "25"
	var use_key: bool = false

	func _ready() -> void:
		custom_minimum_size = Vector2(102, 108)
		size_flags_vertical = Control.SIZE_SHRINK_CENTER
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		CraftUI.attach_bounce(self)

	func configure(p_cost_text: String, p_use_key: bool = false) -> void:
		cost_text = p_cost_text
		use_key = p_use_key
		queue_redraw()

	func _draw() -> void:
		var py := 4.0 if button_pressed else 0.0
		var r := Rect2(Vector2(4, 6 + py), Vector2(size.x - 8, size.y - 12 - py))
		var s := StyleBoxFlat.new()
		s.bg_color = Color("#45D12A")
		s.border_color = Color("#1F7D0E")
		s.set_border_width_all(3)
		s.border_width_bottom = 4 if button_pressed else 9
		s.set_corner_radius_all(24)
		s.shadow_color = Color(0.12, 0.36, 0.08, 0.28)
		s.shadow_size = 7
		s.shadow_offset = Vector2(0, 4)
		s.draw(get_canvas_item(), r)

		# Bright white candy top highlight
		var hi := StyleBoxFlat.new()
		hi.bg_color = Color(1, 1, 1, 0.38)
		hi.set_corner_radius_all(16)
		hi.draw(get_canvas_item(), Rect2(r.position + Vector2(8, 5), Vector2(r.size.x - 16, r.size.y * 0.34)))

		# Bold white "+" symbol with 3D shadow
		var cx := r.position.x + r.size.x * 0.5
		var cy := r.position.y + r.size.y * 0.39
		draw_rect(Rect2(Vector2(cx - 17, cy - 3), Vector2(34, 10)), Color("#1B6E0B"), true)
		draw_rect(Rect2(Vector2(cx - 5, cy - 15), Vector2(10, 34)), Color("#1B6E0B"), true)
		draw_rect(Rect2(Vector2(cx - 16, cy - 5), Vector2(32, 9)), Color.WHITE, true)
		draw_rect(Rect2(Vector2(cx - 4.5, cy - 16), Vector2(9, 32)), Color.WHITE, true)

		var font := CraftUI.get_game_font()
		var txt := ("1" if use_key else cost_text)
		var sz := font.get_string_size(txt, HORIZONTAL_ALIGNMENT_CENTER, -1, 19)
		draw_string(font, Vector2(cx - sz.x * 0.5, r.end.y - 14.0), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 19, Color("#F2FFE8"))


class StitchedPillButton extends BaseButton:
	var bg_color: Color = Color("#FFBE2E")
	var border_color: Color = Color("#C2740A")
	var stitch_color: Color = Color("#FFE394")
	var text_color: Color = Color.WHITE
	var label_text: String = "+30"
	var show_coin: bool = false
	var corner_radius: int = 24
	var font_size: int = 28

	func _ready() -> void:
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		CraftUI.attach_bounce(self)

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
		var press_y := 4.0 if (button_pressed and not disabled) else 0.0
		var r := Rect2(Vector2(0, press_y), Vector2(size.x, size.y - press_y))
		var s := StyleBoxFlat.new()
		s.bg_color = bg_color
		s.border_color = border_color
		s.set_border_width_all(3)
		s.border_width_bottom = 4 if (button_pressed and not disabled) else 8
		s.set_corner_radius_all(corner_radius)
		s.shadow_color = Color(0.14, 0.18, 0.28, 0.20)
		s.shadow_size = 7
		s.shadow_offset = Vector2(0, 4)
		s.draw(get_canvas_item(), r)

		# Glossy candy top highlight bar
		var hi := StyleBoxFlat.new()
		hi.bg_color = Color(1, 1, 1, 0.32)
		hi.set_corner_radius_all(maxi(8, corner_radius - 8))
		hi.draw(get_canvas_item(), Rect2(r.position + Vector2(10, 5), Vector2(r.size.x - 20, r.size.y * 0.36)))

		var font := CraftUI.get_game_font()
		var sz := font.get_string_size(label_text, HORIZONTAL_ALIGNMENT_CENTER, -1, font_size)
		var cy := r.position.y + r.size.y * 0.48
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
		var box_w := minf(w - 96.0, 740.0)
		var box_h := 84.0
		var bx := (w - box_w) * 0.5
		var by := (h - box_h) * 0.5

		var r := Rect2(Vector2(bx, by), Vector2(box_w, box_h))
		var s := StyleBoxFlat.new()
		s.bg_color = Color("#3498FF")
		s.border_color = Color("#1857A8")
		s.set_border_width_all(4)
		s.border_width_bottom = 9
		s.set_corner_radius_all(30)
		s.shadow_color = Color(0.12, 0.22, 0.42, 0.26)
		s.shadow_size = 10
		s.shadow_offset = Vector2(0, 5)
		s.draw(get_canvas_item(), r)

		var hi := StyleBoxFlat.new()
		hi.bg_color = Color(1, 1, 1, 0.30)
		hi.set_corner_radius_all(20)
		hi.draw(get_canvas_item(), Rect2(r.position + Vector2(16, 6), Vector2(r.size.x - 32, r.size.y * 0.36)))

		var font := CraftUI.get_game_font()
		var fsize := 34
		var sz := font.get_string_size(title_text, HORIZONTAL_ALIGNMENT_CENTER, -1, fsize)
		var total_w := 56.0 + sz.x
		var start_x := bx + (box_w - total_w) * 0.5
		if icon_kind == "palette":
			CraftUI.draw_palette_icon(self, Vector2(start_x + 22.0, by + box_h * 0.48), 21.0)
		else:
			CraftUI.draw_trophy_icon(self, Vector2(start_x + 20.0, by + box_h * 0.46), 21.0)
		var tp := Vector2(start_x + 56.0, by + box_h * 0.61)
		for off in [Vector2(-2, 0), Vector2(2, 0), Vector2(0, -2), Vector2(0, 2)]:
			draw_string(font, tp + off, title_text, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize, Color("#114080"))
		draw_string(font, tp, title_text, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize, Color.WHITE)


class CraftProgressBar extends Control:
	var ratio: float = 0.0

	func _ready() -> void:
		custom_minimum_size = Vector2(0, 24)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func set_ratio(r: float) -> void:
		ratio = clampf(r, 0.0, 1.0)
		queue_redraw()

	func _draw() -> void:
		var rect := Rect2(Vector2(0, 2), Vector2(size.x, size.y - 4))
		var bg := StyleBoxFlat.new()
		bg.bg_color = Color("#DCEEFF")
		bg.border_color = Color("#94C2EB")
		bg.set_border_width_all(2)
		bg.set_corner_radius_all(12)
		bg.draw(get_canvas_item(), rect)

		var fw := rect.size.x * ratio
		if fw > 4.0:
			var fill := StyleBoxFlat.new()
			fill.bg_color = Color("#FFB81C")
			fill.border_color = Color("#C97B00")
			fill.set_border_width_all(2)
			fill.set_corner_radius_all(11)
			fill.draw(get_canvas_item(), Rect2(rect.position, Vector2(maxf(20.0, fw), rect.size.y)))
			draw_rect(Rect2(rect.position + Vector2(6, 3), Vector2(maxf(8.0, fw - 12.0), 4.0)), Color(1, 1, 1, 0.45), true)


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
			draw_rect(fr, Color("#E09446"), true)
			draw_rect(fr, Color("#7A4414"), false, 3.0)
			draw_rect(Rect2(fr.position + Vector2(7, 7), fr.size - Vector2(14, 14)), Color("#FFF8EB"), true)
			draw_colored_polygon(PackedVector2Array([c + Vector2(-16, -2), c + Vector2(-18, -16), c + Vector2(-6, -8)]), Color("#FF9234"))
			draw_colored_polygon(PackedVector2Array([c + Vector2(16, -2), c + Vector2(18, -16), c + Vector2(6, -8)]), Color("#FF9234"))
			draw_circle(c + Vector2(0, 6), 17.0, Color("#FF9234"))
			draw_circle(c + Vector2(0, 12), 11.0, Color("#FFF6E6"))
			draw_circle(c + Vector2(-6, 4), 2.8, Color("#3B2112"))
			draw_circle(c + Vector2(6, 4), 2.8, Color("#3B2112"))
			draw_circle(c + Vector2(0, 9), 2.5, Color("#FF6B8B"))
		elif kind == "spools":
			_draw_3d_quest_spool(c + Vector2(10, -14), Color("#46CC6B"), Color("#9CF5B3"), Color("#1E823B"), 0.88)
			_draw_3d_quest_spool(c + Vector2(-18, 6), Color("#FF5E8A"), Color("#FFB3C9"), Color("#B0244E"), 0.96)
			_draw_3d_quest_spool(c + Vector2(16, 16), Color("#369EFF"), Color("#9AD4FF"), Color("#155BA8"), 0.92)
		elif kind == "canvases":
			_draw_3d_quest_canvas(c + Vector2(0, -16), "sky")
			_draw_3d_quest_canvas(c + Vector2(-18, 12), "flower")
			_draw_3d_quest_canvas(c + Vector2(18, 14), "needle")
		elif kind == "trophy":
			CraftUI.draw_trophy_icon(self, c, 24.0)
		elif kind == "home":
			var body := Rect2(c + Vector2(-20, -4), Vector2(40, 30))
			draw_rect(body, Color("#FFF4E0"), true)
			draw_rect(body, Color("#7A4E2D"), false, 3.0)
			draw_colored_polygon(PackedVector2Array([c + Vector2(-28, -2), c + Vector2(0, -28), c + Vector2(28, -2)]), Color("#FF6452"))
			draw_polyline(PackedVector2Array([c + Vector2(-28, -2), c + Vector2(0, -28), c + Vector2(28, -2), c + Vector2(-28, -2)]), Color("#8F261A"), 3.0, true)
			draw_rect(Rect2(c + Vector2(-7, 8), Vector2(14, 18)), Color("#C98344"), true)
		elif kind == "palette":
			CraftUI.draw_palette_icon(self, c, 25.0)
		elif kind == "gear":
			draw_circle(c + Vector2(0, 4), 36.0, Color("#1857A8"))
			draw_circle(c, 36.0, Color("#339CFF"))
			draw_arc(c, 36.0, 0.0, TAU, 28, Color("#1857A8"), 3.5, true)
			draw_arc(c + Vector2(0, -4), 26.0, PI * 1.15, PI * 1.85, 14, Color(1, 1, 1, 0.45), 5.0, true)
			for i in range(8):
				var a := TAU * float(i) / 8.0
				draw_circle(c + Vector2(cos(a), sin(a)) * 16.0, 5.5, Color.WHITE)
			draw_circle(c, 14.0, Color.WHITE)
			draw_circle(c, 7.0, Color("#2988E6"))

	func _draw_3d_quest_spool(p: Vector2, col: Color, light: Color, dark: Color, sc: float) -> void:
		var rx := 20.0 * sc
		var ry := 7.0 * sc
		var bw := 15.0 * sc
		var top_y := p.y - 16.0 * sc
		var bot_y := p.y + 15.0 * sc
		var outline := Color("#4D2B12")
		_draw_ell(Vector2(p.x + 1.5, bot_y + 4.5), rx + 2.0, ry + 1.0, Color(0.18, 0.20, 0.30, 0.22))
		draw_polyline(PackedVector2Array([Vector2(p.x + bw * 0.6, bot_y + 1.0), Vector2(p.x + rx + 6.0, bot_y + 7.0), Vector2(p.x + rx + 12.0, bot_y + 3.0)]), dark, 2.4, true)
		_draw_ell(Vector2(p.x, bot_y + 2.5), rx, ry, Color("#8F4E14"))
		_draw_ell(Vector2(p.x, bot_y), rx, ry, Color("#E39D4C"))
		_draw_ell_out(Vector2(p.x, bot_y), rx, ry, outline, 1.8)
		var bh := bot_y - top_y
		draw_rect(Rect2(Vector2(p.x - bw, top_y), Vector2(bw * 2.0, bh)), col, true)
		draw_rect(Rect2(Vector2(p.x - bw, top_y), Vector2(bw * 0.55, bh)), light * Color(1, 1, 1, 0.55), true)
		draw_rect(Rect2(Vector2(p.x + bw * 0.35, top_y), Vector2(bw * 0.65, bh)), dark * Color(1, 1, 1, 0.45), true)
		for i in range(4):
			var yy := lerpf(top_y + 5.0 * sc, bot_y - 3.0 * sc, float(i) / 3.0)
			draw_line(Vector2(p.x - bw + 1.0, yy), Vector2(p.x + bw - 1.0, yy + 1.5), dark, 1.8, true)
			draw_line(Vector2(p.x - bw + 2.0, yy - 1.2), Vector2(p.x + 2.0, yy), light * Color(1, 1, 1, 0.65), 1.3, true)
		draw_line(Vector2(p.x - bw, top_y), Vector2(p.x - bw, bot_y), outline, 1.8, true)
		draw_line(Vector2(p.x + bw, top_y), Vector2(p.x + bw, bot_y), outline, 1.8, true)
		_draw_ell(Vector2(p.x, top_y + 2.5), rx, ry, Color("#8F4E14"))
		_draw_ell(Vector2(p.x, top_y), rx, ry, Color("#F6C984"))
		_draw_ell(Vector2(p.x, top_y), rx * 0.28, ry * 0.32, Color("#7A4414"))
		_draw_ell_out(Vector2(p.x, top_y), rx, ry, outline, 1.8)

	func _draw_3d_quest_canvas(p: Vector2, motif: String) -> void:
		var r := Rect2(p + Vector2(-22, -25), Vector2(44, 50))
		draw_rect(Rect2(r.position + Vector2(3, 4), r.size), Color(0.18, 0.20, 0.30, 0.22), true)
		draw_rect(r, Color("#E39D4C"), true)
		draw_rect(r, Color("#7A4414"), false, 2.4)
		var inn := Rect2(r.position + Vector2(5, 5), r.size - Vector2(10, 10))
		draw_rect(inn, Color("#D6F0FA") if motif == "sky" else Color("#FFF8EB"), true)
		draw_rect(inn, Color("#C9B08E"), false, 1.4)
		if motif == "sky":
			draw_circle(p + Vector2(8, -11), 5.0, Color("#FFD447"))
			draw_colored_polygon(PackedVector2Array([inn.position + Vector2(0, inn.size.y), inn.position + Vector2(0, 22), inn.position + Vector2(16, 15), inn.position + Vector2(inn.size.x, 24), inn.end]), Color("#46CC6B"))
		elif motif == "flower":
			draw_line(p + Vector2(0, 2), p + Vector2(0, 15), Color("#3BB554"), 2.8, true)
			draw_circle(p + Vector2(-6, 9), 3.8, Color("#46CC6B"))
			for a_i in range(5):
				var a := TAU * float(a_i) / 5.0
				draw_circle(p + Vector2(cos(a) * 6.0, -4.0 + sin(a) * 6.0), 4.8, Color("#FF5E8A"))
			draw_circle(p + Vector2(0, -4), 4.0, Color("#FFD447"))
		else:
			for row in range(3):
				for col in range(3):
					var sp := p + Vector2((float(col) - 1.0) * 7.5, (float(row) - 1.0) * 7.5 + 3.0)
					draw_circle(sp, 2.4, Color("#369EFF"))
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
	var gold := Color("#FFE259")
	var dark := Color("#8C4B00")
	var bow_c := center + Vector2(-11.0 * sc, 0.0)
	canvas.draw_circle(bow_c + Vector2(0, 2.0 * sc), 9.8 * sc, Color(0.20, 0.10, 0.0, 0.25))
	canvas.draw_circle(bow_c, 9.8 * sc, gold)
	canvas.draw_arc(bow_c, 9.8 * sc, 0.0, TAU, 18, dark, 2.6 * sc, true)
	canvas.draw_circle(bow_c, 3.8 * sc, dark)
	var shaft := Rect2(center + Vector2(-2.0 * sc, -2.6 * sc), Vector2(20.0 * sc, 5.2 * sc))
	canvas.draw_rect(shaft, gold, true)
	canvas.draw_rect(shaft, dark, false, 1.8 * sc)
	canvas.draw_rect(Rect2(center + Vector2(8.0 * sc, 2.0 * sc), Vector2(4.2 * sc, 6.2 * sc)), gold, true)
	canvas.draw_rect(Rect2(center + Vector2(14.0 * sc, 2.0 * sc), Vector2(4.2 * sc, 7.8 * sc)), gold, true)
	canvas.draw_rect(Rect2(center + Vector2(8.0 * sc, 2.0 * sc), Vector2(4.2 * sc, 6.2 * sc)), dark, false, 1.5 * sc)
	canvas.draw_rect(Rect2(center + Vector2(14.0 * sc, 2.0 * sc), Vector2(4.2 * sc, 7.8 * sc)), dark, false, 1.5 * sc)


static func draw_coin_icon(canvas: CanvasItem, center: Vector2, r: float) -> void:
	var tex := CraftUI.get_tex("res://assets/ui/icon_coin_3d.png")
	if tex != null:
		var d := r * 2.45
		canvas.draw_texture_rect(tex, Rect2(center - Vector2(d * 0.5, d * 0.5), Vector2(d, d)), false)
		return
	canvas.draw_circle(center + Vector2(0, 2.8), r, Color(0.25, 0.14, 0.02, 0.28))
	canvas.draw_circle(center, r, Color("#FFC224"))
	canvas.draw_arc(center, r, 0.0, TAU, 24, Color("#B56900"), 2.8, true)


static func draw_palette_icon(canvas: CanvasItem, center: Vector2, r: float) -> void:
	canvas.draw_circle(center, r, Color("#F2C280"))
	canvas.draw_arc(center, r, 0.0, TAU, 24, Color("#7A4414"), 2.8, true)
	canvas.draw_circle(center + Vector2(-r * 0.40, -r * 0.32), r * 0.22, Color("#FF5E8A"))
	canvas.draw_circle(center + Vector2(r * 0.16, -r * 0.44), r * 0.22, Color("#FFD93D"))
	canvas.draw_circle(center + Vector2(r * 0.50, 0.0), r * 0.22, Color("#369EFF"))
	canvas.draw_circle(center + Vector2(-r * 0.42, r * 0.30), r * 0.22, Color("#46CC6B"))
	canvas.draw_circle(center + Vector2(r * 0.24, r * 0.42), r * 0.19, Color("#FFF8EB"))


static func draw_trophy_icon(canvas: CanvasItem, center: Vector2, r: float) -> void:
	var gold := Color("#FFC629")
	var dark := Color("#A86000")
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
	_draw_dashed_line(canvas, Vector2(rect.position.x + r, rect.position.y), Vector2(rect.end.x - r, rect.position.y), col, width, dash, gap)
	_draw_dashed_line(canvas, Vector2(rect.position.x + r, rect.end.y), Vector2(rect.end.x - r, rect.end.y), col, width, dash, gap)
	_draw_dashed_line(canvas, Vector2(rect.position.x, rect.position.y + r), Vector2(rect.position.x, rect.end.y - r), col, width, dash, gap)
	_draw_dashed_line(canvas, Vector2(rect.end.x, rect.position.y + r), Vector2(rect.end.x, rect.end.y - r), col, width, dash, gap)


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
