class_name LevelPillBar
extends Control

## Juicy 3D Royal-Match style Level Capsule HUD ("Seviye 1 (Orta)") with bright glossy
## purple/blue 3D capsule, golden star crest, and shiny golden progress bar underneath.

var level_text: String = "Seviye 1 (Orta)"
var progress: float = 0.0
var unraveled_count: int = 0
var total_count: int = 1600
var _visual_progress: float = 0.0


func _ready() -> void:
	custom_minimum_size = Vector2(460, 134)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_process(true)


func _process(delta: float) -> void:
	if absf(_visual_progress - progress) > 0.002:
		_visual_progress = lerpf(_visual_progress, progress, minf(1.0, delta * 10.0))
		queue_redraw()


func set_level_info(text: String, p_progress: float, p_unraveled: int = 0, p_total: int = 1600) -> void:
	level_text = text
	progress = clampf(p_progress, 0.0, 1.0)
	unraveled_count = p_unraveled
	total_count = maxi(1, p_total)
	queue_redraw()


func set_progress(p_progress: float, p_unraveled: int = -1, p_total: int = -1) -> void:
	progress = clampf(p_progress, 0.0, 1.0)
	if p_unraveled >= 0:
		unraveled_count = p_unraveled
	if p_total > 0:
		total_count = p_total
	queue_redraw()


func _draw() -> void:
	var w := size.x
	if w < 80.0:
		return

	# Lower glossy white-blue capsule holding the progress counter & shiny golden bar
	var sub_w := minf(w - 48.0, 386.0)
	var sub_rect := Rect2(Vector2((w - sub_w) * 0.5, 66.0), Vector2(sub_w, 62.0))
	var sub_s := StyleBoxFlat.new()
	sub_s.bg_color = Color("#F8FCFF")
	sub_s.border_color = Color("#7CBCEB")
	sub_s.set_border_width_all(3)
	sub_s.border_width_bottom = 7
	sub_s.set_corner_radius_all(22)
	sub_s.shadow_color = Color(0.14, 0.24, 0.42, 0.20)
	sub_s.shadow_size = 8
	sub_s.shadow_offset = Vector2(0, 4)
	sub_s.draw(get_canvas_item(), sub_rect)

	var font := CraftUI.get_game_font()
	var cnt_txt := "%d / %d" % [unraveled_count, total_count]
	var cnt_sz := font.get_string_size(cnt_txt, HORIZONTAL_ALIGNMENT_CENTER, -1, 22)
	draw_string(font, Vector2((w - cnt_sz.x) * 0.5, sub_rect.position.y + 28.0), cnt_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color("#24528A"))

	# Recessed glossy progress track
	var track_r := Rect2(Vector2(sub_rect.position.x + 42.0, sub_rect.position.y + 36.0), Vector2(sub_rect.size.x - 62.0, 15.0))
	var track_s := StyleBoxFlat.new()
	track_s.bg_color = Color("#D8ECFF")
	track_s.border_color = Color("#8BC2EC")
	track_s.set_border_width_all(2)
	track_s.set_corner_radius_all(8)
	track_s.draw(get_canvas_item(), track_r)

	var fill_w := track_r.size.x * clampf(_visual_progress, 0.0, 1.0)
	if fill_w > 3.0:
		var fill_s := StyleBoxFlat.new()
		fill_s.bg_color = Color("#FFB81C")
		fill_s.set_corner_radius_all(7)
		fill_s.draw(get_canvas_item(), Rect2(track_r.position + Vector2(1, 1), Vector2(maxf(12.0, fill_w - 2.0), track_r.size.y - 2.0)))
		draw_rect(Rect2(track_r.position + Vector2(4, 2), Vector2(maxf(6.0, fill_w - 8.0), 4.0)), Color(1, 1, 1, 0.55), true)

	_draw_star(Vector2(sub_rect.position.x + 34.0, track_r.position.y + 7.5), 16.0, Color("#FFD43B"), Color("#B56900"))

	# Upper juicy 3D glossy purple/royal capsule ("Seviye 1 (Orta)")
	var plaque_w := minf(w - 10.0, 444.0)
	var plaque_r := Rect2(Vector2((w - plaque_w) * 0.5, 14.0), Vector2(plaque_w, 58.0))
	var pl_s := StyleBoxFlat.new()
	pl_s.bg_color = Color("#8254FF")
	pl_s.border_color = Color("#4820B8")
	pl_s.set_border_width_all(4)
	pl_s.border_width_bottom = 9
	pl_s.set_corner_radius_all(28)
	pl_s.shadow_color = Color(0.20, 0.12, 0.46, 0.28)
	pl_s.shadow_size = 10
	pl_s.shadow_offset = Vector2(0, 5)
	pl_s.draw(get_canvas_item(), plaque_r)

	# Bright glossy top specular shine bar on the level capsule
	var hi := StyleBoxFlat.new()
	hi.bg_color = Color(1, 1, 1, 0.34)
	hi.set_corner_radius_all(18)
	hi.draw(get_canvas_item(), Rect2(plaque_r.position + Vector2(18, 5), Vector2(plaque_r.size.x - 36, 16.0)))

	# Top perched golden star crest
	_draw_star(Vector2(w * 0.5, 14.0), 18.5, Color("#FFE047"), Color("#A65E00"))

	# Crisp bold white outlined level title
	var fsize := 30
	var sz := font.get_string_size(level_text, HORIZONTAL_ALIGNMENT_CENTER, -1, fsize)
	var pos := Vector2((w - sz.x) * 0.5, plaque_r.position.y + 39.0)
	for off in [Vector2(-2.5, 0), Vector2(2.5, 0), Vector2(0, -2.5), Vector2(0, 2.5), Vector2(0, 4)]:
		draw_string(font, pos + off, level_text, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize, Color("#36158C"))
	draw_string(font, pos, level_text, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize, Color.WHITE)


func _draw_star(center: Vector2, r: float, fill: Color, border: Color) -> void:
	var pts := PackedVector2Array()
	for i in range(10):
		var a := (TAU * float(i)) / 10.0 - PI * 0.5
		var rr := r if i % 2 == 0 else r * 0.48
		pts.append(center + Vector2(cos(a) * rr, sin(a) * rr))
	draw_colored_polygon(pts, fill)
	var closed := PackedVector2Array(pts)
	closed.append(pts[0])
	draw_polyline(closed, border, 2.6, true)
