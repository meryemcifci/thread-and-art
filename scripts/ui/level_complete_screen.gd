class_name LevelCompleteScreen
extends Control

## High-production cozy craft "Bölüm Tamamlandı!" (Level Complete) screen.
## Features woven beige linen background, stitched top bar (Hearts, Coins, Gear),
## celebratory wooden-rimmed stitched card with curved terracotta ribbon banner,
## 3 glowing golden stars, completed knitted tapestry hanging from a wooden dowel
## surrounded by festive curly yarn ribbons & craft buttons, "+Coin" & "+1 Anahtar"
## stitched reward badges, glossy green "SONRAKİ SEVİYE" CTA, "Koleksiyona Ekle" button,
## and luminous foreground fireworks!

signal next_level_requested()
signal replay_requested()
signal collection_requested()
signal settings_requested()

# Legacy scene refs kept for compatibility with MainController / LevelCompleteScreen.tscn
@onready var stars_label: Label = %StarsLabel
@onready var completed_artwork: ArtworkRenderer = %CompletedArtwork
@onready var reward_title_label: Label = %RewardTitleLabel
@onready var reward_desc_label: Label = %RewardDescLabel
@onready var next_level_button: Button = %NextLevelButton
@onready var replay_button: Button = %ReplayButton

var _hearts_badge: HeartsBar
var _coin_badge: CraftUI.StitchedCoinBadge
var _gear_btn: CraftUI.StitchedGearButton
var _card_canvas: _VictoryCardBackdrop
var _preview_artwork: ArtworkRenderer
var _reward_coins_badge: _RewardPillBadge
var _reward_keys_badge: _RewardPillBadge
var _cta_next_btn: _StitchedGreenCTA
var _cta_collect_btn: CraftUI.StitchedPillButton
var _front_fx: _FireworksFrontLayer

var _stars_earned: int = 3
var _coin_reward: int = 25
var _has_next_level: bool = true


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	visible = false

	# Hide legacy plain scene containers while keeping @onready refs valid
	var old_dim := get_node_or_null("DimBackdrop") as Control
	if old_dim != null:
		old_dim.visible = false
	var old_center := get_node_or_null("CenterContainer") as Control
	if old_center != null:
		old_center.visible = false

	_build_craft_victory_ui()

	_front_fx = _FireworksFrontLayer.new()
	add_child(_front_fx)


