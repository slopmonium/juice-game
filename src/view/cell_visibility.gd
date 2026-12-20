class_name CellVisibility
extends RefCounted
## Cells whose blocks some animation is drawing by itself for a moment (a
## block gliding into place). Views of the world leave hidden cells out.

signal changed(cell: Vector3i)

var _hidden: Dictionary[Vector3i, int] = {}


## Hides [param cell] until a matching [method reveal]. Calls nest.
func hide(cell: Vector3i) -> void:
	_hidden[cell] = _hidden.get(cell, 0) + 1
	if _hidden[cell] == 1:
		changed.emit(cell)


func reveal(cell: Vector3i) -> void:
	if not _hidden.has(cell):
		return
	_hidden[cell] -= 1
	if _hidden[cell] <= 0:
		_hidden.erase(cell)
		changed.emit(cell)


func is_hidden(cell: Vector3i) -> bool:
	return _hidden.has(cell)
