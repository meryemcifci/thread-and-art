class_name HomeScreen
extends Control

## Hand-stitched craft & linen Home Hub screen for THREAD & ART.
## Matches the cozy stitched mockup across Top Bar, Görevler (5 stitched craft quest cards),
## Ana Sayfa (mascot + OYNA), Koleksiyon (color/grayscale gallery), and Curved Bottom Dock.

signal play_level_requested(level_id: String)
signal settings_requested()
signal quest_claimed(reward_coins: int)

const ShopPaneScript = preload("res://scripts/ui/shop_pane.gd")
const SpinWheelPaneScript = preload("res://scripts/ui/spin_wheel_pane.gd")

const QUESTS := [
	{"id": "q_coins_25", "title_tr": "İlk 25 Coin Kazan", "title_en": "Earn Your First 25 Coins", "icon": "coins_small", "type": "coins", "target": 25, "reward": 15},
	{"id": "q_levels_1", "title_tr": "1 Örgü Tablo Tamamla", "title_en": "Complete 1 Knitted Art", "icon": "framed_cat", "type": "levels", "target": 1, "reward": 20},
	{"id": "q_coins_50", "title_tr": "Toplam 50 Coin Kazan", "title_en": "Earn 50 Total Coins", "icon": "coins_big", "type": "coins", "target": 50, "reward": 25},
	{"id": "q_merge_1", "title_tr": "3 Makarayı Birleştir", "title_en": "Merge 3 Yarn Spools", "icon": "spools", "type": "merges", "target": 1, "reward": 30},
	{"id": "q_levels_3", "title_tr": "3 Farklı Tablo Tamamla", "title_en": "Complete 3 Artworks", "icon": "canvases", "type": "levels", "target": 3, "reward": 50}
]

var _save_manager: SaveManager
var _level_manager: LevelManager
var _active_tab: int = 1 # 0=Görevler, 1=Ana Sayfa, 2=Koleksiyon

var _lives_badge: _TopStatBadge
var _coins_badge: _TopStatBadge
var _home_pane: Control
var _home_sub_lbl: Label
var _quests_pane: ScrollContainer
var _quests_vbox: VBoxContainer
var _collections_pane: ScrollContainer
var _collections_vbox: VBoxContainer
var _shop_pane: ScrollContainer
var _spin_pane: Control
var _play_button: _StitchedPlayButton
var _nav_dock: _StitchedBottomDock
var _nav_tabs: Array[_NavTabButton] = []


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build_ui()


func setup(p_save: SaveManager, p_levels: LevelManager) -> void:
	_save_manager = p_save
	_level_manager = p_levels
	refresh()


func open_collections_tab() -> void:
	_active_tab = 2
	refresh()


func refresh() -> void:
	if _save_manager == null or _level_manager == null:
		return
	var lives_left := int(_save_manager.data.get("lives", 3))
	_lives_badge.set_value("%d/3" % lives_left)
	_coins_badge.set_value(str(_save_manager.get_coins()))

	var next_lvl := _get_next_playable_level_entry()
	var lvl_num := int(next_lvl.get("level_number", 1))
	var diff := String(next_lvl.get("difficulty", "Orta"))
	_play_button.set_labels(Loc.t("play"), "%s (%s)" % [Loc.t("level_n") % lvl_num, diff])
	_home_sub_lbl.text = Loc.t("home_sub")

	var tab_titles := [Loc.t("tab_quests"), Loc.t("tab_home"), Loc.t("tab_collections")]
	for i in range(mini(3, _nav_tabs.size())):
		_nav_tabs[i].set_title(tab_titles[i])

	_rebuild_quests()
	_rebuild_collections()
	if _shop_pane != null:
		_shop_pane.setup(_save_manager)
	if _spin_pane != null:
		_spin_pane.setup(_save_manager)
	_select_tab(_active_tab)


func _get_next_playable_level_entry() -> Dictionary:
	var levels := _level_manager.get_all_level_entries()
	for entry in levels:
		if not _save_manager.is_level_completed(String(entry.get("id", ""))):
			return entry
	return levels[0] if not levels.is_empty() else {"id": "level_01_orange_cat", "level_number": 1, "difficulty": "Orta"}


