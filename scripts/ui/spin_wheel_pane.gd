class_name SpinWheelPane
extends Control

## Interactive 3D "GÜNLÜK ŞANS ÇARKI" (Daily Spin Wheel) screen matching the cozy
## wooden embroidery hoop & stitched craft aesthetic.
## Features 3D extruded wooden wheel depth, brass pegs, physics-ticking pointer,
## glossy bevel highlights, wooden stand pedestal, and a full celebratory
## post-spin Reward Showcase (rotating sunburst rays + bursting confetti + bouncing prize card).

signal reward_won(summary_text: String)

const SLICES := [
	{"id": "coins_100", "label_tr": "+100\nCoin", "label_en": "+100\nCoins", "color": Color("#F6DA84"), "kind": "coins", "amount": 100},
	{"id": "lives_30m", "label_tr": "30 Dk.\nSınırsız Can", "label_en": "30 Min\nFull Lives", "color": Color("#F2997A"), "kind": "lives", "amount": 3},
	{"id": "spool_1", "label_tr": "+1 Makara", "label_en": "+1 Spool", "color": Color("#8ABCE0"), "kind": "spool", "amount": 1},
	{"id": "coins_300", "label_tr": "+300\nCoin", "label_en": "+300\nCoins", "color": Color("#F5D47A"), "kind": "pouch", "amount": 300},
	{"id": "scissors_1", "label_tr": "+1 Makas", "label_en": "+1 Scissors", "color": Color("#F2A77D"), "kind": "scissors", "amount": 1},
	{"id": "key_1", "label_tr": "+1 Anahtar", "label_en": "+1 Key", "color": Color("#89B8D8"), "kind": "key", "amount": 1},
	{"id": "shuffle_1", "label_tr": "+1 Karıştır", "label_en": "+1 Shuffle", "color": Color("#F29FB4"), "kind": "shuffle", "amount": 1},
	{"id": "coins_50", "label_tr": "+50\nCoin", "label_en": "+50\nCoins", "color": Color("#8EC4A1"), "kind": "coins", "amount": 50}
]

var _save_manager: SaveManager
var _header: _WheelBannerHeader
var _wheel: _EmbroiderySpinWheel3D
var _spin_btn: _StitchedSpinButton
var _countdown_lbl: Label
var _extra_btn: Button
var _result_lbl: Label
var _reward_overlay: _RewardShowcaseOverlay

var _spinning: bool = false
var _spin_elapsed: float = 0.0
var _spin_duration: float = 3.8
var _start_angle: float = 0.0
var _target_angle: float = 0.0
var _target_slice_idx: int = 0
var _last_peg_idx: int = -1
var _clock_accum: float = 0.0


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build_ui()
	set_process(true)


func setup(p_save: SaveManager) -> void:
	_save_manager = p_save
	refresh()


func refresh() -> void:
	if _header == null:
		return
	var is_tr := (Loc.lang == "tr")
	_header.set_texts(
		"GÜNLÜK ŞANS ÇARKI" if is_tr else "DAILY SPIN WHEEL",
		"Her gün çevir, sürpriz ödüller kazan!" if is_tr else "Spin daily to win cozy rewards!"
	)
	_spin_btn.set_title("ÜCRETSİZ ÇEVİR" if is_tr else "FREE SPIN")
	_extra_btn.text = "🎬  " + ("Bonus ile Tekrar Çevir" if is_tr else "Bonus Spin Again")
	_wheel.queue_redraw()
	_update_countdown_text()


func _build_ui() -> void:
	var m := MarginContainer.new()
	m.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	m.add_theme_constant_override("margin_left", 24)
	m.add_theme_constant_override("margin_right", 24)
	m.add_theme_constant_override("margin_top", 2)
	m.add_theme_constant_override("margin_bottom", 12)
	add_child(m)

	var vbox := VBoxContainer.new()
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 10)
	m.add_child(vbox)

	_header = _WheelBannerHeader.new()
	vbox.add_child(_header)

	_wheel = _EmbroiderySpinWheel3D.new()
	_wheel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_wheel.custom_minimum_size = Vector2(0, 720)
	vbox.add_child(_wheel)

	_result_lbl = Label.new()
	_result_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_result_lbl.add_theme_font_size_override("font_size", 26)
	_result_lbl.add_theme_color_override("font_color", Color("#2E6F38"))
	_result_lbl.custom_minimum_size = Vector2(0, 32)
	vbox.add_child(_result_lbl)

	var btn_center := CenterContainer.new()
	vbox.add_child(btn_center)

	_spin_btn = _StitchedSpinButton.new()
	_spin_btn.custom_minimum_size = Vector2(560, 110)
	_spin_btn.pressed.connect(func() -> void: _start_spin(false))
	btn_center.add_child(_spin_btn)

	_countdown_lbl = Label.new()
	_countdown_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_countdown_lbl.add_theme_font_size_override("font_size", 25)
	_countdown_lbl.add_theme_color_override("font_color", Color("#5A361C"))
	vbox.add_child(_countdown_lbl)

	var extra_center := CenterContainer.new()
	vbox.add_child(extra_center)

	_extra_btn = Button.new()
	_extra_btn.flat = true
	_extra_btn.add_theme_font_size_override("font_size", 25)
	_extra_btn.add_theme_color_override("font_color", Color("#9C6B3B"))
	_extra_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_extra_btn.pressed.connect(func() -> void: _start_spin(true))
	extra_center.add_child(_extra_btn)

	# Full-pane 3D celebratory reward showcase overlay
	_reward_overlay = _RewardShowcaseOverlay.new()
	_reward_overlay.visible = false
	add_child(_reward_overlay)


