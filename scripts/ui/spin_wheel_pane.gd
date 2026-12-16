class_name SpinWheelPane
extends Control

## Interactive "GÜNLÜK ŞANS ÇARKI" (Daily Spin Wheel) screen matching the cozy
## wooden embroidery hoop & stitched fabric craft aesthetic.
## Features 8 pastel stitched slices, smooth cubic ease-out spin animation,
## wooden button hub, top wooden pointer, scarf-wearing ginger kitten + red yarn ball,
## live 24h countdown, and real offline reward payouts into SaveManager.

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
var _wheel: _EmbroiderySpinWheel
var _spin_btn: _StitchedSpinButton
var _countdown_lbl: Label
var _extra_btn: Button
var _result_lbl: Label

var _spinning: bool = false
var _spin_elapsed: float = 0.0
var _spin_duration: float = 3.5
var _start_angle: float = 0.0
var _target_angle: float = 0.0
var _target_slice_idx: int = 0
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
		"Hergün çevir, sürpriz ödüller kazan!" if is_tr else "Spin daily to win cozy rewards!"
	)
	_spin_btn.set_title("ÜCRETSİZ ÇEVİR" if is_tr else "FREE SPIN")
	_extra_btn.text = "🎬  " + ("Reklamla Tekrar Çevir" if is_tr else "Watch Ad to Spin Again")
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
	vbox.add_theme_constant_override("separation", 12)
	m.add_child(vbox)

	_header = _WheelBannerHeader.new()
	vbox.add_child(_header)

	_wheel = _EmbroiderySpinWheel.new()
	_wheel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_wheel.custom_minimum_size = Vector2(0, 720)
	vbox.add_child(_wheel)

	_result_lbl = Label.new()
	_result_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_result_lbl.add_theme_font_size_override("font_size", 28)
	_result_lbl.add_theme_color_override("font_color", Color("#2E6F38"))
	_result_lbl.custom_minimum_size = Vector2(0, 34)
	vbox.add_child(_result_lbl)

	var btn_center := CenterContainer.new()
	vbox.add_child(btn_center)

	_spin_btn = _StitchedSpinButton.new()
	_spin_btn.custom_minimum_size = Vector2(560, 114)
	_spin_btn.pressed.connect(func() -> void: _start_spin(false))
	btn_center.add_child(_spin_btn)

	_countdown_lbl = Label.new()
	_countdown_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_countdown_lbl.add_theme_font_size_override("font_size", 26)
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
	_target_slice_idx = randi() % SLICES.size()
	var slice_step := TAU / float(SLICES.size())
	# Top pointer sits at -PI/2; slice i center is at angle + i * slice_step - PI/2
	# So to place slice_idx directly under the top pointer, final_angle mod TAU == -slice_idx * slice_step
	var desired_mod := fposmod(-float(_target_slice_idx) * slice_step, TAU)
	var cur_mod := fposmod(_wheel.wheel_angle, TAU)
	var delta_a := fposmod(desired_mod - cur_mod, TAU)
	_start_angle = _wheel.wheel_angle
	_target_angle = _start_angle + TAU * float(randi_range(4, 6)) + delta_a

	if not is_bonus_spin and _save_manager != null:
		_save_manager.data["last_spin_unix"] = int(Time.get_unix_time_from_system())
		_save_manager.save_to_disk()


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	if _spinning:
		_spin_elapsed += delta
		var t := clampf(_spin_elapsed / _spin_duration, 0.0, 1.0)
		var ease_t := 1.0 - pow(1.0 - t, 3.0)
		_wheel.wheel_angle = lerpf(_start_angle, _target_angle, ease_t)
		_wheel.queue_redraw()
		if t >= 1.0:
			_spinning = false
			_grant_slice_reward(SLICES[_target_slice_idx])

	_clock_accum += delta
	if _clock_accum >= 1.0:
		_clock_accum = 0.0
		_update_countdown_text()


