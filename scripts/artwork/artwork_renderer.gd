class_name ArtworkRenderer
extends Control

## High-performance 60 FPS 2D knitted tapestry renderer.
## Pre-bakes plush 3D yarn loop tiles + woven Aida linen into ONE single GPU atlas texture,
## so all 1,600 stitches (40x40) render in a SINGLE batched draw call while keeping smooth
## per-column downward sliding animation, thick wooden dowel, and braided hanging cords.

const WOOD_HIGHLIGHT := Color("#F7E2BC")
const WOOD_LIGHT := Color("#E2B982")
const WOOD_MID := Color("#B88148")
const WOOD_SHADOW := Color("#7D4E24")
const WOOD_OUTLINE := Color("#543114")
const CANVAS_BG := Color("#F6EAD4")
const TILE_PX := 20

var color_palette: Dictionary = {}
var grid: Array = []
var grid_w: int = 0
var grid_h: int = 0
var grayscale_preview: bool = false
var compact_frame: bool = false

var _grid_rect: Rect2 = Rect2()
var _cell_size: float = 16.0
var _col_slide_offset: Array[float] = []

var _atlas_tex: ImageTexture
var _atlas_regions: Dictionary = {} # color_id (or "__linen__") -> Rect2
var _atlas_dirty: bool = true


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_process(false)


func _process(delta: float) -> void:
	var any_sliding := false
	for i in range(_col_slide_offset.size()):
		if absf(_col_slide_offset[i]) > 0.25:
			_col_slide_offset[i] = lerpf(_col_slide_offset[i], 0.0, minf(1.0, delta * 15.0))
			any_sliding = true
		elif _col_slide_offset[i] != 0.0:
			_col_slide_offset[i] = 0.0
			any_sliding = true
	if any_sliding:
		queue_redraw()
	else:
		set_process(false)


func configure(p_color_palette: Dictionary, p_grid: Array) -> void:
	color_palette = p_color_palette.duplicate(true)
	_col_slide_offset.clear()
	_atlas_dirty = true
	update_grid(p_grid)


func update_grid(p_grid: Array) -> void:
	grid = p_grid
	grid_h = grid.size()
	grid_w = grid[0].size() if grid_h > 0 else 0
	if _col_slide_offset.size() != grid_w:
		_col_slide_offset.resize(grid_w)
		for i in range(grid_w):
			_col_slide_offset[i] = 0.0
	queue_redraw()


func notify_columns_slid(pulled_cells: Array) -> void:
	_compute_layout()
	for cell in pulled_cells:
		var c := int(cell.get("col", -1))
		if c >= 0 and c < _col_slide_offset.size():
			_col_slide_offset[c] = maxf(-_cell_size * 2.0, _col_slide_offset[c] - _cell_size)
	set_process(true)
	queue_redraw()


func set_completed_preview(p_color_palette: Dictionary, p_initial_grid: Array = [], p_grayscale: bool = false, p_compact: bool = false) -> void:
	color_palette = p_color_palette.duplicate(true)
	grayscale_preview = p_grayscale
	compact_frame = p_compact
	_atlas_dirty = true
	if not p_initial_grid.is_empty():
		update_grid(p_initial_grid)
	queue_redraw()


func get_cell_global_center(row: int, col: int) -> Vector2:
	_compute_layout()
	var local_pos := _grid_rect.position + Vector2((float(col) + 0.5) * _cell_size, (float(row) + 0.5) * _cell_size)
	return get_global_transform() * local_pos


func _compute_layout() -> void:
	if grid_w <= 0 or grid_h <= 0:
		return
	var pad_x := 8.0 if compact_frame else 58.0
	var pad_top := 8.0 if compact_frame else 44.0
	var pad_bot := 8.0 if compact_frame else 22.0
	var avail_w := maxf(24.0, size.x - pad_x * 2.0)
	var avail_h := maxf(24.0, size.y - pad_top - pad_bot)
	_cell_size = maxf(2.0, floorf(minf(avail_w / float(grid_w), avail_h / float(grid_h))))
	var total_w := _cell_size * float(grid_w)
	var total_h := _cell_size * float(grid_h)
	var start_x := (size.x - total_w) * 0.5
	var start_y := pad_top + (avail_h - total_h) * 0.5
	_grid_rect = Rect2(Vector2(start_x, start_y), Vector2(total_w, total_h))


