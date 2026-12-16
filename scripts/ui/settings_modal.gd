class_name SettingsModal
extends Control

## Cozy hand-stitched craft "AYARLAR" (Settings) modal matching the wooden-framed
## fabric UI aesthetic of THREAD & ART.
## Features terracotta embroidered "AYARLAR" banner, red stitched "X" close button,
## 3 stitched cream toggle rows ("Müzik", "Ses Efektleri", "Titreşim") with green
## "AÇIK" / muted "KAPALI" pill switches, "Dil: Türkçe" globe pill, side-by-side
## "Gizlilik Politikası" & "Destek" stitched buttons, gameplay "Ana Sayfa" / "Tekrar Dene"
## actions with "-1 can" confirmation, and "Versiyon 1.2.0" footer.

signal closed()
signal settings_changed(sound: bool, music: bool, vibration: bool, language: String)
signal home_confirmed()
signal retry_confirmed()

var _card_bg: _SettingsCardBackdrop
var _close_btn: _RedStitchedCloseBtn
var _music_switch: _LabeledPillSwitch
var _sound_switch: _LabeledPillSwitch
var _vib_switch: _LabeledPillSwitch
var _music_lbl: Label
var _sound_lbl: Label
var _vib_lbl: Label
var _lang_btn: _LanguagePillBtn
var _privacy_btn: _IconStitchedBtn
var _support_btn: _IconStitchedBtn
var _gameplay_row: HBoxContainer
var _home_btn: CraftUI.StitchedPillButton
var _retry_btn: CraftUI.StitchedPillButton
var _info_lbl: Label
var _version_lbl: Label

var _main_wrapper: Control
var _confirm_card: PanelContainer
var _confirm_hdr_lbl: Label
var _confirm_body_lbl: Label
var _cancel_btn: Button
var _yes_btn: Button

var _language: String = "tr"
var _pending_action: String = ""


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	z_index = 50
	visible = false
	_build_ui()


func open_settings(save_mgr: SaveManager, in_gameplay: bool) -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_music_switch.set_on(bool(save_mgr.get_setting("music", false)))
	_sound_switch.set_on(bool(save_mgr.get_setting("sound", true)))
	_vib_switch.set_on(bool(save_mgr.get_setting("vibration", true)))
	_language = String(save_mgr.get_setting("language", "tr"))
	Loc.set_lang(_language)
	_info_lbl.text = ""
	_gameplay_row.visible = in_gameplay
	_main_wrapper.visible = true
	_confirm_card.visible = false
	_refresh_texts()
	visible = true


func _refresh_texts() -> void:
	var is_tr := (_language == "tr")
	_card_bg.set_title("AYARLAR" if is_tr else "SETTINGS")
	_music_lbl.text = "Müzik" if is_tr else "Music"
	_sound_lbl.text = "Ses Efektleri" if is_tr else "Sound Effects"
	_vib_lbl.text = "Titreşim" if is_tr else "Vibration"
	_music_switch.set_labels("AÇIK" if is_tr else "ON", "KAPALI" if is_tr else "OFF")
	_sound_switch.set_labels("AÇIK" if is_tr else "ON", "KAPALI" if is_tr else "OFF")
	_vib_switch.set_labels("AÇIK" if is_tr else "ON", "KAPALI" if is_tr else "OFF")
	_lang_btn.set_text("Dil: Türkçe" if is_tr else "Language: English")
	_privacy_btn.set_text("Gizlilik\nPolitikası" if is_tr else "Privacy\nPolicy")
	_support_btn.set_text("Destek" if is_tr else "Support")
	_home_btn.configure("Ana Sayfa" if is_tr else "Home", Color("#F5922A"), Color("#B85D0E"), Color("#FFD099"), Color.WHITE, false, 28)
	_retry_btn.configure("Tekrar Dene" if is_tr else "Retry", Color("#5EC437"), Color("#347A16"), Color("#D6F7B8"), Color.WHITE, false, 28)
	_version_lbl.text = "Versiyon 1.2.0" if is_tr else "Version 1.2.0"
	_confirm_hdr_lbl.text = Loc.t("confirm_title")
	_confirm_body_lbl.text = Loc.t("confirm_body")
	_cancel_btn.text = Loc.t("cancel")
	_yes_btn.text = Loc.t("yes_lose_life")