func _build_ui() -> void:
	# Warm woven linen canvas background
	add_child(CraftUI.LinenBackground.new())

	var root_vbox := VBoxContainer.new()
	root_vbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root_vbox.add_theme_constant_override("separation", 0)
	add_child(root_vbox)

	# Top Bar: Stitched Heart Badge (2/3), Stitched Coin Badge (385), Blue Circular Stitched Gear
	var top_margin := MarginContainer.new()
	top_margin.add_theme_constant_override("margin_left", 28)
	top_margin.add_theme_constant_override("margin_right", 28)
	top_margin.add_theme_constant_override("margin_top", 38)
	top_margin.add_theme_constant_override("margin_bottom", 14)
	root_vbox.add_child(top_margin)

	var hud := HBoxContainer.new()
	hud.add_theme_constant_override("separation", 18)
	top_margin.add_child(hud)

	_lives_badge = _TopStatBadge.new("heart", "3/3")
	hud.add_child(_lives_badge)

	_coins_badge = _TopStatBadge.new("coin", "0")
	_coins_badge.pressed.connect(func() -> void: _select_tab(3))
	hud.add_child(_coins_badge)

	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hud.add_child(spacer)

	var wheel_btn := _SpinWheelShortcutBtn.new()
	wheel_btn.pressed.connect(func() -> void: _select_tab(4))
	hud.add_child(wheel_btn)

	var gear_btn := BaseButton.new()
	gear_btn.custom_minimum_size = Vector2(92, 92)
	gear_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var gear_icon := CraftUI.CraftIcon.new("gear")
	gear_icon.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	gear_btn.add_child(gear_icon)
	gear_btn.pressed.connect(func() -> void: settings_requested.emit())
	hud.add_child(gear_btn)

	# Middle Content Area (clipped cleanly so panes never overlap the persistent bottom nav dock)
	var content := Control.new()
	content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.clip_contents = true
	root_vbox.add_child(content)

	# Pane 1: Ana Sayfa
	_home_pane = _build_home_pane()
	content.add_child(_home_pane)

	# Pane 0: Görevler
	_quests_pane = ScrollContainer.new()
	_quests_pane.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_quests_pane.visible = false
	content.add_child(_quests_pane)
	var q_margin := MarginContainer.new()
	q_margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	q_margin.add_theme_constant_override("margin_left", 28)
	q_margin.add_theme_constant_override("margin_right", 28)
	q_margin.add_theme_constant_override("margin_top", 4)
	q_margin.add_theme_constant_override("margin_bottom", 48)
	_quests_pane.add_child(q_margin)
	_quests_vbox = VBoxContainer.new()
	_quests_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_quests_vbox.add_theme_constant_override("separation", 20)
	q_margin.add_child(_quests_vbox)

	# Pane 2: Koleksiyonlar / Galeri
	_collections_pane = ScrollContainer.new()
	_collections_pane.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_collections_pane.visible = false
	content.add_child(_collections_pane)
	var c_margin := MarginContainer.new()
	c_margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	c_margin.add_theme_constant_override("margin_left", 28)
	c_margin.add_theme_constant_override("margin_right", 28)
	c_margin.add_theme_constant_override("margin_top", 4)
	c_margin.add_theme_constant_override("margin_bottom", 48)
	_collections_pane.add_child(c_margin)
	_collections_vbox = VBoxContainer.new()
	_collections_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_collections_vbox.add_theme_constant_override("separation", 22)
	c_margin.add_child(_collections_vbox)

	# Pane 3: Mağaza & İplik Paketleri (opened by tapping the top Coin badge)
	_shop_pane = ShopPaneScript.new()
	_shop_pane.visible = false
	_shop_pane.purchase_succeeded.connect(func(_msg: String) -> void:
		_coins_badge.set_value(str(_save_manager.get_coins()))
		quest_claimed.emit(0)
	)
	content.add_child(_shop_pane)

	# Pane 4: Günlük Şans Çarkı (opened by tapping the golden wheel button in Top Bar)
	_spin_pane = SpinWheelPaneScript.new()
	_spin_pane.visible = false
	_spin_pane.reward_won.connect(func(_msg: String) -> void:
		var lives_left := int(_save_manager.data.get("lives", 3))
		_lives_badge.set_value("%d/3" % lives_left)
		_coins_badge.set_value(str(_save_manager.get_coins()))
		quest_claimed.emit(0)
	)
	content.add_child(_spin_pane)

	# Persistent Curved Plush Stitched Bottom Navigation Dock (always visible on Home/Quests/Collections/Shop/Wheel)
	_nav_dock = _StitchedBottomDock.new()
	_nav_dock.z_index = 10
	root_vbox.add_child(_nav_dock)

	var nav_row := HBoxContainer.new()
	nav_row.custom_minimum_size = Vector2(0, 148)
	nav_row.add_theme_constant_override("separation", 12)
	_nav_dock.add_child(nav_row)

	var tab_specs := [
		{"icon": "trophy", "title": "Görevler"},
		{"icon": "home", "title": "Ana Sayfa"},
		{"icon": "palette", "title": "Koleksiyon"}
	]
	for i in range(3):
		var tb := _NavTabButton.new(String(tab_specs[i]["icon"]), String(tab_specs[i]["title"]))
		tb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var idx := i
		tb.pressed.connect(func() -> void: _select_tab(idx))
		nav_row.add_child(tb)
		_nav_tabs.append(tb)


