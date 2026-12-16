class_name ShopPane
extends ScrollContainer

## Cozy hand-stitched "Mağaza & İplik Paketleri" (Shop & Yarn Bundles) screen.
## Features:
## 1. Embroidered cream ribbon header with colorful yarn spool icon
## 2. Featured wooden-rimmed stitched bundle card ("Öne Çıkan Paket" / "POPÜLER" / "Usta Örgücü Paketi")
## 3. "Güçlendirici Paketleri" (3x Makara 100 Coin, 3x Karıştır 80 Coin, 3x Makas 100 Coin)
## 4. "Coin Keseleri" (150 / 500 / 1.200 Coin burlap pouches with glossy green TL buttons).

signal purchase_succeeded(message: String)
signal purchase_failed(message: String)

var _save_manager: SaveManager
var _vbox: VBoxContainer
var _toast_lbl: Label
var _toast_timer: float = 0.0


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var m := MarginContainer.new()
	m.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	m.add_theme_constant_override("margin_left", 28)
	m.add_theme_constant_override("margin_right", 28)
	m.add_theme_constant_override("margin_top", 4)
	m.add_theme_constant_override("margin_bottom", 54)
	add_child(m)

	_vbox = VBoxContainer.new()
	_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_vbox.add_theme_constant_override("separation", 20)
	m.add_child(_vbox)
	set_process(false)


func _process(delta: float) -> void:
	if _toast_timer > 0.0:
		_toast_timer -= delta
		if _toast_timer <= 0.0 and _toast_lbl != null:
			_toast_lbl.modulate.a = 0.0
			set_process(false)


func setup(p_save: SaveManager) -> void:
	_save_manager = p_save
	rebuild()


func rebuild() -> void:
	if _vbox == null:
		return
	for ch in _vbox.get_children():
		ch.queue_free()

	var is_tr := (Loc.lang == "tr")

	# 1. Header Embroidered Ribbon ("Mağaza & İplik Paketleri")
	var hdr := _ShopRibbonHeader.new()
	hdr.set_title("Mağaza & İplik Paketleri" if is_tr else "Shop & Yarn Bundles")
	_vbox.add_child(hdr)

	# Feedback toast line
	_toast_lbl = Label.new()
	_toast_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast_lbl.add_theme_font_size_override("font_size", 24)
	_toast_lbl.add_theme_color_override("font_color", Color("#2E6F38"))
	_toast_lbl.modulate.a = 0.0
	_toast_lbl.custom_minimum_size = Vector2(0, 26)
	_vbox.add_child(_toast_lbl)

	# 2. Featured Stitched Bundle Card ("Usta Örgücü Paketi" - ₺49,99)
	var feat := _FeaturedBundleCard.new()
	feat.configure(
		"Öne Çıkan Paket" if is_tr else "Featured Bundle",
		"POPÜLER" if is_tr else "POPULAR",
		"Usta Örgücü Paketi" if is_tr else "Master Knitter Pack",
		"2 Saat" if is_tr else "2 Hours",
		"₺49,99"
	)
	feat.buy_pressed.connect(func() -> void:
		_show_preview_notice("Usta Örgücü Paketi" if is_tr else "Master Knitter Pack")
	)
	_vbox.add_child(feat)

	# 3. Middle Section: "Güçlendirici Paketleri"
	var sec1 := _SectionDivider.new("Güçlendirici Paketleri" if is_tr else "Booster Packs")
	_vbox.add_child(sec1)

	var boost_row := HBoxContainer.new()
	boost_row.add_theme_constant_override("separation", 18)
	_vbox.add_child(boost_row)

	var boost_specs := [
		{"kind": "spool", "title": "3x Makara" if is_tr else "3x Spool", "cost": 100},
		{"kind": "shuffle", "title": "3x Karıştır" if is_tr else "3x Shuffle", "cost": 80},
		{"kind": "scissors", "title": "3x Makas" if is_tr else "3x Scissors", "cost": 100}
	]
	for sp in boost_specs:
		var card := _BoosterShopCard.new(String(sp["kind"]), String(sp["title"]), int(sp["cost"]))
		var b_kind := String(sp["kind"])
		var b_title := String(sp["title"])
		var b_cost := int(sp["cost"])
		card.buy_pressed.connect(func() -> void: _buy_booster_pack(b_kind, b_title, b_cost))
		boost_row.add_child(card)

	# 4. Bottom Section: "Coin Keseleri"
	var sec2 := _SectionDivider.new("Coin Keseleri" if is_tr else "Coin Pouches")
	_vbox.add_child(sec2)

	var pouch_row := HBoxContainer.new()
	pouch_row.add_theme_constant_override("separation", 18)
	_vbox.add_child(pouch_row)

	var pouch_specs := [
		{"size_idx": 0, "coins": "150 Coin", "price": "₺19,99"},
		{"size_idx": 1, "coins": "500 Coin", "price": "₺59,99"},
		{"size_idx": 2, "coins": "1.200 Coin", "price": "₺119,99"}
	]
	for ps in pouch_specs:
		var pcard := _CoinPouchCard.new(int(ps["size_idx"]), String(ps["coins"]), String(ps["price"]))
		var p_label := String(ps["coins"])
		pcard.buy_pressed.connect(func() -> void: _show_preview_notice(p_label))
		pouch_row.add_child(pcard)


