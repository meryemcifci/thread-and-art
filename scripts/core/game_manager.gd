class_name GameManager
extends RefCounted

## Central gameplay coordinator for THREAD & ART (Yarn Sort Craze style).
## Players tap unlocked front-row spools to place them into the 3-slot active dock;
## docked spools continuously unravel matching bottom-edge stitches from the knitted tapestry.

enum GameState {
	READY,
	PLAYING,
	PAUSED,
	WON,
	LOST
}

signal level_loaded(level_data: Dictionary)
signal state_changed(new_state: int)
signal move_feedback(is_valid: bool, message: String, color_id: String, amount: int)
signal tapestry_pulled(slot_index: int, color_id: String, cells: Array, progress_ratio: float)
signal spools_merged(slot_index: int, color_id: String, total_remaining: int)
signal spool_completed(slot_index: int, color_id: String)
signal level_won(stars: int, gallery_reward: Dictionary, level_data: Dictionary)
signal level_lost(reason: String)

var level_manager: LevelManager
var yarn_manager: YarnManager
var storage_manager: StorageManager
var life_manager: LifeManager
var puzzle_solver: PuzzleSolver
var save_manager: SaveManager

var state: int = GameState.READY
var current_level_data: Dictionary = {}
var current_rules: Dictionary = {}
var moves_taken: int = 0
var last_validation_result: Dictionary = {}


func _init(p_save_path: String = SaveManager.DEFAULT_SAVE_PATH) -> void:
	level_manager = LevelManager.new()
	yarn_manager = YarnManager.new()
	storage_manager = StorageManager.new()
	life_manager = LifeManager.new()
	puzzle_solver = PuzzleSolver.new()
	save_manager = SaveManager.new(p_save_path)


func start_tutorial_level() -> bool:
	var data := level_manager.load_tutorial_level()
	if data.is_empty():
		return start_level_by_index(0)
	return start_level_from_data(data)


func start_level_by_index(index: int = 0) -> bool:
	var data := level_manager.load_level_by_index(index)
	if data.is_empty():
		return false
	return start_level_from_data(data)


func start_level_by_id(level_id: String) -> bool:
	var data := level_manager.load_level_by_id(level_id)
	if data.is_empty():
		return false
	return start_level_from_data(data)


func start_level_from_data(level_data: Dictionary) -> bool:
	last_validation_result = PuzzleSolver.validate_level_solvability(level_data)
	if not bool(last_validation_result.get("solvable", false)):
		push_error("GameManager: Level failed solvability validation: %s" % str(last_validation_result.get("errors", [])))
		return false

	current_level_data = level_data.duplicate(true)
	current_rules = level_manager.get_rules(current_level_data)
	moves_taken = 0

	yarn_manager.setup(current_level_data)
	storage_manager.setup(int(current_rules.get("storage_slots", 3)))
	life_manager.setup(int(current_rules.get("max_lives", 3)))
	puzzle_solver.setup(current_level_data)

	_set_state(GameState.PLAYING)
	level_loaded.emit(current_level_data)
	return true


func restart_level() -> bool:
	if current_level_data.is_empty():
		return start_level_by_index(0)
	return start_level_from_data(current_level_data)


func buy_extra_slot(cost: int = 25, max_slots: int = 5) -> Dictionary:
	if state != GameState.PLAYING:
		return {"ok": false, "reason": "not_playing"}
	if storage_manager.slot_count >= max_slots:
		var m_msg := "Maksimum yuva sayısına ulaştın!" if Loc.lang == "tr" else "Maximum slots reached!"
		move_feedback.emit(false, m_msg, "", 0)
		return {"ok": false, "reason": "max_slots"}
	if not save_manager.spend_coins(cost):
		var c_msg := ("Ekstra yuva için %d Coin gerekli!" % cost) if Loc.lang == "tr" else ("Need %d Coins for an extra slot!" % cost)
		move_feedback.emit(false, c_msg, "", 0)
		return {"ok": false, "reason": "no_coins"}
	storage_manager.add_extra_slot(max_slots)
	var ok_msg := "Yeni yuva açıldı! (-%d Coin)" % cost if Loc.lang == "tr" else ("Extra slot unlocked! (-%d Coins)" % cost)
	move_feedback.emit(true, ok_msg, "", 0)
	return {"ok": true, "slots": storage_manager.slot_count}


