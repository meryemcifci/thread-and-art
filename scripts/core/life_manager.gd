class_name LifeManager
extends RefCounted

## Manages player lives (default 3 per level), failure detection, and star rating calculation.

signal lives_changed(current_lives: int, max_lives: int)
signal lives_depleted()

var max_lives: int = 3
var current_lives: int = 3


func setup(p_max_lives: int = 3) -> void:
	max_lives = maxi(1, p_max_lives)
	current_lives = max_lives
	lives_changed.emit(current_lives, max_lives)


func lose_life() -> int:
	if current_lives <= 0:
		return 0
	current_lives = maxi(0, current_lives - 1)
	lives_changed.emit(current_lives, max_lives)
	if current_lives == 0:
		lives_depleted.emit()
	return current_lives


func is_depleted() -> bool:
	return current_lives <= 0


func get_star_rating() -> int:
	if current_lives >= max_lives:
		return 3
	if current_lives == max_lives - 1:
		return 2
	return 1