func _get_palette(color_id: String) -> Dictionary:
	var info: Dictionary = color_palette.get(color_id, {})
	var base := Color.html(String(info.get("hex", "#FF9F43")))
	var light := Color.html(String(info.get("highlight_hex", "#FFCA8C")))
	var dark := Color.html(String(info.get("shadow_hex", "#CC6D14")))
	if grayscale_preview:
		var lum := base.r * 0.299 + base.g * 0.587 + base.b * 0.114
		var g := lerpf(0.35, 0.78, lum)
		base = Color(g, g, g, 0.88)
		light = Color(minf(1.0, g + 0.12), minf(1.0, g + 0.12), minf(1.0, g + 0.12), 0.88)
		dark = Color(maxf(0.15, g - 0.14), maxf(0.15, g - 0.14), maxf(0.15, g - 0.14), 0.88)
	return {
		"base": base,
		"light": light,
		"dark": dark,
		"deep": dark.darkened(0.32),
		"fuzz": light.lightened(0.24)
	}


func _ensure_atlas() -> void:
	if not _atlas_dirty and _atlas_tex != null:
		return
	_atlas_dirty = false
	_atlas_regions.clear()

	var keys: Array[String] = ["__linen__"]
	for cid in color_palette.keys():
		keys.append(String(cid))

	var atlas_w := keys.size() * TILE_PX
	var img := Image.create(atlas_w, TILE_PX, false, Image.FORMAT_RGBA8)

	# Tile 0: Woven Aida linen backing cell
	_bake_linen_tile(img, 0)
	_atlas_regions["__linen__"] = Rect2(0, 0, TILE_PX, TILE_PX)

	# Tiles 1..N: Soft plush 3D rounded yarn loops per color
	for i in range(1, keys.size()):
		var cid := keys[i]
		var pal := _get_palette(cid)
		var ox := i * TILE_PX
		_bake_plush_yarn_tile(img, ox, pal)
		_atlas_regions[cid] = Rect2(ox, 0, TILE_PX, TILE_PX)

	_atlas_tex = ImageTexture.create_from_image(img)


func _bake_linen_tile(img: Image, ox: int) -> void:
	var bg := CANVAS_BG
	var light := Color("#FFF9EE")
	var dark := Color("#E2D0B3")
	var hole := Color("#C9B290")
	for y in range(TILE_PX):
		for x in range(TILE_PX):
			var c := bg
			if y == 9 or y == 10:
				c = light
			elif x == 9 or x == 10:
				c = dark
			if (x <= 2 and y <= 2) or (x >= TILE_PX - 2 and y >= TILE_PX - 2):
				c = hole
			img.set_pixel(ox + x, y, c)


