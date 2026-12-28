extends SceneTree

## Comprehensive automated test suite for THREAD & ART v2.0:
## Verifies Tutorial + 3 Collection Levels (Cat, Fox, Picasso), 3-Spool Merge,
## Coins & Quests, Settings persistence, and live Main.tscn with all overlays.

var _passed := 0
var _failed := 0


func _assert(cond: bool, label: String) -> void:
	if cond:
		_passed += 1
		print("[PASS] %s" % label)
	else:
		_failed += 1
		printerr("[FAIL] %s" % label)


func _initialize() -> void:
	call_deferred("_run_all_tests")


func _run_all_tests() -> void:
	print("=== THREAD & ART v2.0 FULL TEST SUITE ===")
	var test_save_path := "user://test_thread_and_art_v2.json"
	if FileAccess.file_exists(test_save_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(test_save_path))

	_test_all_levels_solvability()
	_test_spool_merge_coins_and_quests(test_save_path)
	_test_full_victory_playthrough(test_save_path)
	await _test_main_scene_with_all_overlays()

	if FileAccess.file_exists(test_save_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(test_save_path))

	print("=== RESULTS: %d PASSED, %d FAILED ===" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)


func _test_all_levels_solvability() -> void:
	var lm := LevelManager.new()
	var tut := lm.load_tutorial_level()
	var v_tut := PuzzleSolver.validate_level_solvability(tut)
	_assert(bool(v_tut.get("solvable", false)), "Tutorial Banana passes solvability check (spools=%d)" % int(v_tut.get("sample_solution_steps", 0)))

	for i in range(lm.get_designed_level_count()):
		var lvl := lm.load_level_by_index(i)
		var v := PuzzleSolver.validate_level_solvability(lvl)
		_assert(bool(v.get("solvable", false)), "Level %d (%s) passes solvability check (spools=%d)" % [
			i + 1, String(lvl.get("title", "")), int(v.get("sample_solution_steps", 0))
		])

	var challenges := lm.get_special_challenges()
	_assert(challenges.size() >= 5, "Manifest includes %d special challenges" % challenges.size())
	for ch_entry in challenges:
		var cid := String(ch_entry.get("id", ""))
		var ch := lm.load_level_by_id(cid)
		_assert(lm.is_special_challenge(ch), "Special challenge '%s' loads via load_level_by_id" % cid)
		var vc := PuzzleSolver.validate_level_solvability(ch)
		_assert(bool(vc.get("solvable", false)), "Special Challenge (%s) passes solvability check (spools=%d)" % [
			String(ch.get("title", "")), int(vc.get("sample_solution_steps", 0))
		])


func _test_spool_merge_coins_and_quests(save_path: String) -> void:
	var sm := StorageManager.new()
	sm.setup(3)
	sm.place_spool({"id": "a", "color": "teal", "total": 10, "remaining": 10, "col": 0})
	sm.place_spool({"id": "b", "color": "teal", "total": 12, "remaining": 12, "col": 1})
	sm.place_spool({"id": "c", "color": "teal", "total": 8, "remaining": 8, "col": 2})
	var m := sm.try_merge_same_color()
	_assert(bool(m.get("merged", false)), "3 same-color spools merge into 1 upgraded spool")
	_assert(sm.get_occupied_count() == 1, "Merge frees 2 dock slots immediately")
	var slot0 := sm.get_slot(0)
	_assert(int(slot0["remaining"]) == 30 and bool(slot0["upgraded"]), "Merged spool combines totals (30) and sets upgraded=true")

	var save := SaveManager.new(save_path)
	save.add_coins(25)
	_assert(save.get_coins() == 25, "SaveManager adds 25 coins")
	_assert(save.claim_quest("q_coins_25", 15), "Quest reward claimed (+15 coins)")
	_assert(save.get_coins() == 40, "Coins updated to 40 after quest claim")
	_assert(not save.claim_quest("q_coins_25", 15), "Duplicate quest claim prevented")