func _build_home_pane() -> Control:
	var vbox := VBoxContainer.new()
	vbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 22)

	# Embroidered yarn "THREAD & ART" logo texture
	var logo_tex := ResourceLoader.load("res://assets/ui/home_logo.png") as Texture2D
	if logo_tex != null:
		var logo_rect := TextureRect.new()
		logo_rect.texture = logo_tex
		logo_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		logo_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		logo_rect.custom_minimum_size = Vector2(720, 270)
		logo_rect.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		vbox.add_child(logo_rect)
	else:
		var title := Label.new()
		title.text = "THREAD & ART"
		title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		title.add_theme_font_size_override("font_size", 58)
		title.add_theme_color_override("font_color", Color("#5A361C"))
		vbox.add_child(title)

	_home_sub_lbl = Label.new()
	_home_sub_lbl.text = Loc.t("home_sub")
	_home_sub_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_home_sub_lbl.add_theme_font_size_override("font_size", 28)
	_home_sub_lbl.add_theme_color_override("font_color", Color("#5A361C"))
	vbox.add_child(_home_sub_lbl)

	# Wooden-trimmed stitched showcase frame holding the knitted cat & weaving loom artwork!
	var wood_outer := PanelContainer.new()
	wood_outer.custom_minimum_size = Vector2(880, 560)
	wood_outer.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var ws := StyleBoxFlat.new()
	ws.bg_color = Color("#BD8B5A")
	ws.border_color = Color("#87592B")
	ws.set_border_width_all(5)
	ws.border_width_bottom = 10
	ws.set_corner_radius_all(42)
	ws.shadow_color = Color(0.28, 0.18, 0.08, 0.24)
	ws.shadow_size = 14
	ws.shadow_offset = Vector2(0, 7)
	ws.set_content_margin_all(12)
	wood_outer.add_theme_stylebox_override("panel", ws)
	vbox.add_child(wood_outer)

	var inner_card := CraftUI.StitchedPanel.new()
	inner_card.configure(Color("#FAF1E2"), Color("#D4BA98"), Color("#B08E68"), 32, 18, 18)
	wood_outer.add_child(inner_card)

	var cat_tex := ResourceLoader.load("res://assets/ui/home_cat_loom.png") as Texture2D
	if cat_tex != null:
		var art_rect := TextureRect.new()
		art_rect.texture = cat_tex
		art_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		art_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		art_rect.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		art_rect.size_flags_vertical = Control.SIZE_EXPAND_FILL
		inner_card.add_child(art_rect)
	else:
		var mascot := _HomeMascotCanvas.new()
		mascot.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		mascot.size_flags_vertical = Control.SIZE_EXPAND_FILL
		inner_card.add_child(mascot)

	# Juicy stitched glossy green OYNA button with wooden border & star sparkles!
	_play_button = _StitchedPlayButton.new()
	_play_button.custom_minimum_size = Vector2(640, 168)
	_play_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_play_button.pressed.connect(func() -> void:
		var nxt := _get_next_playable_level_entry()
		play_level_requested.emit(String(nxt.get("id", "level_01_orange_cat")))
	)
	vbox.add_child(_play_button)

	return vbox


func _rebuild_quests() -> void:
	for child in _quests_vbox.get_children():
		child.queue_free()

	# Embroidered Ribbon Banner ("Görevler & Coin Ödülleri")
	var banner := CraftUI.EmbroideredRibbonBanner.new()
	banner.set_title(Loc.t("quests_title"))
	_quests_vbox.add_child(banner)

	for q in QUESTS:
		var qid := String(q["id"])
		var target := int(q["target"])
		var reward := int(q["reward"])
		var current := 0
		match String(q["type"]):
			"coins":
				current = _save_manager.get_total_coins_earned()
			"levels":
				current = _save_manager.get_completed_level_count()
			"merges":
				current = _save_manager.get_merges_done()

		var claimed := _save_manager.is_quest_claimed(qid)
		var ready := current >= target and not claimed
		var ratio := clampf(float(current) / float(maxi(1, target)), 0.0, 1.0)

		var card := CraftUI.StitchedPanel.new()
		card.configure(Color("#FCF5E7"), Color("#C9B08E"), Color("#BC9F7B"), 28, 22, 20)
		_quests_vbox.add_child(card)

		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 18)
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		card.add_child(row)

		# Left bespoke craft icon
		var icon := CraftUI.CraftIcon.new(String(q["icon"]))
		icon.custom_minimum_size = Vector2(96, 96)
		row.add_child(icon)

		# Middle title + progress text + craft progress bar
		var info := VBoxContainer.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info.add_theme_constant_override("separation", 8)
		row.add_child(info)

		var t_lbl := Label.new()
		t_lbl.text = String(q["title_tr"]) if Loc.lang == "tr" else String(q["title_en"])
		t_lbl.add_theme_font_size_override("font_size", 30)
		t_lbl.add_theme_color_override("font_color", Color("#523118"))
		info.add_child(t_lbl)

		var p_lbl := Label.new()
		p_lbl.text = Loc.t("progress_fmt") % [mini(current, target), target]
		p_lbl.add_theme_font_size_override("font_size", 23)
		p_lbl.add_theme_color_override("font_color", Color("#7A583A"))
		info.add_child(p_lbl)

		var pbar := CraftUI.CraftProgressBar.new()
		pbar.set_ratio(ratio)
		info.add_child(pbar)

		# Right stitched pill reward button
		var btn := CraftUI.StitchedPillButton.new()
		btn.custom_minimum_size = Vector2(204, 82)
		btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		if claimed:
			btn.disabled = true
			btn.configure(Loc.t("claimed"), Color("#DCD0BC"), Color("#B0A08A"), Color("#B0A08A"), Color("#6B5744"), false, 28)
		elif ready:
			btn.disabled = false
			btn.configure("+%d" % reward, Color("#F8C952"), Color("#C88D1E"), Color("#D89E2A"), Color("#543214"), true, 30)
			btn.pressed.connect(func() -> void:
				if _save_manager.claim_quest(qid, reward):
					quest_claimed.emit(reward)
					refresh()
			)
		else:
			btn.disabled = true
			btn.configure("+%d" % reward, Color("#F5D37B"), Color("#C89B42"), Color("#D4A852"), Color("#6E4822"), true, 28)
		row.add_child(btn)