func _build_ui() -> void:
	var dim := ColorRect.new()
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.20, 0.14, 0.09, 0.62)
	add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	_main_wrapper = Control.new()
	_main_wrapper.custom_minimum_size = Vector2(880, 1080)
	center.add_child(_main_wrapper)

	_card_bg = _SettingsCardBackdrop.new()
	_card_bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_card_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_main_wrapper.add_child(_card_bg)

	# Content VBox inside the stitched cream card
	var content_margin := MarginContainer.new()
	content_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	content_margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content_margin.add_theme_constant_override("margin_left", 74)
	content_margin.add_theme_constant_override("margin_right", 74)
	content_margin.add_theme_constant_override("margin_top", 182)
	content_margin.add_theme_constant_override("margin_bottom", 44)
	_main_wrapper.add_child(content_margin)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 20)
	content_margin.add_child(vbox)

	# 3 Horizontal Stitched Cream Toggle Rows
	_music_switch = _LabeledPillSwitch.new()
	_music_switch.toggled_changed.connect(func(_v: bool) -> void: _emit_settings())
	_music_lbl = _add_stitched_toggle_row(vbox, "music", "Müzik", _music_switch)

	_sound_switch = _LabeledPillSwitch.new()
	_sound_switch.toggled_changed.connect(func(_v: bool) -> void: _emit_settings())
	_sound_lbl = _add_stitched_toggle_row(vbox, "sound", "Ses Efektleri", _sound_switch)

	_vib_switch = _LabeledPillSwitch.new()
	_vib_switch.toggled_changed.connect(func(_v: bool) -> void: _emit_settings())
	_vib_lbl = _add_stitched_toggle_row(vbox, "vibration", "Titreşim", _vib_switch)

	# Language Selector Pill ("Dil: Türkçe ▾")
	var lang_center := CenterContainer.new()
	vbox.add_child(lang_center)
	_lang_btn = _LanguagePillBtn.new()
	_lang_btn.custom_minimum_size = Vector2(440, 86)
	_lang_btn.pressed.connect(_on_toggle_language)
	lang_center.add_child(_lang_btn)

	# Gameplay-only Ana Sayfa / Tekrar Dene row
	_gameplay_row = HBoxContainer.new()
	_gameplay_row.add_theme_constant_override("separation", 22)
	vbox.add_child(_gameplay_row)

	_home_btn = CraftUI.StitchedPillButton.new()
	_home_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_home_btn.custom_minimum_size = Vector2(0, 82)
	_home_btn.pressed.connect(func() -> void: _ask_confirm("home"))
	_gameplay_row.add_child(_home_btn)

	_retry_btn = CraftUI.StitchedPillButton.new()
	_retry_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_retry_btn.custom_minimum_size = Vector2(0, 82)
	_retry_btn.pressed.connect(func() -> void: _ask_confirm("retry"))
	_gameplay_row.add_child(_retry_btn)

	# Two Stitched Buttons side-by-side ("Gizlilik Politikası" & "Destek")
	var links_row := HBoxContainer.new()
	links_row.add_theme_constant_override("separation", 22)
	vbox.add_child(links_row)

	_privacy_btn = _IconStitchedBtn.new("doc", "Gizlilik\nPolitikası")
	_privacy_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_privacy_btn.custom_minimum_size = Vector2(0, 108)
	_privacy_btn.pressed.connect(func() -> void:
		_info_lbl.text = "Çevrimdışı oyun — kişisel veri toplanmaz, reklam yok." if _language == "tr" else "Offline game — no personal data collected, no ads."
	)
	links_row.add_child(_privacy_btn)

	_support_btn = _IconStitchedBtn.new("support", "Destek")
	_support_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_support_btn.custom_minimum_size = Vector2(0, 108)
	_support_btn.pressed.connect(func() -> void:
		_info_lbl.text = "Destek & Geri Bildirim: Thread & Art v1.2.0" if _language == "tr" else "Support & Feedback: Thread & Art v1.2.0"
	)
	links_row.add_child(_support_btn)

	_info_lbl = Label.new()
	_info_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_info_lbl.add_theme_font_size_override("font_size", 22)
	_info_lbl.add_theme_color_override("font_color", Color("#2E6F38"))
	_info_lbl.custom_minimum_size = Vector2(0, 26)
	vbox.add_child(_info_lbl)

	_version_lbl = Label.new()
	_version_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_version_lbl.add_theme_font_size_override("font_size", 24)
	_version_lbl.add_theme_color_override("font_color", Color("#7A5838"))
	_version_lbl.text = "Versiyon 1.2.0"
	vbox.add_child(_version_lbl)

	# Red stitched circular "X" close button added LAST so it always receives taps first!
	_close_btn = _RedStitchedCloseBtn.new()
	_close_btn.position = Vector2(768, 54)
	_close_btn.size = Vector2(98, 98)
	_close_btn.z_index = 6
	_close_btn.pressed.connect(func() -> void:
		visible = false
		closed.emit()
	)
	_main_wrapper.add_child(_close_btn)

	# "-1 Can" Confirmation Card (used when tapping Ana Sayfa / Tekrar Dene in gameplay)
	_confirm_card = PanelContainer.new()
	_confirm_card.custom_minimum_size = Vector2(780, 0)
	_confirm_card.visible = false
	var cs := StyleBoxFlat.new()
	cs.bg_color = Color("#FCF4E4")
	cs.border_color = Color("#B87F49")
	cs.set_border_width_all(6)
	cs.border_width_bottom = 10
	cs.set_corner_radius_all(36)
	cs.set_content_margin_all(36)
	_confirm_card.add_theme_stylebox_override("panel", cs)
	center.add_child(_confirm_card)

	var cv := VBoxContainer.new()
	cv.add_theme_constant_override("separation", 24)
	_confirm_card.add_child(cv)

	_confirm_hdr_lbl = Label.new()
	_confirm_hdr_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_confirm_hdr_lbl.add_theme_font_size_override("font_size", 42)
	_confirm_hdr_lbl.add_theme_color_override("font_color", Color("#C93842"))
	cv.add_child(_confirm_hdr_lbl)

	_confirm_body_lbl = Label.new()
	_confirm_body_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_confirm_body_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
	_confirm_body_lbl.add_theme_font_size_override("font_size", 30)
	_confirm_body_lbl.add_theme_color_override("font_color", Color("#523118"))
	cv.add_child(_confirm_body_lbl)

	var cb_row := HBoxContainer.new()
	cb_row.add_theme_constant_override("separation", 20)
	cv.add_child(cb_row)

	_cancel_btn = Button.new()
	_cancel_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_cancel_btn.custom_minimum_size = Vector2(0, 92)
	RoyalUI.style_puffy_button(_cancel_btn, Color("#8E9AA8"), 24, 30)
	_cancel_btn.pressed.connect(func() -> void:
		_confirm_card.visible = false
		_main_wrapper.visible = true
	)
	cb_row.add_child(_cancel_btn)

	_yes_btn = Button.new()
	_yes_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_yes_btn.custom_minimum_size = Vector2(0, 92)
	RoyalUI.style_puffy_button(_yes_btn, Color("#E54853"), 24, 30)
	_yes_btn.pressed.connect(_on_confirm_yes)
	cb_row.add_child(_yes_btn)


