class_name RemoveTool
extends WorldTool
## Tap a built block to remove it and get back what it cost (a juicer also
## gives its bush back).

var _pressed := false
var _pressed_cell := Vector3i.ZERO


func hover(hit: VoxelRaycast.Hit) -> void:
	_show(hit.position if hit else null)


func press(hit: VoxelRaycast.Hit, _screen_position: Vector2) -> void:
	_pressed = true
	_pressed_cell = hit.position
	_show(hit.position)


func release(_screen_position: Vector2, tap: bool) -> void:
	if tap and _pressed:
		context.purchases.remove(_pressed_cell)
	_pressed = false
	context.highlighter.clear()


func cancel() -> void:
	_pressed = false
	super()


func _show(cell: Variant) -> void:
	if cell == null:
		context.highlighter.clear()
		return
	var base := Footprints.base_of(context.world, cell)
	var style := CellHighlighter.Style.REMOVE if context.purchases.can_remove(cell) else CellHighlighter.Style.INVALID
	context.highlighter.show_cell(base, style, Footprints.size_at(context.world, base))
