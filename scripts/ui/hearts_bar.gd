class_name HeartsBar
extends Control

## Juicy 3D glossy capsule heart/energy HUD badge ("3/3" or "2/3") with thick 3D lip,
## white top specular shine, and plump glossy 3D vector heart icon.

var max_lives: int = 3
var current_lives: int = 3


func _ready() -> void:
	custom_minimum_size = Vector2(180, 76)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func set_lives(cur: int, max_val: int = 3) -> void:
	max_lives = maxi(1, max_val)
	current_lives = clampi(cur, 0, max_lives)
	queue_redraw()


func _draw() -> void:
	var r := Rect2(Vector2(0, 3), Vector2(size.x, size.y - 6))
	var s := StyleBoxFlat.new()
	s.bg_color = Color("#FFF4F7")
	s.border_color = Color("#D95B7A")
	s.set_border_width_all(4)
	s.border_width_bottom = 8
	s.set_corner_radius_all(34)
	s.shadow_color = Color(0.14, 0.24, 0.42, 0.22)
	s.shadow_size = 8
	s.shadow_offset = Vector2(0, 4)
	s.draw(get_canvas_item(), r)

	# Bright white candy top highlight pill
	var hi := StyleBoxFlat.new()
	hi.bg_color = Color(1, 1, 1, 0.58)
	hi.set_corner_radius_all(20)
	hi.draw(get_canvas_item(), Rect2(r.position + Vector2(16, 5), Vector2(r.size.x - 32, 12.0)))

	var cy := r.position.y + r.size.y * 0.48
	_draw_glossy_heart(Vector2(42.0, cy), 22.0, current_lives > 0)

	var font := CraftUI.get_game_font()
	var txt := "%d/%d" % [current_lives, max_lives]
	var sz := font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 33)
	var col := Color("#8C1D3A") if current_lives > 0 else Color("#9C8890")
	var tp := Vector2(76.0, cy + sz.y * 0.30)
	draw_string(font, tp + Vector2(0, 2), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 33, Color(1, 1, 1, 0.85))
	draw_string(font, tp, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 33, col)


func _draw_glossy_heart(center: Vector2, r: float, alive: bool) -> void:
	var tex := CraftUI.get_tex("res://assets/ui/icon_heart_3d.png")
	if tex != null:
		var d := r * 2.55
		var tint := Color.WHITE if alive else Color(0.65, 0.65, 0.68, 0.65)
		draw_texture_rect(tex, Rect2(center - Vector2(d * 0.5, d * 0.5), Vector2(d, d)), false, tint)
		return
	var pts := PackedVector2Array()
	var steps := 26
	for i in range(steps):
		var t := (TAU * float(i)) / float(steps)
		var x := 16.0 * pow(sin(t), 3.0)
		var y := -(13.0 * cos(t) - 5.0 * cos(2.0 * t) - 2.0 * cos(3.0 * t) - cos(4.0 * t))
		pts.append(center + Vector2(x, y) * (r / 16.0))

	var sh_pts := PackedVector2Array()
	for p in pts:
		sh_pts.append(p + Vector2(0.0, 3.0))
	draw_colored_polygon(sh_pts, Color(0.32, 0.08, 0.14, 0.24))

	var fill_c := Color("#FF3B6B") if alive else Color("#B8A5AC")
	var border_c := Color("#A81238") if alive else Color("#7A686E")
	draw_colored_polygon(pts, fill_c)

	var closed := PackedVector2Array(pts)
	closed.append(pts[0])
	draw_polyline(closed, border_c, 3.0, true)

	if alive:
		# Juicy specular white shine blobs on upper-left lobe
		draw_circle(center + Vector2(-r * 0.38, -r * 0.28), r * 0.24, Color(1.0, 1.0, 1.0, 0.65))
		draw_circle(center + Vector2(-r * 0.12, -r * 0.44), r * 0.10, Color(1.0, 1.0, 1.0, 0.70))