func _build_craft_victory_ui() -> void:
	# Warm woven beige linen canvas background (fast single-call tile)
	var linen_bg := CraftUI.LinenBackground.new()
	add_child(linen_bg)

	# Subtle warm ambient vignette
	var tint := ColorRect.new()
	tint.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	tint.color = Color(0.55, 0.44, 0.30, 0.14)
	tint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(tint)

	var safe := MarginContainer.new()
	safe.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	safe.add_theme_constant_override("margin_left", 28)
	safe.add_theme_constant_override("margin_right", 28)
	safe.add_theme_constant_override("margin_top", 38)
	safe.add_theme_constant_override("margin_bottom", 34)
	add_child(safe)

	var root_vbox := VBoxContainer.new()
	root_vbox.add_theme_constant_override("separation", 18)
	safe.add_child(root_vbox)

	# Top Bar: Stitched Heart Badge, Stitched Coin Badge, Blue Stitched Gear Button
	var top_bar := HBoxContainer.new()
	top_bar.add_theme_constant_override("separation", 16)
	root_vbox.add_child(top_bar)

	_hearts_badge = HeartsBar.new()
	top_bar.add_child(_hearts_badge)

	_coin_badge = CraftUI.StitchedCoinBadge.new()
	top_bar.add_child(_coin_badge)

	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_bar.add_child(spacer)

	_gear_btn = CraftUI.StitchedGearButton.new()
	_gear_btn.pressed.connect(func() -> void: settings_requested.emit())
	top_bar.add_child(_gear_btn)

	# Center Celebratory Popup Stage
	var stage := Control.new()
	stage.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_vbox.add_child(stage)

	var center_box := CenterContainer.new()
	center_box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	stage.add_child(center_box)

	_card_canvas = _VictoryCardBackdrop.new()
	_card_canvas.custom_minimum_size = Vector2(960, 1460)
	center_box.add_child(_card_canvas)

	# Interactive content laid out cleanly inside the celebratory wooden-rimmed card
	var card_vbox := VBoxContainer.new()
	card_vbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	card_vbox.add_theme_constant_override("separation", 18)
	card_vbox.alignment = BoxContainer.ALIGNMENT_BEGIN
	_card_canvas.add_child(card_vbox)

	# Top headroom for arched terracotta ribbon + 3 glowing golden stars (drawn by _card_canvas)
	var top_headroom := Control.new()
	top_headroom.custom_minimum_size = Vector2(0, 355)
	top_headroom.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card_vbox.add_child(top_headroom)

	# Completed Knitted Artwork hanging from wooden dowel rod
	var art_center := CenterContainer.new()
	card_vbox.add_child(art_center)

	_preview_artwork = ArtworkRenderer.new()
	_preview_artwork.custom_minimum_size = Vector2(680, 520)
	art_center.add_child(_preview_artwork)

	# Two Stitched Cream Reward Pill Badges ("+50 Coin" and "+1 Anahtar")
	var rewards_row := HBoxContainer.new()
	rewards_row.alignment = BoxContainer.ALIGNMENT_CENTER
	rewards_row.add_theme_constant_override("separation", 34)
	card_vbox.add_child(rewards_row)

	_reward_coins_badge = _RewardPillBadge.new("coin", "+25", "Coin")
	rewards_row.add_child(_reward_coins_badge)

	_reward_keys_badge = _RewardPillBadge.new("key", "+1", "Anahtar")
	rewards_row.add_child(_reward_keys_badge)

	var btn_spacer := Control.new()
	btn_spacer.custom_minimum_size = Vector2(0, 10)
	card_vbox.add_child(btn_spacer)

	# Primary Vibrant Glossy Green Stitched CTA ("SONRAKİ SEVİYE")
	var next_center := CenterContainer.new()
	card_vbox.add_child(next_center)

	_cta_next_btn = _StitchedGreenCTA.new()
	_cta_next_btn.custom_minimum_size = Vector2(660, 126)
	_cta_next_btn.pressed.connect(func() -> void: next_level_requested.emit())
	next_center.add_child(_cta_next_btn)

	var gap_below_cta := Control.new()
	gap_below_cta.custom_minimum_size = Vector2(0, 22)
	card_vbox.add_child(gap_below_cta)

	# Secondary Stitched Warm Beige Button ("Koleksiyona Ekle") inside lower fabric tab
	var collect_center := CenterContainer.new()
	card_vbox.add_child(collect_center)

	_cta_collect_btn = CraftUI.StitchedPillButton.new()
	_cta_collect_btn.custom_minimum_size = Vector2(460, 96)
	_cta_collect_btn.configure("Koleksiyona Ekle", Color("#FCF4E4"), Color("#B99B74"), Color("#C6A882"), Color("#543318"), false, 32)
	_cta_collect_btn.pressed.connect(func() -> void: collection_requested.emit())
	collect_center.add_child(_cta_collect_btn)


func show_complete(
	stars: int,
	gallery_reward: Dictionary,
	color_palette: Dictionary,
	initial_grid: Array,
	has_next: bool,
	coin_reward: int = 25,
	lives: int = 3,
	max_lives: int = 3,
	total_coins: int = 0
) -> void:
	_stars_earned = clampi(stars, 1, 3)
	_coin_reward = coin_reward
	_has_next_level = has_next

	_hearts_badge.set_lives(lives, max_lives)
	_coin_badge.set_coins(total_coins)
	_card_canvas.set_stars(_stars_earned)
	_preview_artwork.set_completed_preview(color_palette, initial_grid, false, false)

	_reward_coins_badge.set_data("+%d" % coin_reward, "Coin")
	_reward_keys_badge.set_data("+1", "Anahtar" if Loc.lang == "tr" else "Key")

	# Keep legacy labels updated too
	reward_title_label.text = Loc.t("gallery_unlocked") % String(gallery_reward.get("title", "Örgü Eser"))
	reward_desc_label.text = String(gallery_reward.get("description", ""))

	refresh_language()
	visible = true
	_front_fx.start_celebration()


