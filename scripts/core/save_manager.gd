class_name SaveManager
extends RefCounted

## Lightweight offline-only local JSON persistence for coins, levels, quests,
## tutorial progress, gallery rewards, and user settings.

const DEFAULT_SAVE_PATH := "user://thread_and_art_save.json"

var save_path: String = DEFAULT_SAVE_PATH
var data: Dictionary = {}


func _init(p_save_path: String = DEFAULT_SAVE_PATH) -> void:
	save_path = p_save_path
	_reset_defaults()
	load_save()


func _reset_defaults() -> void:
	data = {
		"version": 2,
		"coins": 0,
		"total_coins_earned": 0,
		"tutorial_done": false,
		"merge_tutorial_seen": false,
		"merges_done": 0,
		"completed_levels": {},
		"unlocked_gallery": [],
		"claimed_quests": [],
		"settings": {
			"sound": true,
			"music": false,
			"vibration": true,
			"language": "tr"
		}
	}


func load_save() -> void:
	if not FileAccess.file_exists(save_path):
		return
	var file := FileAccess.open(save_path, FileAccess.READ)
	if file == null:
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if typeof(parsed) == TYPE_DICTIONARY:
		for key in parsed.keys():
			data[key] = parsed[key]
		if typeof(data.get("settings", null)) != TYPE_DICTIONARY:
			data["settings"] = {"sound": true, "music": false, "vibration": true, "language": "tr"}


func save_to_disk() -> bool:
	var file := FileAccess.open(save_path, FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(JSON.stringify(data, "\t"))
	file.close()
	return true


func add_coins(amount: int) -> int:
	if amount <= 0:
		return get_coins()
	data["coins"] = get_coins() + amount
	data["total_coins_earned"] = int(data.get("total_coins_earned", 0)) + amount
	save_to_disk()
	return get_coins()


func get_coins() -> int:
	return int(data.get("coins", 0))


func spend_coins(amount: int) -> bool:
	if amount <= 0 or get_coins() < amount:
		return false
	data["coins"] = get_coins() - amount
	save_to_disk()
	return true


func get_total_coins_earned() -> int:
	return int(data.get("total_coins_earned", 0))


func is_tutorial_done() -> bool:
	return bool(data.get("tutorial_done", false))


func set_tutorial_done(done: bool = true) -> void:
	data["tutorial_done"] = done
	save_to_disk()


func is_merge_tutorial_seen() -> bool:
	return bool(data.get("merge_tutorial_seen", false))


func set_merge_tutorial_seen(seen: bool = true) -> void:
	data["merge_tutorial_seen"] = seen
	save_to_disk()


func record_merge() -> void:
	data["merges_done"] = int(data.get("merges_done", 0)) + 1
	save_to_disk()


func get_merges_done() -> int:
	return int(data.get("merges_done", 0))


func record_level_completion(level_id: String, stars: int, gallery_reward_id: String = "") -> void:
	var completed: Dictionary = data.get("completed_levels", {})
	var prev_stars := int(completed.get(level_id, 0))
	completed[level_id] = maxi(prev_stars, clampi(stars, 1, 3))
	data["completed_levels"] = completed

	if not gallery_reward_id.is_empty():
		var gallery: Array = data.get("unlocked_gallery", [])
		if not gallery.has(gallery_reward_id):
			gallery.append(gallery_reward_id)
		data["unlocked_gallery"] = gallery

	save_to_disk()


func is_level_completed(level_id: String) -> bool:
	var completed: Dictionary = data.get("completed_levels", {})
	return int(completed.get(level_id, 0)) > 0


func get_completed_level_count() -> int:
	var completed: Dictionary = data.get("completed_levels", {})
	return completed.size()


func get_best_stars(level_id: String) -> int:
	var completed: Dictionary = data.get("completed_levels", {})
	return int(completed.get(level_id, 0))


func get_total_stars() -> int:
	var completed: Dictionary = data.get("completed_levels", {})
	var total := 0
	for k in completed.keys():
		total += int(completed[k])
	return total


func get_completed_challenge_count() -> int:
	var completed: Dictionary = data.get("completed_levels", {})
	var cnt := 0
	for k in completed.keys():
		if String(k).begins_with("challenge_") and int(completed[k]) > 0:
			cnt += 1
	return cnt


func is_gallery_unlocked(gallery_reward_id: String) -> bool:
	var gallery: Array = data.get("unlocked_gallery", [])
	return gallery.has(gallery_reward_id)


func is_quest_claimed(quest_id: String) -> bool:
	var claimed: Array = data.get("claimed_quests", [])
	return claimed.has(quest_id)


func claim_quest(quest_id: String, reward_coins: int) -> bool:
	if is_quest_claimed(quest_id):
		return false
	var claimed: Array = data.get("claimed_quests", [])
	claimed.append(quest_id)
	data["claimed_quests"] = claimed
	add_coins(reward_coins)
	return true


func get_setting(key: String, default_val: Variant) -> Variant:
	var s: Dictionary = data.get("settings", {})
	return s.get(key, default_val)


func set_setting(key: String, val: Variant) -> void:
	var s: Dictionary = data.get("settings", {})
	s[key] = val
	data["settings"] = s
	save_to_disk()


func add_booster(kind: String, amount: int) -> int:
	if amount <= 0:
		return get_booster_count(kind)
	var b: Dictionary = data.get("boosters", {})
	b[kind] = int(b.get(kind, 0)) + amount
	data["boosters"] = b
	save_to_disk()
	return int(b[kind])


func get_booster_count(kind: String) -> int:
	var b: Dictionary = data.get("boosters", {})
	return int(b.get(kind, 0))


func consume_booster(kind: String) -> bool:
	var cnt := get_booster_count(kind)
	if cnt <= 0:
		return false
	var b: Dictionary = data.get("boosters", {})
	b[kind] = cnt - 1
	data["boosters"] = b
	save_to_disk()
	return true