func _buy_booster_pack(kind: String, title: String, cost: int) -> void:
	if _save_manager == null:
		return
	var is_tr := (Loc.lang == "tr")
	if not _save_manager.spend_coins(cost):
		var msg := ("%s için %d Coin gerekli!" % [title, cost]) if is_tr else ("Need %d Coins for %s!" % [cost, title])
		_show_toast(msg, false)
		purchase_failed.emit(msg)
		return
	_save_manager.add_booster(kind, 3)
	var ok_msg := ("%s alındı! (Stok: %d)" % [title, _save_manager.get_booster_count(kind)]) if is_tr else ("%s purchased! (Stock: %d)" % [title, _save_manager.get_booster_count(kind)])
	_show_toast(ok_msg, true)
	purchase_succeeded.emit(ok_msg)


func _show_preview_notice(pack_name: String) -> void:
	var msg := ("%s — Çevrimdışı önizleme modu (gerçek ödeme kapalı)." % pack_name) if Loc.lang == "tr" else ("%s — Offline preview mode (real billing disabled)." % pack_name)
	_show_toast(msg, true)


func _show_toast(msg: String, positive: bool) -> void:
	if _toast_lbl == null:
		return
	_toast_lbl.text = msg
	_toast_lbl.modulate.a = 1.0
	_toast_lbl.add_theme_color_override("font_color", Color("#2E6F38") if positive else Color("#C0392B"))
	_toast_timer = 2.6
	set_process(true)


class _ShopRibbonHeader extends Control:
	var title_text: String = "Mağaza & İplik Paketleri"

	func _ready() -> void:
		custom_minimum_size = Vector2(0, 108)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func set_title(t: String) -> void:
		title_text = t
		queue_redraw()

	func _draw() -> void:
		var w := size.x
		var h := size.y
		var box_w := minf(w - 110.0, 760.0)
		var box_h := 82.0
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
		var total_w := 62.0 + sz.x
		var start_x := bx + (box_w - total_w) * 0.5
		# Cute colorful striped yarn spool icon on left of title
		var sc := Vector2(start_x + 24.0, by + box_h * 0.50)
		draw_rect(Rect2(sc + Vector2(-14, -14), Vector2(28, 10)), Color("#4FA3D9"), true)
		draw_rect(Rect2(sc + Vector2(-14, -4), Vector2(28, 10)), Color("#EC6A8C"), true)
		draw_rect(Rect2(sc + Vector2(-14, 6), Vector2(28, 8)), Color("#F2B84B"), true)
		draw_rect(Rect2(sc + Vector2(-18, -20), Vector2(36, 7)), Color("#C98F54"), true)
		draw_rect(Rect2(sc + Vector2(-18, 13), Vector2(36, 7)), Color("#C98F54"), true)
		draw_rect(Rect2(sc + Vector2(-14, -14), Vector2(28, 28)), Color("#5C371C"), false, 2.2)

		draw_string(font, Vector2(start_x + 60.0, by + box_h * 0.62), title_text, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize, Color("#57361C"))