func refresh_language() -> void:
	if _card_canvas != null:
		_card_canvas.set_banner_title("BÖLÜM TAMAMLANDI!" if Loc.lang == "tr" else "LEVEL COMPLETE!")
	if _reward_keys_badge != null:
		_reward_keys_badge.set_data("+1", "Anahtar" if Loc.lang == "tr" else "Key")
	if _cta_next_btn != null:
		if _has_next_level:
			_cta_next_btn.set_title("SONRAKİ SEVİYE" if Loc.lang == "tr" else "NEXT LEVEL")
		else:
			_cta_next_btn.set_title("ANA SAYFA" if Loc.lang == "tr" else "MAIN MENU")
	if _cta_collect_btn != null:
		_cta_collect_btn.configure(
			"Koleksiyona Ekle" if Loc.lang == "tr" else "Add to Collection",
			Color("#FCF4E4"), Color("#B99B74"), Color("#C6A882"), Color("#543318"), false, 32
		)


class _VictoryCardBackdrop extends Control:
	## Draws the stitched fabric backing banner with grommets, wooden-rimmed stitched card,
	## curved terracotta stitched ribbon ("BÖLÜM TAMAMLANDI!"), 3 glowing golden stars,
	## and festive curly colorful yarn threads, buttons & sparkles around the card.
	var banner_title: String = "BÖLÜM TAMAMLANDI!"
	var stars_count: int = 3

	func set_banner_title(txt: String) -> void:
		banner_title = txt
		queue_redraw()

	func set_stars(cnt: int) -> void:
		stars_count = clampi(cnt, 1, 3)
		queue_redraw()

	func _draw() -> void:
		var w := size.x
		var h := size.y
		if w < 100.0:
			return

		# 1. Outer stitched beige fabric banner behind the wooden card (top grommets + lower button tab)
		var top_tab := Rect2(Vector2(66.0, 26.0), Vector2(w - 132.0, 140.0))
		_draw_fabric_tab(top_tab, true)

		var bot_tab := Rect2(Vector2(118.0, h - 220.0), Vector2(w - 236.0, 200.0))
		_draw_fabric_tab(bot_tab, false)

		# 2. Main wooden-rimmed celebratory card
		var wood_r := Rect2(Vector2(44.0, 96.0), Vector2(w - 88.0, h - 296.0))
		var wood_s := StyleBoxFlat.new()
		wood_s.bg_color = Color("#B87F49")
		wood_s.border_color = Color("#6D401A")
		wood_s.set_border_width_all(4)
		wood_s.border_width_bottom = 9
		wood_s.set_corner_radius_all(36)
		wood_s.shadow_color = Color(0.22, 0.13, 0.05, 0.28)
		wood_s.shadow_size = 16
		wood_s.shadow_offset = Vector2(0, 8)
		wood_s.draw(get_canvas_item(), wood_r)

		# Inner cream stitched parchment panel
		var card_r := Rect2(wood_r.position + Vector2(18.0, 18.0), wood_r.size - Vector2(36.0, 38.0))
		var card_s := StyleBoxFlat.new()
		card_s.bg_color = Color("#FCF4E4")
		card_s.border_color = Color("#D6BA94")
		card_s.set_border_width_all(3)
		card_s.set_corner_radius_all(26)
		card_s.draw(get_canvas_item(), card_r)
		CraftUI.draw_dashed_rounded_rect(self, Rect2(card_r.position + Vector2(11, 11), card_r.size - Vector2(22, 22)), 18.0, Color("#BEA07A"), 2.4)

		# 3. Curved terracotta stitched ribbon banner across the top ("BÖLÜM TAMAMLANDI!")
		_draw_terracotta_ribbon(w)

		# 4. 3 Large Glowing Golden Stars below the ribbon
		_draw_celebration_stars(w)

		# 5. Festive flying colorful curly yarn threads, tiny craft buttons & golden sparkles!
		_draw_festive_yarn_and_buttons(wood_r)

	func _draw_fabric_tab(r: Rect2, with_grommets: bool) -> void:
		var s := StyleBoxFlat.new()
		s.bg_color = Color("#D4C2A6")
		s.border_color = Color("#A8906E")
		s.set_border_width_all(3)
		s.border_width_bottom = 6
		s.set_corner_radius_all(20)
		s.shadow_color = Color(0.24, 0.15, 0.06, 0.18)
		s.shadow_size = 8
		s.shadow_offset = Vector2(0, 4)
		s.draw(get_canvas_item(), r)
		CraftUI.draw_dashed_rounded_rect(self, Rect2(r.position + Vector2(10, 10), r.size - Vector2(20, 22)), 12.0, Color("#9C8260"), 2.0)
		if with_grommets:
			for gx: float in [r.position.x + 32.0, r.end.x - 32.0]:
				var gc := Vector2(gx, r.position.y + 30.0)
				draw_circle(gc, 11.0, Color("#8D96A0"))
				draw_arc(gc, 11.0, 0.0, TAU, 16, Color("#4A525A"), 2.4, true)
				draw_circle(gc, 5.0, Color("#5A4532"))

	func _draw_terracotta_ribbon(w: float) -> void:
		var cx := w * 0.5
		var top_y := 64.0
		var rib_h := 112.0
		var half_w := minf(w * 0.44, 415.0)

		# Swallowtail ribbon ends on left & right
		for side: float in [-1.0, 1.0]:
			var sx := cx + side * (half_w - 28.0)
			var tail := PackedVector2Array([
				Vector2(sx, top_y + 42.0),
				Vector2(sx + side * 88.0, top_y + 62.0),
				Vector2(sx + side * 56.0, top_y + 104.0),
				Vector2(sx + side * 78.0, top_y + 150.0),
				Vector2(sx - side * 8.0, top_y + 132.0)
			])
			draw_colored_polygon(tail, Color("#C64E26"))
			var closed := PackedVector2Array(tail)
			closed.append(tail[0])
			draw_polyline(closed, Color("#7A2B10"), 3.2, true)

		# Gently arched terracotta main ribbon polygon
		var top_pts := PackedVector2Array()
		var bot_pts := PackedVector2Array()
		var steps := 18
		for i in range(steps + 1):
			var t := lerpf(-1.0, 1.0, float(i) / float(steps))
			var x := cx + t * half_w
			var arch := (1.0 - t * t) * 28.0
			top_pts.append(Vector2(x, top_y + 30.0 - arch))
			bot_pts.append(Vector2(x, top_y + 30.0 + rib_h - arch))

		var poly := PackedVector2Array()
		for p in top_pts:
			poly.append(p)
		for i in range(bot_pts.size() - 1, -1, -1):
			poly.append(bot_pts[i])

		# Drop shadow behind ribbon
		var sh_poly := PackedVector2Array()
		for p in poly:
			sh_poly.append(p + Vector2(0, 7))
		draw_colored_polygon(sh_poly, Color(0.24, 0.12, 0.05, 0.28))

		draw_colored_polygon(poly, Color("#DC6838"))

		# Top warm glossy highlight strip inside ribbon
		var hi_pts := PackedVector2Array()
		for p in top_pts:
			hi_pts.append(p + Vector2(0, 10))
		draw_polyline(hi_pts, Color("#F59B6B"), 6.0, true)

		# Dashed cream stitching along top & bottom of arched terracotta ribbon
		for i in range(0, top_pts.size() - 1, 2):
			draw_line(top_pts[i] + Vector2(0, 12), top_pts[i + 1] + Vector2(0, 12), Color("#FCE6C8"), 2.4, true)
			draw_line(bot_pts[i] + Vector2(0, -12), bot_pts[i + 1] + Vector2(0, -12), Color("#FCE6C8"), 2.4, true)

		var outline := PackedVector2Array(poly)
		outline.append(poly[0])
		draw_polyline(outline, Color("#7A2B10"), 3.6, true)

		# Bold cream-gold outlined title text
		var font := ThemeDB.fallback_font
		var fsize := 50
		var sz := font.get_string_size(banner_title, HORIZONTAL_ALIGNMENT_CENTER, -1, fsize)
		var tp := Vector2(cx - sz.x * 0.5, top_y + 92.0)
		for off in [Vector2(-3, 0), Vector2(3, 0), Vector2(0, -3), Vector2(0, 3), Vector2(0, 5)]:
			draw_string(font, tp + off, banner_title, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize, Color("#6E240B"))
		draw_string(font, tp, banner_title, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize, Color("#FFF3D4"))

	func _draw_celebration_stars(w: float) -> void:
		var cx := w * 0.5
		var specs := [
			{"pos": Vector2(cx - 146.0, 278.0), "r": 58.0, "rot": -0.16, "filled": stars_count >= 1},
			{"pos": Vector2(cx, 252.0), "r": 74.0, "rot": 0.0, "filled": stars_count >= 2},
			{"pos": Vector2(cx + 146.0, 278.0), "r": 58.0, "rot": 0.16, "filled": stars_count >= 3}
		]
		# Soft warm golden halo behind center star
		draw_circle(Vector2(cx, 256.0), 118.0, Color(1.0, 0.86, 0.40, 0.20))
		draw_circle(Vector2(cx, 256.0), 76.0, Color(1.0, 0.92, 0.55, 0.28))

		for sp in specs:
			var p: Vector2 = sp["pos"]
			var r: float = sp["r"]
			var rot: float = sp["rot"]
			var filled: bool = sp["filled"]
			var fill_c := Color("#FFD447") if filled else Color("#DFCEB4")
			var hi_c := Color("#FFF3A8") if filled else Color("#EDE0CA")
			var edge_c := Color("#A86910") if filled else Color("#9C8568")
			# Drop shadow
			_draw_star_poly(p + Vector2(0, 6), r, rot, Color(0.32, 0.18, 0.05, 0.24), Color(0, 0, 0, 0))
			# Main star + inner bright highlight star
			_draw_star_poly(p, r, rot, fill_c, edge_c)
			_draw_star_poly(p + Vector2(-2, -3), r * 0.62, rot, hi_c, Color(0, 0, 0, 0))

	func _draw_star_poly(center: Vector2, r: float, rot: float, fill: Color, border: Color) -> void:
		var pts := PackedVector2Array()
		for i in range(10):
			var a := rot + (TAU * float(i)) / 10.0 - PI * 0.5
			var rr := r if i % 2 == 0 else r * 0.48
			pts.append(center + Vector2(cos(a) * rr, sin(a) * rr))
		draw_colored_polygon(pts, fill)
		if border.a > 0.01:
			var closed := PackedVector2Array(pts)
			closed.append(pts[0])
			draw_polyline(closed, border, 3.6, true)

	func _draw_festive_yarn_and_buttons(wood_r: Rect2) -> void:
		var lx := wood_r.position.x + 12.0
		var rx := wood_r.end.x - 12.0
		var mid_y := wood_r.position.y + wood_r.size.y * 0.46

		# Curly colorful yarn ribbons flanking left & right of the completed tapestry
		_draw_curly_yarn(Vector2(lx - 18, mid_y - 140), Color("#F2C14E"), Color("#A67512"), 1.0)
		_draw_curly_yarn(Vector2(lx - 26, mid_y + 10), Color("#4E94D4"), Color("#24588A"), 1.0)
		_draw_curly_yarn(Vector2(lx - 10, mid_y + 145), Color("#49B6A8"), Color("#226E64"), 1.0)

		_draw_curly_yarn(Vector2(rx + 18, mid_y - 110), Color("#EA698B"), Color("#992E4D"), -1.0)
		_draw_curly_yarn(Vector2(rx + 24, mid_y + 65), Color("#4E94D4"), Color("#24588A"), -1.0)
		_draw_curly_yarn(Vector2(rx + 12, mid_y - 210), Color("#F2C14E"), Color("#A67512"), -1.0)

		# Cute tiny sewn craft buttons
		_draw_tiny_button(Vector2(lx + 18, mid_y + 72), 16.0, Color("#E07A5F"), Color("#8F3B24"))
		_draw_tiny_button(Vector2(rx - 14, mid_y - 12), 14.0, Color("#56B89E"), Color("#296E5C"))

		# Golden 4-point celebration sparkles
		for sp_p in [
			Vector2(lx - 18, mid_y - 45),
			Vector2(lx + 24, mid_y + 205),
			Vector2(rx + 22, mid_y - 175),
			Vector2(rx + 16, mid_y - 30),
			Vector2(wood_r.position.x + wood_r.size.x * 0.5 + 110, 210.0),
			Vector2(wood_r.position.x + wood_r.size.x * 0.5 - 110, 216.0)
		]:
			_draw_sparkle(sp_p, 15.0, Color("#FFE066"))

	func _draw_curly_yarn(origin: Vector2, col: Color, dark: Color, dir: float) -> void:
		var pts := PackedVector2Array()
		for i in range(16):
			var t := float(i) / 15.0
			var x := origin.x + dir * (t * 62.0 - 26.0) + sin(t * TAU * 1.3) * 16.0
			var y := origin.y + t * 76.0 - 38.0 + cos(t * TAU * 1.3) * 10.0
			pts.append(Vector2(x, y))
		draw_polyline(pts, dark, 10.5, true)
		draw_polyline(pts, col, 6.2, true)

	func _draw_tiny_button(c: Vector2, r: float, col: Color, dark: Color) -> void:
		draw_circle(c + Vector2(0, 2), r, Color(0.24, 0.14, 0.06, 0.20))
		draw_circle(c, r, col)
		draw_arc(c, r, 0.0, TAU, 18, dark, 2.4, true)
		draw_arc(c, r * 0.68, 0.0, TAU, 14, Color(1, 1, 1, 0.35), 1.5, true)
		for h_off in [Vector2(-3.5, -3.5), Vector2(3.5, -3.5), Vector2(-3.5, 3.5), Vector2(3.5, 3.5)]:
			draw_circle(c + h_off, 1.8, dark)

	func _draw_sparkle(c: Vector2, r: float, col: Color) -> void:
		var pts := PackedVector2Array([
			c + Vector2(0, -r), c + Vector2(r * 0.26, -r * 0.26),
			c + Vector2(r, 0), c + Vector2(r * 0.26, r * 0.26),
			c + Vector2(0, r), c + Vector2(-r * 0.26, r * 0.26),
			c + Vector2(-r, 0), c + Vector2(-r * 0.26, -r * 0.26)
		])
		draw_colored_polygon(pts, col)


