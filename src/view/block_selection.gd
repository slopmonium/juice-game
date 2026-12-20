class_name BlockSelection
extends RefCounted
## The block the player has selected to look at, if any.

signal changed

var position := Vector3i.ZERO
var active := false


func select(cell: Vector3i) -> void:
	position = cell
	active = true
	changed.emit()


func clear() -> void:
	if active:
		active = false
		changed.emit()
