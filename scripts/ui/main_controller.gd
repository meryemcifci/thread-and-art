class_name MainController
extends Control

## Master UI & flow controller for THREAD & ART:
## SplashScreen (cat chasing yarn) -> First-time Tutorial (Banana + Hand Pointer)
## -> HomeScreen (Mascot, Quests, Art Collections) -> Gameplay (Tapestry + 3-Slot Dock + Spools)
## -> SettingsModal (Gear icon) & Fireworks "Harika!" Victory Screen.

const UNRAVEL_TICK_INTERVAL := 0.085
const QuestCatalogScript = preload("res://scripts/core/quest_catalog.gd")
const QuestToastBannerScript = preload("res://scripts/ui/quest_toast_banner.gd")

@onready var safe_area_margin: MarginContainer = $SafeAreaMargin
@onready var hearts_bar: HeartsBar = %HeartsBar
@onready var coins_label: Label = %CoinsLabel
@onready var level_pill_bar: LevelPillBar = %LevelPillBar
@onready var pause_button: Button = %PauseButton
@onready var artwork_renderer: ArtworkRenderer = %ArtworkRenderer
@onready var feedback_toast: Label = %FeedbackToast
@onready var storage_slots_row: HBoxContainer = %StorageSlotsRow
@onready var yarn_balls_grid: GridContainer = %YarnBallsGrid
@onready var booster_dock: BoosterDock = %BoosterDock
@onready var yarn_ribbon_layer: YarnRibbonLayer = %YarnRibbonLayer
@onready var pause_overlay: PauseOverlay = %PauseOverlay
@onready var game_over_screen: GameOverScreen = %GameOverScreen
@onready var level_complete_screen: LevelCompleteScreen = %LevelCompleteScreen

var game_manager: GameManager
var audio_manager: AudioManager
var splash_screen: SplashScreen
var home_screen: HomeScreen
var settings_modal: SettingsModal
var tutorial_overlays: TutorialOverlays
var quest_toast_banner: Control

var _storage_views: Array[StorageSlotView] = []
var _spool_buttons: Dictionary = {}
var _prev_visible_spools: Dictionary = {}
var _feedback_timer: float = 0.0
var _unravel_timer: float = 0.0
var _in_home: bool = false
var _level_keys: int = 1
var _coin_badge: CraftUI.StitchedCoinBadge
var _wood_tray: CraftUI.StitchedWoodTray


func _ready() -> void:
	game_manager = GameManager.new()
	audio_manager = AudioManager.new()
	add_child(audio_manager)
	_apply_saved_audio_settings()

	_mount_craft_gameplay_chrome()
	_mount_dynamic_overlays()
	RoyalUI.style_puffy_button(level_complete_screen.next_level_button, Color("#49C014"), 28, 30)
	RoyalUI.style_puffy_button(level_complete_screen.replay_button, Color("#FF921C"), 26, 26)
	RoyalUI.style_puffy_button(game_over_screen.restart_button, Color("#EF4444"), 28, 30)
	_connect_signals()

	# Default initial state is ALWAYS Home Screen ("Ana Sayfa") underneath the Splash Screen.
	# Never auto-launch a gameplay level on startup — wait for explicit user tap on OYNA!
	_in_home = true
	safe_area_margin.visible = false
	home_screen.visible = true
	home_screen.refresh()


