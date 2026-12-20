class_name InspectTool
extends WorldTool
## Tap a block to select it and see what it is doing; tap empty space to
## clear the selection.

var _pressed := false
var _pressed_cell := Vector3i.ZERO


func activate() -> void:
	context.selection.changed.connect(_show_selection)
	_show_selection()


func deactivate() -> void:
	context.selection.changed.disconnect(_show_selection)
	context.selection.clear()
	super()


func press(hit: VoxelRaycast.Hit, _screen_position: Vector2) -> void:
	_pressed = true
	_pressed_cell = hit.position


func release(_screen_position: Vector2, tap: bool) -> void:
	if tap and _pressed:
		context.selection.select(_pressed_cell)
	_pressed = false


func cancel() -> void:
	_pressed = false


func tap_empty() -> void:
	context.selection.clear()


func _show_selection() -> void:
	if context.selection.active:
		context.highlighter.show_cell(context.selection.position, CellHighlighter.Style.SELECTED)
	else:
		context.highlighter.clear()