func continue_with_extra_slot(cost: int = 150) -> Dictionary:
	## Second-chance recovery from "SLOTLAR DOLDU!": spends coins, opens an extra slot, restores 1 life.
	if storage_manager.slot_count >= 6:
		return {"ok": false, "msg": "Maksimum yuva sayısına ulaştın!" if Loc.lang == "tr" else "Maximum slots reached!"}
	if not save_manager.spend_coins(cost):
		return {"ok": false, "msg": ("Devam etmek için %d Coin gerekli!" % cost) if Loc.lang == "tr" else ("Need %d Coins to continue!" % cost)}
	storage_manager.add_extra_slot(6)
	if life_manager.current_lives <= 0:
		life_manager.current_lives = 1
		life_manager.lives_changed.emit(1, life_manager.max_lives)
	_set_state(GameState.PLAYING)
	move_feedback.emit(true, "Ekstra slot açıldı! Devam edebilirsin." if Loc.lang == "tr" else "Extra slot opened! Keep playing.", "", 0)
	return {"ok": true}


func continue_by_clearing_tray() -> Dictionary:
	## Second-chance recovery: returns all spools in the tray back to the board & restores 1 life.
	var guard := 0
	while storage_manager.get_occupied_count() > 0 and guard < 12:
		guard += 1
		var ret := storage_manager.pop_last_placed_spool()
		if ret.is_empty():
			break
		yarn_manager.return_spool_to_front(ret)
	if life_manager.current_lives <= 0:
		life_manager.current_lives = 1
		life_manager.lives_changed.emit(1, life_manager.max_lives)
	_set_state(GameState.PLAYING)
	move_feedback.emit(true, "Tepsi temizlendi! Devam edebilirsin." if Loc.lang == "tr" else "Tray cleared! Keep playing.", "", 0)
	return {"ok": true}


func use_booster_spool(cost: int = 20) -> Dictionary:
	## Makara booster: pulls a matching exposed color spool from anywhere in the tray into the dock!
	if state != GameState.PLAYING:
		return {"ok": false}
	if not storage_manager.has_empty_slot():
		move_feedback.emit(false, "Yuvalar dolu!" if Loc.lang == "tr" else "Dock is full!", "", 0)
		return {"ok": false}
	var exposed := puzzle_solver.get_exposed_colors()
	if exposed.is_empty():
		return {"ok": false}
	var used_free := save_manager.consume_booster("spool")
	if not used_free and not save_manager.spend_coins(cost):
		move_feedback.emit(false, ("Makara için %d Coin gerekli!" % cost) if Loc.lang == "tr" else ("Need %d Coins!" % cost), "", 0)
		return {"ok": false}
	var sp := yarn_manager.pop_matching_any_row(exposed)
	if sp.is_empty():
		if used_free:
			save_manager.add_booster("spool", 1)
		else:
			save_manager.add_coins(cost)
		return {"ok": false}
	sp["upgraded"] = true
	var idx := storage_manager.place_spool(sp)
	move_feedback.emit(true, "✨ Süper Makara yuvaya yerleşti!" if Loc.lang == "tr" else "✨ Super Spool placed!", String(sp["color"]), 0)
	step_unravel_tick()
	return {"ok": true, "slot_index": idx}


func use_booster_shuffle(cost: int = 15) -> Dictionary:
	## Karıştır booster: shuffles tray spools so exposed colors come to the front!
	if state != GameState.PLAYING:
		return {"ok": false}
	if not save_manager.consume_booster("shuffle") and not save_manager.spend_coins(cost):
		move_feedback.emit(false, ("Karıştırmak için %d Coin gerekli!" % cost) if Loc.lang == "tr" else ("Need %d Coins!" % cost), "", 0)
		return {"ok": false}
	yarn_manager.shuffle_spools(puzzle_solver.get_exposed_colors())
	move_feedback.emit(true, "🔀 Makaralar karıştırıldı!" if Loc.lang == "tr" else "🔀 Spools shuffled!", "", 0)
	return {"ok": true}