class _SectionDivider extends Control:
	var title_text: String = ""

	func _init(p_title: String) -> void:
		title_text = p_title
		custom_minimum_size = Vector2(0, 56)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var w := size.x
		var cy := size.y * 0.5
		var font := ThemeDB.fallback_font
		var fsize := 27
		var sz := font.get_string_size(title_text, HORIZONTAL_ALIGNMENT_CENTER, -1, fsize)
		var pill_w := sz.x + 64.0
		var pill_h := 46.0
		var px := (w - pill_w) * 0.5
		var py := (size.y - pill_h) * 0.5

		# Horizontal double dashed craft lines flanking the section label
		CraftUI._draw_dashed_line(self, Vector2(12.0, cy - 3.0), Vector2(px - 18.0, cy - 3.0), Color("#BDA27E"), 2.0, 9.0, 6.0)
		CraftUI._draw_dashed_line(self, Vector2(12.0, cy + 3.0), Vector2(px - 18.0, cy + 3.0), Color("#D6C0A0"), 1.6, 9.0, 6.0)
		CraftUI._draw_dashed_line(self, Vector2(px + pill_w + 18.0, cy - 3.0), Vector2(w - 12.0, cy - 3.0), Color("#BDA27E"), 2.0, 9.0, 6.0)
		CraftUI._draw_dashed_line(self, Vector2(px + pill_w + 18.0, cy + 3.0), Vector2(w - 12.0, cy + 3.0), Color("#D6C0A0"), 1.6, 9.0, 6.0)

		var r := Rect2(Vector2(px, py), Vector2(pill_w, pill_h))
		var s := StyleBoxFlat.new()
		s.bg_color = Color("#F9EEDB")
		s.border_color = Color("#C4A882")
		s.set_border_width_all(2)
		s.border_width_bottom = 4
		s.set_corner_radius_all(12)
		s.draw(get_canvas_item(), r)
		CraftUI.draw_dashed_rounded_rect(self, Rect2(r.position + Vector2(5, 5), r.size - Vector2(10, 11)), 8.0, Color("#C4A882"), 1.4)
		draw_string(font, Vector2((w - sz.x) * 0.5, cy + sz.y * 0.28), title_text, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize, Color("#57361C"))