func _mount_craft_gameplay_chrome() -> void:
	## Upgrades the gameplay background, top badges, wooden tray, and fabric spool board
	## to tactile hand-stitched linen & wood craft surfaces.
	var linen_bg := CraftUI.LinenBackground.new()
	add_child(linen_bg)
	move_child(linen_bg, 1)

	# Replace plain top-bar Coin label & Gear button with stitched craft versions
	var header_row := hearts_bar.get_parent()
	coins_label.visible = false
	_coin_badge = CraftUI.StitchedCoinBadge.new()
	header_row.add_child(_coin_badge)
	header_row.move_child(_coin_badge, coins_label.get_index() + 1)

	pause_button.visible = false
	var gear_btn := CraftUI.StitchedGearButton.new()
	gear_btn.pressed.connect(func() -> void: _open_settings(true))
	header_row.add_child(gear_btn)

	# Upgrade StorageSection to textured StitchedWoodTray (with dangling golden key badge)
	var old_storage := storage_slots_row.get_parent()
	var root_vbox := old_storage.get_parent()
	var storage_idx := old_storage.get_index()
	_wood_tray = CraftUI.StitchedWoodTray.new()
	root_vbox.add_child(_wood_tray)
	root_vbox.move_child(_wood_tray, storage_idx)
	storage_slots_row.reparent(_wood_tray)
	storage_slots_row.custom_minimum_size = Vector2(0, 122)
	storage_slots_row.add_theme_constant_override("separation", 10)
	old_storage.queue_free()

	# Upgrade YarnTraySection to fixed-height padded woven StitchedFabricBoard
	# so the Artwork stage stays large & prominent and never jumps as spools deplete!
	var yarn_vbox := yarn_balls_grid.get_parent()
	var old_yarn_panel := yarn_vbox.get_parent()
	var yarn_idx := old_yarn_panel.get_index()
	var fabric_board := CraftUI.StitchedFabricBoard.new()
	fabric_board.custom_minimum_size = Vector2(0, 462)
	fabric_board.size_flags_vertical = Control.SIZE_SHRINK_END
	fabric_board.clip_contents = true
	root_vbox.add_child(fabric_board)
	root_vbox.move_child(fabric_board, yarn_idx)
	yarn_vbox.reparent(fabric_board)
	yarn_balls_grid.add_theme_constant_override("h_separation", 8)
	yarn_balls_grid.add_theme_constant_override("v_separation", 8)
	old_yarn_panel.queue_free()

	# Keep knitted artwork big and front-and-center!
	artwork_renderer.custom_minimum_size = Vector2(0, 560)
	artwork_renderer.size_flags_vertical = Control.SIZE_EXPAND_FILL


func _mount_dynamic_overlays() -> void:
	tutorial_overlays = TutorialOverlays.new()
	add_child(tutorial_overlays)
	tutorial_overlays.merge_tutorial_acknowledged.connect(_on_merge_tutorial_ok)

	home_screen = HomeScreen.new()
	home_screen.visible = true
	add_child(home_screen)
	home_screen.setup(game_manager.save_manager, game_manager.level_manager)
	home_screen.play_level_requested.connect(_on_home_play_level)
	home_screen.settings_requested.connect(func() -> void: _open_settings(false))
	home_screen.quest_claimed.connect(func(_r: int) -> void:
		audio_manager.play_sfx("star_pop")
	)

	settings_modal = SettingsModal.new()
	add_child(settings_modal)
	settings_modal.closed.connect(_on_settings_closed)
	settings_modal.settings_changed.connect(_on_settings_changed)
	settings_modal.home_confirmed.connect(_on_settings_home_confirmed)
	settings_modal.retry_confirmed.connect(_on_settings_retry_confirmed)

	quest_toast_banner = QuestToastBannerScript.new()
	add_child(quest_toast_banner)

	splash_screen = SplashScreen.new()
	add_child(splash_screen)
	splash_screen.splash_finished.connect(_on_splash_finished)


func _apply_saved_audio_settings() -> void:
	var s := game_manager.save_manager
	Loc.set_lang(String(s.get_setting("language", "tr")))
	audio_manager.apply_settings(
		bool(s.get_setting("sound", true)),
		bool(s.get_setting("music", false)),
		bool(s.get_setting("vibration", true))
	)


func _on_splash_finished() -> void:
	# Home Screen is already visible underneath during the smooth fade-out -> zero flash!
	_in_home = true
	safe_area_margin.visible = false
	home_screen.visible = true
	home_screen.refresh()


func _show_home_screen() -> void:
	_in_home = true
	tutorial_overlays.hide_hand()
	level_complete_screen.visible = false
	game_over_screen.visible = false
	safe_area_margin.visible = false
	home_screen.refresh()
	home_screen.visible = true


