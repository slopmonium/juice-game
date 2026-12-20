class_name PortEditing
extends RefCounted
## Whether the player is setting the selected machine's ports. The card's
## Ports button opens it and Done closes it; choosing another block (or
## none) closes it too, so it is always about the selected block.

signal changed

var active := false
var _selection: BlockSelection


func _init(selection: BlockSelection) -> void:
	_selection = selection
	selection.changed.connect(close)


## The machine whose ports are being set.
func get_cell() -> Vector3i:
	return _selection.position


func open() -> void:
	if _selection.active and not active:
		active = true
		changed.emit()


func close() -> void:
	if active:
		active = false
		changed.emit()
