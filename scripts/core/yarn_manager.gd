class_name YarnManager
extends RefCounted

## Manages the multi-column spool queue board (Yarn Sort Craze style).
## Only the front spool (index 0) in each column is raised & unlocked; taking it
## shifts the column forward to unlock the next spool behind it.

signal spools_changed(columns: Array)

var color_palette: Dictionary = {}
var spool_columns: Array = []


func setup(level_data: Dictionary) -> void:
	color_palette = level_data.get("colors", {}).duplicate(true)
	spool_columns.clear()
	var raw_cols: Array = level_data.get("spool_columns", [])
	for col_idx in range(raw_cols.size()):
		var col_arr: Array = []
		var raw_col: Array = raw_cols[col_idx]
		for row_idx in range(raw_col.size()):
			var raw: Dictionary = raw_col[row_idx]
			var qty := maxi(1, int(raw.get("quantity", 1)))
			col_arr.append({
				"id": String(raw.get("id", "spool_%d_%d" % [col_idx, row_idx])),
				"color": String(raw.get("color", "")),
				"total": qty,
				"remaining": qty,
				"col": col_idx
			})
		spool_columns.append(col_arr)
	spools_changed.emit(get_columns_snapshot())


func get_columns_snapshot() -> Array:
	var copy: Array = []
	for col_idx in range(spool_columns.size()):
		var col_copy: Array = []
		var col: Array = spool_columns[col_idx]
		for row_idx in range(col.size()):
			var item: Dictionary = col[row_idx].duplicate(true)
			item["unlocked"] = (row_idx == 0)
			item["row"] = row_idx
			col_copy.append(item)
		copy.append(col_copy)
	return copy


func is_spool_unlocked(spool_id: String) -> bool:
	for col in spool_columns:
		if not col.is_empty() and String(col[0]["id"]) == spool_id:
			return true
	return false


func find_spool(spool_id: String) -> Dictionary:
	for col_idx in range(spool_columns.size()):
		var col: Array = spool_columns[col_idx]
		for row_idx in range(col.size()):
			if String(col[row_idx]["id"]) == spool_id:
				var item: Dictionary = col[row_idx].duplicate(true)
				item["unlocked"] = (row_idx == 0)
				item["col"] = col_idx
				item["row"] = row_idx
				return item
	return {}


func pop_front_spool(spool_id: String) -> Dictionary:
	for col_idx in range(spool_columns.size()):
		var col: Array = spool_columns[col_idx]
		if not col.is_empty() and String(col[0]["id"]) == spool_id:
			var spool: Dictionary = col.pop_front()
			spool_columns[col_idx] = col
			spools_changed.emit(get_columns_snapshot())
			return spool.duplicate(true)
	return {}


func return_spool_to_front(spool: Dictionary) -> void:
	var col_idx := clampi(int(spool.get("col", 0)), 0, maxi(0, spool_columns.size() - 1))
	if spool_columns.is_empty():
		spool_columns.append([])
		col_idx = 0
	var col: Array = spool_columns[col_idx]
	col.push_front(spool.duplicate(true))
	spool_columns[col_idx] = col
	spools_changed.emit(get_columns_snapshot())


func get_front_spools() -> Array[Dictionary]:
	var fronts: Array[Dictionary] = []
	for col in spool_columns:
		if not col.is_empty():
			fronts.append(col[0].duplicate(true))
	return fronts


func shuffle_spools(preferred_colors: Array[String] = []) -> bool:
	## Shuffles all remaining spools across columns, prioritizing exposed colors near the front!
	var pool: Array[Dictionary] = []
	for col in spool_columns:
		for sp in col:
			pool.append(sp.duplicate(true))
	if pool.size() <= 1:
		return false

	pool.shuffle()
	if not preferred_colors.is_empty():
		var priority: Array[Dictionary] = []
		var rest: Array[Dictionary] = []
		for sp in pool:
			if preferred_colors.has(String(sp["color"])):
				priority.append(sp)
			else:
				rest.append(sp)
		pool = priority + rest

	var col_count := maxi(1, spool_columns.size())
	for c in range(col_count):
		spool_columns[c] = []
	for i in range(pool.size()):
		var ci := i % col_count
		var sp: Dictionary = pool[i]
		sp["col"] = ci
		spool_columns[ci].append(sp)

	spools_changed.emit(get_columns_snapshot())
	return true


func pop_matching_any_row(preferred_colors: Array[String]) -> Dictionary:
	## Booster helper: finds and pops a spool matching any preferred color (even from back rows).
	for col_idx in range(spool_columns.size()):
		var col: Array = spool_columns[col_idx]
		for row_idx in range(col.size()):
			if preferred_colors.has(String(col[row_idx]["color"])):
				var sp: Dictionary = col[row_idx].duplicate(true)
				col.remove_at(row_idx)
				spool_columns[col_idx] = col
				spools_changed.emit(get_columns_snapshot())
				return sp
	return {}


func get_total_remaining_in_tray() -> int:
	var total := 0
	for col in spool_columns:
		for sp in col:
			total += int(sp["remaining"])
	return total


func is_tray_empty() -> bool:
	for col in spool_columns:
		if not col.is_empty():
			return false
	return true


func get_color_info(color_id: String) -> Dictionary:
	return color_palette.get(color_id, {
		"name": color_id.capitalize(),
		"hex": "#CCCCCC",
		"highlight_hex": "#EEEEEE",
		"shadow_hex": "#999999"
	})


func get_color(color_id: String) -> Color:
	var info := get_color_info(color_id)
	return Color.html(String(info.get("hex", "#CCCCCC")))