class _FeaturedBundleCard extends Control:
	signal buy_pressed()

	var plaque_text: String = "Öne Çıkan Paket"
	var corner_text: String = "POPÜLER"
	var bundle_title: String = "Usta Örgücü Paketi"
	var hours_text: String = "2 Saat"
	var price_text: String = "₺49,99"
	var _buy_btn: _GreenPriceButton

	func _ready() -> void:
		custom_minimum_size = Vector2(0, 410)
		_buy_btn = _GreenPriceButton.new("₺49,99", 36)
		_buy_btn.pressed.connect(func() -> void: buy_pressed.emit())
		add_child(_buy_btn)

	func configure(p_plaque: String, p_corner: String, p_title: String, p_hours: String, p_price: String) -> void:
		plaque_text = p_plaque
		corner_text = p_corner
		bundle_title = p_title
		hours_text = p_hours
		price_text = p_price
		if _buy_btn != null:
			_buy_btn.set_price(price_text)
		queue_redraw()

	func _notification(what: int) -> void:
		if what == NOTIFICATION_RESIZED and _buy_btn != null:
			_buy_btn.position = Vector2(size.x * 0.48, size.y - 116.0)
			_buy_btn.size = Vector2(size.x * 0.44, 82.0)

	func _draw() -> void:
		var w := size.x
		var h := size.y
		if _buy_btn != null:
			_buy_btn.position = Vector2(w * 0.48, h - 114.0)
			_buy_btn.size = Vector2(w * 0.44, 80.0)

		# Main wooden-rimmed stitched warm gold-cream bundle card
		var card_r := Rect2(Vector2(0, 26.0), Vector2(w, h - 28.0))
		var outer := StyleBoxFlat.new()
		outer.bg_color = Color("#B87F49")
		outer.border_color = Color("#73451E")
		outer.set_border_width_all(4)
		outer.border_width_bottom = 8
		outer.set_corner_radius_all(32)
		outer.shadow_color = Color(0.24, 0.14, 0.06, 0.22)
		outer.shadow_size = 12
		outer.shadow_offset = Vector2(0, 5)
		outer.draw(get_canvas_item(), card_r)

		var inner_r := Rect2(card_r.position + Vector2(12, 12), card_r.size - Vector2(24, 28))
		var inner := StyleBoxFlat.new()
		inner.bg_color = Color("#F8E5C3")
		inner.border_color = Color("#D6B585")
		inner.set_border_width_all(2)
		inner.set_corner_radius_all(22)
		inner.draw(get_canvas_item(), inner_r)
		CraftUI.draw_dashed_rounded_rect(self, Rect2(inner_r.position + Vector2(8, 8), inner_r.size - Vector2(16, 16)), 16.0, Color("#B89468"), 2.0)

		# Protruding brown stitched wooden plaque at top center ("Öne Çıkan Paket")
		var font := ThemeDB.fallback_font
		var psz := font.get_string_size(plaque_text, HORIZONTAL_ALIGNMENT_CENTER, -1, 26)
		var pl_w := maxf(290.0, psz.x + 84.0)
		var pl_r := Rect2(Vector2((w - pl_w) * 0.5, 4.0), Vector2(pl_w, 50.0))
		var pl_s := StyleBoxFlat.new()
		pl_s.bg_color = Color("#A56736")
		pl_s.border_color = Color("#633614")
		pl_s.set_border_width_all(3)
		pl_s.border_width_bottom = 5
		pl_s.set_corner_radius_all(22)
		pl_s.draw(get_canvas_item(), pl_r)
		CraftUI.draw_dashed_rounded_rect(self, Rect2(pl_r.position + Vector2(6, 5), pl_r.size - Vector2(12, 12)), 16.0, Color("#EDD0A4"), 1.7)
		draw_string(font, Vector2((w - psz.x) * 0.5, pl_r.position.y + 33.0), plaque_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 26, Color("#FFF4E0"))

		# "POPÜLER" corner ribbon on top-right
		var pop_r := Rect2(Vector2(w - 196.0, 68.0), Vector2(198.0, 44.0))
		var pop_s := StyleBoxFlat.new()
		pop_s.bg_color = Color("#FCF4E4")
		pop_s.border_color = Color("#B99B74")
		pop_s.set_border_width_all(2)
		pop_s.border_width_bottom = 4
		pop_s.set_corner_radius_all(12)
		pop_s.draw(get_canvas_item(), pop_r)
		var pop_sz := font.get_string_size(corner_text, HORIZONTAL_ALIGNMENT_CENTER, -1, 22)
		draw_string(font, Vector2(pop_r.position.x + (pop_r.size.x - pop_sz.x) * 0.5, pop_r.position.y + 29.0), corner_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color("#633818"))

		# Bundle title ("Usta Örgücü Paketi")
		var tsz := font.get_string_size(bundle_title, HORIZONTAL_ALIGNMENT_CENTER, -1, 36)
		draw_string(font, Vector2((w - tsz.x) * 0.5 - 30.0, 108.0), bundle_title, HORIZONTAL_ALIGNMENT_LEFT, -1, 36, Color("#523015"))

		# Left illustration: Woven treasure basket overflowing with shiny gold coins!
		_draw_treasure_basket(Vector2(w * 0.24, 262.0))

		# Right icons row: Unlimited Heart ("2 Saat"), Wooden Spool, Pink Shuffle, Craft Scissors
		var ry := 196.0
		var rx0 := w * 0.51
		_draw_unlimited_heart(Vector2(rx0, ry))
		_draw_small_wood_spool(Vector2(rx0 + 106.0, ry), Color("#D69E54"), Color("#8F5B1C"))
		_draw_small_shuffle(Vector2(rx0 + 206.0, ry))
		_draw_small_scissors(Vector2(rx0 + 306.0, ry))

	func _draw_treasure_basket(c: Vector2) -> void:
		# Soft golden glow behind chest
		draw_circle(c + Vector2(0, -14), 108.0, Color(1.0, 0.92, 0.65, 0.35))
		# Open woven lid behind coins
		var lid := Rect2(c + Vector2(-92, -108), Vector2(184, 58))
		var ls := StyleBoxFlat.new()
		ls.bg_color = Color("#B57B44")
		ls.border_color = Color("#6B3E1C")
		ls.set_border_width_all(3)
		ls.set_corner_radius_all(18)
		ls.draw(get_canvas_item(), lid)
		# Overflowing pile of golden coins
		for off in [
			Vector2(-48, -42), Vector2(-18, -50), Vector2(16, -48), Vector2(46, -38),
			Vector2(-32, -26), Vector2(0, -30), Vector2(32, -24), Vector2(-12, -14), Vector2(20, -14)
		]:
			CraftUI.draw_coin_icon(self, c + off, 22.0)
		# Woven basket chest body
		var body := Rect2(c + Vector2(-90, -24), Vector2(180, 96))
		var bs := StyleBoxFlat.new()
		bs.bg_color = Color("#C98E52")
		bs.border_color = Color("#6B3E1C")
		bs.set_border_width_all(3)
		bs.border_width_bottom = 6
		bs.set_corner_radius_all(16)
		bs.draw(get_canvas_item(), body)
		# Basket weave lines
		for i in range(1, 4):
			var yy := body.position.y + float(i) * 23.0
			draw_line(Vector2(body.position.x + 8, yy), Vector2(body.end.x - 8, yy), Color("#8C5728"), 2.4, true)
		for j in range(1, 6):
			var xx := body.position.x + float(j) * 30.0
			draw_line(Vector2(xx, body.position.y + 6), Vector2(xx, body.end.y - 6), Color("#8C5728"), 2.0, true)
		# Scattered coins on the floor beside basket
		CraftUI.draw_coin_icon(self, c + Vector2(-96, 62), 20.0)
		CraftUI.draw_coin_icon(self, c + Vector2(-68, 76), 21.0)
		CraftUI.draw_coin_icon(self, c + Vector2(96, 66), 21.0)
		CraftUI.draw_coin_icon(self, c + Vector2(114, 52), 19.0)

	func _draw_unlimited_heart(c: Vector2) -> void:
		var pts := PackedVector2Array()
		for i in range(24):
			var t := (TAU * float(i)) / 24.0
			var x := 16.0 * pow(sin(t), 3.0)
			var y := -(13.0 * cos(t) - 5.0 * cos(2.0 * t) - 2.0 * cos(3.0 * t) - cos(4.0 * t))
			pts.append(c + Vector2(x, y) * 2.1)
		draw_colored_polygon(pts, Color("#EA526F"))
		var cl := PackedVector2Array(pts)
		cl.append(pts[0])
		draw_polyline(cl, Color("#992038"), 3.0, true)
		var font := ThemeDB.fallback_font
		draw_string(font, c + Vector2(-14, 10), "∞", HORIZONTAL_ALIGNMENT_LEFT, -1, 32, Color.WHITE)
		# "2 Saat" cream pill below heart
		var pr := Rect2(c + Vector2(-42, 30), Vector2(84, 30))
		var ps := StyleBoxFlat.new()
		ps.bg_color = Color("#FCF4E4")
		ps.border_color = Color("#B99B74")
		ps.set_border_width_all(2)
		ps.set_corner_radius_all(12)
		ps.draw(get_canvas_item(), pr)
		var hsz := font.get_string_size(hours_text, HORIZONTAL_ALIGNMENT_CENTER, -1, 18)
		draw_string(font, Vector2(c.x - hsz.x * 0.5, pr.position.y + 21.0), hours_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color("#543318"))

	func _draw_small_wood_spool(c: Vector2, col: Color, dark: Color) -> void:
		draw_rect(Rect2(c + Vector2(-18, -20), Vector2(36, 40)), col, true)
		draw_rect(Rect2(c + Vector2(-24, -27), Vector2(48, 9)), Color("#D9A066"), true)
		draw_rect(Rect2(c + Vector2(-24, 18), Vector2(48, 9)), Color("#D9A066"), true)
		draw_rect(Rect2(c + Vector2(-18, -20), Vector2(36, 40)), dark, false, 2.5)

	func _draw_small_shuffle(c: Vector2) -> void:
		draw_polyline(PackedVector2Array([c + Vector2(-24, 14), c + Vector2(-4, 14), c + Vector2(6, -14), c + Vector2(24, -14)]), Color("#EB6E8A"), 7.0, true)
		draw_polyline(PackedVector2Array([c + Vector2(-24, -14), c + Vector2(-4, -14), c + Vector2(6, 14), c + Vector2(24, 14)]), Color("#EB6E8A"), 7.0, true)
		draw_colored_polygon(PackedVector2Array([c + Vector2(20, -24), c + Vector2(32, -14), c + Vector2(20, -4)]), Color("#EB6E8A"))
		draw_colored_polygon(PackedVector2Array([c + Vector2(20, 4), c + Vector2(32, 14), c + Vector2(20, 24)]), Color("#EB6E8A"))

	func _draw_small_scissors(c: Vector2) -> void:
		draw_line(c + Vector2(-16, 12), c + Vector2(22, -22), Color("#8B96A2"), 6.5, true)
		draw_line(c + Vector2(-2, 18), c + Vector2(22, -22), Color("#CBD5E1"), 5.5, true)
		draw_arc(c + Vector2(-18, 18), 9.5, 0.0, TAU, 16, Color("#E65A3E"), 4.2, true)
		draw_arc(c + Vector2(4, 24), 9.5, 0.0, TAU, 16, Color("#E65A3E"), 4.2, true)