func _start_spin(is_bonus_spin: bool) -> void:
	if _spinning:
		return
	if not is_bonus_spin and _get_remaining_cooldown_sec() > 0:
		_result_lbl.text = "Günlük ücretsiz çevirme kullanıldı — bonus ile tekrar çevirebilirsin!" if Loc.lang == "tr" else "Daily free spin used — tap bonus spin to spin again!"
		_result_lbl.add_theme_color_override("font_color", Color("#B5651D"))
		return

	_spinning = true
	_spin_elapsed = 0.0
	_result_lbl.text = ""
	_wheel.highlight_slice = -1
	_target_slice_idx = randi() % SLICES.size()
	var slice_step := TAU / float(SLICES.size())
	var desired_mod := fposmod(-float(_target_slice_idx) * slice_step, TAU)
	var cur_mod := fposmod(_wheel.wheel_angle, TAU)
	var delta_a := fposmod(desired_mod - cur_mod, TAU)
	_start_angle = _wheel.wheel_angle
	_target_angle = _start_angle + TAU * float(randi_range(5, 7)) + delta_a
	_last_peg_idx = int(floor((_wheel.wheel_angle + slice_step * 0.5) / slice_step))

	if not is_bonus_spin and _save_manager != null:
		_save_manager.data["last_spin_unix"] = int(Time.get_unix_time_from_system())
		_save_manager.save_to_disk()


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	if _spinning:
		_spin_elapsed += delta
		var t := clampf(_spin_elapsed / _spin_duration, 0.0, 1.0)
		var ease_t := 1.0 - pow(1.0 - t, 3.4)
		_wheel.wheel_angle = lerpf(_start_angle, _target_angle, ease_t)

		# Pointer peg-tick physics deflection
		var slice_step := TAU / float(SLICES.size())
		var peg_idx := int(floor((_wheel.wheel_angle + slice_step * 0.5) / slice_step))
		if peg_idx != _last_peg_idx:
			_last_peg_idx = peg_idx
			_wheel.pointer_kick = 0.42
		_wheel.pointer_kick = lerpf(_wheel.pointer_kick, 0.0, minf(1.0, delta * 18.0))
		_wheel.queue_redraw()

		if t >= 1.0:
			_spinning = false
			_wheel.pointer_kick = 0.0
			_wheel.highlight_slice = _target_slice_idx
			_wheel.queue_redraw()
			_grant_slice_reward(SLICES[_target_slice_idx])
	elif _wheel.highlight_slice >= 0:
		_wheel.highlight_pulse += delta * 4.5
		_wheel.queue_redraw()

	_clock_accum += delta
	if _clock_accum >= 1.0:
		_clock_accum = 0.0
		_update_countdown_text()


func _grant_slice_reward(sl: Dictionary) -> void:
	var kind := String(sl["kind"])
	var amt := int(sl["amount"])
	var is_tr := (Loc.lang == "tr")
	var msg := ""
	var headline := ""
	if _save_manager != null:
		match kind:
			"coins", "pouch":
				_save_manager.add_coins(amt)
				headline = "+%d %s" % [amt, "Coin" if is_tr else "Coins"]
				msg = ("Tebrikler! +%d Coin kazandın!" % amt) if is_tr else ("Congrats! You won +%d Coins!" % amt)
			"lives":
				_save_manager.data["lives"] = 3
				_save_manager.save_to_disk()
				headline = "3/3 Can Doldu!" if is_tr else "Full Lives (3/3)!"
				msg = "Tebrikler! Canların doldu (3/3)!" if is_tr else "Congrats! Lives refilled (3/3)!"
			"spool", "shuffle", "scissors", "key":
				_save_manager.add_booster(kind, amt)
				var lbl := String(sl["label_tr"] if is_tr else sl["label_en"]).replace("\n", " ")
				headline = lbl
				msg = ("Tebrikler! %s kazandın!" % lbl) if is_tr else ("Congrats! You won %s!" % lbl)
	_result_lbl.text = msg
	_result_lbl.add_theme_color_override("font_color", Color("#2E6F38"))
	_update_countdown_text()
	_reward_overlay.show_reward(kind, headline, msg, sl["color"])
	reward_won.emit(msg)


func _get_remaining_cooldown_sec() -> int:
	if _save_manager == null:
		return 0
	var last_t := int(_save_manager.data.get("last_spin_unix", 0))
	if last_t <= 0:
		return 0
	var now_t := int(Time.get_unix_time_from_system())
	return maxi(0, 86400 - (now_t - last_t))


func _update_countdown_text() -> void:
	if _countdown_lbl == null:
		return
	var rem := _get_remaining_cooldown_sec()
	var is_tr := (Loc.lang == "tr")
	if rem <= 0:
		_countdown_lbl.text = "Günlük ücretsiz çevirmen hazır!" if is_tr else "Your daily free spin is ready!"
	else:
		var hrs := rem / 3600
		var mins := (rem % 3600) / 60
		var secs := rem % 60
		var prefix := "Sonraki Çevirme: " if is_tr else "Next Free Spin: "
		_countdown_lbl.text = "%s%02d:%02d:%02d" % [prefix, hrs, mins, secs]


