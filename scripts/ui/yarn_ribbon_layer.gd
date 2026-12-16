class_name YarnRibbonLayer
extends Control

## Realistic multi-ply twisted yarn strand overlay.
## Draws taut cubic-Bezier wool strands with helical fiber twist highlights and
## soft floating wool-fuzz motes streaming from the knitted tapestry into active dock spools!

var _ribbons: Array[Dictionary] = []
var _fuzz_motes: Array[Dictionary] = []
var _time: float = 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_process(true)


func spawn_ribbons(start_global_points: Array, target_global_pos: Vector2, color_info: Dictionary) -> void:
	var base_c := Color.html(String(color_info.get("hex", "#FF9F43")))
	var light_c := Color.html(String(color_info.get("highlight_hex", "#FFCA8C")))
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
		# Tiny cozy wool fuzz mote detaching from the unraveling stitch
		_fuzz_motes.append({
			"pos": start_local,
			"vel": Vector2(randf_range(-28.0, 28.0), randf_range(-18.0, 32.0)),
			"color": light_c,
			"radius": randf_range(3.0, 5.5),
			"life": 0.42,
			"max_life": 0.42
		})
	queue_redraw()


func clear_ribbons() -> void:
	_ribbons.clear()
	_fuzz_motes.clear()
	queue_redraw()


func _process(delta: float) -> void:
	if _ribbons.is_empty() and _fuzz_motes.is_empty():
		return
	_time += delta
	for i in range(_ribbons.size() - 1, -1, -1):
		var r: Dictionary = _ribbons[i]
		r["life"] = float(r["life"]) - delta
		if float(r["life"]) <= 0.0:
			_ribbons.remove_at(i)
		else:
			_ribbons[i] = r

	for i in range(_fuzz_motes.size() - 1, -1, -1):
		var m: Dictionary = _fuzz_motes[i]
		m["life"] = float(m["life"]) - delta
		m["pos"] = Vector2(m["pos"]) + Vector2(m["vel"]) * delta
		if float(m["life"]) <= 0.0:
			_fuzz_motes.remove_at(i)
		else:
			_fuzz_motes[i] = m
	queue_redraw()


func _draw() -> void:
	for r in _ribbons:
		var life := float(r["life"])
		var max_life := float(r["max_life"])
		var progress := 1.0 - clampf(life / max_life, 0.0, 1.0)
		var alpha := clampf(1.0 - maxf(0.0, (progress - 0.62) / 0.38), 0.0, 1.0)

		var p0: Vector2 = r["start"]
		var p3: Vector2 = r["end"]
		var p1 := Vector2(lerpf(p0.x, p3.x, 0.25), p0.y + 42.0)
		var p2 := Vector2(lerpf(p0.x, p3.x, 0.78), p3.y - 46.0)

		var pts := PackedVector2Array()
		var ply_pts := PackedVector2Array()
		var steps := 18
		for i in range(steps + 1):
			var u := float(i) / float(steps)
			var inv := 1.0 - u
			var pos := (
				inv * inv * inv * p0
				+ 3.0 * inv * inv * u * p1
				+ 3.0 * inv * u * u * p2
				+ u * u * u * p3
			)
			var wave := sin(u * 12.0 + _time * 24.0 + float(r["wave_phase"])) * 4.5 * sin(u * PI)
			pos.x += wave
			pts.append(pos)
			# Helical twisted yarn ply offset
			var ply_off := Vector2(cos(u * 26.0 - _time * 28.0) * 2.5, sin(u * 26.0 - _time * 28.0) * 1.5)
			ply_pts.append(pos + ply_off)

		if pts.size() >= 2:
			var dark_c: Color = r["dark"]
			var base_c: Color = r["base"]
			var light_c: Color = r["light"]
			var shadow_c := Color(0.22, 0.14, 0.08, alpha * 0.22)
			dark_c.a = alpha * 0.90
			base_c.a = alpha
			light_c.a = alpha * 0.78

			# Soft cast shadow below the streaming yarn strand
			var shadow_pts := PackedVector2Array()
			for sp in pts:
				shadow_pts.append(sp + Vector2(3.0, 6.0))
			draw_polyline(shadow_pts, shadow_c, 13.0, true)

			# Multi-ply twisted wool body
			draw_polyline(pts, dark_c, 13.5, true)
			draw_polyline(pts, base_c, 10.0, true)
			draw_polyline(ply_pts, light_c, 3.6, true)

	for m in _fuzz_motes:
		var a := clampf(float(m["life"]) / float(m["max_life"]), 0.0, 1.0)
		var c: Color = m["color"]
		c.a = a * 0.65
		draw_circle(Vector2(m["pos"]), float(m["radius"]) * a, c)
