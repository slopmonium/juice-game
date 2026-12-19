class_name BerryBushState
extends BlockState
## Which of a berry bush's berries are still on it.

## Number of berry spots on the bush. Read by [BerryBushModel].
@export_range(0, 32) var max_berries := 7

var _present := PackedByteArray()


func initialize() -> void:
	_present.resize(max_berries)
	_present.fill(1)


func has_berry(slot: int) -> bool:
	return slot >= 0 and slot < _present.size() and _present[slot] == 1


func get_berry_count() -> int:
	return _present.count(1)


## Removes the berry in [param slot]. Returns false if it was already gone.
func remove_berry(slot: int) -> bool:
	if not has_berry(slot):
		return false
	_present[slot] = 0
	emit_changed()
	return true


## Removes any one remaining berry. Returns its slot, or -1 if none are left.
func pick_berry() -> int:
	var slot := _present.rfind(1)
	if slot >= 0:
		remove_berry(slot)
	return slot


## Puts every berry back.
func regrow() -> void:
	_present.fill(1)
	emit_changed()