static func draw_reward_icon(canvas: CanvasItem, p: Vector2, kind: String, sc: float = 1.0) -> void:
	match kind:
		"coins":
			CraftUI.draw_coin_icon(canvas, p + Vector2(-10, 4) * sc, 16.0 * sc)
			CraftUI.draw_coin_icon(canvas, p + Vector2(10, -4) * sc, 16.0 * sc)
		"pouch":
			canvas.draw_circle(p + Vector2(0, 6) * sc, 18.0 * sc, Color("#C9AB84"))
			canvas.draw_arc(p + Vector2(0, 6) * sc, 18.0 * sc, 0.0, TAU, 18, Color("#7A5934"), 2.4 * sc, true)
			CraftUI.draw_coin_icon(canvas, p + Vector2(-7, -10) * sc, 11.0 * sc)
			CraftUI.draw_coin_icon(canvas, p + Vector2(7, -10) * sc, 11.0 * sc)
		"lives":
			var pts := PackedVector2Array()
			for i in range(20):
				var t := (TAU * float(i)) / 20.0
				var x := 16.0 * pow(sin(t), 3.0)
				var y := -(13.0 * cos(t) - 5.0 * cos(2.0 * t) - 2.0 * cos(3.0 * t) - cos(4.0 * t))
				pts.append(p + Vector2(x, y) * (1.45 * sc))
			canvas.draw_colored_polygon(pts, Color("#E84A5F"))
			canvas.draw_string(ThemeDB.fallback_font, p + Vector2(-10, 7) * sc, "∞", HORIZONTAL_ALIGNMENT_LEFT, -1, int(22 * sc), Color.WHITE)
		"spool":
			canvas.draw_rect(Rect2(p + Vector2(-12, -13) * sc, Vector2(24, 26) * sc), Color("#9B6BD6"), true)
			canvas.draw_rect(Rect2(p + Vector2(-16, -18) * sc, Vector2(32, 7) * sc), Color("#D9A066"), true)
			canvas.draw_rect(Rect2(p + Vector2(-16, 11) * sc, Vector2(32, 7) * sc), Color("#D9A066"), true)
		"scissors":
			canvas.draw_line(p + Vector2(-10, 10) * sc, p + Vector2(14, -14) * sc, Color("#8B96A2"), 5.0 * sc, true)
			canvas.draw_line(p + Vector2(2, 12) * sc, p + Vector2(14, -14) * sc, Color("#CBD5E1"), 4.2 * sc, true)
			canvas.draw_arc(p + Vector2(-12, 14) * sc, 7.0 * sc, 0.0, TAU, 12, Color("#E65A3E"), 3.2 * sc, true)
			canvas.draw_arc(p + Vector2(4, 16) * sc, 7.0 * sc, 0.0, TAU, 12, Color("#E65A3E"), 3.2 * sc, true)
		"key":
			CraftUI.draw_key_icon(canvas, p, 1.25 * sc)
		"shuffle":
			canvas.draw_polyline(PackedVector2Array([p + Vector2(-16, 9) * sc, p + Vector2(-2, 9) * sc, p + Vector2(4, -9) * sc, p + Vector2(16, -9) * sc]), Color("#FFF4E4"), 4.8 * sc, true)
			canvas.draw_polyline(PackedVector2Array([p + Vector2(-16, -9) * sc, p + Vector2(-2, -9) * sc, p + Vector2(4, 9) * sc, p + Vector2(16, 9) * sc]), Color("#FFF4E4"), 4.8 * sc, true)


class _WheelBannerHeader extends Control:
	var title_text: String = "GÜNLÜK ŞANS ÇARKI"
	var sub_text: String = "Her gün çevir, sürpriz ödüller kazan!"

	func _ready() -> void:
		custom_minimum_size = Vector2(0, 166)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func set_texts(t: String, s: String) -> void:
		title_text = t
		sub_text = s
		queue_redraw()

	func _draw() -> void:
		var w := size.x
		var cx := w * 0.5
		var box_w := minf(w - 110.0, 790.0)
		var box_h := 90.0
		var bx := (w - box_w) * 0.5
		var by := 26.0

		for side: float in [-1.0, 1.0]:
			var sx := bx if side < 0.0 else (bx + box_w)
			var tail := PackedVector2Array([
				Vector2(sx, by + 20.0),
				Vector2(sx + side * 54.0, by + 26.0),
				Vector2(sx + side * 34.0, by + 58.0),
				Vector2(sx + side * 54.0, by + 92.0),
				Vector2(sx, by + 86.0)
			])
			draw_colored_polygon(tail, Color("#E7D2B3"))
			var cl := PackedVector2Array(tail)
			cl.append(tail[0])
			draw_polyline(cl, Color("#B99B74"), 2.8, true)

		var r := Rect2(Vector2(bx, by), Vector2(box_w, box_h))
		var s := StyleBoxFlat.new()
		s.bg_color = Color("#FCF4E4")
		s.border_color = Color("#C2A580")
		s.set_border_width_all(3)
		s.border_width_bottom = 6
		s.set_corner_radius_all(26)
		s.shadow_color = Color(0.28, 0.18, 0.08, 0.18)
		s.shadow_size = 8
		s.shadow_offset = Vector2(0, 4)
		s.draw(get_canvas_item(), r)
		CraftUI.draw_dashed_rounded_rect(self, Rect2(r.position + Vector2(8, 8), r.size - Vector2(16, 19)), 18.0, Color("#B89B75"), 2.1)

		var crest_c := Vector2(cx, by + 2.0)
		draw_circle(crest_c, 30.0, Color("#FCF4E4"))
		draw_arc(crest_c, 30.0, 0.0, TAU, 24, Color("#C2A580"), 3.0, true)
		var star_pts := PackedVector2Array()
		for i in range(10):
			var a := (TAU * float(i)) / 10.0 - PI * 0.5
			var rr := 19.0 if i % 2 == 0 else 9.0
			star_pts.append(crest_c + Vector2(cos(a) * rr, sin(a) * rr))
		draw_colored_polygon(star_pts, Color("#FFD247"))
		var scl := PackedVector2Array(star_pts)
		scl.append(star_pts[0])
		draw_polyline(scl, Color("#A66A12"), 2.4, true)

		var font := ThemeDB.fallback_font
		var fsize := 42
		var tsz := font.get_string_size(title_text, HORIZONTAL_ALIGNMENT_CENTER, -1, fsize)
		var tp := Vector2(cx - tsz.x * 0.5, by + 63.0)
		for off in [Vector2(-2.5, 0), Vector2(2.5, 0), Vector2(0, -2.5), Vector2(0, 2.5), Vector2(0, 4)]:
			draw_string(font, tp + off, title_text, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize, Color("#734218"))
		draw_string(font, tp, title_text, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize, Color("#F6C358"))

		var ssz := font.get_string_size(sub_text, HORIZONTAL_ALIGNMENT_CENTER, -1, 26)
		draw_string(font, Vector2(cx - ssz.x * 0.5, by + box_h + 36.0), sub_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 26, Color("#5A361C"))