func _on_home_play_level(level_id: String) -> void:
	audio_manager.play_sfx("click")
	_in_home = false
	home_screen.visible = false
	safe_area_margin.visible = true
	if not game_manager.save_manager.is_tutorial_done():
		game_manager.start_tutorial_level()
		return
	game_manager.start_level_by_id(level_id)
	if not game_manager.save_manager.is_merge_tutorial_seen():
		game_manager.set_paused(true)
		tutorial_overlays.show_merge_tutorial()


func _on_merge_tutorial_ok() -> void:
	audio_manager.play_sfx("click")
	game_manager.save_manager.set_merge_tutorial_seen(true)
	game_manager.set_paused(false)


func _process(delta: float) -> void:
	if _feedback_timer > 0.0:
		_feedback_timer -= delta
		if _feedback_timer <= 0.0:
			feedback_toast.modulate.a = 0.0

	if not _in_home and not splash_screen.visible and game_manager.state == GameManager.GameState.PLAYING and game_manager.storage_manager.get_occupied_count() > 0:
		_unravel_timer += delta
		if _unravel_timer >= UNRAVEL_TICK_INTERVAL:
			_unravel_timer -= UNRAVEL_TICK_INTERVAL
			game_manager.step_unravel_tick()
	else:
		_unravel_timer = 0.0


func _connect_signals() -> void:
	game_manager.level_loaded.connect(_on_level_loaded)
	game_manager.move_feedback.connect(_on_move_feedback)
	game_manager.tapestry_pulled.connect(_on_tapestry_pulled)
	game_manager.spools_merged.connect(_on_spools_merged)
	game_manager.spool_completed.connect(_on_spool_completed)
	game_manager.level_won.connect(_on_level_won)
	game_manager.level_lost.connect(_on_level_lost)

	game_manager.puzzle_solver.tapestry_changed.connect(_on_tapestry_changed)
	game_manager.yarn_manager.spools_changed.connect(_on_spools_changed)
	game_manager.storage_manager.storage_changed.connect(_on_storage_changed)
	game_manager.life_manager.lives_changed.connect(_on_lives_changed)

	pause_button.pressed.connect(func() -> void: _open_settings(true))
	booster_dock.spool_booster_pressed.connect(_on_booster_spool)
	booster_dock.shuffle_booster_pressed.connect(_on_booster_shuffle)
	booster_dock.scissors_booster_pressed.connect(_on_booster_scissors)
	pause_overlay.resume_requested.connect(_on_resume_requested)
	pause_overlay.restart_requested.connect(_on_restart_requested)
	game_over_screen.restart_requested.connect(_on_restart_requested)
	game_over_screen.extra_slot_continue_requested.connect(_on_second_chance_extra_slot)
	game_over_screen.clear_tray_continue_requested.connect(_on_second_chance_clear_tray)
	game_over_screen.give_up_requested.connect(_on_second_chance_give_up)
	level_complete_screen.replay_requested.connect(_on_restart_requested)
	level_complete_screen.next_level_requested.connect(_on_next_level_requested)
	level_complete_screen.collection_requested.connect(_on_victory_collection_requested)
	level_complete_screen.settings_requested.connect(func() -> void: _open_settings(false))


func _on_level_loaded(level_data: Dictionary) -> void:
	pause_overlay.visible = false
	game_over_screen.visible = false
	level_complete_screen.visible = false
	yarn_ribbon_layer.clear_ribbons()
	_unravel_timer = 0.0
	_level_keys = 1
	if _wood_tray != null:
		_wood_tray.set_key_count(_level_keys)

	var pill_text := _build_level_pill_text(level_data)
	level_pill_bar.set_level_info(
		pill_text,
		game_manager.puzzle_solver.get_progress_ratio(),
		game_manager.puzzle_solver.unraveled_stitches,
		game_manager.puzzle_solver.total_stitches
	)
	_refresh_coins_hud()
	booster_dock.refresh_language()
	booster_dock.refresh_state(game_manager.save_manager)
	_prev_visible_spools.clear()

	artwork_renderer.configure(
		level_data.get("colors", {}),
		game_manager.puzzle_solver.get_grid_snapshot()
	)
	_rebuild_storage_slots(game_manager.storage_manager.get_slots())
	_rebuild_spool_board(game_manager.yarn_manager.get_columns_snapshot())
	_on_lives_changed(game_manager.life_manager.current_lives, game_manager.life_manager.max_lives)
	_show_toast(Loc.t("toast_start"), true)
	call_deferred("_update_tutorial_hand")