func _add_stitched_toggle_row(parent: VBoxContainer, icon_kind: String, text: String, sw: _LabeledPillSwitch) -> Label:
	var row_panel := CraftUI.StitchedPanel.new()
	row_panel.configure(Color("#FAF0DC"), Color("#C9B08E"), Color("#C2A47E"), 24, 24.0, 14.0)
	row_panel.custom_minimum_size = Vector2(0, 108)
	parent.add_child(row_panel)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 20)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row_panel.add_child(row)

	var ic := _SettingsRowIcon.new(icon_kind)
	row.add_child(ic)

	var lbl := Label.new()
	lbl.text = text
	lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl.add_theme_font_size_override("font_size", 32)
	lbl.add_theme_color_override("font_color", Color("#523118"))
	row.add_child(lbl)

	row.add_child(sw)
	return lbl


func _on_toggle_language() -> void:
	_language = "en" if _language == "tr" else "tr"
	Loc.set_lang(_language)
	_refresh_texts()
	_emit_settings()


func _emit_settings() -> void:
	settings_changed.emit(_sound_switch.is_on, _music_switch.is_on, _vib_switch.is_on, _language)


func _ask_confirm(action: String) -> void:
	_pending_action = action
	_main_wrapper.visible = false
	_confirm_card.visible = true