class _EmbroiderySpinWheel3D extends Control:
	## 3D extruded perspective spin wheel with wooden pedestal stand, deep rim cylinder,
	## glossy satin sheen, metallic 3D pegs, domed center medallion, and ticking pointer.
	var wheel_angle: float = 0.0
	var pointer_kick: float = 0.0
	var highlight_slice: int = -1
	var highlight_pulse: float = 0.0

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _ell_pt(center: Vector2, r: float, angle: float, tilt_y: float) -> Vector2:
		return center + Vector2(cos(angle) * r, sin(angle) * r * tilt_y)

	func _draw_ellipse(center: Vector2, rx: float, ry: float, col: Color) -> void:
		var pts := PackedVector2Array()
		for i in range(48):
			var a := (TAU * float(i)) / 48.0
			pts.append(center + Vector2(cos(a) * rx, sin(a) * ry))
		draw_colored_polygon(pts, col)

	func _draw_ellipse_arc(center: Vector2, rx: float, ry: float, col: Color, width: float, a0: float = 0.0, a1: float = TAU) -> void:
		var pts := PackedVector2Array()
		var steps := 48
		for i in range(steps + 1):
			var a := lerpf(a0, a1, float(i) / float(steps))
			pts.append(center + Vector2(cos(a) * rx, sin(a) * ry))
		draw_polyline(pts, col, width, true)

	func _draw() -> void:
		var w := size.x
		var h := size.y
		var radius := minf(w * 0.40, h * 0.41)
		var tilt_y := 0.86 # 3D perspective foreshortening!
		var depth := 26.0  # 3D extruded cylinder rim thickness!
		var center := Vector2(w * 0.5, h * 0.47)

		# 1. Ground shadow & 3D Wooden Pedestal Stand beneath the wheel
		var stand_base := Vector2(center.x, center.y + radius * tilt_y + depth + 48.0)
		_draw_ellipse(stand_base + Vector2(0, 10.0), radius * 0.56, 22.0, Color(0.22, 0.13, 0.05, 0.25))
		var stand_poly := PackedVector2Array([
			Vector2(center.x - 56.0, center.y + radius * tilt_y - 12.0),
			Vector2(center.x + 56.0, center.y + radius * tilt_y - 12.0),
			Vector2(center.x + 116.0, stand_base.y),
			Vector2(center.x - 116.0, stand_base.y)
		])
		draw_colored_polygon(stand_poly, Color("#8E5728"))
		var stand_hi := PackedVector2Array([
			Vector2(center.x - 42.0, center.y + radius * tilt_y - 10.0),
			Vector2(center.x - 8.0, center.y + radius * tilt_y - 10.0),
			Vector2(center.x - 36.0, stand_base.y - 4.0),
			Vector2(center.x - 94.0, stand_base.y - 4.0)
		])
		draw_colored_polygon(stand_hi, Color("#B87B42"))
		var scl := PackedVector2Array(stand_poly)
		scl.append(stand_poly[0])
		draw_polyline(scl, Color("#4F2B0F"), 3.2, true)
		_draw_ellipse(stand_base, 128.0, 18.0, Color("#B57B44"))
		_draw_ellipse_arc(stand_base, 128.0, 18.0, Color("#4F2B0F"), 3.2)

		# 2. Brass embroidery tension screw at top
		_draw_hoop_hardware(center + Vector2(0, -radius * tilt_y - 28.0))

		# 3. 3D Extruded Wooden Rim Side-Wall (thick cylinder depth!)
		var outer_rx := radius + 24.0
		var outer_ry := (radius + 24.0) * tilt_y
		for layer in range(int(depth), 0, -2):
			var frac := float(layer) / depth
			var col := Color("#7D491D").lerp(Color("#4E2B0E"), frac)
			_draw_ellipse(center + Vector2(0, float(layer)), outer_rx, outer_ry, col)
		_draw_ellipse_arc(center + Vector2(0, depth), outer_rx, outer_ry, Color("#3B1E08"), 3.5, 0.0, PI)

		# Top 3D Beveled Wooden Rim Face
		_draw_ellipse(center, outer_rx, outer_ry, Color("#C48A4E"))
		_draw_ellipse_arc(center, outer_rx, outer_ry, Color("#593212"), 3.8)
		_draw_ellipse_arc(center, radius + 14.0, (radius + 14.0) * tilt_y, Color("#EBC594"), 6.5, PI * 1.08, PI * 1.92)
		_draw_ellipse(center, radius + 5.0, (radius + 5.0) * tilt_y, Color("#7A491E"))

		# 4. 8 Rotating 3D Perspective Pastel Stitched Slices
		var count := SpinWheelPane.SLICES.size()
		var step := TAU / float(count)
		var font := ThemeDB.fallback_font
		for i in range(count):
			var sl: Dictionary = SpinWheelPane.SLICES[i]
			var a_mid := wheel_angle + float(i) * step - PI * 0.5
			var a0 := a_mid - step * 0.5
			var a1 := a_mid + step * 0.5
			var pts := PackedVector2Array([center])
			for k in range(12):
				var a := lerpf(a0, a1, float(k) / 11.0)
				pts.append(_ell_pt(center, radius, a, tilt_y))

			# 3D directional lighting per slice (top-left brighter, bottom-right shaded)
			var base_col: Color = sl["color"]
			var light_bias := -sin(a_mid) * 0.08 - cos(a_mid) * 0.05
			var lit_col := base_col.lightened(maxf(0.0, light_bias)) if light_bias >= 0.0 else base_col.darkened(minf(0.14, -light_bias))
			if i == highlight_slice:
				var pulse := 0.16 + 0.14 * sin(highlight_pulse)
				lit_col = lit_col.lightened(pulse)
			draw_colored_polygon(pts, lit_col)

			# Outer curved inner-bevel rim shadow on each slice
			var rim_pts := PackedVector2Array()
			for k in range(12):
				var a := lerpf(a0, a1, float(k) / 11.0)
				rim_pts.append(_ell_pt(center, radius - 4.0, a, tilt_y))
			draw_polyline(rim_pts, Color(0.25, 0.14, 0.05, 0.22), 5.0, true)

			# Dashed stitched divider
			CraftUI._draw_dashed_line(
				self,
				_ell_pt(center, 58.0, a0, tilt_y),
				_ell_pt(center, radius - 6.0, a0, tilt_y),
				Color(0.42, 0.27, 0.13, 0.55), 2.2, 8.0, 6.0
			)

			# Winning slice glowing golden border!
			if i == highlight_slice:
				var cl := PackedVector2Array(pts)
				cl.append(center)
				draw_polyline(cl, Color("#FFD647"), 5.5, true)

			# Slice icon & text
			var icon_pos := _ell_pt(center, radius * 0.67, a_mid, tilt_y)
			SpinWheelPane.draw_reward_icon(self, icon_pos, String(sl["kind"]), 0.96)

			var lbl := String(sl["label_tr"] if Loc.lang == "tr" else sl["label_en"])
			var lines := lbl.split("\n")
			var txt_pos := _ell_pt(center, radius * 0.42, a_mid, tilt_y)
			for li in range(lines.size()):
				var line := lines[li]
				var lsz := font.get_string_size(line, HORIZONTAL_ALIGNMENT_CENTER, -1, 19)
				var lp := txt_pos + Vector2(-lsz.x * 0.5, float(li) * 20.0 - float(lines.size() - 1) * 8.0 + 7.0)
				draw_string(font, lp + Vector2(0, 1.8), line, HORIZONTAL_ALIGNMENT_LEFT, -1, 19, Color("#FFF7E8"))
				draw_string(font, lp, line, HORIZONTAL_ALIGNMENT_LEFT, -1, 19, Color("#4D2B12"))

		# Glossy 3D upper-left satin specular sheen arc
		_draw_ellipse_arc(center, radius * 0.88, radius * 0.88 * tilt_y, Color(1, 1, 1, 0.24), 10.0, PI * 1.12, PI * 1.72)

		# 3D Brass Rim Pegs around the wheel circumference
		for i in range(count):
			var a0 := wheel_angle + (float(i) - 0.5) * step - PI * 0.5
			var peg_p := _ell_pt(center, radius + 9.0, a0, tilt_y)
			draw_circle(peg_p + Vector2(0, 4.0), 8.5, Color(0.20, 0.11, 0.04, 0.35))
			draw_circle(peg_p, 8.5, Color("#E8B949"))
			draw_arc(peg_p, 8.5, 0.0, TAU, 14, Color("#7A4D10"), 2.0, true)
			draw_circle(peg_p + Vector2(-2.5, -2.5), 3.0, Color("#FFF5C8"))

		# 5. 3D Raised Domed Wooden & Gold Center Medallion Hub
		_draw_ellipse(center + Vector2(0, 11.0), 58.0, 58.0 * tilt_y, Color(0.20, 0.11, 0.04, 0.34))
		_draw_ellipse(center + Vector2(0, 6.0), 56.0, 56.0 * tilt_y, Color("#7A491E"))
		_draw_ellipse(center, 55.0, 55.0 * tilt_y, Color("#D19658"))
		_draw_ellipse_arc(center, 55.0, 55.0 * tilt_y, Color("#593212"), 3.6)
		_draw_ellipse(center - Vector2(0, 3.0), 40.0, 40.0 * tilt_y, Color("#F2C994"))
		_draw_ellipse_arc(center - Vector2(0, 3.0), 40.0, 40.0 * tilt_y, Color("#A87038"), 2.2)
		# Glossy highlight on dome + sewn X button thread
		_draw_ellipse(center + Vector2(-12.0, -14.0), 16.0, 9.0, Color(1, 1, 1, 0.32))
		draw_line(center + Vector2(-11, -13), center + Vector2(11, 7), Color("#6B3E1C"), 5.0, true)
		draw_line(center + Vector2(11, -13), center + Vector2(-11, 7), Color("#6B3E1C"), 5.0, true)

		# 6. Fixed 3D Top Pointer with live peg-tick swing!
		var ptr_top := center + Vector2(0, -radius * tilt_y - 22.0)
		var rot := -pointer_kick
		var p_fn := func(v: Vector2) -> Vector2:
			return ptr_top + Vector2(v.x * cos(rot) - v.y * sin(rot), v.x * sin(rot) + v.y * cos(rot))
		var ptr_shadow := PackedVector2Array([p_fn.call(Vector2(-24, 6)), p_fn.call(Vector2(24, 6)), p_fn.call(Vector2(0, 64))])
		draw_colored_polygon(ptr_shadow, Color(0.20, 0.11, 0.04, 0.32))
		var ptr := PackedVector2Array([p_fn.call(Vector2(-24, 0)), p_fn.call(Vector2(24, 0)), p_fn.call(Vector2(0, 58))])
		draw_colored_polygon(ptr, Color("#E84A4A"))
		var ptr_hi := PackedVector2Array([p_fn.call(Vector2(-16, 4)), p_fn.call(Vector2(0, 4)), p_fn.call(Vector2(0, 48))])
		draw_colored_polygon(ptr_hi, Color("#FF7D7D"))
		var pcl := PackedVector2Array(ptr)
		pcl.append(ptr[0])
		draw_polyline(pcl, Color("#731616"), 3.2, true)
		draw_circle(ptr_top + Vector2(0, 4), 22.0, Color("#F2C45A"))
		draw_arc(ptr_top + Vector2(0, 4), 22.0, 0.0, TAU, 20, Color("#7A4E10"), 3.0, true)
		draw_circle(ptr_top + Vector2(-5, -1), 6.0, Color("#FFF7D6"))

		# 7. Cute Scarf-Wearing Ginger Kitten & Red Yarn Ball at Bottom-Left
		_draw_kitten_and_yarn(Vector2(center.x - radius * 0.88, center.y + radius * 0.72))

	func _draw_hoop_hardware(c: Vector2) -> void:
		draw_rect(Rect2(c + Vector2(-68, -10), Vector2(136, 14)), Color("#C49442"), true)
		draw_rect(Rect2(c + Vector2(-68, -10), Vector2(136, 14)), Color("#6E4B14"), false, 2.4)
		draw_rect(Rect2(c + Vector2(36, -16), Vector2(38, 26)), Color("#E0B25A"), true)
		draw_rect(Rect2(c + Vector2(36, -16), Vector2(38, 26)), Color("#6E4B14"), false, 2.4)
		draw_rect(Rect2(c + Vector2(-28, -22), Vector2(16, 36)), Color("#A8B2BC"), true)
		draw_rect(Rect2(c + Vector2(12, -22), Vector2(16, 36)), Color("#A8B2BC"), true)

	func _draw_kitten_and_yarn(c: Vector2) -> void:
		var outline := Color("#633818")
		draw_circle(c + Vector2(0, 40), 46.0, Color("#F5A24C"))
		draw_arc(c + Vector2(0, 40), 46.0, 0.0, TAU, 24, outline, 2.8, true)
		draw_circle(c + Vector2(0, 48), 26.0, Color("#FFF3DC"))
		draw_rect(Rect2(c + Vector2(-38, 2), Vector2(76, 20)), Color("#F5DFB8"), true)
		draw_rect(Rect2(c + Vector2(-38, 2), Vector2(76, 20)), outline, false, 2.4)
		draw_rect(Rect2(c + Vector2(-20, 20), Vector2(22, 32)), Color("#EBD0A0"), true)
		draw_rect(Rect2(c + Vector2(-20, 20), Vector2(22, 32)), outline, false, 2.2)
		draw_colored_polygon(PackedVector2Array([c + Vector2(-44, -22), c + Vector2(-52, -70), c + Vector2(-12, -44)]), Color("#F5A24C"))
		draw_colored_polygon(PackedVector2Array([c + Vector2(44, -22), c + Vector2(52, -70), c + Vector2(12, -44)]), Color("#F5A24C"))
		draw_circle(c + Vector2(0, -22), 48.0, Color("#F5A24C"))
		draw_arc(c + Vector2(0, -22), 48.0, 0.0, TAU, 28, outline, 2.8, true)
		draw_circle(c + Vector2(0, -10), 24.0, Color("#FFF3DC"))
		draw_arc(c + Vector2(-17, -26), 8.5, PI * 1.15, PI * 1.85, 10, outline, 3.2, true)
		draw_arc(c + Vector2(17, -26), 8.5, PI * 1.15, PI * 1.85, 10, outline, 3.2, true)
		draw_circle(c + Vector2(-26, -13), 7.0, Color(0.95, 0.55, 0.58, 0.45))
		draw_circle(c + Vector2(26, -13), 7.0, Color(0.95, 0.55, 0.58, 0.45))
		draw_circle(c + Vector2(0, -13), 4.8, Color("#E86A7A"))
		draw_arc(c + Vector2(0, -7), 8.5, 0.1, PI - 0.1, 10, outline, 2.5, true)
		var yc := c + Vector2(74.0, 52.0)
		draw_circle(yc + Vector2(2, 5), 30.0, Color(0.24, 0.14, 0.06, 0.22))
		draw_circle(yc, 30.0, Color("#DC5A5A"))
		draw_arc(yc, 30.0, 0.0, TAU, 22, Color("#7A2424"), 2.6, true)
		draw_arc(yc + Vector2(-7, -5), 20.0, -0.4, 1.8, 12, Color("#F28B8B"), 2.4, true)
		draw_arc(yc + Vector2(5, 5), 18.0, 1.8, 4.2, 12, Color("#A83434"), 2.4, true)