func _rebuild_storage_slots(slots: Array) -> void:
	for child in storage_slots_row.get_children():
		child.queue_free()
	_storage_views.clear()

	for slot in slots:
		var view := StorageSlotView.new()
		storage_slots_row.add_child(view)
		var cid := String(slot.get("color", ""))
		view.update_slot(slot, game_manager.yarn_manager.get_color_info(cid))
		_storage_views.append(view)

	# Show stitched locked square pockets up to 5 visible tray slots (expandable up to 6!)
	var min_visual_slots := maxi(5, slots.size())
	for locked_idx in range(slots.size(), min_visual_slots):
		var locked_view := StorageSlotView.new()
		storage_slots_row.add_child(locked_view)
		locked_view.set_locked_placeholder(locked_idx)

	# Green stitched "+" unlock button on the right (up to 6 total slots!)
	if slots.size() < 6:
		var add_btn := CraftUI.StitchedAddSlotButton.new()
		add_btn.configure("25", _level_keys > 0)
		add_btn.pressed.connect(_on_buy_extra_slot_pressed)
		storage_slots_row.add_child(add_btn)


func _on_buy_extra_slot_pressed() -> void:
	if _level_keys > 0 and game_manager.storage_manager.slot_count < 6:
		if game_manager.storage_manager.add_extra_slot(6):
			_level_keys -= 1
			if _wood_tray != null:
				_wood_tray.set_key_count(_level_keys)
			audio_manager.play_sfx("star_pop")
			audio_manager.vibrate(25)
			_rebuild_storage_slots(game_manager.storage_manager.get_slots())
			_show_toast(Loc.t("extra_slot_bought") % game_manager.storage_manager.slot_count, true)
			return
	var res := game_manager.buy_extra_slot(25, 6)
	if bool(res.get("ok", false)):
		audio_manager.play_sfx("star_pop")
		audio_manager.vibrate(25)
		_refresh_coins_hud()
		_rebuild_storage_slots(game_manager.storage_manager.get_slots())
	else:
		audio_manager.play_sfx("error")
		audio_manager.vibrate(40)


func _on_booster_spool() -> void:
	var res := game_manager.use_booster_spool(20)
	if bool(res.get("ok", false)):
		audio_manager.play_sfx("merge")
		audio_manager.vibrate(25)
		_refresh_coins_hud()
	else:
		audio_manager.play_sfx("error")


func _on_booster_shuffle() -> void:
	var res := game_manager.use_booster_shuffle(15)
	if bool(res.get("ok", false)):
		audio_manager.play_sfx("click")
		audio_manager.vibrate(20)
		_refresh_coins_hud()
	else:
		audio_manager.play_sfx("error")


func _on_booster_scissors() -> void:
	var res := game_manager.use_booster_scissors(20)
	if bool(res.get("ok", false)):
		audio_manager.play_sfx("star_pop")
		audio_manager.vibrate(30)
		_refresh_coins_hud()
	else:
		audio_manager.play_sfx("error")


func _refresh_coins_hud() -> void:
	var c := game_manager.save_manager.get_coins()
	coins_label.text = "  🪙 %d  " % c
	if _coin_badge != null:
		_coin_badge.set_coins(c)
	if booster_dock != null:
		booster_dock.refresh_state(game_manager.save_manager)


func _check_quest_notifications() -> void:
	if quest_toast_banner == null or game_manager == null:
		return
	for q in QuestCatalogScript.pop_newly_completed_quests(game_manager.save_manager):
		quest_toast_banner.enqueue_quest(q)
		audio_manager.play_sfx("star_pop")