func _bake_plush_yarn_tile(img: Image, ox: int, pal: Dictionary) -> void:
	var deep: Color = pal["deep"]
	var dark: Color = pal["dark"]
	var base: Color = pal["base"]
	var light: Color = pal["light"]
	var fuzz: Color = pal["fuzz"]

	var inv := 1.0 / float(TILE_PX)
	# Twin plump rounded 3D yarn lobes + lower rounded knit tuck
	var l_c := Vector2(0.30, 0.36)
	var r_c := Vector2(0.70, 0.36)
	var b_c := Vector2(0.50, 0.72)

	for y in range(TILE_PX):
		var ny := (float(y) + 0.5) * inv
		for x in range(TILE_PX):
			var nx := (float(x) + 0.5) * inv
			var p := Vector2(nx, ny)
			var dl := p.distance_to(l_c) / 0.33
			var dr := p.distance_to(r_c) / 0.33
			var db := p.distance_to(b_c) / 0.28
			var d := minf(minf(dl, dr), db)

			var col := deep
			if d < 1.0:
				# Smooth 3D spherical lighting across the plump yarn loop
				var shade := 1.0 - d * d
				if shade > 0.62:
					col = base.lerp(light, clampf((shade - 0.62) / 0.38, 0.0, 1.0))
				elif shade > 0.24:
					col = dark.lerp(base, (shade - 0.24) / 0.38)
				else:
					col = deep.lerp(dark, shade / 0.24)
				# Extra upper-left soft wool specular catchlight on each lobe
				if p.distance_to(l_c + Vector2(-0.07, -0.09)) < 0.13:
					col = col.lerp(fuzz, 0.55)
				elif p.distance_to(r_c + Vector2(-0.05, -0.09)) < 0.11:
					col = col.lerp(fuzz, 0.42)
				# Subtle center stitch crease between left & right yarn puffs
				if absf(nx - 0.50) < 0.055 and ny < 0.58:
					col = col.lerp(deep, 0.45)
			img.set_pixel(ox + x, y, col)


func _draw() -> void:
	if grid_w <= 0 or grid_h <= 0:
		return
	_compute_layout()
	_ensure_atlas()

	var hem := 0.0 if compact_frame else 16.0
	var canvas_rect := Rect2(
		_grid_rect.position - Vector2(hem, hem * 0.75),
		_grid_rect.size + Vector2(hem * 2.0, hem * 1.5)
	)

	# Soft drop shadow beneath hanging fabric canvas
	draw_rect(Rect2(canvas_rect.position + Vector2(6.0, 9.0), canvas_rect.size), Color(0.30, 0.20, 0.10, 0.15), true)

	# Cream woven linen canvas backing with stitched outer hem
	draw_rect(canvas_rect, CANVAS_BG, true)
	if not compact_frame:
		draw_rect(canvas_rect, Color("#C4A982"), false, 2.8)
		CraftUI.draw_dashed_rounded_rect(self, Rect2(canvas_rect.position + Vector2(6, 6), canvas_rect.size - Vector2(12, 12)), 6.0, Color("#B8986E"), 1.9)

	# Single-atlas batched draw for ALL 1,600 stitches + empty woven linen cells!
	var linen_reg: Rect2 = _atlas_regions["__linen__"]
	var cs_vec := Vector2(_cell_size, _cell_size)
	var min_y := _grid_rect.position.y
	var max_y := _grid_rect.end.y

	for r in range(grid_h):
		var row_arr: Array = grid[r]
		var base_y := _grid_rect.position.y + float(r) * _cell_size
		for c in range(grid_w):
			var cid := String(row_arr[c])
			var x := _grid_rect.position.x + float(c) * _cell_size
			if cid.is_empty():
				draw_texture_rect_region(_atlas_tex, Rect2(Vector2(x, base_y), cs_vec), linen_reg)
			else:
				var slide_y := _col_slide_offset[c] if c < _col_slide_offset.size() else 0.0
				var y := base_y + slide_y
				if y + _cell_size < min_y or y > max_y:
					continue
				var reg: Rect2 = _atlas_regions.get(cid, linen_reg)
				draw_texture_rect_region(_atlas_tex, Rect2(Vector2(x, y), cs_vec), reg)

	# Subtle top shadow cast by the wooden hanging dowel
	draw_rect(Rect2(canvas_rect.position, Vector2(canvas_rect.size.x, 8.0)), Color(0.28, 0.18, 0.08, 0.14), true)

	if not compact_frame:
		_draw_wooden_dowel_and_cords(canvas_rect)