func _on_confirm_yes() -> void:
	visible = false
	_confirm_card.visible = false
	_main_wrapper.visible = true
	if _pending_action == "home":
		home_confirmed.emit()
	elif _pending_action == "retry":
		retry_confirmed.emit()


class _SettingsCardBackdrop extends Control:
	var title_text: String = "AYARLAR"

	func set_title(t: String) -> void:
		title_text = t
		queue_redraw()

	func _draw() -> void:
		var w := size.x
		var h := size.y
		var cx := w * 0.5

		# Wooden-framed stitched cream modal card
		var wood_r := Rect2(Vector2(28, 86), Vector2(w - 56, h - 104))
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
		var cs := StyleBoxFlat.new()
		cs.bg_color = Color("#FCF4E4")
		cs.border_color = Color("#D6BA94")
		cs.set_border_width_all(3)
		cs.set_corner_radius_all(26)
		cs.draw(get_canvas_item(), card_r)
		CraftUI.draw_dashed_rounded_rect(self, Rect2(card_r.position + Vector2(11, 11), card_r.size - Vector2(22, 22)), 18.0, Color("#BEA07A"), 2.3)

		# Decorative sewn wooden buttons in top-left and bottom-right corners
		for bp in [Vector2(card_r.position.x + 38, card_r.position.y + 40), Vector2(card_r.end.x - 38, card_r.end.y - 38)]:
			draw_circle(bp, 17.0, Color("#DFAA66"))
			draw_arc(bp, 17.0, 0.0, TAU, 18, Color("#7A4A1C"), 2.4, true)
			for ho in [Vector2(-4, -4), Vector2(4, -4), Vector2(-4, 4), Vector2(4, 4)]:
				draw_circle(bp + ho, 1.8, Color("#5A3210"))

		# Arched terracotta embroidered "AYARLAR" banner at top center
		var top_y := 22.0
		var rib_h := 102.0
		var half_w := 248.0
		for side: float in [-1.0, 1.0]:
			var sx := cx + side * (half_w - 22.0)
			var tail := PackedVector2Array([
				Vector2(sx, top_y + 38.0),
				Vector2(sx + side * 72.0, top_y + 52.0),
				Vector2(sx + side * 46.0, top_y + 88.0),
				Vector2(sx + side * 66.0, top_y + 126.0),
				Vector2(sx - side * 6.0, top_y + 114.0)
			])
			draw_colored_polygon(tail, Color("#C65028"))
			var cl := PackedVector2Array(tail)
			cl.append(tail[0])
			draw_polyline(cl, Color("#7A2B10"), 3.0, true)

		var top_pts := PackedVector2Array()
		var bot_pts := PackedVector2Array()
		for i in range(17):
			var t := lerpf(-1.0, 1.0, float(i) / 16.0)
			var x := cx + t * half_w
			var arch := (1.0 - t * t) * 20.0
			top_pts.append(Vector2(x, top_y + 24.0 - arch))
			bot_pts.append(Vector2(x, top_y + 24.0 + rib_h - arch))

		var poly := PackedVector2Array()
		for p in top_pts:
			poly.append(p)
		for i in range(bot_pts.size() - 1, -1, -1):
			poly.append(bot_pts[i])

		draw_colored_polygon(poly, Color("#DE6E3C"))
		for i in range(0, top_pts.size() - 1, 2):
			draw_line(top_pts[i] + Vector2(0, 11), top_pts[i + 1] + Vector2(0, 11), Color("#FCE6C8"), 2.2, true)
			draw_line(bot_pts[i] + Vector2(0, -11), bot_pts[i + 1] + Vector2(0, -11), Color("#FCE6C8"), 2.2, true)
		var ol := PackedVector2Array(poly)
		ol.append(poly[0])
		draw_polyline(ol, Color("#7A2B10"), 3.4, true)

		var font := ThemeDB.fallback_font
		var fsize := 52
		var sz := font.get_string_size(title_text, HORIZONTAL_ALIGNMENT_CENTER, -1, fsize)
		var tp := Vector2(cx - sz.x * 0.5, top_y + 84.0)
		for off in [Vector2(-3, 0), Vector2(3, 0), Vector2(0, -3), Vector2(0, 3), Vector2(0, 5)]:
			draw_string(font, tp + off, title_text, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize, Color("#6E240B"))
		draw_string(font, tp, title_text, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize, Color("#FFF4DA"))