func _rebuild_spool_board(columns: Array) -> void:
	for child in yarn_balls_grid.get_children():
		child.queue_free()
	_spool_buttons.clear()

	var col_count := maxi(1, columns.size())
	yarn_balls_grid.columns = col_count
	# Always render 3 fixed visible rows so the board NEVER shrinks!
	# As front spools are picked, deeper spools emerge smoothly from the bottom row.
	const VISIBLE_ROWS := 3
	var had_prev := not _prev_visible_spools.is_empty()
	var next_visible: Dictionary = {}

	var exposed_colors := game_manager.puzzle_solver.get_exposed_colors()
	for r in range(VISIBLE_ROWS):
		for c in range(col_count):
			var col_arr: Array = columns[c]
			if r < col_arr.size():
				var sp: Dictionary = col_arr[r]
				var sp_id := String(sp.get("id", ""))
				var btn := YarnBallButton.new()
				yarn_balls_grid.add_child(btn)
				var cid := String(sp.get("color", ""))
				btn.setup_spool(sp, game_manager.yarn_manager.get_color_info(cid), exposed_colors.has(cid))
				btn.spool_tapped.connect(_on_spool_tapped)
				_spool_buttons[sp_id] = btn
				next_visible[sp_id] = r
				# Smooth bottom-up emergence animation when a new spool enters from below!
				if had_prev and not _prev_visible_spools.has(sp_id):
					btn.modulate.a = 0.0
					btn.scale = Vector2(0.80, 0.80)
					btn.pivot_offset = Vector2(90, 71)
					var tw := btn.create_tween().set_parallel(true).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
					tw.tween_property(btn, "modulate:a", 1.0, 0.24)
					tw.tween_property(btn, "scale", Vector2.ONE, 0.28)
			else:
				var spacer := Control.new()
				spacer.custom_minimum_size = Vector2(168, 134)
				spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				yarn_balls_grid.add_child(spacer)

	_prev_visible_spools = next_visible


func _update_tutorial_hand() -> void:
	if _in_home or splash_screen.visible or not bool(game_manager.current_level_data.get("is_tutorial", false)):
		tutorial_overlays.hide_hand()
		return
	if game_manager.state != GameManager.GameState.PLAYING:
		tutorial_overlays.hide_hand()
		return

	var exposed := game_manager.puzzle_solver.get_exposed_colors()
	var target_id := ""
	for sp in game_manager.yarn_manager.get_front_spools():
		if exposed.has(String(sp["color"])):
			target_id = String(sp["id"])
			break
	if target_id.is_empty():
		var fronts := game_manager.yarn_manager.get_front_spools()
		if not fronts.is_empty():
			target_id = String(fronts[0]["id"])

	if _spool_buttons.has(target_id):
		var btn: Control = _spool_buttons[target_id]
		if is_instance_valid(btn):
			var center_g := btn.get_global_transform() * (btn.size * 0.5)
			tutorial_overlays.show_hand_at(center_g)
			return
	tutorial_overlays.hide_hand()


func _on_spool_tapped(spool_id: String) -> void:
	var res := game_manager.on_spool_tapped(spool_id)
	if bool(res.get("valid", false)):
		audio_manager.play_sfx("click")
		audio_manager.vibrate(18)
		if int(game_manager.current_rules.get("move_limit", 0)) > 0:
			level_pill_bar.level_text = _build_level_pill_text(game_manager.current_level_data)
			level_pill_bar.queue_redraw()
	else:
		audio_manager.play_sfx("error")
		audio_manager.vibrate(45)
	call_deferred("_update_tutorial_hand")


func _on_tapestry_changed(grid: Array, _w: int, _h: int) -> void:
	artwork_renderer.update_grid(grid)
	_update_progress_ui(game_manager.puzzle_solver.get_progress_ratio())
	_refresh_spool_exposed_highlights()
	call_deferred("_update_tutorial_hand")


func _refresh_spool_exposed_highlights() -> void:
	var exposed := game_manager.puzzle_solver.get_exposed_colors()
	for sp_id in _spool_buttons.keys():
		var btn: YarnBallButton = _spool_buttons[sp_id]
		if is_instance_valid(btn):
			btn.set_exposed_match(exposed.has(btn.color_id))