class _RewardShowcaseOverlay extends Control:
	## Celebratory post-spin reward showcase with rotating golden sunburst rays,
	## bursting confetti particles, and a spring-bouncing 3D stitched prize card!
	var _kind: String = "coins"
	var _headline: String = "+100 Coin"
	var _subtitle: String = ""
	var _accent: Color = Color("#F6DA84")
	var _elapsed: float = 0.0
	var _confetti: Array[Dictionary] = []

	func _ready() -> void:
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		mouse_filter = Control.MOUSE_FILTER_STOP
		set_process(false)

	func show_reward(kind: String, headline: String, subtitle: String, accent: Color) -> void:
		_kind = kind
		_headline = headline
		_subtitle = subtitle
		_accent = accent
		_elapsed = 0.0
		_confetti.clear()
		var palette := [Color("#FFD247"), Color("#FF6B8B"), Color("#4EA8DE"), Color("#56CC0A"), Color("#FF9F43"), Color("#C77DFF")]
		for i in range(52):
			var ang := randf() * TAU
			var spd := randf_range(160.0, 540.0)
			_confetti.append({
				"pos": Vector2.ZERO,
				"vel": Vector2(cos(ang) * spd, sin(ang) * spd - 140.0),
				"rot": randf() * TAU,
				"vrot": randf_range(-8.0, 8.0),
				"size": randf_range(9.0, 17.0),
				"col": palette[i % palette.size()]
			})
		visible = true
		set_process(true)
		queue_redraw()

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventMouseButton and event.pressed and _elapsed > 0.35:
			visible = false
			set_process(false)
			accept_event()

	func _process(delta: float) -> void:
		if not visible:
			return
		_elapsed += delta
		for p in _confetti:
			p["vel"] = Vector2(p["vel"].x * (1.0 - delta * 1.1), p["vel"].y + 420.0 * delta)
			p["pos"] = p["pos"] + p["vel"] * delta
			p["rot"] = float(p["rot"]) + float(p["vrot"]) * delta
		queue_redraw()

	func _draw() -> void:
		var cx := size.x * 0.5
		var cy := size.y * 0.46
		var center := Vector2(cx, cy)

		# Warm dimmed backdrop
		var alpha := minf(0.68, _elapsed * 2.8)
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.14, 0.08, 0.03, alpha), true)

		# Spring bounce scale (0.2 -> 1.10 -> 1.0)
		var t := clampf(_elapsed / 0.45, 0.0, 1.0)
		var sc := 1.0 - pow(1.0 - t, 3.0) + sin(t * PI) * 0.14

		# Rotating golden sunburst rays behind prize!
		var ray_count := 16
		var ray_r := 440.0 * sc
		for i in range(ray_count):
			var a0 := _elapsed * 0.65 + (TAU * float(i)) / float(ray_count)
			var a1 := a0 + (TAU / float(ray_count)) * 0.44
			var ray_pts := PackedVector2Array([
				center,
				center + Vector2(cos(a0), sin(a0)) * ray_r,
				center + Vector2(cos(a1), sin(a1)) * ray_r
			])
			draw_colored_polygon(ray_pts, Color(1.0, 0.88, 0.42, 0.24))

		# Bursting confetti particles
		for p in _confetti:
			var pp: Vector2 = center + p["pos"]
			var sz: float = p["size"]
			var r: float = p["rot"]
			var dx := Vector2(cos(r), sin(r)) * (sz * 0.6)
			var dy := Vector2(-sin(r), cos(r)) * (sz * 0.35)
			var quad := PackedVector2Array([pp - dx - dy, pp + dx - dy, pp + dx + dy, pp - dx + dy])
			draw_colored_polygon(quad, p["col"])

		# Bouncing 3D Stitched Prize Card
		var cw := 680.0 * sc
		var ch := 520.0 * sc
		var card_r := Rect2(center - Vector2(cw * 0.5, ch * 0.5), Vector2(cw, ch))
		var cs := StyleBoxFlat.new()
		cs.bg_color = Color("#FFF9EC")
		cs.border_color = Color("#D99B26")
		cs.set_border_width_all(6)
		cs.border_width_bottom = 12
		cs.set_corner_radius_all(38)
		cs.shadow_color = Color(0.18, 0.10, 0.02, 0.45)
		cs.shadow_size = 24
		cs.shadow_offset = Vector2(0, 10)
		cs.draw(get_canvas_item(), card_r)
		CraftUI.draw_dashed_rounded_rect(self, Rect2(card_r.position + Vector2(14, 14), card_r.size - Vector2(28, 32)), 26.0, Color("#D9A84E"), 2.8)

		# Glowing circular medallion behind prize icon
		var icon_c := center + Vector2(0, -42.0 * sc)
		draw_circle(icon_c, 92.0 * sc, _accent.lightened(0.25))
		draw_arc(icon_c, 92.0 * sc, 0.0, TAU, 36, Color("#D99B26"), 5.0 * sc, true)
		SpinWheelPane.draw_reward_icon(self, icon_c, _kind, 2.35 * sc)

		var font := ThemeDB.fallback_font
		var top_txt := "🎉 TEBRİKLER! 🎉" if Loc.lang == "tr" else "🎉 CONGRATS! 🎉"
		var t_sz := font.get_string_size(top_txt, HORIZONTAL_ALIGNMENT_CENTER, -1, 38)
		draw_string(font, Vector2(cx - t_sz.x * 0.5, card_r.position.y + 68.0 * sc), top_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 38, Color("#B56500"))

		var h_sz := font.get_string_size(_headline, HORIZONTAL_ALIGNMENT_CENTER, -1, 52)
		var hp := Vector2(cx - h_sz.x * 0.5, center.y + 114.0 * sc)
		for off in [Vector2(-2, 0), Vector2(2, 0), Vector2(0, -2), Vector2(0, 3)]:
			draw_string(font, hp + off, _headline, HORIZONTAL_ALIGNMENT_LEFT, -1, 52, Color("#61330A"))
		draw_string(font, hp, _headline, HORIZONTAL_ALIGNMENT_LEFT, -1, 52, Color("#F6B828"))

		# Collect pill button at bottom of card
		var btn_w := 340.0 * sc
		var btn_h := 76.0 * sc
		var btn_r := Rect2(Vector2(cx - btn_w * 0.5, card_r.end.y - btn_h - 32.0 * sc), Vector2(btn_w, btn_h))
		var bs := StyleBoxFlat.new()
		bs.bg_color = Color("#5EC437")
		bs.border_color = Color("#2F7514")
		bs.set_border_width_all(3)
		bs.border_width_bottom = 7
		bs.set_corner_radius_all(30)
		bs.draw(get_canvas_item(), btn_r)
		var btn_txt := "HARİKA!" if Loc.lang == "tr" else "AWESOME!"
		var b_sz := font.get_string_size(btn_txt, HORIZONTAL_ALIGNMENT_CENTER, -1, 32)
		draw_string(font, Vector2(cx - b_sz.x * 0.5, btn_r.position.y + btn_h * 0.65), btn_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 32, Color.WHITE)