class _RedStitchedCloseBtn extends BaseButton:
	func _ready() -> void:
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	func _draw() -> void:
		var py := 3.0 if button_pressed else 0.0
		var c := Vector2(size.x * 0.5, size.y * 0.5 + py)
		var r := 42.0
		draw_circle(c + Vector2(0, 4), r, Color(0.24, 0.10, 0.06, 0.28))
		draw_circle(c, r, Color("#E3524F"))
		draw_arc(c, r, 0.0, TAU, 28, Color("#8F2220"), 3.6, true)
		for i in range(14):
			var a0 := (TAU * float(i)) / 14.0
			draw_arc(c, r - 6.5, a0, a0 + 0.26, 3, Color("#FFD2CE"), 1.9, true)
		draw_line(c + Vector2(-14, -14), c + Vector2(14, 14), Color.WHITE, 7.5, true)
		draw_line(c + Vector2(14, -14), c + Vector2(-14, 14), Color.WHITE, 7.5, true)


class _LabeledPillSwitch extends BaseButton:
	signal toggled_changed(new_state: bool)

	var is_on: bool = true
	var on_text: String = "AÇIK"
	var off_text: String = "KAPALI"

	func _ready() -> void:
		custom_minimum_size = Vector2(182, 62)
		size_flags_vertical = Control.SIZE_SHRINK_CENTER
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		pressed.connect(func() -> void:
			is_on = not is_on
			queue_redraw()
			toggled_changed.emit(is_on)
		)

	func set_on(val: bool) -> void:
		is_on = val
		queue_redraw()

	func set_labels(p_on: String, p_off: String) -> void:
		on_text = p_on
		off_text = p_off
		queue_redraw()

	func _draw() -> void:
		var r := Rect2(Vector2.ZERO, size)
		var s := StyleBoxFlat.new()
		s.bg_color = Color("#74B84A") if is_on else Color("#D6C6B0")
		s.border_color = Color("#487D28") if is_on else Color("#A8947C")
		s.set_border_width_all(3)
		s.set_corner_radius_all(31)
		s.draw(get_canvas_item(), r)

		var font := ThemeDB.fallback_font
		if is_on:
			draw_string(font, Vector2(22.0, size.y * 0.65), on_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color.WHITE)
		else:
			draw_string(font, Vector2(66.0, size.y * 0.65), off_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color("#6D5A47"))

		var kx := (size.x - 31.0) if is_on else 31.0
		var kc := Vector2(kx, size.y * 0.5)
		draw_circle(kc + Vector2(0, 2), 24.0, Color(0.20, 0.14, 0.08, 0.22))
		draw_circle(kc, 24.0, Color("#FFF9EE"))
		draw_arc(kc, 24.0, 0.0, TAU, 24, Color("#B59E82"), 2.6, true)