func _on_tapestry_pulled(slot_index: int, color_id: String, cells: Array, progress_ratio: float) -> void:
	_update_progress_ui(progress_ratio)
	artwork_renderer.notify_columns_slid(cells)
	audio_manager.play_sfx("wind")
	if slot_index >= 0 and slot_index < _storage_views.size():
		var starts: Array = []
		for cell in cells:
			starts.append(artwork_renderer.get_cell_global_center(int(cell["row"]), int(cell["col"])))
		var target_pos := _storage_views[slot_index].get_spool_top_global_pos()
		yarn_ribbon_layer.spawn_ribbons(starts, target_pos, game_manager.yarn_manager.get_color_info(color_id))


func _on_spools_merged(_slot_index: int, _color_id: String, _total_remaining: int) -> void:
	audio_manager.play_sfx("merge")
	audio_manager.vibrate(35)
	_check_quest_notifications()


func _on_spool_completed(slot_index: int, color_id: String) -> void:
	audio_manager.play_sfx("star_pop")
	audio_manager.vibrate(25)
	if slot_index >= 0 and slot_index < _storage_views.size():
		yarn_ribbon_layer.spawn_confetti_burst(
			_storage_views[slot_index].get_spool_top_global_pos(),
			game_manager.yarn_manager.get_color_info(color_id)
		)


func _on_spools_changed(columns: Array) -> void:
	_rebuild_spool_board(columns)
	call_deferred("_update_tutorial_hand")


func _on_storage_changed(slots: Array) -> void:
	if slots.size() != _storage_views.size():
		_rebuild_storage_slots(slots)
		return
	for i in range(mini(slots.size(), _storage_views.size())):
		var slot: Dictionary = slots[i]
		var cid := String(slot.get("color", ""))
		_storage_views[i].update_slot(slot, game_manager.yarn_manager.get_color_info(cid))


func _update_progress_ui(ratio: float) -> void:
	level_pill_bar.set_progress(
		ratio,
		game_manager.puzzle_solver.unraveled_stitches,
		game_manager.puzzle_solver.total_stitches
	)


func _on_lives_changed(current_lives: int, max_lives: int) -> void:
	hearts_bar.set_lives(current_lives, max_lives)
	game_manager.save_manager.data["lives"] = current_lives
	game_manager.save_manager.save_to_disk()


func _on_move_feedback(is_valid: bool, message: String, _color_id: String, _amount: int) -> void:
	_show_toast(message, is_valid)


func _show_toast(message: String, is_positive: bool) -> void:
	feedback_toast.text = message
	feedback_toast.modulate.a = 1.0
	var col := Color("#2B6E68") if is_positive else Color("#C83E4D")
	feedback_toast.add_theme_color_override("font_color", col)
	_feedback_timer = 2.2


func _open_settings(in_gameplay: bool) -> void:
	audio_manager.play_sfx("click")
	if in_gameplay:
		game_manager.set_paused(true)
	settings_modal.open_settings(game_manager.save_manager, in_gameplay)


func _on_settings_closed() -> void:
	if not _in_home:
		game_manager.set_paused(false)


func _on_settings_changed(sound: bool, music: bool, vibration: bool, language: String) -> void:
	var s := game_manager.save_manager
	s.set_setting("sound", sound)
	s.set_setting("music", music)
	s.set_setting("vibration", vibration)
	s.set_setting("language", language)
	Loc.set_lang(language)
	audio_manager.apply_settings(sound, music, vibration)
	_refresh_localized_ui()


func _build_level_pill_text(level_data: Dictionary) -> String:
	var lvl_num := int(level_data.get("level_number", 1))
	var diff := String(level_data.get("difficulty", "Orta"))
	if lvl_num == 0:
		return Loc.t("tutorial_short")
	if game_manager.level_manager.is_special_challenge(level_data):
		var move_limit := int(game_manager.current_rules.get("move_limit", 0))
		if move_limit > 0:
			var left := maxi(0, move_limit - game_manager.moves_taken)
			return "★ %s · %d" % [String(level_data.get("title", Loc.t("challenge_short"))), left]
		return "★ %s" % String(level_data.get("title", Loc.t("challenge_short")))
	return "%s (%s)" % [Loc.t("level_n") % lvl_num, diff]