class _RewardPillBadge extends Control:
	## Stitched cream reward pill ("+50" + Coin or "+1" + Golden Key) with crisp subtitle below.
	var icon_kind: String = "coin"
	var amount_text: String = "+25"
	var sub_text: String = "Coin"

	func _init(p_kind: String, p_amt: String, p_sub: String) -> void:
		icon_kind = p_kind
		amount_text = p_amt
		sub_text = p_sub
		custom_minimum_size = Vector2(246, 118)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func set_data(p_amt: String, p_sub: String) -> void:
		amount_text = p_amt
		sub_text = p_sub
		queue_redraw()

	func _draw() -> void:
		var pill_r := Rect2(Vector2(8, 10), Vector2(size.x - 16, 68))
		var s := StyleBoxFlat.new()
		s.bg_color = Color("#F9EEDB")
		s.border_color = Color("#C2A580")
		s.set_border_width_all(3)
		s.border_width_bottom = 5
		s.set_corner_radius_all(34)
		s.shadow_color = Color(0.28, 0.18, 0.08, 0.16)
		s.shadow_size = 6
		s.shadow_offset = Vector2(0, 3)
		s.draw(get_canvas_item(), pill_r)
		CraftUI.draw_dashed_rounded_rect(self, Rect2(pill_r.position + Vector2(7, 7), pill_r.size - Vector2(14, 16)), 26.0, Color("#B8986E"), 1.8)

		var font := ThemeDB.fallback_font
		var cy := pill_r.position.y + pill_r.size.y * 0.50
		var asz := font.get_string_size(amount_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 38)
		draw_string(font, Vector2(pill_r.position.x + 34.0, cy + asz.y * 0.30), amount_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 38, Color("#543318"))

		var icon_c := Vector2(pill_r.end.x - 42.0, cy - 1.0)
		if icon_kind == "coin":
			CraftUI.draw_coin_icon(self, icon_c, 32.0)
		else:
			CraftUI.draw_key_icon(self, icon_c - Vector2(6.0, 0.0), 1.65)

		# Subtitle ("Coin" / "Anahtar") centered below pill
		var ssz := font.get_string_size(sub_text, HORIZONTAL_ALIGNMENT_CENTER, -1, 26)
		draw_string(font, Vector2((size.x - ssz.x) * 0.5, size.y - 6.0), sub_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 26, Color("#57361C"))


