class_name StorageSlotView
extends Control

## Deep 3D inset-shadowed slot pocket inside the glossy holding tray.
## Shows recessed 3D sockets for empty slots, vibrant glossy golden/orange padlocks
## for locked slots, and plump 3D glossy toy yarn balls with star-burst particles on completion.

var slot_index: int = 0
var color_id: String = ""
var base_color: Color = Color("#CCCCCC")
var highlight_color: Color = Color("#EEEEEE")
var shadow_color: Color = Color("#999999")
var remaining: int = 0
var total: int = 1
var is_pulling: bool = false
var is_upgraded: bool = false
var is_locked_slot: bool = false

var _time: float = 0.0
var _bounce: float = 0.0
var _poof_particles: Array[Dictionary] = []


func _ready() -> void:
	custom_minimum_size = Vector2(104, 114)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_process(false)


func _process(delta: float) -> void:
	_time += delta
	var needs_redraw := is_pulling
	if _bounce > 0.0:
		_bounce = maxf(0.0, _bounce - delta * 6.0)
		needs_redraw = true
	if not _poof_particles.is_empty():
		needs_redraw = true
		for i in range(_poof_particles.size() - 1, -1, -1):
			var p: Dictionary = _poof_particles[i]
			p["life"] = float(p["life"]) - delta
			p["pos"] = Vector2(p["pos"]) + Vector2(p["vel"]) * delta
			p["vel"] = Vector2(p["vel"]) * (1.0 - delta * 3.5)
			if float(p["life"]) <= 0.0:
				_poof_particles.remove_at(i)
			else:
				_poof_particles[i] = p
	if needs_redraw:
		queue_redraw()
	else:
		set_process(false)


func set_locked_placeholder(idx: int) -> void:
	slot_index = idx
	is_locked_slot = true
	color_id = ""
	remaining = 0
	is_pulling = false
	is_upgraded = false
	queue_redraw()


func update_slot(slot_data: Dictionary, color_info: Dictionary) -> void:
	var prev_rem := remaining
	var prev_color := base_color
	var prev_light := highlight_color

	is_locked_slot = false
	slot_index = int(slot_data.get("index", 0))
	color_id = String(slot_data.get("color", ""))
	remaining = int(slot_data.get("remaining", 0))
	total = maxi(1, int(slot_data.get("total", remaining)))
	is_pulling = bool(slot_data.get("pulling", false)) and remaining > 0
	is_upgraded = bool(slot_data.get("upgraded", false)) and remaining > 0
	base_color = Color.html(String(color_info.get("hex", "#CCCCCC")))
	highlight_color = Color.html(String(color_info.get("highlight_hex", "#EEEEEE")))
	shadow_color = Color.html(String(color_info.get("shadow_hex", "#999999")))

	if prev_rem > 0 and remaining == 0:
		_spawn_poof(prev_color, prev_light)
		set_process(true)
	elif remaining > 0 and remaining != prev_rem:
		_bounce = 1.0
		set_process(true)
	elif is_pulling:
		set_process(true)
	queue_redraw()


func _spawn_poof(col_a: Color, col_b: Color) -> void:
	var origin := Vector2(size.x * 0.5, size.y * 0.48)
	for i in range(16):
		var a := (TAU * float(i)) / 16.0 + randf_range(-0.22, 0.22)
		var spd := randf_range(85.0, 190.0)
		var star_col := Color("#FFE047") if i % 3 == 0 else (col_b if i % 2 == 0 else col_a)
		_poof_particles.append({
			"pos": origin + Vector2(cos(a), sin(a)) * 8.0,
			"vel": Vector2(cos(a), sin(a)) * spd,
			"radius": randf_range(8.5, 15.0),
			"rot": randf_range(0.0, TAU),
			"color": star_col,
			"life": 0.62,
			"max_life": 0.62
		})


func get_spool_top_global_pos() -> Vector2:
	return get_global_transform() * Vector2(size.x * 0.5, size.y * 0.30)