func use_booster_scissors(cost: int = 20) -> Dictionary:
	## Makas booster: instantly snips & unravels a batch of stitches across exposed colors!
	if state != GameState.PLAYING:
		return {"ok": false}
	if not save_manager.consume_booster("scissors") and not save_manager.spend_coins(cost):
		move_feedback.emit(false, ("Makas için %d Coin gerekli!" % cost) if Loc.lang == "tr" else ("Need %d Coins!" % cost), "", 0)
		return {"ok": false}
	var total_cut := 0
	for cid in puzzle_solver.get_exposed_colors():
		var cut := puzzle_solver.unravel_exposed_batch(cid, 16)
		if not cut.is_empty():
			total_cut += cut.size()
			# Also deduct matching remaining count from dock or tray so totals stay conserved
			var rem_to_deduct := cut.size()
			for slot in storage_manager.get_slots():
				if rem_to_deduct <= 0:
					break
				var si := int(slot["index"])
				if String(slot["color"]) == cid and int(slot["remaining"]) > 0:
					var w := storage_manager.wind_into_slot(si, rem_to_deduct)
					rem_to_deduct -= int(w["wound"])
			if rem_to_deduct > 0:
				for ci in range(yarn_manager.spool_columns.size()):
					var col: Array = yarn_manager.spool_columns[ci]
					for ri in range(col.size() - 1, -1, -1):
						if rem_to_deduct <= 0:
							break
						if String(col[ri]["color"]) == cid:
							var take := mini(rem_to_deduct, int(col[ri]["remaining"]))
							col[ri]["remaining"] = int(col[ri]["remaining"]) - take
							rem_to_deduct -= take
							if int(col[ri]["remaining"]) <= 0:
								col.remove_at(ri)
					yarn_manager.spool_columns[ci] = col
				yarn_manager.spools_changed.emit(yarn_manager.get_columns_snapshot())
			tapestry_pulled.emit(0, cid, cut, puzzle_solver.get_progress_ratio())
	move_feedback.emit(true, ("✂️ Makas %d ilmek kesti!" % total_cut) if Loc.lang == "tr" else ("✂️ Scissors snipped %d stitches!" % total_cut), "", total_cut)
	_check_post_tick_conditions(total_cut)
	return {"ok": true, "cut": total_cut}


func set_paused(paused: bool) -> void:
	if state == GameState.WON or state == GameState.LOST:
		return
	_set_state(GameState.PAUSED if paused else GameState.PLAYING)


func on_spool_tapped(spool_id: String) -> Dictionary:
	## Places an unlocked front-row spool into one of the 3 active dock slots.
	if state != GameState.PLAYING:
		return {"status": "ignored", "valid": false, "message": ""}

	var sp := yarn_manager.find_spool(spool_id)
	if sp.is_empty():
		return {"status": "ignored", "valid": false, "message": ""}

	var color_id := String(sp["color"])
	var color_name := String(yarn_manager.get_color_info(color_id).get("name", color_id.capitalize()))

	# Back-row spool (blocked by spool in front)
	if not bool(sp.get("unlocked", false)):
		if bool(current_rules.get("strict_color_mode", false)):
			return _handle_invalid_move("Önce öndeki makarayı almalısın!", color_id)
		var msg := "Önce ön sıradaki bir makarayı seç!"
		move_feedback.emit(true, msg, color_id, 0)
		return {"status": "locked", "valid": false, "message": msg}

	# Check 3-slot dock capacity (prevent overflow!)
	if not storage_manager.has_empty_slot():
		return _handle_invalid_move("Yuvalar dolu! Bir makaranın bitmesini bekle.", color_id)

	var popped := yarn_manager.pop_front_spool(spool_id)
	var slot_idx := storage_manager.place_spool(popped)
	moves_taken += 1

	# Check 3-of-a-kind spool merge into an upgraded 2x spool!
	var merge_res := storage_manager.try_merge_same_color()
	if bool(merge_res.get("merged", false)):
		save_manager.record_merge()
		spools_merged.emit(int(merge_res["slot_index"]), String(merge_res["color"]), int(merge_res["remaining"]))
		move_feedback.emit(true, "✨ 3 makara birleşti! Gelişmiş 2x makara!", String(merge_res["color"]), 0)
	else:
		var is_exposed := puzzle_solver.count_exposed_for_color(color_id) > 0
		var feedback := "%s iplik çözülüyor!" % color_name if is_exposed else "%s makara yuvada bekliyor." % color_name
		move_feedback.emit(true, feedback, color_id, 0)

	# Immediately execute one unravel tick so feedback feels instant!
	step_unravel_tick()

	return {
		"status": "placed",
		"valid": true,
		"slot_index": slot_idx,
		"color": color_id,
		"merged": bool(merge_res.get("merged", false))
	}