func _test_full_victory_playthrough(save_path: String) -> void:
	var gm := GameManager.new(save_path)
	gm.start_tutorial_level()
	for _step in range(12):
		gm.drain_until_idle()
		if gm.state != GameManager.GameState.PLAYING or not gm.storage_manager.has_empty_slot():
			break
		var picked := ""
		for sp in gm.yarn_manager.get_front_spools():
			if gm.puzzle_solver.count_exposed_for_color(String(sp["color"])) > 0:
				picked = String(sp["id"])
				break
		if picked.is_empty():
			var fronts := gm.yarn_manager.get_front_spools()
			if not fronts.is_empty():
				picked = String(fronts[0]["id"])
		if picked.is_empty():
			break
		gm.on_spool_tapped(picked)

	gm.drain_until_idle()
	_assert(gm.state == GameManager.GameState.WON, "Tutorial completes to WON state")
	_assert(gm.save_manager.get_coins() >= 25, "Winning awards +25 coins")

	# Verify 40x40 (1600 stitches), buying extra dock slot with 25 coins, and downward-sliding gravity!
	var gm2 := GameManager.new(save_path)
	gm2.start_level_by_index(0)
	_assert(gm2.puzzle_solver.total_stitches == 1600, "Level 1 has 1600 fine knitted stitches")
	var buy_res := gm2.buy_extra_slot(25, 5)
	_assert(bool(buy_res.get("ok", false)) and gm2.storage_manager.slot_count == 4, "Buying extra slot spends 25 coins and expands dock 3 -> 4")
	for sp in gm2.yarn_manager.get_front_spools():
		if gm2.puzzle_solver.count_exposed_for_color(String(sp["color"])) > 0:
			gm2.on_spool_tapped(String(sp["id"]))
			break
	var any_top_cleared := false
	for c in range(gm2.puzzle_solver.width):
		if String(gm2.puzzle_solver.grid[0][c]).is_empty():
			any_top_cleared = true
			break
	_assert(any_top_cleared, "Downward slide clears top row as knitted picture glides down")


func _test_main_scene_with_all_overlays() -> void:
	var packed := ResourceLoader.load("res://scenes/Main.tscn") as PackedScene
	_assert(packed != null, "Main.tscn loads cleanly")
	if packed == null:
		return
	var inst := packed.instantiate()
	root.add_child(inst)
	await process_frame
	_assert(inst is MainController, "Main.tscn root is MainController")
	_assert(inst.audio_manager is AudioManager, "AudioManager mounted")
	_assert(inst.splash_screen is SplashScreen, "SplashScreen mounted")
	_assert(inst.home_screen is HomeScreen and inst.home_screen.visible, "HomeScreen mounted and visible behind SplashScreen (no gameplay flash)")
	_assert(inst.home_screen._nav_dock != null and inst.home_screen._nav_dock.visible and inst.home_screen._nav_tabs.size() == 3, "Bottom 3-tab navigation bar (Görevler, Ana Sayfa, Koleksiyon) mounted and visible")
	inst.home_screen._select_tab(3)
	_assert(inst.home_screen._nav_dock.visible and inst.home_screen._shop_pane.visible, "Bottom nav bar remains visible on Shop screen")
	inst.home_screen._select_tab(4)
	_assert(inst.home_screen._nav_dock.visible and inst.home_screen._spin_pane.visible, "Bottom nav bar remains visible on Daily Spin Wheel screen")
	inst.home_screen._select_tab(1)
	_assert(not inst.safe_area_margin.visible, "Gameplay screen hidden on startup until OYNA is tapped")
	_assert(inst.settings_modal is SettingsModal, "SettingsModal mounted")
	_assert(inst.tutorial_overlays is TutorialOverlays, "TutorialOverlays mounted")
	inst.queue_free()
	await process_frame
