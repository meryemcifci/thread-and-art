class_name LevelManager
extends RefCounted

## Manages loading tutorial, themed collection levels, and future special challenges.

const MANIFEST_PATH := "res://data/levels/levels_manifest.json"

var manifest: Dictionary = {}
var current_level_index: int = 0
var current_level_data: Dictionary = {}


func _init() -> void:
	load_manifest()


func load_manifest(path: String = MANIFEST_PATH) -> bool:
	if not FileAccess.file_exists(path):
		push_error("LevelManager: Manifest not found at %s" % path)
		return false
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return false
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if typeof(parsed) != TYPE_DICTIONARY:
		return false
	manifest = parsed
	return true


func get_designed_level_count() -> int:
	return manifest.get("levels", []).size()


func get_all_level_entries() -> Array:
	return manifest.get("levels", []).duplicate(true)


func get_collections() -> Array:
	return manifest.get("collections", []).duplicate(true)


func get_special_challenges() -> Array:
	return manifest.get("special_challenges", []).duplicate(true)


func load_tutorial_level() -> Dictionary:
	var tut: Dictionary = manifest.get("tutorial_level", {})
	current_level_index = -1
	return load_level_from_path(String(tut.get("path", "")))


func load_level_by_index(index: int) -> Dictionary:
	var levels: Array = manifest.get("levels", [])
	if index < 0 or index >= levels.size():
		push_error("LevelManager: Level index %d out of range." % index)
		return {}
	current_level_index = index
	var entry: Dictionary = levels[index]
	return load_level_from_path(String(entry.get("path", "")))


func load_level_by_id(level_id: String) -> Dictionary:
	var levels: Array = manifest.get("levels", [])
	for i in range(levels.size()):
		if String(levels[i].get("id", "")) == level_id:
			return load_level_by_index(i)
	var challenges: Array = manifest.get("special_challenges", [])
	for ch in challenges:
		if String(ch.get("id", "")) == level_id:
			current_level_index = -2
			return load_level_from_path(String(ch.get("path", "")))
	var tut: Dictionary = manifest.get("tutorial_level", {})
	if String(tut.get("id", "")) == level_id:
		return load_tutorial_level()
	return {}


func load_level_from_path(path: String) -> Dictionary:
	if path.is_empty() or not FileAccess.file_exists(path):
		push_error("LevelManager: Level file not found at %s" % path)
		return {}
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {}
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if typeof(parsed) != TYPE_DICTIONARY:
		return {}
	current_level_data = parsed
	return current_level_data.duplicate(true)


func has_next_level() -> bool:
	if current_level_index < -1:
		return false
	return current_level_index + 1 < get_designed_level_count()


func is_special_challenge(level_data: Dictionary = current_level_data) -> bool:
	return String(level_data.get("level_type", "designed")) == "special_challenge"


func get_rules(level_data: Dictionary = current_level_data) -> Dictionary:
	var defaults := {
		"batch_size": 3,
		"max_lives": 3,
		"storage_slots": 3,
		"strict_color_mode": false,
		"move_limit": 0,
		"special_mechanics": []
	}
	var raw_rules: Dictionary = level_data.get("rules", {})
	for key in raw_rules.keys():
		defaults[key] = raw_rules[key]
	return defaults