func step_unravel_tick() -> int:
	## Executes one partial-batch unraveling tick across all occupied dock slots.
	## Called automatically by MainController on a smooth timer (and callable in tests).
	if state != GameState.PLAYING:
		return 0

	var batch_size := int(current_rules.get("batch_size", 3))
	var total_pulled := 0

	for slot in storage_manager.get_slots():
		var idx := int(slot["index"])
		if storage_manager.is_slot_empty(idx):
			continue
		var cid := String(slot["color"])
		var rem := int(slot["remaining"])
		var mult := 2 if bool(slot.get("upgraded", false)) else 1
		var want := mini(batch_size * mult, rem)
		var pulled := puzzle_solver.unravel_exposed_batch(cid, want)
		if not pulled.is_empty():
			var wind_res := storage_manager.wind_into_slot(idx, pulled.size())
			total_pulled += pulled.size()
			tapestry_pulled.emit(idx, cid, pulled, puzzle_solver.get_progress_ratio())
			if bool(wind_res.get("completed", false)):
				spool_completed.emit(idx, cid)
		else:
			storage_manager.set_slot_pulling(idx, false)

	_check_post_tick_conditions(total_pulled)
	return total_pulled


func drain_until_idle(max_ticks: int = 200) -> int:
	## Helper for deterministic testing: ticks until no dock spool can pull any more stitches.
	var total := 0
	for _i in range(max_ticks):
		if state != GameState.PLAYING:
			break
		var pulled := step_unravel_tick()
		total += pulled
		if pulled == 0:
			break
	return total


func _check_post_tick_conditions(pulled_this_tick: int) -> void:
	if puzzle_solver.is_all_unraveled():
		_set_state(GameState.WON)
		var stars := life_manager.get_star_rating()
		var level_id := String(current_level_data.get("id", "level_1"))
		var reward: Dictionary = current_level_data.get("gallery_reward", {})
		var coin_reward := int(current_level_data.get("coin_reward", 25))
		save_manager.add_coins(coin_reward)
		if bool(current_level_data.get("is_tutorial", false)):
			save_manager.set_tutorial_done(true)
		else:
			save_manager.record_level_completion(level_id, stars, String(reward.get("id", "")))
		level_won.emit(stars, reward, current_level_data)
		return

	# Fair deadlock detection: all 3 dock slots occupied, and 0 stitches could be pulled by any of them!
	if pulled_this_tick == 0 and not storage_manager.has_empty_slot():
		var any_can_pull := false
		for slot in storage_manager.get_slots():
			var cid := String(slot["color"])
			if not cid.is_empty() and puzzle_solver.count_exposed_for_color(cid) > 0:
				any_can_pull = true
				break
		if not any_can_pull:
			var returned := storage_manager.pop_last_placed_spool()
			if not returned.is_empty():
				yarn_manager.return_spool_to_front(returned)
			_handle_invalid_move("Yuvalar sıkıştı! Son makara geri alındı (-1 can).", String(returned.get("color", "")))
			return

	var move_limit := int(current_rules.get("move_limit", 0))
	if move_limit > 0 and moves_taken >= move_limit and storage_manager.get_occupied_count() == 0:
		_set_state(GameState.LOST)
		level_lost.emit("Hamle hakkın bitti!")


func _handle_invalid_move(message: String, color_id: String) -> Dictionary:
	var remaining_lives := life_manager.lose_life()
	move_feedback.emit(false, message, color_id, 0)
	if remaining_lives <= 0:
		_set_state(GameState.LOST)
		level_lost.emit("Canların bitti!")
	return {
		"status": "invalid",
		"valid": false,
		"lives_remaining": remaining_lives,
		"message": message
	}


func _set_state(new_state: int) -> void:
	if state == new_state:
		return
	state = new_state
	state_changed.emit(state)
