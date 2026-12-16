class_name HeartsBar
extends Control

## Stitched cream pill-shaped energy/life badge ("3/3" or "2/3") with a plush
## stitched vector heart icon, matching the Coin badge in the craft top bar.

var max_lives: int = 3
var current_lives: int = 3


func _ready() -> void:
	custom_minimum_size = Vector2(176, 74)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func set_lives(cur: int, max_val: int = 3) -> void:
	max_lives = maxi(1, max_val)
	current_lives = clampi(cur, 0, max_lives)
	queue_redraw()


func _draw() -> void:
	var r := Rect2(Vector2(0, 3), Vector2(size.x, size.y - 6))
	var s := StyleBoxFlat.new()
	s.bg_color = Color("#FCF4E4")
	s.border_color = Color("#C9B08E")
	s.set_border_width_all(3)
	s.border_width_bottom = 5
	s.set_corner_radius_all(32)
	s.shadow_color = Color(0.28, 0.18, 0.08, 0.18)
	s.shadow_size = 7
	s.shadow_offset = Vector2(0, 3)
	s.draw(get_canvas_item(), r)
	CraftUI.draw_dashed_rounded_rect(self, Rect2(r.position + Vector2(6, 6), r.size - Vector2(12, 14)), 26.0, Color("#BA9E7B"), 1.9)

	var cy := r.position.y + r.size.y * 0.49
	_draw_plush_heart(Vector2(40.0, cy), 21.0, current_lives > 0)

	var font := ThemeDB.fallback_font
	var txt := "%d/%d" % [current_lives, max_lives]
	var sz := font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 33)
	var col := Color("#523118") if current_lives > 0 else Color("#A63A48")
	draw_string(font, Vector2(74.0, cy + sz.y * 0.30), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 33, col)


func _draw_plush_heart(center: Vector2, r: float, alive: bool) -> void:
	var pts := PackedVector2Array()
	var steps := 26
	for i in range(steps):
		var t := (TAU * float(i)) / float(steps)
		var x := 16.0 * pow(sin(t), 3.0)
		var y := -(13.0 * cos(t) - 5.0 * cos(2.0 * t) - 2.0 * cos(3.0 * t) - cos(4.0 * t))
		pts.append(center + Vector2(x, y) * (r / 16.0))

	var sh_pts := PackedVector2Array()
	for p in pts:
		sh_pts.append(p + Vector2(0.0, 2.5))
	draw_colored_polygon(sh_pts, Color(0.24, 0.10, 0.08, 0.22))

	var fill_c := Color("#EA4C66") if alive else Color("#B8A594")
	var border_c := Color("#9E1C36") if alive else Color("#7A6858")
	draw_colored_polygon(pts, fill_c)

	var closed := PackedVector2Array(pts)
	closed.append(pts[0])
	draw_polyline(closed, border_c, 2.8, true)

	if alive:
		# Glossy plush highlight & subtle stitched dash accents inside heart
		draw_circle(center + Vector2(-r * 0.36, -r * 0.26), r * 0.22, Color(1.0, 1.0, 1.0, 0.45))
		draw_line(center + Vector2(r * 0.22, -r * 0.16), center + Vector2(r * 0.38, 0.02), Color(1, 0.88, 0.90, 0.65), 1.8, true)
		draw_line(center + Vector2(r * 0.16, r * 0.22), center + Vector2(r * 0.02, r * 0.38), Color(1, 0.88, 0.90, 0.65), 1.8, true)
