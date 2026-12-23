class_name CozyInventory
extends Resource
## Typed stackable RPG inventory with slot cap and JSON-ready save/load helpers.

signal changed()
signal item_added(item_id: StringName, amount: int, new_total: int)
signal item_removed(item_id: StringName, amount: int, new_total: int)

@export_range(1, 200, 1) var max_slots: int = 24
## Internal storage: Array of {"id": StringName, "count": int}
var _slots: Array[Dictionary] = []


func add_item(item_id: StringName, amount: int = 1, max_stack: int = 99) -> int:
	if item_id == &"" or amount <= 0:
		return 0
	var remaining: int = amount
	for slot in _slots:
		if slot["id"] == item_id and slot["count"] < max_stack:
			var add_now: int = mini(remaining, max_stack - int(slot["count"]))
			slot["count"] = int(slot["count"]) + add_now
			remaining -= add_now
			if remaining <= 0:
				break

	while remaining > 0 and _slots.size() < max_slots:
		var add_now: int = mini(remaining, max_stack)
		_slots.append({"id": item_id, "count": add_now})
		remaining -= add_now

	var added: int = amount - remaining
	if added > 0:
		item_added.emit(item_id, added, get_count(item_id))
		changed.emit()
	return added


func remove_item(item_id: StringName, amount: int = 1) -> int:
	if item_id == &"" or amount <= 0:
		return 0
	var remaining: int = amount
	for i in range(_slots.size() - 1, -1, -1):
		if _slots[i]["id"] == item_id:
			var take_now: int = mini(remaining, int(_slots[i]["count"]))
			_slots[i]["count"] = int(_slots[i]["count"]) - take_now
			remaining -= take_now
			if int(_slots[i]["count"]) <= 0:
				_slots.remove_at(i)
			if remaining <= 0:
				break

	var removed: int = amount - remaining
	if removed > 0:
		item_removed.emit(item_id, removed, get_count(item_id))
		changed.emit()
	return removed


func get_count(item_id: StringName) -> int:
	var total: int = 0
	for slot in _slots:
		if slot["id"] == item_id:
			total += int(slot["count"])
	return total


func has_item(item_id: StringName, amount: int = 1) -> bool:
	return get_count(item_id) >= amount


func get_slots_snapshot() -> Array[Dictionary]:
	var copy: Array[Dictionary] = []
	for slot in _slots:
		copy.append({"id": slot["id"], "count": int(slot["count"])})
	return copy


func to_dict() -> Dictionary:
	var serialized: Array = []
	for slot in _slots:
		serialized.append({"id": String(slot["id"]), "count": int(slot["count"])})
	return {"max_slots": max_slots, "slots": serialized}


func from_dict(data: Dictionary) -> void:
	max_slots = int(data.get("max_slots", max_slots))
	_slots.clear()
	for entry in data.get("slots", []):
		if entry is Dictionary and entry.has("id") and entry.has("count"):
			var count: int = int(entry["count"])
			if count > 0:
				_slots.append({"id": StringName(str(entry["id"])), "count": count})
	changed.emit()