func _draw() -> void:
	var side_len := minf(size.x - 8.0, size.y - 10.0)
	var tile_rect := Rect2(Vector2((size.x - side_len) * 0.5, (size.y - side_len) * 0.5), Vector2(side_len, side_len))

	# Deep 3D inset-shadowed toy slot socket
	var outer := StyleBoxFlat.new()
	outer.bg_color = Color("#DCEBFF") if is_locked_slot else (Color("#D2E6FA") if remaining <= 0 else Color("#E4F2FF"))
	outer.border_color = base_color if is_pulling else Color("#7BB2E0")
	outer.set_border_width_all(4 if is_pulling else 3)
	outer.border_width_top = 6 if not is_pulling else 4
	outer.set_corner_radius_all(20)
	outer.draw(get_canvas_item(), tile_rect)

	# Deep top inset shadow + bright bottom inner bevel lip for real 3D recessed look
	var inner_sh := StyleBoxFlat.new()
	inner_sh.bg_color = Color(0.18, 0.34, 0.54, 0.16)
	inner_sh.set_corner_radius_all(14)
	inner_sh.draw(get_canvas_item(), Rect2(tile_rect.position + Vector2(4, 4), Vector2(tile_rect.size.x - 8, 16.0)))
	draw_line(
		Vector2(tile_rect.position.x + 14, tile_rect.end.y - 4),
		Vector2(tile_rect.end.x - 14, tile_rect.end.y - 4),
		Color(1, 1, 1, 0.72), 2.5, true
	)

	if is_locked_slot:
		_draw_glossy_gold_padlock(tile_rect.get_center())
	elif remaining > 0 and not color_id.is_empty():
		_draw_3d_pocket_yarn_ball(tile_rect)

	# Sparkling 5-pointed confetti stars bursting out on completion
	for p in _poof_particles:
		var t := clampf(float(p["life"]) / float(p["max_life"]), 0.0, 1.0)
		var c: Color = p["color"]
		c.a = t
		var r := float(p["radius"]) * (0.45 + 0.65 * t)
		var rot := float(p.get("rot", 0.0)) + (1.0 - t) * 2.8
		_draw_star(Vector2(p["pos"]), r, r * 0.45, rot, c)


func _draw_glossy_gold_padlock(c: Vector2) -> void:
	## Vibrant golden-orange glossy 3D padlock icon for locked tray slots!
	draw_arc(c + Vector2(0, -10), 12.0, PI, TAU, 14, Color("#8F4E00"), 6.5, true)
	draw_arc(c + Vector2(0, -10), 12.0, PI, TAU, 14, Color("#FFE26A"), 3.2, true)
	var body := Rect2(c + Vector2(-17, -9), Vector2(34, 28))
	var bs := StyleBoxFlat.new()
	bs.bg_color = Color("#FFA81A")
	bs.border_color = Color("#944B00")
	bs.set_border_width_all(3)
	bs.border_width_bottom = 5
	bs.set_corner_radius_all(9)
	bs.shadow_color = Color(0.24, 0.14, 0.04, 0.25)
	bs.shadow_size = 4
	bs.shadow_offset = Vector2(0, 3)
	bs.draw(get_canvas_item(), body)
	draw_rect(Rect2(body.position + Vector2(5, 4), Vector2(body.size.x - 10, 5.0)), Color(1, 1, 1, 0.45), true)
	draw_circle(c + Vector2(0, 2), 4.0, Color("#733400"))
	draw_rect(Rect2(c + Vector2(-2, 4), Vector2(4, 7)), Color("#733400"), true)


