class_name StorageManager
extends RefCounted

## Manages the 3 active spool dock / temporary storage slots below the knitted tapestry.
## Each occupied slot holds a spool (id, color, total, remaining) that automatically pulls
## matching bottom-edge stitches from the tapestry and frees its slot when remaining hits 0.

signal storage_changed(slots: Array)

var slot_count: int = 3
var slots: Array[Dictionary] = []
var _placement_order: Array[int] = []


func setup(p_slot_count: int = 3, _p_unused_cap: int = 0) -> void:
	slot_count = maxi(1, p_slot_count)
	slots.clear()
	_placement_order.clear()
	for i in range(slot_count):
		slots.append(_make_empty_slot(i))
	storage_changed.emit(get_slots())


func add_extra_slot(max_slots: int = 5) -> bool:
	if slot_count >= max_slots:
		return false
	var next_idx := slots.size()
	slots.append(_make_empty_slot(next_idx))
	slot_count = slots.size()
	storage_changed.emit(get_slots())
	return true


func _make_empty_slot(idx: int) -> Dictionary:
	return {
		"index": idx,
		"spool_id": "",
		"color": "",
		"total": 0,
		"remaining": 0,
		"col": 0,
		"pulling": false,
		"upgraded": false
	}


func get_slots() -> Array[Dictionary]:
	var copy: Array[Dictionary] = []
	for slot in slots:
		copy.append(slot.duplicate(true))
	return copy


func get_slot(slot_index: int) -> Dictionary:
	if slot_index < 0 or slot_index >= slots.size():
		return {}
	return slots[slot_index].duplicate(true)


func is_slot_empty(slot_index: int) -> bool:
	if slot_index < 0 or slot_index >= slots.size():
		return true
	return String(slots[slot_index]["color"]).is_empty() or int(slots[slot_index]["remaining"]) <= 0


func has_empty_slot() -> bool:
	for i in range(slots.size()):
		if is_slot_empty(i):
			return true
	return false


func get_occupied_count() -> int:
	var count := 0
	for i in range(slots.size()):
		if not is_slot_empty(i):
			count += 1
	return count


func place_spool(spool: Dictionary) -> int:
	## Places a spool into the first empty dock slot. Returns slot index, or -1 if full (prevents overflow).
	for i in range(slots.size()):
		if is_slot_empty(i):
			slots[i] = {
				"index": i,
				"spool_id": String(spool.get("id", "")),
				"color": String(spool.get("color", "")),
				"total": maxi(1, int(spool.get("total", spool.get("remaining", 1)))),
				"remaining": maxi(1, int(spool.get("remaining", 1))),
				"col": int(spool.get("col", 0)),
				"pulling": false,
				"upgraded": bool(spool.get("upgraded", false))
			}
			_placement_order.erase(i)
			_placement_order.append(i)
			storage_changed.emit(get_slots())
			return i
	return -1


func wind_into_slot(slot_index: int, amount: int) -> Dictionary:
	## Reduces a dock spool's remaining capacity by amount (never negative).
	## Automatically clears and frees the slot when remaining reaches 0!
	if slot_index < 0 or slot_index >= slots.size() or amount <= 0 or is_slot_empty(slot_index):
		return {"wound": 0, "remaining": 0, "completed": false}

	var slot: Dictionary = slots[slot_index]
	var rem := int(slot["remaining"])
	var wound := mini(rem, amount)
	var next_rem := maxi(0, rem - wound)
	slot["remaining"] = next_rem
	slot["pulling"] = (next_rem > 0)

	var completed := next_rem <= 0
	if completed:
		slots[slot_index] = _make_empty_slot(slot_index)
		_placement_order.erase(slot_index)
	else:
		slots[slot_index] = slot

	storage_changed.emit(get_slots())
	return {"wound": wound, "remaining": next_rem, "completed": completed}


func set_slot_pulling(slot_index: int, is_pulling: bool) -> void:
	if slot_index < 0 or slot_index >= slots.size() or is_slot_empty(slot_index):
		return
	if bool(slots[slot_index]["pulling"]) != is_pulling:
		slots[slot_index]["pulling"] = is_pulling
		storage_changed.emit(get_slots())


func try_merge_same_color() -> Dictionary:
	## If 3 occupied slots share the same yarn color, merges them into a single
	## upgraded 2x-speed spool in the first matching slot and frees the other 2 slots!
	var by_color: Dictionary = {}
	for i in range(slots.size()):
		if is_slot_empty(i):
			continue
		var cid := String(slots[i]["color"])
		if not by_color.has(cid):
			by_color[cid] = []
		by_color[cid].append(i)

	for cid in by_color.keys():
		var indices: Array = by_color[cid]
		if indices.size() >= 3:
			var target_idx := int(indices[0])
			var sum_rem := 0
			var sum_tot := 0
			for k in range(3):
				var si := int(indices[k])
				sum_rem += int(slots[si]["remaining"])
				sum_tot += int(slots[si]["total"])
			slots[target_idx]["remaining"] = sum_rem
			slots[target_idx]["total"] = sum_tot
			slots[target_idx]["upgraded"] = true
			for k in range(1, 3):
				var si := int(indices[k])
				slots[si] = _make_empty_slot(si)
				_placement_order.erase(si)
			storage_changed.emit(get_slots())
			return {"merged": true, "color": cid, "slot_index": target_idx, "remaining": sum_rem}

	return {"merged": false}


func pop_last_placed_spool() -> Dictionary:
	## Removes and returns the most recently placed dock spool (used for fair deadlock recovery).
	while not _placement_order.is_empty():
		var idx := int(_placement_order.pop_back())
		if not is_slot_empty(idx):
			var slot := slots[idx].duplicate(true)
			slots[idx] = _make_empty_slot(idx)
			storage_changed.emit(get_slots())
			return {
				"id": String(slot["spool_id"]),
				"color": String(slot["color"]),
				"total": int(slot["total"]),
				"remaining": int(slot["remaining"]),
				"col": int(slot["col"])
			}
	return {}


func get_total_remaining_in_dock() -> int:
	var total := 0
	for slot in slots:
		total += int(slot["remaining"])
	return total
