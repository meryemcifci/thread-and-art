class_name PuzzleSolver
extends RefCounted

## Manages the 2D knitted pixel-grid tapestry (Yarn Sort Craze style).
## Bottom-most non-empty stitch in each column is exposed and can be unraveled
## by matching active spools in the 3-slot dock.

signal tapestry_changed(grid: Array, width: int, height: int)

var width: int = 0
var height: int = 0
var total_stitches: int = 0
var unraveled_stitches: int = 0
## grid[row][col] = color_id String, or "" when unraveled!
var grid: Array = []
var initial_grid: Array = []


func setup(level_data: Dictionary) -> void:
	var rows: Array = level_data.get("tapestry_rows", [])
	var codes: Dictionary = level_data.get("color_codes", {})
	height = rows.size()
	width = String(rows[0]).length() if height > 0 else 0
	total_stitches = 0
	unraveled_stitches = 0
	grid.clear()
	initial_grid.clear()

	for r in range(height):
		var row_str := String(rows[r])
		var row_arr: Array[String] = []
		var init_arr: Array[String] = []
		for c in range(width):
			var ch := row_str.substr(c, 1) if c < row_str.length() else ""
			var color_id := String(codes.get(ch, ""))
			row_arr.append(color_id)
			init_arr.append(color_id)
			if not color_id.is_empty():
				total_stitches += 1
		grid.append(row_arr)
		initial_grid.append(init_arr)

	tapestry_changed.emit(get_grid_snapshot(), width, height)


func get_grid_snapshot() -> Array:
	var copy: Array = []
	for row in grid:
		copy.append(row.duplicate())
	return copy


func get_initial_grid_snapshot() -> Array:
	var copy: Array = []
	for row in initial_grid:
		copy.append(row.duplicate())
	return copy


func get_exposed_bottom_cells() -> Array[Dictionary]:
	## Since unraveled columns slide downward, the active unraveling edge is always
	## the bottom-most row (height - 1) wherever stitches remain!
	var exposed: Array[Dictionary] = []
	if height <= 0:
		return exposed
	var bot_r := height - 1
	for c in range(width):
		var col_id := String(grid[bot_r][c])
		if not col_id.is_empty():
			exposed.append({"row": bot_r, "col": c, "color": col_id})
	return exposed


func get_exposed_colors() -> Array[String]:
	var colors: Array[String] = []
	for cell in get_exposed_bottom_cells():
		var c := String(cell["color"])
		if not colors.has(c):
			colors.append(c)
	return colors


func count_exposed_for_color(color_id: String) -> int:
	var count := 0
	for cell in get_exposed_bottom_cells():
		if String(cell["color"]) == color_id:
			count += 1
	return count


func unravel_exposed_batch(color_id: String, max_count: int) -> Array[Dictionary]:
	## Unravels up to max_count matching stitches from the bottom exposed edge
	## (picking across columns first, then cascading upward if more are needed in the batch).
	var pulled: Array[Dictionary] = []
	if color_id.is_empty() or max_count <= 0:
		return pulled

	var remaining := max_count
	while remaining > 0:
		var matches: Array[Dictionary] = []
		for cell in get_exposed_bottom_cells():
			if String(cell["color"]) == color_id:
				matches.append(cell)
		if matches.is_empty():
			break
		for m in matches:
			if remaining <= 0:
				break
			var c := int(m["col"])
			# Slide the entire column downward by 1 stitch!
			for r in range(height - 1, 0, -1):
				grid[r][c] = grid[r - 1][c]
			grid[0][c] = ""
			unraveled_stitches += 1
			pulled.append(m)
			remaining -= 1

	if not pulled.is_empty():
		tapestry_changed.emit(get_grid_snapshot(), width, height)
	return pulled


func get_progress_ratio() -> float:
	if total_stitches <= 0:
		return 1.0
	return clampf(float(unraveled_stitches) / float(total_stitches), 0.0, 1.0)


func is_all_unraveled() -> bool:
	return total_stitches > 0 and unraveled_stitches >= total_stitches