func _rebuild_collections() -> void:
	for child in _collections_vbox.get_children():
		child.queue_free()

	var banner := CraftUI.EmbroideredRibbonBanner.new()
	banner.set_title(Loc.t("collections_title"), "palette")
	_collections_vbox.add_child(banner)

	var completed_cnt := _save_manager.get_completed_level_count()
	var all_levels := _level_manager.get_all_level_entries()

	for col in _level_manager.get_collections():
		var req := int(col.get("unlock_after_levels", 0))
		var is_unlocked := completed_cnt >= req

		var pack_card := CraftUI.StitchedPanel.new()
		var bg_c := Color("#FCF5E7") if is_unlocked else Color("#EFE3D1")
		pack_card.configure(bg_c, Color("#C9B08E"), Color("#BA9E7B"), 30, 22, 20)
		_collections_vbox.add_child(pack_card)

		var pv := VBoxContainer.new()
		pv.add_theme_constant_override("separation", 14)
		pack_card.add_child(pv)

		var col_title := Label.new()
		col_title.text = ("%s %s" % ["🔓" if is_unlocked else "🔒", String(col.get("title", ""))])
		col_title.add_theme_font_size_override("font_size", 34)
		col_title.add_theme_color_override("font_color", Color("#523118"))
		pv.add_child(col_title)

		var col_sub := Label.new()
		col_sub.text = String(col.get("subtitle", "")) if is_unlocked else (Loc.t("locked_fmt") % [req, completed_cnt, req])
		col_sub.add_theme_font_size_override("font_size", 24)
		col_sub.add_theme_color_override("font_color", Color("#8C6239"))
		pv.add_child(col_sub)

		var lvl_ids: Array = col.get("level_ids", [])
		for lid in lvl_ids:
			var entry := {}
			for e in all_levels:
				if String(e.get("id", "")) == String(lid):
					entry = e
					break
			if entry.is_empty():
				continue
			var is_done := _save_manager.is_level_completed(String(lid))

			# Nested stitched sub-card for each individual level row (matches mockup!)
			var row_card := CraftUI.StitchedPanel.new()
			row_card.configure(Color("#FFFDF7") if is_unlocked else Color("#F5EBDC"), Color("#D6C0A1"), Color("#C5AE8D"), 22, 16, 14)
			pv.add_child(row_card)

			var row := HBoxContainer.new()
			row.add_theme_constant_override("separation", 18)
			row.alignment = BoxContainer.ALIGNMENT_CENTER
			row_card.add_child(row)

			# Wooden-framed art thumbnail: full vibrant COLOR if completed, faded GRAYSCALE if not yet beaten!
			var thumb_path := "res://assets/ui/thumb_%s%s.png" % [String(lid), "" if is_done else "_gray"]
			var thumb_tex := ResourceLoader.load(thumb_path) as Texture2D if ResourceLoader.exists(thumb_path) else null
			if thumb_tex != null:
				var tr := TextureRect.new()
				tr.texture = thumb_tex
				tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
				tr.custom_minimum_size = Vector2(118, 118)
				tr.size_flags_vertical = Control.SIZE_SHRINK_CENTER
				row.add_child(tr)
			else:
				var thumb := ArtworkRenderer.new()
				thumb.custom_minimum_size = Vector2(118, 118)
				row.add_child(thumb)
				var lvl_data := _level_manager.load_level_from_path(String(entry.get("path", "")))
				if not lvl_data.is_empty():
					var tmp_solver := PuzzleSolver.new()
					tmp_solver.setup(lvl_data)
					thumb.set_completed_preview(lvl_data.get("colors", {}), tmp_solver.get_initial_grid_snapshot(), not is_done, true)

			var stars := _save_manager.get_best_stars(String(lid))
			var star_txt := ""
			for s in range(3):
				star_txt += "★ " if s < stars else "☆ "

			var info_v := VBoxContainer.new()
			info_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			info_v.alignment = BoxContainer.ALIGNMENT_CENTER
			info_v.add_theme_constant_override("separation", 4)
			row.add_child(info_v)

			var lbl := Label.new()
			lbl.text = "%s · %s" % [Loc.t("level_n") % int(entry.get("level_number", 1)), String(entry.get("title", ""))]
			lbl.add_theme_font_size_override("font_size", 28)
			lbl.add_theme_color_override("font_color", Color("#523118") if is_unlocked else Color("#8C7A68"))
			lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
			info_v.add_child(lbl)

			var meta_lbl := Label.new()
			meta_lbl.text = "[%s]   %s" % [String(entry.get("difficulty", "Orta")), star_txt.strip_edges()]
			meta_lbl.add_theme_font_size_override("font_size", 24)
			meta_lbl.add_theme_color_override("font_color", Color("#D98A00") if stars > 0 else Color("#8C6239"))
			info_v.add_child(meta_lbl)

			var pbtn := CraftUI.StitchedPillButton.new()
			pbtn.custom_minimum_size = Vector2(168, 78)
			pbtn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			if is_unlocked:
				pbtn.configure(Loc.t("play_btn"), Color("#F69228"), Color("#C4630E"), Color("#FFB969"), Color.WHITE, false, 28)
				var target_id := String(lid)
				pbtn.pressed.connect(func() -> void: play_level_requested.emit(target_id))
			else:
				pbtn.disabled = true
				pbtn.configure("🔒", Color("#DCD0BC"), Color("#B0A08A"), Color("#B0A08A"), Color("#6B5744"), false, 28)
			row.add_child(pbtn)