func _draw_3d_pocket_yarn_ball(tile_rect: Rect2) -> void:
	var c := tile_rect.get_center()
	var bob := sin(_time * 16.0) * 2.4 if is_pulling else 0.0
	var squash := 1.0 + sin(_bounce * PI) * 0.09
	c.y += bob
	var r := minf(tile_rect.size.x, tile_rect.size.y) * 0.40 * squash
	var deep := shadow_color.darkened(0.28)

	if is_upgraded:
		draw_circle(c, r + 7.0, Color(1.0, 0.88, 0.25, 0.55))
	var ball_tex := CraftUI.get_tex("res://assets/ui/toy_ball_white.png")
	if ball_tex != null:
		draw_circle(c + Vector2(2, 6), r * 0.90, Color(0.14, 0.22, 0.36, 0.22))
		var d := minf(tile_rect.size.x, tile_rect.size.y) * 1.06 * squash
		draw_texture_rect(ball_tex, Rect2(c - Vector2(d * 0.5, d * 0.52), Vector2(d, d)), false, base_color.lightened(0.08))
		_draw_white_pill_counter(str(remaining), c + Vector2(0, 2.0), 21)
		return
	draw_circle(c + Vector2(2, 6), r * 0.96, Color(0.14, 0.22, 0.36, 0.26))

	# Glossy 3D sphere base
	draw_circle(c, r, deep)
	draw_circle(c + Vector2(-1.8, -1.8), r * 0.92, base_color)

	# Curved wound yarn coils
	for i in range(-2, 3):
		var off := float(i) * (r * 0.28)
		var chord := sqrt(maxf(4.0, r * r - off * off)) * 0.82
		_draw_curved_strand(c + Vector2(off * 0.45, off * 0.68), chord, 0.48, shadow_color, 3.0)
		_draw_curved_strand(c + Vector2(off * 0.45, off * 0.68 - 1.6), chord * 0.94, 0.48, highlight_color * Color(1, 1, 1, 0.65), 1.9)

	# Bright glossy toy specular shine dot + crisp dark outline
	draw_circle(c + Vector2(-r * 0.32, -r * 0.32), r * 0.26, Color(1, 1, 1, 0.48))
	draw_arc(c, r, 0.0, TAU, 26, deep.darkened(0.25), 2.8, true)

	_draw_white_pill_counter(str(remaining), c + Vector2(0, 2.0), 21)


func _draw_curved_strand(mid: Vector2, half_len: float, angle: float, col: Color, width: float) -> void:
	var dir := Vector2(cos(angle), sin(angle))
	var perp := Vector2(-dir.y, dir.x)
	var pts := PackedVector2Array()
	for i in range(7):
		var t := lerpf(-1.0, 1.0, float(i) / 6.0)
		var bend := (1.0 - t * t) * half_len * 0.22
		pts.append(mid + dir * (t * half_len) + perp * bend)
	draw_polyline(pts, col, width, true)


func _draw_white_pill_counter(txt: String, center_pos: Vector2, font_size: int) -> void:
	var font := CraftUI.get_game_font()
	var sz := font.get_string_size(txt, HORIZONTAL_ALIGNMENT_CENTER, -1, font_size)
	var pw := maxf(48.0, sz.x + 18.0)
	var ph := float(font_size) + 10.0
	var pr := Rect2(center_pos - Vector2(pw * 0.5, ph * 0.5), Vector2(pw, ph))
	var s := StyleBoxFlat.new()
	s.bg_color = Color(1.0, 1.0, 1.0, 0.96)
	s.border_color = Color("#2C4A70")
	s.set_border_width_all(2)
	s.border_width_bottom = 4
	s.set_corner_radius_all(14)
	s.draw(get_canvas_item(), pr)
	draw_string(font, Vector2(center_pos.x - sz.x * 0.5, center_pos.y + sz.y * 0.28), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, Color("#1E3454"))


func _draw_star(center: Vector2, outer_r: float, inner_r: float, rot: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for i in range(10):
		var a := rot + (TAU * float(i)) / 10.0 - PI * 0.5
		var rr := outer_r if i % 2 == 0 else inner_r
		pts.append(center + Vector2(cos(a) * rr, sin(a) * rr))
	draw_colored_polygon(pts, col)
