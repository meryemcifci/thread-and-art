class_name ArtworkRenderer
extends Control

## High-performance 60 FPS Juicy 3D Toy-Like Knitted Tapestry Renderer.
## Pre-bakes plump, beveled 3D yarn-bead cushions + recessed grid sockets into ONE
## single GPU atlas texture, framed inside a thick glossy 3D rounded toy wood frame
## with bright white specular highlights and soft drop shadow.

const WOOD_HIGHLIGHT := Color("#FFF3D6")
const WOOD_LIGHT := Color("#F7BA68")
const WOOD_MID := Color("#E08E38")
const WOOD_SHADOW := Color("#9E5314")
const WOOD_OUTLINE := Color("#6E3306")
const CANVAS_BG := Color("#F2F8FF")
const TILE_PX := 24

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
var _atlas_regions: Dictionary = {}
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
	var pad_x := 8.0 if compact_frame else 36.0
	var pad_top := 8.0 if compact_frame else 28.0
	var pad_bot := 8.0 if compact_frame else 24.0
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
		var g := lerpf(0.38, 0.80, lum)
		base = Color(g, g, g, 0.88)
		light = Color(minf(1.0, g + 0.14), minf(1.0, g + 0.14), minf(1.0, g + 0.14), 0.88)
		dark = Color(maxf(0.18, g - 0.14), maxf(0.18, g - 0.14), maxf(0.18, g - 0.14), 0.88)
	return {
		"base": base,
		"light": light.lightened(0.18),
		"dark": dark,
		"deep": dark.darkened(0.32),
		"spec": Color.WHITE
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

	_bake_socket_tile(img, 0)
	_atlas_regions["__linen__"] = Rect2(0, 0, TILE_PX, TILE_PX)

	for i in range(1, keys.size()):
		var cid := keys[i]
		var pal := _get_palette(cid)
		var ox := i * TILE_PX
		_bake_beveled_3d_bead_tile(img, ox, pal)
		_atlas_regions[cid] = Rect2(ox, 0, TILE_PX, TILE_PX)

	_atlas_tex = ImageTexture.create_from_image(img)


func _bake_socket_tile(img: Image, ox: int) -> void:
	## Soft recessed pastel canvas socket shown where stitches have been unraveled.
	var bg := Color("#EAF4FF")
	var edge := Color("#D3E6FA")
	var dot := Color("#C2DAF5")
	for y in range(TILE_PX):
		for x in range(TILE_PX):
			var c := bg
			if x == 0 or y == 0:
				c = edge
			elif absf(float(x) - 11.5) < 2.2 and absf(float(y) - 11.5) < 2.2:
				c = dot
			img.set_pixel(ox + x, y, c)


func _bake_beveled_3d_bead_tile(img: Image, ox: int, pal: Dictionary) -> void:
	## Plump beveled 3D toy yarn/bead cushion with inner top-left glossy highlight
	## and warm bottom-right 3D drop shadow!
	var deep: Color = pal["deep"]
	var dark: Color = pal["dark"]
	var base: Color = pal["base"]
	var light: Color = pal["light"]
	var spec: Color = pal["spec"]

	var inv := 1.0 / float(TILE_PX)
	for y in range(TILE_PX):
		var ny := (float(y) + 0.5) * inv
		for x in range(TILE_PX):
			var nx := (float(x) + 0.5) * inv
			# Rounded squircle distance from center (0.5, 0.5)
			var dx := absf(nx - 0.5) * 2.0
			var dy := absf(ny - 0.5) * 2.0
			var sq_d := pow(pow(dx, 3.4) + pow(dy, 3.4), 1.0 / 3.4)

			var col := deep
			if sq_d < 0.96:
				# 3D directional dome shading (light from top-left)
				var dome := clampf(1.0 - sq_d * sq_d * 0.72, 0.0, 1.0)
				var dir_light := clampf((1.0 - nx) * 0.55 + (1.0 - ny) * 0.65, 0.0, 1.0)
				var lum := dome * 0.58 + dir_light * 0.42
				if lum > 0.68:
					col = base.lerp(light, clampf((lum - 0.68) / 0.32, 0.0, 1.0))
				elif lum > 0.34:
					col = dark.lerp(base, (lum - 0.34) / 0.34)
				else:
					col = deep.lerp(dark, lum / 0.34)

				# Subtle woven knit diagonal V-groove in center for yarn identity
				var v_dist := absf((ny - 0.24) - absf(nx - 0.5) * 1.15)
				if v_dist < 0.08 and sq_d < 0.76:
					col = col.lerp(dark, 0.24)

				# Crisp glossy white toy specular highlight in upper-left corner!
				var hl_d := Vector2(nx - 0.30, ny - 0.27).length()
				if hl_d < 0.16:
					var st := clampf(1.0 - hl_d / 0.16, 0.0, 1.0)
					col = col.lerp(spec, st * 0.68)

				# Bottom-right inner bevel rim shadow
				if sq_d > 0.80 and (nx > 0.45 or ny > 0.45):
					col = col.lerp(deep, 0.42)
			img.set_pixel(ox + x, y, col)


func _draw() -> void:
	if grid_w <= 0 or grid_h <= 0:
		return
	_compute_layout()
	_ensure_atlas()

	var pad := 0.0 if compact_frame else 20.0
	var frame_rect := Rect2(
		_grid_rect.position - Vector2(pad, pad),
		_grid_rect.size + Vector2(pad * 2.0, pad * 2.0)
	)

	if not compact_frame:
		_draw_glossy_3d_toy_frame(frame_rect)
	else:
		draw_rect(_grid_rect, CANVAS_BG, true)

	# Single-atlas batched draw for ALL 1,600 plump 3D beveled stitches!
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

	# Crisp inner recessed shadow along top of artwork cavity
	if not compact_frame:
		draw_rect(Rect2(_grid_rect.position, Vector2(_grid_rect.size.x, 6.0)), Color(0.18, 0.24, 0.36, 0.16), true)
		draw_rect(_grid_rect, Color("#9E5314"), false, 3.0)


func _draw_glossy_3d_toy_frame(frame_rect: Rect2) -> void:
	## Thick, glossy, rounded-corner 3D toy wood/caramel frame with specular white highlights
	## and soft bottom drop shadow.
	var outer := StyleBoxFlat.new()
	outer.bg_color = WOOD_MID
	outer.border_color = WOOD_OUTLINE
	outer.set_border_width_all(4)
	outer.border_width_bottom = 12
	outer.set_corner_radius_all(32)
	outer.shadow_color = Color(0.12, 0.22, 0.40, 0.28)
	outer.shadow_size = 16
	outer.shadow_offset = Vector2(0, 8)
	outer.draw(get_canvas_item(), frame_rect)

	# Inner bright caramel bevel band
	var bevel := StyleBoxFlat.new()
	bevel.bg_color = WOOD_LIGHT
	bevel.set_corner_radius_all(26)
	bevel.draw(get_canvas_item(), Rect2(frame_rect.position + Vector2(6, 5), frame_rect.size - Vector2(12, 18)))

	# Glossy white specular highlight streak along top edge & left edge
	var top_shine := StyleBoxFlat.new()
	top_shine.bg_color = Color(1.0, 0.98, 0.92, 0.58)
	top_shine.set_corner_radius_all(10)
	top_shine.draw(get_canvas_item(), Rect2(frame_rect.position + Vector2(24, 7), Vector2(frame_rect.size.x - 48, 7.0)))
	draw_rect(Rect2(frame_rect.position + Vector2(8, 28), Vector2(5.0, frame_rect.size.y - 68)), Color(1.0, 0.97, 0.90, 0.36), true)

	# Recessed pastel canvas well behind the knitted grid
	draw_rect(_grid_rect, CANVAS_BG, true)