func _select_tab(idx: int) -> void:
	_active_tab = idx
	_quests_pane.visible = (idx == 0)
	_home_pane.visible = (idx == 1)
	_collections_pane.visible = (idx == 2)
	if _shop_pane != null:
		_shop_pane.visible = (idx == 3)
	if _spin_pane != null:
		_spin_pane.visible = (idx == 4)
		if idx == 4:
			_spin_pane.refresh()
	if _nav_dock != null:
		_nav_dock.visible = true
	for i in range(_nav_tabs.size()):
		_nav_tabs[i].set_selected(i == idx)


class _TopStatBadge extends BaseButton:
	var kind: String = "heart"
	var value_text: String = "3/3"

	func _init(p_kind: String, p_val: String) -> void:
		kind = p_kind
		value_text = p_val
		custom_minimum_size = Vector2(188, 76)
		mouse_filter = Control.MOUSE_FILTER_STOP if kind == "coin" else Control.MOUSE_FILTER_IGNORE
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if kind == "coin" else Control.CURSOR_ARROW

	func set_value(v: String) -> void:
		value_text = v
		queue_redraw()

	func _draw() -> void:
		var r := Rect2(Vector2(0, 2), Vector2(size.x, size.y - 6))
		var s := StyleBoxFlat.new()
		s.bg_color = Color("#FCF4E4")
		s.border_color = Color("#C9B08E")
		s.set_border_width_all(3)
		s.border_width_bottom = 5
		s.set_corner_radius_all(26)
		s.shadow_color = Color(0.28, 0.18, 0.08, 0.16)
		s.shadow_size = 6
		s.shadow_offset = Vector2(0, 3)
		s.draw(get_canvas_item(), r)
		CraftUI.draw_dashed_rounded_rect(self, Rect2(r.position + Vector2(6, 6), r.size - Vector2(12, 14)), 20.0, Color("#BA9E7B"), 2.0)

		var icon_c := Vector2(46.0, r.position.y + r.size.y * 0.48)
		if kind == "heart":
			var pts := PackedVector2Array()
			for i in range(24):
				var t := (TAU * float(i)) / 24.0
				var x := 16.0 * pow(sin(t), 3.0)
				var y := -(13.0 * cos(t) - 5.0 * cos(2.0 * t) - 2.0 * cos(3.0 * t) - cos(4.0 * t))
				pts.append(icon_c + Vector2(x, y) * (20.0 / 16.0))
			draw_colored_polygon(pts, Color("#EE4B5F"))
			draw_circle(icon_c + Vector2(-7, -6), 4.5, Color(1, 1, 1, 0.48))
		else:
			CraftUI.draw_coin_icon(self, icon_c, 22.0)
			# Small green "+" badge on coin indicating Shop opens on tap
			var plus_c := icon_c + Vector2(16.0, 14.0)
			draw_circle(plus_c, 10.0, Color("#56CC0A"))
			draw_arc(plus_c, 10.0, 0.0, TAU, 14, Color("#2A6E04"), 1.8, true)
			draw_line(plus_c + Vector2(-4.5, 0), plus_c + Vector2(4.5, 0), Color.WHITE, 2.2, true)
			draw_line(plus_c + Vector2(0, -4.5), plus_c + Vector2(0, 4.5), Color.WHITE, 2.2, true)

		var font := ThemeDB.fallback_font
		draw_string(font, Vector2(82.0, r.position.y + r.size.y * 0.65), value_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 34, Color("#523118"))


