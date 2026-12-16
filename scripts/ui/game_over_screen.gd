class_name GameOverScreen
extends Control

## Cozy craft "SLOTLAR DOLDU!" (Out of Slots / Second Chance) modal popup.
## Displays a dimmed gameplay backdrop with a wooden-rimmed stitched modal card
## hanging from a wooden dowel, arched terracotta ribbon ("SLOTLAR DOLDU!"),
## sad knitted ginger kitten tangled in colorful yarn beside a yarn basket,
## "EKSTRA SLOT AÇ (150)" green CTA, "TEPSİYİ TEMİZLE (Ücretsiz)" blue CTA,
## and subtle underlined "Vazgeç ve Çık" link.

signal restart_requested()
signal extra_slot_continue_requested()
signal clear_tray_continue_requested()
signal give_up_requested()

# Legacy scene refs kept for compatibility with MainController / GameOverScreen.tscn
@onready var reason_label: Label = %ReasonLabel
@onready var restart_button: Button = %GameOverRestartButton

var _card_backdrop: _OutOfSlotsBackdrop
var _body_lbl: Label
var _status_lbl: Label
var _extra_slot_btn: _SlotCTAButton
var _clear_tray_btn: _SlotCTAButton
var _give_up_btn: _UnderlinedLinkBtn


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	z_index = 40
	visible = false

	var old_dim := get_node_or_null("DimBackdrop") as Control
	if old_dim != null:
		old_dim.visible = false
	var old_center := get_node_or_null("CenterContainer") as Control
	if old_center != null:
		old_center.visible = false

	_build_craft_modal()


func _build_craft_modal() -> void:
	var dim := ColorRect.new()
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.20, 0.14, 0.09, 0.64)
	add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	_card_backdrop = _OutOfSlotsBackdrop.new()
	_card_backdrop.custom_minimum_size = Vector2(920, 1280)
	center.add_child(_card_backdrop)

	var vbox := VBoxContainer.new()
	vbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vbox.add_theme_constant_override("separation", 18)
	vbox.alignment = BoxContainer.ALIGNMENT_BEGIN
	_card_backdrop.add_child(vbox)

	# Space for wooden dowel + arched terracotta ribbon + tangled kitten & yarn basket art
	var art_spacer := Control.new()
	art_spacer.custom_minimum_size = Vector2(0, 748)
	art_spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(art_spacer)

	var body_margin := MarginContainer.new()
	body_margin.add_theme_constant_override("margin_left", 94)
	body_margin.add_theme_constant_override("margin_right", 94)
	vbox.add_child(body_margin)

	_body_lbl = Label.new()
	_body_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_body_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
	_body_lbl.add_theme_font_size_override("font_size", 30)
	_body_lbl.add_theme_color_override("font_color", Color("#523118"))
	body_margin.add_child(_body_lbl)

	_status_lbl = Label.new()
	_status_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_status_lbl.add_theme_font_size_override("font_size", 22)
	_status_lbl.add_theme_color_override("font_color", Color("#C0392B"))
	_status_lbl.custom_minimum_size = Vector2(0, 24)
	vbox.add_child(_status_lbl)

	var btn1_center := CenterContainer.new()
	vbox.add_child(btn1_center)
	_extra_slot_btn = _SlotCTAButton.new("green", "EKSTRA SLOT AÇ", "150", "")
	_extra_slot_btn.custom_minimum_size = Vector2(680, 114)
	_extra_slot_btn.pressed.connect(func() -> void: extra_slot_continue_requested.emit())
	btn1_center.add_child(_extra_slot_btn)

	var btn2_center := CenterContainer.new()
	vbox.add_child(btn2_center)
	_clear_tray_btn = _SlotCTAButton.new("blue", "TEPSİYİ TEMİZLE", "Ücretsiz", "(Reklam)")
	_clear_tray_btn.custom_minimum_size = Vector2(680, 114)
	_clear_tray_btn.pressed.connect(func() -> void: clear_tray_continue_requested.emit())
	btn2_center.add_child(_clear_tray_btn)

	var link_center := CenterContainer.new()
	vbox.add_child(link_center)
	_give_up_btn = _UnderlinedLinkBtn.new()
	_give_up_btn.custom_minimum_size = Vector2(320, 56)
	_give_up_btn.pressed.connect(func() -> void: give_up_requested.emit())
	link_center.add_child(_give_up_btn)

	refresh_language()