static func validate_level_solvability(level_data: Dictionary) -> Dictionary:
	## Deterministic Yarn-Sort-Craze solvability validator:
	## 1. Checks valid rules and tapestry dimensions.
	## 2. Checks exact color conservation (tapestry stitches == spool totals per color).
	## 3. Simulates placing front spools into the 3-slot dock and unraveling bottom-up
	##    to prove a guaranteed 0-error winning sequence exists.
	var errors: Array[String] = []
	var rules: Dictionary = level_data.get("rules", {})
	var batch_size := int(rules.get("batch_size", 3))
	var storage_slots := int(rules.get("storage_slots", 3))
	var max_lives := int(rules.get("max_lives", 3))

	if batch_size <= 0:
		errors.append("batch_size must be > 0")
	if storage_slots <= 0:
		errors.append("storage_slots must be > 0")
	if max_lives <= 0:
		errors.append("max_lives must be > 0")

	var rows: Array = level_data.get("tapestry_rows", [])
	var codes: Dictionary = level_data.get("color_codes", {})
	var raw_cols: Array = level_data.get("spool_columns", [])
	if rows.is_empty():
		errors.append("Missing tapestry_rows")
	if raw_cols.is_empty():
		errors.append("Missing spool_columns")

	var tapestry_totals: Dictionary = {}
	for r in rows:
		var s := String(r)
		for i in range(s.length()):
			var ch := s.substr(i, 1)
			if not codes.has(ch):
				errors.append("Unknown tapestry color code '%s'" % ch)
			else:
				var cid := String(codes[ch])
				tapestry_totals[cid] = int(tapestry_totals.get(cid, 0)) + 1

	var spool_totals: Dictionary = {}
	for col in raw_cols:
		for sp in col:
			var cid := String(sp.get("color", ""))
			var q := int(sp.get("quantity", 0))
			if q <= 0:
				errors.append("Spool '%s' has non-positive quantity" % String(sp.get("id", "")))
			spool_totals[cid] = int(spool_totals.get(cid, 0)) + q

	for cid in tapestry_totals.keys():
		if int(spool_totals.get(cid, 0)) != int(tapestry_totals[cid]):
			errors.append("Color '%s' mismatch: tapestry=%d, spools=%d" % [
				cid, int(tapestry_totals[cid]), int(spool_totals.get(cid, 0))
			])
	for cid in spool_totals.keys():
		if not tapestry_totals.has(cid):
			errors.append("Spool color '%s' does not appear in tapestry" % cid)

	if not errors.is_empty():
		return {"solvable": false, "errors": errors, "sample_solution_steps": 0}

	# Deterministic bounded backtracking DFS: proves a 0-error winning spool order exists!
	var sim_solver := PuzzleSolver.new()
	sim_solver.setup(level_data)
	var sim_yarn := YarnManager.new()
	sim_yarn.setup(level_data)
	var sim_storage := StorageManager.new()
	sim_storage.setup(storage_slots)

	var budget := {"nodes": 0, "max_nodes": 800, "steps": 0}
	var visited: Dictionary = {}
	var solved := _dfs_solve(sim_solver, sim_yarn, sim_storage, batch_size, 0, visited, budget)

	if not solved:
		errors.append("Solver could not find a 0-error winning path within %d dock slots" % storage_slots)
		return {"solvable": false, "errors": errors, "sample_solution_steps": budget["steps"]}

	return {"solvable": true, "errors": [], "sample_solution_steps": budget["steps"]}


static func _dfs_solve(
	solver: PuzzleSolver,
	yarn: YarnManager,
	storage: StorageManager,
	batch_size: int,
	depth: int,
	visited: Dictionary,
	budget: Dictionary
) -> bool:
	# Drain all currently pullable stitches from docked spools
	var drained_any := true
	while drained_any:
		drained_any = false
		for slot in storage.get_slots():
			var idx := int(slot["index"])
			if storage.is_slot_empty(idx):
				continue
			var cid := String(slot["color"])
			var rem := int(slot["remaining"])
			var pulled := solver.unravel_exposed_batch(cid, mini(batch_size, rem))
			if not pulled.is_empty():
				storage.wind_into_slot(idx, pulled.size())
				drained_any = true

	if solver.is_all_unraveled():
		budget["steps"] = depth
		return true

	if not storage.has_empty_slot():
		return false

	budget["nodes"] = int(budget["nodes"]) + 1
	if int(budget["nodes"]) > int(budget["max_nodes"]):
		return false

	# Compact state signature for memoization
	var sig := "%d|" % solver.unraveled_stitches
	for col in yarn.spool_columns:
		sig += "%d," % col.size()
	for slot in storage.slots:
		sig += "%s:%d," % [String(slot["color"]), int(slot["remaining"])]
	if visited.has(sig):
		return false
	visited[sig] = true

	# Order front spools: prefer exposed colors not already in dock
	var dock_colors: Array[String] = []
	for slot in storage.slots:
		var sc := String(slot["color"])
		if not sc.is_empty():
			dock_colors.append(sc)

	var candidates: Array[Dictionary] = []
	for front in yarn.get_front_spools():
		var fcolor := String(front["color"])
		var exp_cnt := solver.count_exposed_for_color(fcolor)
		var score := exp_cnt * 100 - int(front["remaining"]) - (5000 if dock_colors.has(fcolor) else 0)
		candidates.append({"id": String(front["id"]), "score": score})
	candidates.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a["score"]) > int(b["score"]))

	for cand in candidates:
		# Clone lightweight state for branch
		var next_solver := PuzzleSolver.new()
		next_solver.width = solver.width
		next_solver.height = solver.height
		next_solver.total_stitches = solver.total_stitches
		next_solver.unraveled_stitches = solver.unraveled_stitches
		next_solver.grid = solver.get_grid_snapshot()

		var next_yarn := YarnManager.new()
		next_yarn.spool_columns = []
		for col in yarn.spool_columns:
			var col_c: Array = []
			for sp in col:
				col_c.append(sp.duplicate(true))
			next_yarn.spool_columns.append(col_c)

		var next_storage := StorageManager.new()
		next_storage.slot_count = storage.slot_count
		next_storage.slots = storage.get_slots()

		var popped := next_yarn.pop_front_spool(String(cand["id"]))
		next_storage.place_spool(popped)
		next_storage.try_merge_same_color()

		if _dfs_solve(next_solver, next_yarn, next_storage, batch_size, depth + 1, visited, budget):
			return true

	return false