class _StitchedBottomDock extends PanelContainer:
	func _ready() -> void:
		var s := StyleBoxFlat.new()
		s.bg_color = Color("#FCF4E4")
		s.border_color = Color("#C9B08E")
		s.border_width_top = 4
		s.corner_radius_top_left = 44
		s.corner_radius_top_right = 44
		s.shadow_color = Color(0.28, 0.18, 0.08, 0.20)
		s.shadow_size = 14
		s.shadow_offset = Vector2(0, -4)
		s.content_margin_left = 22.0
		s.content_margin_right = 22.0
		s.content_margin_top = 14.0
		s.content_margin_bottom = 14.0
		add_theme_stylebox_override("panel", s)

	func _draw() -> void:
		CraftUI._draw_dashed_line(self, Vector2(36.0, 10.0), Vector2(size.x - 36.0, 10.0), Color("#B89B75"), 2.4, 12.0, 8.0)


class _NavTabButton extends BaseButton:
	var icon_kind: String = "home"
	var title_text: String = "Ana Sayfa"
	var is_selected: bool = false

	func _init(p_icon: String, p_title: String) -> void:
		icon_kind = p_icon
		title_text = p_title
		custom_minimum_size = Vector2(0, 124)
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		var ic := CraftUI.CraftIcon.new(icon_kind)
		ic.custom_minimum_size = Vector2(68, 68)
		ic.position = Vector2(0, 8)
		ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ic.name = "Icon"
		add_child(ic)

	func set_selected(sel: bool) -> void:
		is_selected = sel
		queue_redraw()

	func set_title(t: String) -> void:
		title_text = t
		queue_redraw()

	func _notification(what: int) -> void:
		if what == NOTIFICATION_RESIZED:
			var ic := get_node_or_null("Icon") as Control
			if ic != null:
				ic.position = Vector2((size.x - 68.0) * 0.5, 10.0)

	func _draw() -> void:
		var ic := get_node_or_null("Icon") as Control
		if ic != null:
			ic.position = Vector2((size.x - 68.0) * 0.5, 10.0)

		if is_selected:
			var r := Rect2(Vector2(4, 4), size - Vector2(8, 8))
			var s := StyleBoxFlat.new()
			s.bg_color = Color("#4E94D4")
			s.border_color = Color("#2D69A3")
			s.set_border_width_all(3)
			s.border_width_bottom = 6
			s.set_corner_radius_all(28)
			s.draw(get_canvas_item(), r)
			CraftUI.draw_dashed_rounded_rect(self, Rect2(r.position + Vector2(8, 8), r.size - Vector2(16, 18)), 20.0, Color(1, 1, 1, 0.55), 2.2)

		var font := ThemeDB.fallback_font
		var fsize := 25
		var sz := font.get_string_size(title_text, HORIZONTAL_ALIGNMENT_CENTER, -1, fsize)
		var col := Color.WHITE if is_selected else Color("#57361C")
		draw_string(font, Vector2((size.x - sz.x) * 0.5, size.y - 16.0), title_text, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize, col)