func show_game_over(_reason: String = "") -> void:
	_status_lbl.text = ""
	refresh_language()
	visible = true


func show_status_message(msg: String) -> void:
	if _status_lbl != null:
		_status_lbl.text = msg


func refresh_language() -> void:
	var is_tr := (Loc.lang == "tr")
	if _card_backdrop != null:
		_card_backdrop.set_title("SLOTLAR DOLDU!" if is_tr else "OUT OF SLOTS!")
	if _body_lbl != null:
		_body_lbl.text = "Tepsi tamamen doldu! Devam etmek için bir yer aç veya tepsiyi temizle." if is_tr else "The tray is full! Open an extra slot or clear the tray to continue."
	if _extra_slot_btn != null:
		_extra_slot_btn.set_labels("EKSTRA SLOT AÇ" if is_tr else "OPEN EXTRA SLOT", "150", "")
	if _clear_tray_btn != null:
		_clear_tray_btn.set_labels("TEPSİYİ TEMİZLE" if is_tr else "CLEAR TRAY", "Ücretsiz" if is_tr else "Free", "(Reklam)" if is_tr else "(Bonus)")
	if _give_up_btn != null:
		_give_up_btn.set_text("Vazgeç ve Çık" if is_tr else "Give Up & Exit")


class _OutOfSlotsBackdrop extends Control:
	var banner_title: String = "SLOTLAR DOLDU!"

	func set_title(t: String) -> void:
		banner_title = t
		queue_redraw()

	func _draw() -> void:
		var w := size.x
		var h := size.y
		var cx := w * 0.5

		# 1. Top hanging wooden dowel rod + braided cords + grommeted fabric hanger
		var rod_r := Rect2(Vector2(28, 36), Vector2(w - 56, 26))
		draw_rect(Rect2(rod_r.position + Vector2(3, 5), rod_r.size), Color(0.18, 0.10, 0.04, 0.28), true)
		var rs := StyleBoxFlat.new()
		rs.bg_color = Color("#B57B44")
		rs.border_color = Color("#5A3312")
		rs.set_border_width_all(3)
		rs.set_corner_radius_all(12)
		rs.draw(get_canvas_item(), rod_r)
		draw_rect(Rect2(rod_r.position + Vector2(10, 4), Vector2(rod_r.size.x - 20, 6)), Color("#E8C28C"), true)

		# Fabric backing banner hanging behind the wooden modal card
		var cloth_r := Rect2(Vector2(108, 72), Vector2(w - 216, h - 100))
		var cs := StyleBoxFlat.new()
		cs.bg_color = Color("#CDB99C")
		cs.border_color = Color("#9A805E")
		cs.set_border_width_all(3)
		cs.set_corner_radius_all(22)
		cs.draw(get_canvas_item(), cloth_r)
		CraftUI.draw_dashed_rounded_rect(self, Rect2(cloth_r.position + Vector2(10, 10), cloth_r.size - Vector2(20, 20)), 14.0, Color("#8F7554"), 2.0)

		for gx: float in [cloth_r.position.x + 30.0, cloth_r.end.x - 30.0]:
			var gc := Vector2(gx, cloth_r.position.y + 24.0)
			draw_line(Vector2(gx, 34.0), gc + Vector2(0, -6), Color("#7A522E"), 7.0, true)
			draw_line(Vector2(gx, 34.0), gc + Vector2(0, -6), Color("#D8B88C"), 3.6, true)
			draw_circle(gc, 10.0, Color("#8D96A0"))
			draw_arc(gc, 10.0, 0.0, TAU, 16, Color("#4A525A"), 2.2, true)
			draw_circle(gc, 4.5, Color("#5A4532"))

		# 2. Main Wooden-Rimmed Stitched Cream Modal Card
		var wood_r := Rect2(Vector2(66, 204), Vector2(w - 132, h - 246))
		var ws := StyleBoxFlat.new()
		ws.bg_color = Color("#BA814B")
		ws.border_color = Color("#6B3E1C")
		ws.set_border_width_all(4)
		ws.border_width_bottom = 9
		ws.set_corner_radius_all(36)
		ws.shadow_color = Color(0.18, 0.10, 0.04, 0.34)
		ws.shadow_size = 18
		ws.shadow_offset = Vector2(0, 8)
		ws.draw(get_canvas_item(), wood_r)

		var card_r := Rect2(wood_r.position + Vector2(16, 16), wood_r.size - Vector2(32, 36))
		var pcs := StyleBoxFlat.new()
		pcs.bg_color = Color("#FCF4E4")
		pcs.border_color = Color("#D6BA94")
		pcs.set_border_width_all(3)
		pcs.set_corner_radius_all(26)
		pcs.draw(get_canvas_item(), card_r)
		CraftUI.draw_dashed_rounded_rect(self, Rect2(card_r.position + Vector2(11, 11), card_r.size - Vector2(22, 22)), 18.0, Color("#BEA07A"), 2.3)

		# Cute tiny sewn craft buttons in bottom corners of card
		for bx: float in [card_r.position.x + 36.0, card_r.end.x - 36.0]:
			var bc := Vector2(bx, card_r.end.y - 36.0)
			draw_circle(bc, 15.0, Color("#E8B95B") if bx > cx else Color("#D4804A"))
			draw_arc(bc, 15.0, 0.0, TAU, 18, Color("#7A461C"), 2.2, true)
			for h_off in [Vector2(-3.5, -3.5), Vector2(3.5, -3.5), Vector2(-3.5, 3.5), Vector2(3.5, 3.5)]:
				draw_circle(bc + h_off, 1.8, Color("#5E3212"))

		# 3. Arched Terracotta Stitched Ribbon Banner ("SLOTLAR DOLDU!")
		_draw_terracotta_ribbon(w)

		# 4. Sad Knitted Ginger Kitten Tangled in Colorful Yarn + Wooden Yarn Basket!
		_draw_tangled_kitten_scene(Vector2(cx, 540.0))

	func _draw_terracotta_ribbon(w: float) -> void:
		var cx := w * 0.5
		var top_y := 138.0
		var rib_h := 112.0
		var half_w := minf(w * 0.43, 390.0)

		for side: float in [-1.0, 1.0]:
			var sx := cx + side * (half_w - 26.0)
			var tail := PackedVector2Array([
				Vector2(sx, top_y + 40.0),
				Vector2(sx + side * 86.0, top_y + 58.0),
				Vector2(sx + side * 56.0, top_y + 100.0),
				Vector2(sx + side * 78.0, top_y + 144.0),
				Vector2(sx - side * 8.0, top_y + 128.0)
			])
			draw_colored_polygon(tail, Color("#C64E26"))
			var cl := PackedVector2Array(tail)
			cl.append(tail[0])
			draw_polyline(cl, Color("#7A2B10"), 3.2, true)

		var top_pts := PackedVector2Array()
		var bot_pts := PackedVector2Array()
		for i in range(19):
			var t := lerpf(-1.0, 1.0, float(i) / 18.0)
			var x := cx + t * half_w
			var arch := (1.0 - t * t) * 28.0
			top_pts.append(Vector2(x, top_y + 30.0 - arch))
			bot_pts.append(Vector2(x, top_y + 30.0 + rib_h - arch))

		var poly := PackedVector2Array()
		for p in top_pts:
			poly.append(p)
		for i in range(bot_pts.size() - 1, -1, -1):
			poly.append(bot_pts[i])

		var sh_poly := PackedVector2Array()
		for p in poly:
			sh_poly.append(p + Vector2(0, 7))
		draw_colored_polygon(sh_poly, Color(0.24, 0.12, 0.05, 0.28))
		draw_colored_polygon(poly, Color("#DC6838"))

		for i in range(0, top_pts.size() - 1, 2):
			draw_line(top_pts[i] + Vector2(0, 12), top_pts[i + 1] + Vector2(0, 12), Color("#FCE6C8"), 2.4, true)
			draw_line(bot_pts[i] + Vector2(0, -12), bot_pts[i + 1] + Vector2(0, -12), Color("#FCE6C8"), 2.4, true)

		var outline := PackedVector2Array(poly)
		outline.append(poly[0])
		draw_polyline(outline, Color("#7A2B10"), 3.6, true)

		var font := ThemeDB.fallback_font
		var fsize := 52
		var sz := font.get_string_size(banner_title, HORIZONTAL_ALIGNMENT_CENTER, -1, fsize)
		var tp := Vector2(cx - sz.x * 0.5, top_y + 94.0)
		for off in [Vector2(-3, 0), Vector2(3, 0), Vector2(0, -3), Vector2(0, 3), Vector2(0, 5)]:
			draw_string(font, tp + off, banner_title, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize, Color("#6E240B"))
		draw_string(font, tp, banner_title, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize, Color("#FFF3D4"))

	func _draw_tangled_kitten_scene(c: Vector2) -> void:
		var outline := Color("#5E3415")
		# Soft shadow beneath kitten & basket
		var sh_pts := PackedVector2Array()
		for i in range(28):
			var a := (TAU * float(i)) / 28.0
			sh_pts.append(c + Vector2(cos(a) * 260.0, 138.0 + sin(a) * 26.0))
		draw_colored_polygon(sh_pts, Color(0.55, 0.44, 0.32, 0.20))

		# Right: Wooden basket full of 5 colorful yarn balls
		var bc := c + Vector2(126.0, 62.0)
		var balls := [
			{"off": Vector2(-46, -34), "col": Color("#4FA3E3"), "dark": Color("#245E8C")},
			{"off": Vector2(22, -40), "col": Color("#F28B30"), "dark": Color("#A34E0C")},
			{"off": Vector2(78, -14), "col": Color("#EA698B"), "dark": Color("#992E4D")},
			{"off": Vector2(-80, -4), "col": Color("#4BB8A9"), "dark": Color("#216E63")},
			{"off": Vector2(-12, -2), "col": Color("#F5C84B"), "dark": Color("#A67512")},
			{"off": Vector2(44, 8), "col": Color("#7A5238"), "dark": Color("#452918")}
		]
		for b in balls:
			var bp: Vector2 = bc + Vector2(b["off"])
			draw_circle(bp, 38.0, b["col"])
			draw_arc(bp, 38.0, 0.0, TAU, 22, outline, 2.6, true)
			draw_arc(bp + Vector2(-8, -6), 24.0, -0.4, 1.8, 10, Color(1, 1, 1, 0.35), 2.4, true)
			draw_arc(bp + Vector2(6, 6), 22.0, 1.8, 4.2, 10, b["dark"], 2.4, true)

		# Woven wooden basket front
		var basket_pts := PackedVector2Array([
			bc + Vector2(-126, 4), bc + Vector2(126, 4),
			bc + Vector2(104, 84), bc + Vector2(-104, 84)
		])
		draw_colored_polygon(basket_pts, Color("#C68B50"))
		var bcl := PackedVector2Array(basket_pts)
		bcl.append(basket_pts[0])
		draw_polyline(bcl, outline, 3.2, true)
		draw_line(bc + Vector2(-118, 32), bc + Vector2(118, 32), Color("#8C5624"), 2.4, true)
		draw_line(bc + Vector2(-110, 58), bc + Vector2(110, 58), Color("#8C5624"), 2.4, true)

		# Left: Sad adorable knitted ginger kitten tangled in colorful yarn!
		var kc := c + Vector2(-118.0, 20.0)
		# Curled tail
		draw_arc(kc + Vector2(-84, 34), 48.0, PI * 0.4, PI * 1.45, 16, Color("#F2953B"), 24.0, true)
		draw_arc(kc + Vector2(-84, 34), 48.0, PI * 0.4, PI * 1.45, 16, outline, 3.0, true)
		# Sitting body
		draw_circle(kc + Vector2(0, 52), 78.0, Color("#F2953B"))
		draw_arc(kc + Vector2(0, 52), 78.0, 0.0, TAU, 28, outline, 3.0, true)
		draw_circle(kc + Vector2(8, 60), 46.0, Color("#FFF4DE"))
		# Ears & head
		draw_colored_polygon(PackedVector2Array([kc + Vector2(-72, -46), kc + Vector2(-82, -126), kc + Vector2(-18, -82)]), Color("#F2953B"))
		draw_colored_polygon(PackedVector2Array([kc + Vector2(72, -46), kc + Vector2(82, -126), kc + Vector2(18, -82)]), Color("#F2953B"))
		draw_circle(kc + Vector2(0, -48), 78.0, Color("#F2953B"))
		draw_arc(kc + Vector2(0, -48), 78.0, 0.0, TAU, 32, outline, 3.0, true)
		draw_circle(kc + Vector2(0, -24), 44.0, Color("#FFF4DE"))
		# Sad puppy-dog eyes & worried eyebrows!
		draw_circle(kc + Vector2(-28, -44), 13.0, Color("#3B2010"))
		draw_circle(kc + Vector2(28, -44), 13.0, Color("#3B2010"))
		draw_circle(kc + Vector2(-32, -48), 4.5, Color.WHITE)
		draw_circle(kc + Vector2(24, -48), 4.5, Color.WHITE)
		draw_line(kc + Vector2(-46, -64), kc + Vector2(-18, -74), outline, 4.0, true)
		draw_line(kc + Vector2(46, -64), kc + Vector2(18, -74), outline, 4.0, true)
		# Rosy cheeks & tiny sad frown
		draw_circle(kc + Vector2(-46, -24), 11.0, Color(0.95, 0.55, 0.58, 0.45))
		draw_circle(kc + Vector2(46, -24), 11.0, Color(0.95, 0.55, 0.58, 0.45))
		draw_circle(kc + Vector2(0, -24), 7.0, Color("#E86A7A"))
		draw_arc(kc + Vector2(0, -4), 11.0, PI * 1.15, PI * 1.85, 10, outline, 3.0, true)

		# Colorful tangled yarn strands wrapped around the kitten's head & tummy!
		var strands := [
			{"pts": PackedVector2Array([kc + Vector2(-78, 36), kc + Vector2(0, 62), kc + Vector2(82, 34)]), "col": Color("#4BB8A9")},
			{"pts": PackedVector2Array([kc + Vector2(-72, 16), kc + Vector2(12, 40), kc + Vector2(88, 12)]), "col": Color("#EA698B")},
			{"pts": PackedVector2Array([kc + Vector2(-64, 68), kc + Vector2(8, 86), kc + Vector2(76, 62)]), "col": Color("#F5C84B")},
			{"pts": PackedVector2Array([kc + Vector2(-68, -78), kc + Vector2(-40, -110), kc + Vector2(-14, -92)]), "col": Color("#EA698B")},
			{"pts": PackedVector2Array([kc + Vector2(26, -118), kc + Vector2(66, -96), kc + Vector2(96, -86)]), "col": Color("#4BB8A9")}
		]
		for st in strands:
			draw_polyline(st["pts"], outline, 8.5, true)
			draw_polyline(st["pts"], st["col"], 5.0, true)


