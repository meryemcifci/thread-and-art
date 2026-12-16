class_name LevelPillBar
extends Control

## Stitched leather/wood level plaque ("Seviye 1 (Orta)") with golden star crest
## and a clean stitched cream progress sub-card ("340 / 1600") tucked underneath.

var level_text: String = "Seviye 1 (Orta)"
var progress: float = 0.0
var unraveled_count: int = 0
var total_count: int = 1600
var _visual_progress: float = 0.0


func _ready() -> void:
	custom_minimum_size = Vector2(460, 138)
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

	# Lower tucked stitched cream progress sub-card ("340 / 1600" + star progress bar)
	var sub_w := minf(w - 52.0, 376.0)
	var sub_rect := Rect2(Vector2((w - sub_w) * 0.5, 68.0), Vector2(sub_w, 66.0))
	var sub_s := StyleBoxFlat.new()
	sub_s.bg_color = Color("#FCF4E4")
	sub_s.border_color = Color("#C9B08E")
	sub_s.set_border_width_all(3)
	sub_s.border_width_bottom = 5
	sub_s.set_corner_radius_all(18)
	sub_s.shadow_color = Color(0.25, 0.15, 0.06, 0.18)
	sub_s.shadow_size = 6
	sub_s.shadow_offset = Vector2(0, 3)
	sub_s.draw(get_canvas_item(), sub_rect)
	CraftUI.draw_dashed_rounded_rect(self, Rect2(sub_rect.position + Vector2(6, 5), sub_rect.size - Vector2(12, 12)), 12.0, Color("#BA9E7B"), 1.8)

	var font := ThemeDB.fallback_font
	var cnt_txt := "%d / %d" % [unraveled_count, total_count]
	var cnt_sz := font.get_string_size(cnt_txt, HORIZONTAL_ALIGNMENT_CENTER, -1, 22)
	draw_string(font, Vector2((w - cnt_sz.x) * 0.5, sub_rect.position.y + 30.0), cnt_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color("#57361C"))

	# Clean recessed progress track inside sub-card
	var track_r := Rect2(Vector2(sub_rect.position.x + 42.0, sub_rect.position.y + 39.0), Vector2(sub_rect.size.x - 62.0, 14.0))
	var track_s := StyleBoxFlat.new()
	track_s.bg_color = Color("#E6D4B8")
	track_s.border_color = Color("#C4A982")
	track_s.set_border_width_all(2)
	track_s.set_corner_radius_all(7)
	track_s.draw(get_canvas_item(), track_r)

	var fill_w := track_r.size.x * clampf(_visual_progress, 0.0, 1.0)
	if fill_w > 3.0:
		var fill_s := StyleBoxFlat.new()
		fill_s.bg_color = Color("#F5C344")
		fill_s.set_corner_radius_all(6)
		fill_s.draw(get_canvas_item(), Rect2(track_r.position + Vector2(1, 1), Vector2(maxf(12.0, fill_w - 2.0), track_r.size.y - 2.0)))
		draw_rect(Rect2(track_r.position + Vector2(4, 2), Vector2(maxf(6.0, fill_w - 8.0), 3.0)), Color(1, 1, 1, 0.45), true)

	_draw_star(Vector2(sub_rect.position.x + 34.0, track_r.position.y + 7.0), 15.0, Color("#F8C944"), Color("#A66E12"))

	# Upper stitched leather/wood plaque ("Seviye 1 (Orta)")
	var plaque_w := minf(w - 10.0, 444.0)
	var plaque_r := Rect2(Vector2((w - plaque_w) * 0.5, 16.0), Vector2(plaque_w, 56.0))
	var pl_s := StyleBoxFlat.new()
	pl_s.bg_color = Color("#9F6434")
	pl_s.border_color = Color("#613615")
	pl_s.set_border_width_all(3)
	pl_s.border_width_bottom = 6
	pl_s.set_corner_radius_all(24)
	pl_s.shadow_color = Color(0.22, 0.12, 0.05, 0.26)
	pl_s.shadow_size = 8
	pl_s.shadow_offset = Vector2(0, 4)
	pl_s.draw(get_canvas_item(), plaque_r)

	# Warm leather/wood grain & beveled upper highlight
	CraftUI.draw_wood_grain(self, Rect2(plaque_r.position + Vector2(18, 10), plaque_r.size - Vector2(36, 20)), Color(0.38, 0.20, 0.08, 0.22), Color(1.0, 0.88, 0.70, 0.18))
	draw_rect(Rect2(plaque_r.position + Vector2(22, 4), Vector2(plaque_r.size.x - 44, 4.0)), Color(1.0, 0.90, 0.75, 0.28), true)
	CraftUI.draw_dashed_rounded_rect(self, Rect2(plaque_r.position + Vector2(8, 7), plaque_r.size - Vector2(16, 17)), 16.0, Color("#ECD0A6"), 2.1)

	# Small decorative brass rivets on left & right of leather/wood plaque
	for rx: float in [plaque_r.position.x + 22.0, plaque_r.end.x - 22.0]:
		var rc := Vector2(rx, plaque_r.position.y + 27.0)
		draw_circle(rc, 4.5, Color("#613615"))
		draw_circle(rc + Vector2(-0.8, -0.8), 3.0, Color("#E8C48A"))

	# Top perched golden star crest
	_draw_star(Vector2(w * 0.5, 16.0), 17.5, Color("#FFD647"), Color("#8F5710"))

	# Crisp bold white outlined level title
	var fsize := 29
	var sz := font.get_string_size(level_text, HORIZONTAL_ALIGNMENT_CENTER, -1, fsize)
	var pos := Vector2((w - sz.x) * 0.5, plaque_r.position.y + 39.0)
	for off in [Vector2(-2, 0), Vector2(2, 0), Vector2(0, -2), Vector2(0, 2)]:
		draw_string(font, pos + off, level_text, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize, Color("#4A2610"))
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
	draw_polyline(closed, border, 2.4, true)