class _BoosterShopCard extends Control:
	signal buy_pressed()

	var kind: String = "spool"
	var title_text: String = "3x Makara"
	var coin_cost: int = 100
	var _btn: CraftUI.StitchedPillButton

	func _init(p_kind: String, p_title: String, p_cost: int) -> void:
		kind = p_kind
		title_text = p_title
		coin_cost = p_cost
		size_flags_horizontal = Control.SIZE_EXPAND_FILL
		custom_minimum_size = Vector2(260, 290)
		_btn = CraftUI.StitchedPillButton.new()
		_btn.configure("%d Coin" % coin_cost, Color("#FCF4E4"), Color("#B99B74"), Color("#C8AD88"), Color("#543318"), true, 24)
		_btn.pressed.connect(func() -> void: buy_pressed.emit())
		add_child(_btn)

	func _draw() -> void:
		var w := size.x
		var h := size.y
		_btn.position = Vector2(20.0, h - 78.0)
		_btn.size = Vector2(w - 40.0, 58.0)

		ShopPane._draw_wood_shop_card(self, Rect2(Vector2.ZERO, size))

		var font := ThemeDB.fallback_font
		var tsz := font.get_string_size(title_text, HORIZONTAL_ALIGNMENT_CENTER, -1, 27)
		draw_string(font, Vector2((w - tsz.x) * 0.5, 52.0), title_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 27, Color("#523118"))

		var c := Vector2(w * 0.5, 134.0)
		if kind == "spool":
			_draw_trio_spool(c + Vector2(-46, -6), Color("#F2C14E"), Color("#A67512"))
			_draw_trio_spool(c + Vector2(46, -6), Color("#49B6A8"), Color("#226E64"))
			_draw_trio_spool(c + Vector2(0, 12), Color("#EA698B"), Color("#992E4D"))
		elif kind == "shuffle":
			for off in [Vector2(-46, 2), Vector2(46, 2), Vector2(0, 0)]:
				var r := 34.0 if off.x != 0 else 42.0
				draw_circle(c + off, r, Color("#FF8CA8"))
				draw_arc(c + off, r, 0.0, TAU, 24, Color("#B54864"), 3.0, true)
			draw_polyline(PackedVector2Array([c + Vector2(-18, 10), c + Vector2(-4, 10), c + Vector2(4, -10), c + Vector2(18, -10)]), Color("#FFF4E4"), 5.2, true)
			draw_polyline(PackedVector2Array([c + Vector2(-18, -10), c + Vector2(-4, -10), c + Vector2(4, 10), c + Vector2(18, 10)]), Color("#FFF4E4"), 5.2, true)
		elif kind == "scissors":
			for off: Vector2 in [Vector2(-40, 2), Vector2(40, 2), Vector2(0, -4)]:
				var p: Vector2 = c + off
				draw_line(p + Vector2(-12, 10), p + Vector2(16, -24), Color("#8B96A2"), 5.5, true)
				draw_line(p + Vector2(2, 14), p + Vector2(16, -24), Color("#CBD5E1"), 4.5, true)
				draw_arc(p + Vector2(-14, 16), 8.0, 0.0, TAU, 14, Color("#E65A3E"), 3.8, true)
				draw_arc(p + Vector2(4, 20), 8.0, 0.0, TAU, 14, Color("#E65A3E"), 3.8, true)

	func _draw_trio_spool(p: Vector2, col: Color, dark: Color) -> void:
		draw_rect(Rect2(p + Vector2(-20, -22), Vector2(40, 44)), col, true)
		draw_rect(Rect2(p + Vector2(-26, -29), Vector2(52, 9)), Color("#D9A066"), true)
		draw_rect(Rect2(p + Vector2(-26, 20), Vector2(52, 9)), Color("#D9A066"), true)
		draw_rect(Rect2(p + Vector2(-20, -22), Vector2(40, 44)), dark, false, 2.5)