class _SlotCTAButton extends BaseButton:
	var style_kind: String = "green"
	var main_text: String = "EKSTRA SLOT AÇ"
	var badge_line1: String = "150"
	var badge_line2: String = ""

	func _init(p_style: String, p_main: String, p_b1: String, p_b2: String) -> void:
		style_kind = p_style
		main_text = p_main
		badge_line1 = p_b1
		badge_line2 = p_b2
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	func set_labels(p_main: String, p_b1: String, p_b2: String) -> void:
		main_text = p_main
		badge_line1 = p_b1
		badge_line2 = p_b2
		queue_redraw()

	func _draw() -> void:
		var py := 4.0 if button_pressed else 0.0
		var r := Rect2(Vector2(0, py), Vector2(size.x, size.y - py))
		var is_green := (style_kind == "green")

		var s := StyleBoxFlat.new()
		s.bg_color = Color("#5EC437") if is_green else Color("#4C96D7")
		s.border_color = Color("#347A16") if is_green else Color("#265F94")
		s.set_border_width_all(4)
		s.border_width_bottom = 4 if button_pressed else 8
		s.set_corner_radius_all(32)
		s.shadow_color = Color(0.18, 0.14, 0.08, 0.24)
		s.shadow_size = 8
		s.shadow_offset = Vector2(0, 4)
		s.draw(get_canvas_item(), r)

		var hi := StyleBoxFlat.new()
		hi.bg_color = Color(1, 1, 1, 0.22)
		hi.set_corner_radius_all(24)
		hi.draw(get_canvas_item(), Rect2(r.position + Vector2(14, 6), Vector2(r.size.x - 28, r.size.y * 0.36)))

		var stitch_c := Color("#D6F7B8") if is_green else Color("#CBE8FF")
		CraftUI.draw_dashed_rounded_rect(self, Rect2(r.position + Vector2(9, 8), r.size - Vector2(18, 20)), 24.0, stitch_c, 2.2)

		var font := ThemeDB.fallback_font
		var fsize := 36
		var cy := r.position.y + r.size.y * 0.50
		var txt_x := 42.0
		var sh_c := Color("#245C0E") if is_green else Color("#1B4773")
		draw_string(font, Vector2(txt_x, cy + 13.0) + Vector2(0, 3), main_text, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize, sh_c)
		draw_string(font, Vector2(txt_x, cy + 13.0), main_text, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize, Color.WHITE)

		if is_green:
			# Golden stitched "150" coin badge on the right
			var br := Rect2(Vector2(r.end.x - 178.0, r.position.y + 18.0), Vector2(152.0, r.size.y - 40.0))
			var bs := StyleBoxFlat.new()
			bs.bg_color = Color("#F5C84B")
			bs.border_color = Color("#A87014")
			bs.set_border_width_all(3)
			bs.set_corner_radius_all(20)
			bs.draw(get_canvas_item(), br)
			CraftUI.draw_coin_icon(self, Vector2(br.position.x + 32.0, br.position.y + br.size.y * 0.50), 20.0)
			draw_string(font, Vector2(br.position.x + 64.0, br.position.y + br.size.y * 0.67), badge_line1, HORIZONTAL_ALIGNMENT_LEFT, -1, 32, Color("#5A3410"))
		else:
			# Crisp blue-bordered video ad badge ("Ücretsiz (Reklam)")
			var br := Rect2(Vector2(r.end.x - 216.0, r.position.y + 18.0), Vector2(190.0, r.size.y - 40.0))
			var bs := StyleBoxFlat.new()
			bs.bg_color = Color("#3A7DBB")
			bs.border_color = Color("#8AC4F7")
			bs.set_border_width_all(2)
			bs.set_corner_radius_all(18)
			bs.draw(get_canvas_item(), br)
			# White video camera / play icon
			var vc := Vector2(br.position.x + 32.0, br.position.y + br.size.y * 0.50)
			draw_rect(Rect2(vc + Vector2(-18, -12), Vector2(28, 24)), Color.WHITE, true)
			draw_colored_polygon(PackedVector2Array([vc + Vector2(10, -4), vc + Vector2(20, -11), vc + Vector2(20, 11), vc + Vector2(10, 4)]), Color.WHITE)
			draw_colored_polygon(PackedVector2Array([vc + Vector2(-8, -6), vc + Vector2(4, 0), vc + Vector2(-8, 6)]), Color("#3A7DBB"))
			draw_string(font, Vector2(br.position.x + 62.0, br.position.y + 29.0), badge_line1, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color.WHITE)
			draw_string(font, Vector2(br.position.x + 62.0, br.position.y + 52.0), badge_line2, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color("#D8EEFF"))


class _UnderlinedLinkBtn extends BaseButton:
	var link_text: String = "Vazgeç ve Çık"

	func _ready() -> void:
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	func set_text(t: String) -> void:
		link_text = t
		queue_redraw()

	func _draw() -> void:
		var font := ThemeDB.fallback_font
		var fsize := 28
		var sz := font.get_string_size(link_text, HORIZONTAL_ALIGNMENT_CENTER, -1, fsize)
		var x := (size.x - sz.x) * 0.5
		var y := size.y * 0.65
		var col := Color("#7A5838") if not button_pressed else Color("#4A2F18")
		draw_string(font, Vector2(x, y), link_text, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize, col)
		draw_line(Vector2(x, y + 5.0), Vector2(x + sz.x, y + 5.0), col, 2.2, true)