func _draw_wooden_dowel_and_cords(canvas_rect: Rect2) -> void:
	var rod_h := 26.0
	var overhang := 46.0
	var rod_x := canvas_rect.position.x - overhang
	var rod_w := canvas_rect.size.x + overhang * 2.0
	var rod_y := canvas_rect.position.y - rod_h - 8.0
	var rod_rect := Rect2(Vector2(rod_x, rod_y), Vector2(rod_w, rod_h))

	for side: float in [-1.0, 1.0]:
		var cord_x := (rod_x + 22.0) if side < 0.0 else (rod_rect.end.x - 22.0)
		var cord_top := rod_y + rod_h - 4.0
		var cord_len := minf(148.0, canvas_rect.size.y * 0.42)
		var sway := side * 12.0
		var pts := PackedVector2Array()
		for i in range(8):
			var t := float(i) / 7.0
			pts.append(Vector2(cord_x + sin(t * PI * 1.4) * sway * 0.45 + side * t * 6.0, cord_top + t * cord_len))
		draw_polyline(pts, Color("#7A522E"), 7.0, true)
		draw_polyline(pts, Color("#D6B180"), 4.2, true)
		var tip := pts[pts.size() - 1]
		draw_circle(tip, 5.5, Color("#8F5D32"))
		for j in range(-2, 3):
			draw_line(tip + Vector2(0, 3), tip + Vector2(float(j) * 3.8, 22.0), Color("#C99E67"), 2.6, true)

	draw_rect(Rect2(rod_rect.position + Vector2(3, 6), rod_rect.size), Color(0.24, 0.14, 0.06, 0.22), true)
	var dowel_s := StyleBoxFlat.new()
	dowel_s.bg_color = WOOD_MID
	dowel_s.border_color = WOOD_OUTLINE
	dowel_s.set_border_width_all(3)
	dowel_s.set_corner_radius_all(12)
	dowel_s.draw(get_canvas_item(), rod_rect)

	draw_rect(Rect2(rod_rect.position + Vector2(8, 3), Vector2(rod_rect.size.x - 16, 7.0)), WOOD_LIGHT, true)
	draw_rect(Rect2(rod_rect.position + Vector2(12, 4), Vector2(rod_rect.size.x - 24, 3.0)), WOOD_HIGHLIGHT, true)
	draw_rect(Rect2(rod_rect.position + Vector2(8, rod_h - 7.0), Vector2(rod_rect.size.x - 16, 5.0)), WOOD_SHADOW, true)
	CraftUI.draw_wood_grain(self, Rect2(rod_rect.position + Vector2(14, 6), Vector2(rod_rect.size.x - 28, rod_h - 12)), Color(0.38, 0.21, 0.09, 0.26), Color(1.0, 0.90, 0.72, 0.20))

	for kx: float in [rod_rect.position.x - 2.0, rod_rect.end.x + 2.0]:
		var kc := Vector2(kx, rod_y + rod_h * 0.5)
		draw_circle(kc + Vector2(2, 4), 16.0, Color(0.24, 0.14, 0.06, 0.22))
		draw_circle(kc, 16.0, WOOD_MID)
		draw_circle(kc + Vector2(-4.0, -4.0), 7.0, WOOD_HIGHLIGHT)
		draw_arc(kc, 16.0, 0.0, TAU, 20, WOOD_OUTLINE, 2.8, true)

	for gx: float in [canvas_rect.position.x + 30.0, canvas_rect.end.x - 30.0]:
		var grommet := Vector2(gx, canvas_rect.position.y + 18.0)
		draw_line(Vector2(gx - 4.0, rod_y - 2.0), grommet + Vector2(-2.0, -4.0), Color("#7A522E"), 7.5, true)
		draw_line(Vector2(gx - 4.0, rod_y - 2.0), grommet + Vector2(-2.0, -4.0), Color("#DEC092"), 4.0, true)
		draw_line(Vector2(gx + 4.0, rod_y - 2.0), grommet + Vector2(2.0, -4.0), Color("#7A522E"), 7.5, true)
		draw_line(Vector2(gx + 4.0, rod_y - 2.0), grommet + Vector2(2.0, -4.0), Color("#DEC092"), 4.0, true)
		draw_circle(grommet, 9.5, Color("#8D96A0"))
		draw_arc(grommet, 9.5, 0.0, TAU, 16, Color("#4A525A"), 2.2, true)
		draw_circle(grommet, 4.5, Color("#5D422A"))