class _StitchedPlayButton extends BaseButton:
	var main_text: String = "OYNA"
	var sub_text: String = "Seviye 1 (Orta)"
	var _t: float = 0.0

	func _ready() -> void:
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		set_process(true)

	func _process(delta: float) -> void:
		_t += delta
		queue_redraw()

	func set_labels(p_main: String, p_sub: String) -> void:
		main_text = p_main
		sub_text = p_sub
		queue_redraw()

	func _draw() -> void:
		var py := 5.0 if button_pressed else 0.0
		var outer_r := Rect2(Vector2(0, py), Vector2(size.x, size.y - py))

		# Warm wooden outer trim
		var wood := StyleBoxFlat.new()
		wood.bg_color = Color("#BD8B5A")
		wood.border_color = Color("#7D4E24")
		wood.set_border_width_all(4)
		wood.border_width_bottom = 5 if button_pressed else 10
		wood.set_corner_radius_all(42)
		wood.shadow_color = Color(0.25, 0.15, 0.06, 0.28)
		wood.shadow_size = 12
		wood.shadow_offset = Vector2(0, 6)
		wood.draw(get_canvas_item(), outer_r)

		# Juicy glossy green button body
		var inner_r := Rect2(outer_r.position + Vector2(10, 9), outer_r.size - Vector2(20, 22))
		var green := StyleBoxFlat.new()
		green.bg_color = Color("#5EC437")
		green.border_color = Color("#3A8C1C")
		green.set_border_width_all(3)
		green.border_width_bottom = 6
		green.set_corner_radius_all(32)
		green.draw(get_canvas_item(), inner_r)

		# Glossy top highlight strip
		var hi := StyleBoxFlat.new()
		hi.bg_color = Color(1, 1, 1, 0.28)
		hi.set_corner_radius_all(24)
		hi.draw(get_canvas_item(), Rect2(inner_r.position + Vector2(12, 6), Vector2(inner_r.size.x - 24, inner_r.size.y * 0.36)))

		# Delicate dashed stitching inside green button
		CraftUI.draw_dashed_rounded_rect(self, Rect2(inner_r.position + Vector2(8, 8), inner_r.size - Vector2(16, 18)), 24.0, Color("#D9FFBE"), 2.4)

		# Playful twinkling 4-point golden star sparkles on left & right!
		var pulse := 0.85 + 0.18 * sin(_t * 4.5)
		_draw_sparkle(inner_r.position + Vector2(68, inner_r.size.y * 0.56), 18.0 * pulse)
		_draw_sparkle(inner_r.position + Vector2(104, inner_r.size.y * 0.72), 10.0 / pulse)
		_draw_sparkle(inner_r.position + Vector2(inner_r.size.x - 74, inner_r.size.y * 0.34), 19.0 * pulse)
		_draw_sparkle(inner_r.position + Vector2(inner_r.size.x - 46, inner_r.size.y * 0.58), 11.0 / pulse)

		# Bold white outlined "OYNA" + subtitle "Seviye X (Zor)"
		var font := ThemeDB.fallback_font
		var m_sz := font.get_string_size(main_text, HORIZONTAL_ALIGNMENT_CENTER, -1, 52)
		var m_pos := Vector2((size.x - m_sz.x) * 0.5, inner_r.position.y + inner_r.size.y * 0.52)
		for off in [Vector2(-3, 0), Vector2(3, 0), Vector2(0, -3), Vector2(0, 3), Vector2(-2, 3), Vector2(2, 3)]:
			draw_string(font, m_pos + off, main_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 52, Color("#245C0E"))
		draw_string(font, m_pos, main_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 52, Color.WHITE)

		var s_sz := font.get_string_size(sub_text, HORIZONTAL_ALIGNMENT_CENTER, -1, 28)
		var s_pos := Vector2((size.x - s_sz.x) * 0.5, inner_r.position.y + inner_r.size.y * 0.82)
		for off in [Vector2(-2, 0), Vector2(2, 0), Vector2(0, 2)]:
			draw_string(font, s_pos + off, sub_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 28, Color("#245C0E"))
		draw_string(font, s_pos, sub_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 28, Color("#F5FFE8"))

	func _draw_sparkle(c: Vector2, r: float) -> void:
		var pts := PackedVector2Array([
			c + Vector2(0, -r), c + Vector2(r * 0.28, -r * 0.28),
			c + Vector2(r, 0), c + Vector2(r * 0.28, r * 0.28),
			c + Vector2(0, r), c + Vector2(-r * 0.28, r * 0.28),
			c + Vector2(-r, 0), c + Vector2(-r * 0.28, -r * 0.28)
		])
		draw_colored_polygon(pts, Color("#FFF07C"))