class _CoinPouchCard extends Control:
	signal buy_pressed()

	var pouch_size: int = 0
	var coins_text: String = "150 Coin"
	var price_text: String = "₺19,99"
	var _btn: _GreenPriceButton

	func _init(p_size: int, p_coins: String, p_price: String) -> void:
		pouch_size = p_size
		coins_text = p_coins
		price_text = p_price
		size_flags_horizontal = Control.SIZE_EXPAND_FILL
		custom_minimum_size = Vector2(260, 290)
		_btn = _GreenPriceButton.new(price_text, 26)
		_btn.pressed.connect(func() -> void: buy_pressed.emit())
		add_child(_btn)

	func _draw() -> void:
		var w := size.x
		var h := size.y
		_btn.position = Vector2(22.0, h - 76.0)
		_btn.size = Vector2(w - 44.0, 56.0)

		ShopPane._draw_wood_shop_card(self, Rect2(Vector2.ZERO, size))

		var c := Vector2(w * 0.5, 112.0)
		var sc := 0.85 + float(pouch_size) * 0.16
		# Coins overflowing out of woven burlap pouch
		var coin_count := 3 + pouch_size * 2
		for i in range(coin_count):
			var ox := lerpf(-22.0 * sc, 22.0 * sc, float(i) / float(maxi(1, coin_count - 1)))
			CraftUI.draw_coin_icon(self, c + Vector2(ox, -36.0 * sc + absf(ox) * 0.22), 14.0 * sc)

		# Burlap pouch sack body
		var sack_r := 38.0 * sc
		draw_circle(c + Vector2(0, 12.0), sack_r, Color("#C9AB84"))
		draw_arc(c + Vector2(0, 12.0), sack_r, 0.0, TAU, 24, Color("#7A5934"), 2.8, true)
		# Rope tie around pouch neck
		draw_rect(Rect2(c + Vector2(-24.0 * sc, -22.0 * sc), Vector2(48.0 * sc, 9.0)), Color("#A5743E"), true)
		draw_rect(Rect2(c + Vector2(-24.0 * sc, -22.0 * sc), Vector2(48.0 * sc, 9.0)), Color("#613C18"), false, 2.0)

		# Extra coin stacks beside medium & large pouches
		if pouch_size >= 1:
			CraftUI.draw_coin_icon(self, c + Vector2(40.0 * sc, 36.0), 14.0)
			CraftUI.draw_coin_icon(self, c + Vector2(40.0 * sc, 28.0), 14.0)
		if pouch_size >= 2:
			CraftUI.draw_coin_icon(self, c + Vector2(-42.0 * sc, 36.0), 14.0)
			CraftUI.draw_coin_icon(self, c + Vector2(-42.0 * sc, 28.0), 14.0)

		var font := ThemeDB.fallback_font
		var csz := font.get_string_size(coins_text, HORIZONTAL_ALIGNMENT_CENTER, -1, 27)
		draw_string(font, Vector2((w - csz.x) * 0.5, h - 92.0), coins_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 27, Color("#523118"))