class _LanguagePillBtn extends BaseButton:
	var label_text: String = "Dil: Türkçe"

	func _ready() -> void:
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	func set_text(t: String) -> void:
		label_text = t
		queue_redraw()

	func _draw() -> void:
		var py := 3.0 if button_pressed else 0.0
		var r := Rect2(Vector2(0, py), Vector2(size.x, size.y - py))
		var s := StyleBoxFlat.new()
		s.bg_color = Color("#FAF0DC")
		s.border_color = Color("#C2A580")
		s.set_border_width_all(3)
		s.border_width_bottom = 3 if button_pressed else 6
		s.set_corner_radius_all(42)
		s.shadow_color = Color(0.24, 0.14, 0.06, 0.16)
		s.shadow_size = 6
		s.shadow_offset = Vector2(0, 3)
		s.draw(get_canvas_item(), r)
		CraftUI.draw_dashed_rounded_rect(self, Rect2(r.position + Vector2(7, 7), r.size - Vector2(14, 17)), 34.0, Color("#B8986E"), 1.9)

		var cy := r.position.y + r.size.y * 0.48
		# Globe icon on left
		var gc := Vector2(56.0, cy)
		var gr := 20.0
		draw_arc(gc, gr, 0.0, TAU, 22, Color("#8C5D34"), 2.6, true)
		draw_line(gc + Vector2(-gr, 0), gc + Vector2(gr, 0), Color("#8C5D34"), 2.0, true)
		draw_line(gc + Vector2(0, -gr), gc + Vector2(0, gr), Color("#8C5D34"), 2.0, true)

		var font := ThemeDB.fallback_font
		var sz := font.get_string_size(label_text, HORIZONTAL_ALIGNMENT_CENTER, -1, 30)
		draw_string(font, Vector2((r.size.x - sz.x) * 0.5 + 8.0, cy + sz.y * 0.28), label_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 30, Color("#523118"))

		# Dropdown chevron on right
		var ac := Vector2(r.end.x - 48.0, cy)
		draw_colored_polygon(PackedVector2Array([ac + Vector2(-10, -4), ac + Vector2(10, -4), ac + Vector2(0, 8)]), Color("#8C5D34"))