class _StitchedGreenCTA extends BaseButton:
	## Vibrant glossy green stitched CTA button ("SONRAKİ SEVİYE") with twinkling sparkles.
	var title_text: String = "SONRAKİ SEVİYE"

	func _ready() -> void:
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	func set_title(t: String) -> void:
		title_text = t
		queue_redraw()

	func _draw() -> void:
		var py := 4.0 if button_pressed else 0.0
		var r := Rect2(Vector2(0, py), Vector2(size.x, size.y - py))
		var s := StyleBoxFlat.new()
		s.bg_color = Color("#5EC437")
		s.border_color = Color("#347A16")
		s.set_border_width_all(4)
		s.border_width_bottom = 4 if button_pressed else 8
		s.set_corner_radius_all(36)
		s.shadow_color = Color(0.18, 0.32, 0.08, 0.28)
		s.shadow_size = 10
		s.shadow_offset = Vector2(0, 5)
		s.draw(get_canvas_item(), r)

		# Glossy upper highlight bar
		var hi := StyleBoxFlat.new()
		hi.bg_color = Color(1, 1, 1, 0.25)
		hi.set_corner_radius_all(26)
		hi.draw(get_canvas_item(), Rect2(r.position + Vector2(16, 7), Vector2(r.size.x - 32, r.size.y * 0.38)))

		CraftUI.draw_dashed_rounded_rect(self, Rect2(r.position + Vector2(10, 10), r.size - Vector2(20, 24)), 26.0, Color("#D6F7B8"), 2.4)

		# Playful star sparkles on left & right of text
		for sp in [Vector2(48, r.position.y + r.size.y * 0.36), Vector2(r.size.x - 48, r.position.y + r.size.y * 0.62)]:
			var rr := 14.0
			draw_colored_polygon(PackedVector2Array([
				sp + Vector2(0, -rr), sp + Vector2(rr * 0.28, -rr * 0.28),
				sp + Vector2(rr, 0), sp + Vector2(rr * 0.28, rr * 0.28),
				sp + Vector2(0, rr), sp + Vector2(-rr * 0.28, rr * 0.28),
				sp + Vector2(-rr, 0), sp + Vector2(-rr * 0.28, -rr * 0.28)
			]), Color("#FFF59D"))

		var font := ThemeDB.fallback_font
		var fsize := 44
		var sz := font.get_string_size(title_text, HORIZONTAL_ALIGNMENT_CENTER, -1, fsize)
		var pos := Vector2((r.size.x - sz.x) * 0.5, r.position.y + r.size.y * 0.62)
		for off in [Vector2(-2.5, 0), Vector2(2.5, 0), Vector2(0, -2.5), Vector2(0, 2.5), Vector2(0, 4)]:
			draw_string(font, pos + off, title_text, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize, Color("#245C0E"))
		draw_string(font, pos, title_text, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize, Color.WHITE)