func _grant_slice_reward(sl: Dictionary) -> void:
	var kind := String(sl["kind"])
	var amt := int(sl["amount"])
	var is_tr := (Loc.lang == "tr")
	var msg := ""
	if _save_manager != null:
		match kind:
			"coins", "pouch":
				_save_manager.add_coins(amt)
				msg = ("Tebrikler! +%d Coin kazandın!" % amt) if is_tr else ("Congrats! You won +%d Coins!" % amt)
			"lives":
				_save_manager.data["lives"] = 3
				_save_manager.save_to_disk()
				msg = "Tebrikler! Canların doldu (3/3)!" if is_tr else "Congrats! Lives refilled (3/3)!"
			"spool", "shuffle", "scissors", "key":
				_save_manager.add_booster(kind, amt)
				var lbl := String(sl["label_tr"] if is_tr else sl["label_en"]).replace("\n", " ")
				msg = ("Tebrikler! %s kazandın!" % lbl) if is_tr else ("Congrats! You won %s!" % lbl)
	_result_lbl.text = msg
	_result_lbl.add_theme_color_override("font_color", Color("#2E6F38"))
	_update_countdown_text()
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


class _WheelBannerHeader extends Control:
	var title_text: String = "GÜNLÜK ŞANS ÇARKI"
	var sub_text: String = "Hergün çevir, sürpriz ödüller kazan!"

	func _ready() -> void:
		custom_minimum_size = Vector2(0, 174)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func set_texts(t: String, s: String) -> void:
		title_text = t
		sub_text = s
		queue_redraw()

	func _draw() -> void:
		var w := size.x
		var cx := w * 0.5
		var box_w := minf(w - 110.0, 790.0)
		var box_h := 94.0
		var bx := (w - box_w) * 0.5
		var by := 30.0

		# Swallowtail ribbon tails
		for side: float in [-1.0, 1.0]:
			var sx := bx if side < 0.0 else (bx + box_w)
			var tail := PackedVector2Array([
				Vector2(sx, by + 22.0),
				Vector2(sx + side * 56.0, by + 28.0),
				Vector2(sx + side * 36.0, by + 62.0),
				Vector2(sx + side * 56.0, by + 98.0),
				Vector2(sx, by + 92.0)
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

		# Top golden star medallion crest
		var crest_c := Vector2(cx, by + 2.0)
		draw_circle(crest_c, 32.0, Color("#FCF4E4"))
		draw_arc(crest_c, 32.0, 0.0, TAU, 24, Color("#C2A580"), 3.0, true)
		var star_pts := PackedVector2Array()
		for i in range(10):
			var a := (TAU * float(i)) / 10.0 - PI * 0.5
			var rr := 20.0 if i % 2 == 0 else 9.5
			star_pts.append(crest_c + Vector2(cos(a) * rr, sin(a) * rr))
		draw_colored_polygon(star_pts, Color("#FFD247"))
		var scl := PackedVector2Array(star_pts)
		scl.append(star_pts[0])
		draw_polyline(scl, Color("#A66A12"), 2.4, true)

		var font := ThemeDB.fallback_font
		var fsize := 44
		var tsz := font.get_string_size(title_text, HORIZONTAL_ALIGNMENT_CENTER, -1, fsize)
		var tp := Vector2(cx - tsz.x * 0.5, by + 67.0)
		for off in [Vector2(-2.5, 0), Vector2(2.5, 0), Vector2(0, -2.5), Vector2(0, 2.5), Vector2(0, 4)]:
			draw_string(font, tp + off, title_text, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize, Color("#734218"))
		draw_string(font, tp, title_text, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize, Color("#F6C358"))

		var ssz := font.get_string_size(sub_text, HORIZONTAL_ALIGNMENT_CENTER, -1, 27)
		draw_string(font, Vector2(cx - ssz.x * 0.5, by + box_h + 38.0), sub_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 27, Color("#5A361C"))


class _EmbroiderySpinWheel extends Control:
	var wheel_angle: float = 0.0

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var w := size.x
		var h := size.y
		var radius := minf(w * 0.40, h * 0.44)
		var center := Vector2(w * 0.5, h * 0.52)

		# 1. Brass embroidery hoop tension screw hardware at top
		_draw_hoop_hardware(center + Vector2(0, -radius - 26.0))

		# 2. Drop shadow + Thick wooden embroidery hoop frame
		draw_circle(center + Vector2(0, 12.0), radius + 24.0, Color(0.24, 0.14, 0.06, 0.22))
		draw_circle(center, radius + 24.0, Color("#B57E48"))
		draw_arc(center, radius + 24.0, 0.0, TAU, 48, Color("#663C18"), 4.0, true)
		draw_arc(center, radius + 14.0, 0.0, TAU, 48, Color("#DFB482"), 7.0, true)
		draw_arc(center, radius + 4.0, 0.0, TAU, 48, Color("#7D4D22"), 3.5, true)

		# 3. 8 Rotating Pastel Stitched Fabric Slices
		var count := SpinWheelPane.SLICES.size()
		var step := TAU / float(count)
		var font := ThemeDB.fallback_font
		for i in range(count):
			var sl: Dictionary = SpinWheelPane.SLICES[i]
			var a_mid := wheel_angle + float(i) * step - PI * 0.5
			var a0 := a_mid - step * 0.5
			var a1 := a_mid + step * 0.5
			var pts := PackedVector2Array([center])
			for k in range(10):
				var a := lerpf(a0, a1, float(k) / 9.0)
				pts.append(center + Vector2(cos(a), sin(a)) * radius)
			draw_colored_polygon(pts, sl["color"])
			# Dashed stitched slice divider line
			CraftUI._draw_dashed_line(self, center + Vector2(cos(a0), sin(a0)) * 56.0, center + Vector2(cos(a0), sin(a0)) * (radius - 6.0), Color(0.45, 0.30, 0.16, 0.55), 2.2, 8.0, 6.0)
			# Small decorative bead on rim
			var bead_p := center + Vector2(cos(a0), sin(a0)) * (radius - 10.0)
			draw_circle(bead_p, 6.5, Color("#FCF4E4"))
			draw_arc(bead_p, 6.5, 0.0, TAU, 12, Color("#8C5D32"), 1.8, true)

			# Slice icon & label positioned cleanly along slice midpoint
			var icon_pos := center + Vector2(cos(a_mid), sin(a_mid)) * (radius * 0.65)
			_draw_slice_icon(icon_pos, String(sl["kind"]))

			var lbl := String(sl["label_tr"] if Loc.lang == "tr" else sl["label_en"])
			var lines := lbl.split("\n")
			var txt_pos := center + Vector2(cos(a_mid), sin(a_mid)) * (radius * 0.42)
			for li in range(lines.size()):
				var line := lines[li]
				var lsz := font.get_string_size(line, HORIZONTAL_ALIGNMENT_CENTER, -1, 20)
				var lp := txt_pos + Vector2(-lsz.x * 0.5, float(li) * 21.0 - float(lines.size() - 1) * 8.0 + 7.0)
				draw_string(font, lp + Vector2(0, 1.8), line, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color("#FFF7E8"))
				draw_string(font, lp, line, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color("#4D2B12"))

		# Inner dashed stitch ring near hoop rim
		for i in range(36):
			var aa0 := (TAU * float(i)) / 36.0
			draw_arc(center, radius - 14.0, aa0, aa0 + 0.10, 3, Color(1, 1, 1, 0.45), 2.0, true)

		# 4. Center Wooden 4-Hole Sewn Button Hub
		draw_circle(center + Vector2(0, 4), 52.0, Color(0.24, 0.14, 0.06, 0.28))
		draw_circle(center, 52.0, Color("#C68E54"))
		draw_arc(center, 52.0, 0.0, TAU, 32, Color("#6B3E1C"), 3.8, true)
		draw_circle(center, 38.0, Color("#DFB27C"))
		draw_arc(center, 38.0, 0.0, TAU, 26, Color("#9C6834"), 2.4, true)
		# Crossed sewn X thread in center of wooden button
		draw_line(center + Vector2(-12, -12), center + Vector2(12, 12), Color("#6B3E1C"), 5.0, true)
		draw_line(center + Vector2(12, -12), center + Vector2(-12, 12), Color("#6B3E1C"), 5.0, true)

		# 5. Fixed Top Wooden Pointer pointing down at winning slice
		var ptr_top := center + Vector2(0, -radius - 22.0)
		var ptr := PackedVector2Array([
			ptr_top + Vector2(-24, 0),
			ptr_top + Vector2(24, 0),
			ptr_top + Vector2(0, 56)
		])
		draw_colored_polygon(ptr, Color("#B57840"))
		var pcl := PackedVector2Array(ptr)
		pcl.append(ptr[0])
		draw_polyline(pcl, Color("#5E3412"), 3.2, true)
		draw_circle(ptr_top + Vector2(0, 4), 22.0, Color("#D69E60"))
		draw_arc(ptr_top + Vector2(0, 4), 22.0, 0.0, TAU, 20, Color("#5E3412"), 2.8, true)
		draw_line(ptr_top + Vector2(-6, -2), ptr_top + Vector2(6, 10), Color("#6B3E1C"), 2.8, true)
		draw_line(ptr_top + Vector2(6, -2), ptr_top + Vector2(-6, 10), Color("#6B3E1C"), 2.8, true)

		# 6. Cute Scarf-Wearing Ginger Kitten & Red Yarn Ball at Bottom-Left!
		_draw_kitten_and_yarn(Vector2(center.x - radius * 0.88, center.y + radius * 0.78))

	func _draw_hoop_hardware(c: Vector2) -> void:
		# Brass screw bar + left/right brackets at top of wooden embroidery hoop
		draw_rect(Rect2(c + Vector2(-68, -10), Vector2(136, 14)), Color("#C49442"), true)
		draw_rect(Rect2(c + Vector2(-68, -10), Vector2(136, 14)), Color("#6E4B14"), false, 2.4)
		draw_rect(Rect2(c + Vector2(36, -16), Vector2(38, 26)), Color("#E0B25A"), true)
		draw_rect(Rect2(c + Vector2(36, -16), Vector2(38, 26)), Color("#6E4B14"), false, 2.4)
		draw_rect(Rect2(c + Vector2(-28, -22), Vector2(16, 36)), Color("#A8B2BC"), true)
		draw_rect(Rect2(c + Vector2(12, -22), Vector2(16, 36)), Color("#A8B2BC"), true)

	func _draw_slice_icon(p: Vector2, kind: String) -> void:
		match kind:
			"coins":
				CraftUI.draw_coin_icon(self, p + Vector2(-10, 4), 16.0)
				CraftUI.draw_coin_icon(self, p + Vector2(10, -4), 16.0)
			"pouch":
				draw_circle(p + Vector2(0, 6), 18.0, Color("#C9AB84"))
				draw_arc(p + Vector2(0, 6), 18.0, 0.0, TAU, 16, Color("#7A5934"), 2.2, true)
				CraftUI.draw_coin_icon(self, p + Vector2(-7, -10), 11.0)
				CraftUI.draw_coin_icon(self, p + Vector2(7, -10), 11.0)
			"lives":
				var pts := PackedVector2Array()
				for i in range(20):
					var t := (TAU * float(i)) / 20.0
					var x := 16.0 * pow(sin(t), 3.0)
					var y := -(13.0 * cos(t) - 5.0 * cos(2.0 * t) - 2.0 * cos(3.0 * t) - cos(4.0 * t))
					pts.append(p + Vector2(x, y) * 1.45)
				draw_colored_polygon(pts, Color("#E84A5F"))
				draw_string(ThemeDB.fallback_font, p + Vector2(-10, 7), "∞", HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color.WHITE)
			"spool":
				draw_rect(Rect2(p + Vector2(-12, -13), Vector2(24, 26)), Color("#E86A8B"), true)
				draw_rect(Rect2(p + Vector2(-16, -18), Vector2(32, 7)), Color("#D9A066"), true)
				draw_rect(Rect2(p + Vector2(-16, 11), Vector2(32, 7)), Color("#D9A066"), true)
			"scissors":
				draw_line(p + Vector2(-10, 10), p + Vector2(14, -14), Color("#8B96A2"), 5.0, true)
				draw_line(p + Vector2(2, 12), p + Vector2(14, -14), Color("#CBD5E1"), 4.2, true)
				draw_arc(p + Vector2(-12, 14), 7.0, 0.0, TAU, 12, Color("#E65A3E"), 3.2, true)
				draw_arc(p + Vector2(4, 16), 7.0, 0.0, TAU, 12, Color("#E65A3E"), 3.2, true)
			"key":
				CraftUI.draw_key_icon(self, p, 1.25)
			"shuffle":
				draw_polyline(PackedVector2Array([p + Vector2(-16, 9), p + Vector2(-2, 9), p + Vector2(4, -9), p + Vector2(16, -9)]), Color("#FFF4E4"), 4.8, true)
				draw_polyline(PackedVector2Array([p + Vector2(-16, -9), p + Vector2(-2, -9), p + Vector2(4, 9), p + Vector2(16, 9)]), Color("#FFF4E4"), 4.8, true)

	func _draw_kitten_and_yarn(c: Vector2) -> void:
		var outline := Color("#633818")
		# Cute curled orange tabby kitten body
		draw_circle(c + Vector2(0, 40), 48.0, Color("#F5A24C"))
		draw_arc(c + Vector2(0, 40), 48.0, 0.0, TAU, 24, outline, 2.8, true)
		draw_circle(c + Vector2(0, 48), 28.0, Color("#FFF3DC"))
		# Knitted cream scarf around neck
		draw_rect(Rect2(c + Vector2(-40, 2), Vector2(80, 22)), Color("#F5DFB8"), true)
		draw_rect(Rect2(c + Vector2(-40, 2), Vector2(80, 22)), outline, false, 2.4)
		draw_rect(Rect2(c + Vector2(-22, 22), Vector2(24, 34)), Color("#EBD0A0"), true)
		draw_rect(Rect2(c + Vector2(-22, 22), Vector2(24, 34)), outline, false, 2.2)
		# Ears & head
		draw_colored_polygon(PackedVector2Array([c + Vector2(-46, -24), c + Vector2(-54, -74), c + Vector2(-12, -46)]), Color("#F5A24C"))
		draw_colored_polygon(PackedVector2Array([c + Vector2(46, -24), c + Vector2(54, -74), c + Vector2(12, -46)]), Color("#F5A24C"))
		draw_circle(c + Vector2(0, -24), 50.0, Color("#F5A24C"))
		draw_arc(c + Vector2(0, -24), 50.0, 0.0, TAU, 28, outline, 2.8, true)
		draw_circle(c + Vector2(0, -10), 26.0, Color("#FFF3DC"))
		# Happy smiling crescent eyes & rosy cheeks
		draw_arc(c + Vector2(-18, -28), 9.0, PI * 1.15, PI * 1.85, 10, outline, 3.4, true)
		draw_arc(c + Vector2(18, -28), 9.0, PI * 1.15, PI * 1.85, 10, outline, 3.4, true)
		draw_circle(c + Vector2(-28, -14), 7.5, Color(0.95, 0.55, 0.58, 0.45))
		draw_circle(c + Vector2(28, -14), 7.5, Color(0.95, 0.55, 0.58, 0.45))
		draw_circle(c + Vector2(0, -14), 5.0, Color("#E86A7A"))
		draw_arc(c + Vector2(0, -8), 9.0, 0.1, PI - 0.1, 10, outline, 2.6, true)

		# Red wound yarn ball beside the kitten
		var yc := c + Vector2(78.0, 56.0)
		draw_circle(yc + Vector2(2, 5), 32.0, Color(0.24, 0.14, 0.06, 0.22))
		draw_circle(yc, 32.0, Color("#DC5A5A"))
		draw_arc(yc, 32.0, 0.0, TAU, 22, Color("#7A2424"), 2.6, true)
		draw_arc(yc + Vector2(-8, -6), 22.0, -0.4, 1.8, 12, Color("#F28B8B"), 2.4, true)
		draw_arc(yc + Vector2(6, 6), 20.0, 1.8, 4.2, 12, Color("#A83434"), 2.4, true)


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
		# Outer wooden rim matching mockup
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
		var fsize := 42
		var sz := font.get_string_size(title_text, HORIZONTAL_ALIGNMENT_CENTER, -1, fsize)
		var pos := Vector2((r.size.x - sz.x) * 0.5, inner_r.position.y + inner_r.size.y * 0.64)
		for off in [Vector2(-2.5, 0), Vector2(2.5, 0), Vector2(0, -2.5), Vector2(0, 2.5), Vector2(0, 4)]:
			draw_string(font, pos + off, title_text, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize, Color("#245C0E"))
		draw_string(font, pos, title_text, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize, Color.WHITE)