func _refresh_localized_ui() -> void:
	var pill_text := _build_level_pill_text(game_manager.current_level_data)
	level_pill_bar.set_level_info(
		pill_text,
		game_manager.puzzle_solver.get_progress_ratio(),
		game_manager.puzzle_solver.unraveled_stitches,
		game_manager.puzzle_solver.total_stitches
	)
	booster_dock.refresh_language()
	home_screen.refresh()
	game_over_screen.refresh_language()
	level_complete_screen.refresh_language()


func _on_settings_home_confirmed() -> void:
	game_manager.life_manager.lose_life()
	_show_home_screen()


func _on_settings_retry_confirmed() -> void:
	var next_lives := maxi(0, game_manager.life_manager.current_lives - 1)
	if next_lives <= 0:
		game_manager.life_manager.lose_life()
		game_manager.level_lost.emit(Loc.t("game_over_reason"))
		return
	game_manager.restart_level()
	game_manager.life_manager.current_lives = next_lives
	game_manager.life_manager.lives_changed.emit(next_lives, game_manager.life_manager.max_lives)
	_show_toast(Loc.t("toast_retry"), false)


func _on_resume_requested() -> void:
	pause_overlay.visible = false
	game_manager.set_paused(false)


func _on_restart_requested() -> void:
	pause_overlay.visible = false
	game_over_screen.visible = false
	level_complete_screen.visible = false
	game_manager.restart_level()


func _on_level_won(stars: int, gallery_reward: Dictionary, level_data: Dictionary) -> void:
	tutorial_overlays.hide_hand()
	audio_manager.play_sfx("firework")
	audio_manager.vibrate(50)
	get_tree().create_timer(0.45).timeout.connect(func() -> void:
		if level_complete_screen.visible:
			audio_manager.play_sfx("firework")
	)
	var coin_reward := int(level_data.get("coin_reward", 25))
	_refresh_coins_hud()
	_check_quest_notifications()
	level_complete_screen.show_complete(
		stars,
		gallery_reward,
		level_data.get("colors", {}),
		game_manager.puzzle_solver.get_initial_grid_snapshot(),
		game_manager.level_manager.has_next_level(),
		coin_reward,
		game_manager.life_manager.current_lives,
		game_manager.life_manager.max_lives,
		game_manager.save_manager.get_coins()
	)


func _on_victory_collection_requested() -> void:
	audio_manager.play_sfx("star_pop")
	_show_home_screen()
	home_screen.open_collections_tab()


func _on_level_lost(reason: String) -> void:
	tutorial_overlays.hide_hand()
	audio_manager.play_sfx("error")
	game_over_screen.show_game_over(reason)


func _on_second_chance_extra_slot() -> void:
	var res := game_manager.continue_with_extra_slot(150)
	if bool(res.get("ok", false)):
		audio_manager.play_sfx("star_pop")
		game_over_screen.visible = false
		_refresh_coins_hud()
		_rebuild_storage_slots(game_manager.storage_manager.get_slots())
	else:
		audio_manager.play_sfx("error")
		game_over_screen.show_status_message(String(res.get("msg", "")))


func _on_second_chance_clear_tray() -> void:
	game_manager.continue_by_clearing_tray()
	audio_manager.play_sfx("merge")
	game_over_screen.visible = false
	_rebuild_storage_slots(game_manager.storage_manager.get_slots())
	_rebuild_spool_board(game_manager.yarn_manager.get_columns_snapshot())


func _on_second_chance_give_up() -> void:
	audio_manager.play_sfx("click")
	game_over_screen.visible = false
	_show_home_screen()


func _on_next_level_requested() -> void:
	audio_manager.play_sfx("click")
	level_complete_screen.visible = false
	# After tutorial, show Home Screen or launch Level 1 directly with Merge Tutorial!
	if bool(game_manager.current_level_data.get("is_tutorial", false)):
		_show_home_screen()
		return
	if game_manager.level_manager.has_next_level():
		game_manager.start_level_by_index(game_manager.level_manager.current_level_index + 1)
	else:
		_show_home_screen()