class _IconStitchedBtn extends BaseButton:
	var kind: String = "doc"
	var label_text: String = "Destek"

	func _init(p_kind: String, p_text: String) -> void:
		kind = p_kind
		label_text = p_text
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	func set_text(t: String) -> void:
		label_text = t
		queue_redraw()

	func _draw() -> void:
		var py := 3.0 if button_pressed else 0.0
		var r := Rect2(Vector2(0, py), Vector2(size.x, size.y - py))
		var s := StyleBoxFlat.new()
		s.bg_color = Color("#F5DFB8")
		s.border_color = Color("#B99062")
		s.set_border_width_all(3)
		s.border_width_bottom = 3 if button_pressed else 6
		s.set_corner_radius_all(22)
		s.shadow_color = Color(0.24, 0.14, 0.06, 0.14)
		s.shadow_size = 5
		s.shadow_offset = Vector2(0, 3)
		s.draw(get_canvas_item(), r)
		CraftUI.draw_dashed_rounded_rect(self, Rect2(r.position + Vector2(7, 7), r.size - Vector2(14, 17)), 15.0, Color("#B58E62"), 1.8)

		var cy := r.position.y + r.size.y * 0.48
		var ic := Vector2(56.0, cy)
		var col := Color("#7D4E26")
		if kind == "doc":
			draw_rect(Rect2(ic + Vector2(-16, -20), Vector2(32, 40)), col, false, 3.0)
			draw_line(ic + Vector2(-9, -6), ic + Vector2(9, -6), col, 2.5, true)
			draw_line(ic + Vector2(-9, 3), ic + Vector2(9, 3), col, 2.5, true)
			draw_line(ic + Vector2(-9, 12), ic + Vector2(4, 12), col, 2.5, true)
		else:
			draw_arc(ic + Vector2(0, -2), 18.0, 0.0, TAU, 22, col, 3.0, true)
			draw_string(ThemeDB.fallback_font, ic + Vector2(-7, 7), "?", HORIZONTAL_ALIGNMENT_LEFT, -1, 26, col)

		var font := ThemeDB.fallback_font
		var lines := label_text.split("\n")
		for i in range(lines.size()):
			var line := lines[i]
			var fsz := 26 if lines.size() > 1 else 30
			var lsz := font.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz)
			var ly := cy + (float(i) - float(lines.size() - 1) * 0.5) * 28.0 + lsz.y * 0.28
			draw_string(font, Vector2(98.0, ly), line, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz, Color("#523118"))


class _SettingsRowIcon extends Control:
	var kind: String = "sound"

	func _init(p_kind: String) -> void:
		kind = p_kind
		custom_minimum_size = Vector2(64, 64)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var c := size * 0.5
		var fill := Color("#B87A46")
		var outline := Color("#6B3E1C")
		if kind == "music":
			draw_circle(c + Vector2(-14, 15), 9.0, fill)
			draw_circle(c + Vector2(14, 11), 9.0, fill)
			draw_arc(c + Vector2(-14, 15), 9.0, 0.0, TAU, 16, outline, 2.4, true)
			draw_arc(c + Vector2(14, 11), 9.0, 0.0, TAU, 16, outline, 2.4, true)
			draw_line(c + Vector2(-6, 13), c + Vector2(-6, -18), outline, 4.5, true)
			draw_line(c + Vector2(22, 9), c + Vector2(22, -22), outline, 4.5, true)
			draw_line(c + Vector2(-6, -18), c + Vector2(22, -22), outline, 6.5, true)
		elif kind == "sound":
			draw_rect(Rect2(c + Vector2(-24, -10), Vector2(14, 20)), fill, true)
			draw_colored_polygon(PackedVector2Array([c + Vector2(-12, -10), c + Vector2(6, -22), c + Vector2(6, 22), c + Vector2(-12, 10)]), fill)
			draw_rect(Rect2(c + Vector2(-24, -10), Vector2(14, 20)), outline, false, 2.4)
			draw_arc(c + Vector2(8, 0), 12.0, -0.75, 0.75, 10, outline, 3.2, true)
			draw_arc(c + Vector2(10, 0), 20.0, -0.80, 0.80, 12, outline, 3.2, true)
		elif kind == "vibration":
			var ph := Rect2(c + Vector2(-13, -22), Vector2(26, 44))
			draw_rect(ph, fill, true)
			draw_rect(ph, outline, false, 2.8)
			draw_rect(Rect2(c + Vector2(-9, -15), Vector2(18, 28)), Color("#FAF0DC"), true)
			for side: float in [-1.0, 1.0]:
				var vx := c.x + side * 21.0
				draw_polyline(PackedVector2Array([Vector2(vx, c.y - 14), Vector2(vx + side * 4.5, c.y - 7), Vector2(vx, c.y), Vector2(vx + side * 4.5, c.y + 7), Vector2(vx, c.y + 14)]), outline, 2.8, true)