class _HomeMascotCanvas extends Control:
	var _t: float = 0.0

	func _process(delta: float) -> void:
		_t += delta
		queue_redraw()

	func _draw() -> void:
		var cx := size.x * 0.5
		var cy := size.y * 0.56
		var rug_pts := PackedVector2Array()
		for i in range(32):
			var a := TAU * float(i) / 32.0
			rug_pts.append(Vector2(cx + cos(a) * 210.0, cy + 92.0 + sin(a) * 44.0))
		draw_colored_polygon(rug_pts, Color("#D9E9F7"))

		var sx := cx + 82.0
		var sy := cy - 10.0
		draw_rect(Rect2(Vector2(sx - 56, sy - 76), Vector2(112, 160)), Color("#2D7DD2"), true)
		for i in range(7):
			var yy := lerpf(sy - 64.0, sy + 70.0, float(i) / 6.0)
			draw_line(Vector2(sx - 52, yy), Vector2(sx + 52, yy), Color("#164E8C"), 6.0, true)
			draw_line(Vector2(sx - 44, yy - 3), Vector2(sx + 10, yy - 3), Color("#75B4F5"), 3.5, true)
		draw_rect(Rect2(Vector2(sx - 68, sy - 92), Vector2(136, 22)), Color("#E2BC84"), true)
		draw_rect(Rect2(Vector2(sx - 68, sy + 76), Vector2(136, 22)), Color("#E2BC84"), true)

		var bob := sin(_t * 3.0) * 6.0
		var cat_c := Vector2(cx - 56.0, cy + 8.0 + bob)
		draw_circle(cat_c + Vector2(0, 34), 48.0, Color("#FF9F43"))
		draw_circle(cat_c + Vector2(0, 42), 34.0, Color("#2D7DD2"))
		var head := cat_c + Vector2(0, -34.0)
		draw_colored_polygon(PackedVector2Array([head + Vector2(-42, -16), head + Vector2(-50, -68), head + Vector2(-10, -44)]), Color("#FF9F43"))
		draw_colored_polygon(PackedVector2Array([head + Vector2(42, -16), head + Vector2(50, -68), head + Vector2(10, -44)]), Color("#FF9F43"))
		draw_circle(head, 50.0, Color("#FF9F43"))
		draw_circle(head + Vector2(-18, -6), 7.5, Color("#2E1A12"))
		draw_circle(head + Vector2(18, -6), 7.5, Color("#2E1A12"))
		draw_circle(head + Vector2(-20, -8), 2.8, Color.WHITE)
		draw_circle(head + Vector2(16, -8), 2.8, Color.WHITE)
		draw_circle(head + Vector2(0, 8), 6.0, Color("#FF6B8B"))
		draw_arc(head + Vector2(0, 16), 12.0, 0.2, PI - 0.2, 12, Color("#5A3318"), 3.5, true)


class _SpinWheelShortcutBtn extends BaseButton:
	## Tactile stitched wooden/gold circular spin wheel shortcut button matching the blue gear button.
	func _ready() -> void:
		custom_minimum_size = Vector2(92, 92)
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	func _draw() -> void:
		var py := 3.0 if button_pressed else 0.0
		var c := Vector2(size.x * 0.5, size.y * 0.5 + py)
		var r := 39.0
		# Soft drop shadow matching the blue gear button
		draw_circle(c + Vector2(0, 5.0), r + 1.0, Color(0.22, 0.14, 0.06, 0.26))
		# Outer turned-wood & gold rim
		draw_circle(c, r, Color("#C68B50"))
		draw_arc(c, r, 0.0, TAU, 32, Color("#6B3E1C"), 3.6, true)
		# Glossy upper gold highlight crescent
		draw_arc(c + Vector2(0, -3), r - 3.5, PI * 1.15, PI * 1.85, 16, Color(1.0, 0.94, 0.78, 0.45), 3.2, true)
		# Dashed cream stitching around the wooden rim
		for i in range(16):
			var a0 := (TAU * float(i)) / 16.0
			draw_arc(c, r - 4.8, a0, a0 + 0.22, 3, Color("#F9E7C8"), 1.8, true)

		# 8 pastel pie slices inside the wooden/gold rim
		var inner_r := r - 9.0
		var cols := [Color("#F6DA84"), Color("#F2997A"), Color("#8ABCE0"), Color("#8EC4A1"), Color("#F29FB4"), Color("#F5D47A"), Color("#9ACCE8"), Color("#F2B088")]
		var step := TAU / float(cols.size())
		for i in range(cols.size()):
			var a0 := float(i) * step - PI * 0.5
			var a1 := a0 + step
			var pts := PackedVector2Array([c])
			for k in range(6):
				var a := lerpf(a0, a1, float(k) / 5.0)
				pts.append(c + Vector2(cos(a), sin(a)) * inner_r)
			draw_colored_polygon(pts, cols[i])
		draw_arc(c, inner_r, 0.0, TAU, 28, Color("#7A491E"), 2.2, true)

		# Plush wooden sewn button hub in center
		draw_circle(c, 10.5, Color("#E5B87A"))
		draw_arc(c, 10.5, 0.0, TAU, 18, Color("#6B3E1C"), 2.2, true)
		draw_line(c + Vector2(-3.2, -3.2), c + Vector2(3.2, 3.2), Color("#6B3E1C"), 2.0, true)
		draw_line(c + Vector2(3.2, -3.2), c + Vector2(-3.2, 3.2), Color("#6B3E1C"), 2.0, true)

		# Crisp terracotta top pointer notch
		var ptr := PackedVector2Array([c + Vector2(-8, -r - 2), c + Vector2(8, -r - 2), c + Vector2(0, -r + 12)])
		draw_colored_polygon(ptr, Color("#DC5E36"))
		var pcl := PackedVector2Array(ptr)
		pcl.append(ptr[0])
		draw_polyline(pcl, Color("#6E240B"), 2.0, true)
