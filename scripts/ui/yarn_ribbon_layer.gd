class_name YarnRibbonLayer
extends Control

## Glowing, stretchy, juicy yarn strand & sparkle/confetti particle overlay.
## Draws luminous elastic Bezier yarn ribbons with soft neon glow halos and
## celebratory sparkle/confetti bursts at unraveled stitches & completed spools!

var _ribbons: Array[Dictionary] = []
var _sparkles: Array[Dictionary] = []
var _time: float = 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_process(false)


func spawn_ribbons(start_global_points: Array, target_global_pos: Vector2, color_info: Dictionary) -> void:
	var base_c := Color.html(String(color_info.get("hex", "#FF9F43")))
	var light_c := Color.html(String(color_info.get("highlight_hex", "#FFCA8C"))).lightened(0.22)
	var dark_c := Color.html(String(color_info.get("shadow_hex", "#CC6D14")))
	var inv_xform := get_global_transform().affine_inverse()
	var end_local := inv_xform * target_global_pos

	for pt in start_global_points:
		var start_local := inv_xform * Vector2(pt)
		_ribbons.append({
			"start": start_local,
			"end": end_local,
			"base": base_c,
			"light": light_c,
			"dark": dark_c,
			"life": 0.36,
			"max_life": 0.36,
			"wave_phase": randf_range(0.0, TAU)
		})
		# Bright sparkling star/confetti burst detaching from each unraveled stitch!
		for k in range(2):
			_sparkles.append({
				"pos": start_local,
				"vel": Vector2(randf_range(-65.0, 65.0), randf_range(-70.0, 25.0)),
				"color": Color("#FFF078") if k == 0 else light_c,
				"radius": randf_range(5.5, 9.5),
				"rot": randf_range(0.0, TAU),
				"life": 0.48,
				"max_life": 0.48
			})
	set_process(true)
	queue_redraw()


func spawn_confetti_burst(global_pos: Vector2, color_info: Dictionary) -> void:
	## Celebratory mini confetti & golden sparkle burst when a spool completes!
	var inv_xform := get_global_transform().affine_inverse()
	var origin := inv_xform * global_pos
	var base_c := Color.html(String(color_info.get("hex", "#FF9F43")))
	var palette := [base_c, Color("#FFE047"), Color("#FF5E99"), Color("#3BE0FF"), Color.WHITE]
	for i in range(14):
		var a := (TAU * float(i)) / 14.0 + randf_range(-0.2, 0.2)
		var spd := randf_range(90.0, 210.0)
		_sparkles.append({
			"pos": origin,
			"vel": Vector2(cos(a), sin(a)) * spd,
			"color": palette[i % palette.size()],
			"radius": randf_range(7.0, 12.0),
			"rot": randf_range(0.0, TAU),
			"life": 0.62,
			"max_life": 0.62
		})
	set_process(true)
	queue_redraw()


func clear_ribbons() -> void:
	_ribbons.clear()
	_sparkles.clear()
	set_process(false)
	queue_redraw()


func _process(delta: float) -> void:
	if _ribbons.is_empty() and _sparkles.is_empty():
		set_process(false)
		return
	_time += delta
	for i in range(_ribbons.size() - 1, -1, -1):
		var r: Dictionary = _ribbons[i]
		r["life"] = float(r["life"]) - delta
		if float(r["life"]) <= 0.0:
			_ribbons.remove_at(i)
		else:
			_ribbons[i] = r

	for i in range(_sparkles.size() - 1, -1, -1):
		var m: Dictionary = _sparkles[i]
		m["life"] = float(m["life"]) - delta
		m["vel"] = Vector2(m["vel"]) + Vector2(0.0, 190.0) * delta
		m["pos"] = Vector2(m["pos"]) + Vector2(m["vel"]) * delta
		if float(m["life"]) <= 0.0:
			_sparkles.remove_at(i)
		else:
			_sparkles[i] = m
	queue_redraw()


func _draw() -> void:
	for r in _ribbons:
		var life := float(r["life"])
		var max_life := float(r["max_life"])
		var progress := 1.0 - clampf(life / max_life, 0.0, 1.0)
		var alpha := clampf(1.0 - maxf(0.0, (progress - 0.60) / 0.40), 0.0, 1.0)

		var p0: Vector2 = r["start"]
		var p3: Vector2 = r["end"]
		var p1 := Vector2(lerpf(p0.x, p3.x, 0.25), p0.y + 44.0)
		var p2 := Vector2(lerpf(p0.x, p3.x, 0.78), p3.y - 48.0)

		var pts := PackedVector2Array()
		var steps := 16
		for i in range(steps + 1):
			var u := float(i) / float(steps)
			var inv := 1.0 - u
			var pos := (
				inv * inv * inv * p0
				+ 3.0 * inv * inv * u * p1
				+ 3.0 * inv * u * u * p2
				+ u * u * u * p3
			)
			var wave := sin(u * 13.0 + _time * 26.0 + float(r["wave_phase"])) * 6.0 * sin(u * PI)
			pos.x += wave
			pts.append(pos)

		if pts.size() >= 2:
			var dark_c: Color = r["dark"]
			var base_c: Color = r["base"]
			var light_c: Color = r["light"]
			var glow_c := light_c
			glow_c.a = alpha * 0.34
			dark_c.a = alpha * 0.92
			base_c.a = alpha
			var shine_c := Color(1.0, 1.0, 1.0, alpha * 0.78)

			# Luminous glowing outer aura + glossy elastic yarn strand!
			draw_polyline(pts, glow_c, 20.0, true)
			draw_polyline(pts, dark_c, 13.5, true)
			draw_polyline(pts, base_c, 9.8, true)
			draw_polyline(pts, shine_c, 3.2, true)

	for m in _sparkles:
		var t := clampf(float(m["life"]) / float(m["max_life"]), 0.0, 1.0)
		var c: Color = m["color"]
		c.a = t
		var p := Vector2(m["pos"])
		var rr := float(m["radius"]) * (0.4 + 0.6 * t)
		# Crisp 4-point toy sparkle star
		draw_colored_polygon(PackedVector2Array([
			p + Vector2(0, -rr), p + Vector2(rr * 0.28, -rr * 0.28),
			p + Vector2(rr, 0), p + Vector2(rr * 0.28, rr * 0.28),
			p + Vector2(0, rr), p + Vector2(-rr * 0.28, rr * 0.28),
			p + Vector2(-rr, 0), p + Vector2(-rr * 0.28, -rr * 0.28)
		]), c)