class _GreenPriceButton extends BaseButton:
	var price_text: String = "₺19,99"
	var font_size: int = 28

	func _init(p_price: String, p_fsize: int = 28) -> void:
		price_text = p_price
		font_size = p_fsize
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	func set_price(p: String) -> void:
		price_text = p
		queue_redraw()

	func _draw() -> void:
		var py := 3.0 if button_pressed else 0.0
		var r := Rect2(Vector2(0, py), Vector2(size.x, size.y - py))
		var s := StyleBoxFlat.new()
		s.bg_color = Color("#5EC437")
		s.border_color = Color("#347A16")
		s.set_border_width_all(3)
		s.border_width_bottom = 3 if button_pressed else 6
		s.set_corner_radius_all(22)
		s.shadow_color = Color(0.18, 0.30, 0.08, 0.22)
		s.shadow_size = 6
		s.shadow_offset = Vector2(0, 3)
		s.draw(get_canvas_item(), r)
		CraftUI.draw_dashed_rounded_rect(self, Rect2(r.position + Vector2(7, 6), r.size - Vector2(14, 15)), 15.0, Color("#D6F7B8"), 1.8)

		var font := ThemeDB.fallback_font
		var sz := font.get_string_size(price_text, HORIZONTAL_ALIGNMENT_CENTER, -1, font_size)
		var pos := Vector2((r.size.x - sz.x) * 0.5, r.position.y + r.size.y * 0.62)
		draw_string(font, pos + Vector2(0, 2), price_text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, Color("#245C0E"))
		draw_string(font, pos, price_text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, Color.WHITE)


static func _draw_wood_shop_card(canvas: CanvasItem, rect: Rect2) -> void:
	var wood := StyleBoxFlat.new()
	wood.bg_color = Color("#B87F49")
	wood.border_color = Color("#73451E")
	wood.set_border_width_all(3)
	wood.border_width_bottom = 7
	wood.set_corner_radius_all(28)
	wood.shadow_color = Color(0.24, 0.14, 0.06, 0.18)
	wood.shadow_size = 8
	wood.shadow_offset = Vector2(0, 4)
	wood.draw(canvas.get_canvas_item(), rect)

	var inner_r := Rect2(rect.position + Vector2(9, 9), rect.size - Vector2(18, 22))
	var inner := StyleBoxFlat.new()
	inner.bg_color = Color("#FCF4E4")
	inner.border_color = Color("#D6B585")
	inner.set_border_width_all(2)
	inner.set_corner_radius_all(20)
	inner.draw(canvas.get_canvas_item(), inner_r)
	CraftUI.draw_dashed_rounded_rect(canvas, Rect2(inner_r.position + Vector2(6, 6), inner_r.size - Vector2(12, 12)), 14.0, Color("#BEA07A"), 1.8)