class _FireworksFrontLayer extends Control:
	var _particles: Array[Dictionary] = []
	var _flashes: Array[Dictionary] = []
	var _burst_timer: float = 0.0

	func _ready() -> void:
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		z_index = 25
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		set_process(false)

	func start_celebration() -> void:
		_particles.clear()
		_flashes.clear()
		_spawn_burst()
		_spawn_burst()
		_burst_timer = 0.55
		set_process(true)

	func _process(delta: float) -> void:
		if not is_visible_in_tree():
			set_process(false)
			return
		_burst_timer -= delta
		if _burst_timer <= 0.0:
			_spawn_burst()
			_burst_timer = 0.60

		for i in range(_particles.size() - 1, -1, -1):
			var p: Dictionary = _particles[i]
			p["life"] = float(p["life"]) - delta
			p["vel"] = Vector2(p["vel"]) + Vector2(0.0, 240.0) * delta
			p["pos"] = Vector2(p["pos"]) + Vector2(p["vel"]) * delta
			if float(p["life"]) <= 0.0:
				_particles.remove_at(i)
			else:
				_particles[i] = p

		for i in range(_flashes.size() - 1, -1, -1):
			var f: Dictionary = _flashes[i]
			f["life"] = float(f["life"]) - delta
			if float(f["life"]) <= 0.0:
				_flashes.remove_at(i)
			else:
				_flashes[i] = f
		queue_redraw()

	func _spawn_burst() -> void:
		if size.x <= 10.0:
			return
		var origin := Vector2(randf_range(size.x * 0.14, size.x * 0.86), randf_range(size.y * 0.10, size.y * 0.36))
		var palette := [Color("#FFE047"), Color("#FF5E8E"), Color("#2EE6D6"), Color("#FFA43B"), Color("#C084FC")]
		var base_c: Color = palette[randi() % palette.size()]
		_flashes.append({"pos": origin, "color": base_c, "life": 0.34, "max_life": 0.34, "radius": 135.0})
		for i in range(24):
			var a := (TAU * float(i)) / 24.0 + randf_range(-0.12, 0.12)
			var spd := randf_range(100.0, 320.0)
			_particles.append({
				"pos": origin,
				"vel": Vector2(cos(a), sin(a)) * spd,
				"color": base_c if i % 3 != 0 else Color("#FFF9C4"),
				"radius": randf_range(5.0, 10.5),
				"life": 0.95,
				"max_life": 0.95
			})

	func _draw() -> void:
		for f in _flashes:
			var t := clampf(float(f["life"]) / float(f["max_life"]), 0.0, 1.0)
			var c: Color = f["color"]
			c.a = t * 0.28
			draw_circle(Vector2(f["pos"]), float(f["radius"]) * (1.3 - 0.3 * t), c)
			draw_circle(Vector2(f["pos"]), float(f["radius"]) * 0.42 * t, Color(1, 1, 0.9, t * 0.60))

		for p in _particles:
			var t := clampf(float(p["life"]) / float(p["max_life"]), 0.0, 1.0)
			var c: Color = p["color"]
			c.a = t
			var pos := Vector2(p["pos"])
			var vel := Vector2(p["vel"])
			draw_line(pos, pos - vel * 0.05, c, 5.0 * t, true)
			draw_circle(pos, float(p["radius"]) * t, c)
			draw_circle(pos, float(p["radius"]) * 0.42 * t, Color(1, 1, 1, t * 0.85))