class _StitchedSpinButton extends BaseButton:
	var title_text: String = "ÜCRETSİZ ÇEVİR"

	func _ready() -> void:
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	func set_title(t: String) -> void:
		title_text = t
		queue_redraw()

	func _draw() -> void:
		var py := 4.0 if button_pressed else 0.0
		var r := Rect2(Vector2(0, py), Vector2(size.x, size.y - py))
		var wood := StyleBoxFlat.new()
		wood.bg_color = Color("#B57B44")
		wood.border_color = Color("#6B3E1C")
		wood.set_border_width_all(3)
		wood.border_width_bottom = 3 if button_pressed else 7
		wood.set_corner_radius_all(42)
		wood.shadow_color = Color(0.24, 0.14, 0.06, 0.24)
		wood.shadow_size = 10
		wood.shadow_offset = Vector2(0, 5)
		wood.draw(get_canvas_item(), r)

		var inner_r := Rect2(r.position + Vector2(7, 6), r.size - Vector2(14, 16))
		var s := StyleBoxFlat.new()
		s.bg_color = Color("#5EC437")
		s.border_color = Color("#347A16")
		s.set_border_width_all(3)
		s.set_corner_radius_all(36)
		s.draw(get_canvas_item(), inner_r)

		var hi := StyleBoxFlat.new()
		hi.bg_color = Color(1, 1, 1, 0.24)
		hi.set_corner_radius_all(26)
		hi.draw(get_canvas_item(), Rect2(inner_r.position + Vector2(14, 5), Vector2(inner_r.size.x - 28, inner_r.size.y * 0.36)))
		CraftUI.draw_dashed_rounded_rect(self, Rect2(inner_r.position + Vector2(9, 8), inner_r.size - Vector2(18, 16)), 26.0, Color("#D6F7B8"), 2.2)

		var font := ThemeDB.fallback_font
		var fsize := 40
		var sz := font.get_string_size(title_text, HORIZONTAL_ALIGNMENT_CENTER, -1, fsize)
		var pos := Vector2((r.size.x - sz.x) * 0.5, inner_r.position.y + inner_r.size.y * 0.64)
		for off in [Vector2(-2.5, 0), Vector2(2.5, 0), Vector2(0, -2.5), Vector2(0, 2.5), Vector2(0, 4)]:
			draw_string(font, pos + off, title_text, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize, Color("#245C0E"))
		draw_string(font, pos, title_text, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize, Color.WHITE)
