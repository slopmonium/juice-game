class_name BuildTool
extends WorldTool
## Builds the selected [BuildItem] for its price: tap a block face to build
## there, or for line items (pipes, belts) press and drag to lay a straight
## run. A preview shows each cell in green where it can be built and paid
## for, and red where it can't. A block that runs one way (a belt) faces the
## way the line was dragged, or away from the camera when tapped; tapping
## one already built turns it instead.

var item: BuildItem

var _pressed := false
var _start := Vector3i.ZERO
var _normal_axis := 1
var _cells: Array[Vector3i] = []
## The block the press landed on, when this item can turn it.
var _turnable: Variant = null


func _init(build_item: BuildItem) -> void:
	item = build_item


func hover(hit: VoxelRaycast.Hit) -> void:
	if _pressed:
		return
	if hit == null:
		context.highlighter.clear()
	elif context.builder.can_turn(item, hit.position):
		context.highlighter.show_cell(hit.position, CellHighlighter.Style.SELECTED)
	else:
		_preview([item.placement.target_cell(hit)])


func press(hit: VoxelRaycast.Hit, _screen_position: Vector2) -> void:
	_pressed = true
	_start = item.placement.target_cell(hit)
	_normal_axis = 0 if hit.normal.x != 0 else (1 if hit.normal.y != 0 else 2)
	_turnable = hit.position if context.builder.can_turn(item, hit.position) else null
	if _turnable != null:
		_cells.clear()
		context.highlighter.show_cell(hit.position, CellHighlighter.Style.SELECTED)
	else:
		_preview([_start])


func drag(screen_position: Vector2) -> void:
	if not _pressed or not item.drag_builds_line:
		return
	var target: Variant = _cell_on_build_plane(screen_position)
	if target != null and (_turnable == null or target != _start):
		_turnable = null
		_preview(BuildLine.cells(_start, target, _normal_axis))


func release(_screen_position: Vector2, tap: bool) -> void:
	if _pressed and tap and _turnable != null:
		context.builder.turn(item, _turnable)
	elif _pressed and (tap or item.drag_builds_line):
		var facing := _facing()
		for cell in _cells:
			context.purchases.build(item, cell, facing)
	_pressed = false
	_turnable = null
	_cells.clear()
	context.highlighter.clear()


func cancel() -> void:
	_pressed = false
	_turnable = null
	_cells.clear()
	super()


func _preview(cells: Array[Vector3i]) -> void:
	_cells = cells
	var styles: Array[int] = []
	var sizes: Array[Vector3i] = []
	var id := context.world.registry.id_of(item.block)
	var type := context.world.registry.get_type(id) if id > 0 else null
	var planned := 0
	for cell in cells:
		var ok := context.purchases.can_build(item, cell, planned)
		if ok:
			planned += item.price
		styles.append(CellHighlighter.Style.VALID if ok else CellHighlighter.Style.INVALID)
		sizes.append(type.footprint_size if type else Vector3i.ONE)
	context.highlighter.show_cells(cells, styles, sizes)


## Which way a block that runs one way should point: along the dragged
## line, or (for a tap or an upright line) away from the camera.
func _facing() -> Vector3i:
	if not item.directional:
		return Vector3i.ZERO
	if _cells.size() > 1:
		var step := _cells[1] - _cells[0]
		if step.y == 0:
			return step
	return Facings.away_from(context.camera)


## The cell under the pointer in the layer the drag started in, or null.
func _cell_on_build_plane(screen_position: Vector2) -> Variant:
	var camera := context.camera
	var normal := Vector3.ZERO
	normal[_normal_axis] = 1.0
	var plane := Plane(normal, _start[_normal_axis] + 0.5)
	var point: Variant = plane.intersects_ray(camera.project_ray_origin(screen_position),
			camera.project_ray_normal(screen_position))
	if point == null:
		return null
	var cell := Vector3i((point as Vector3).floor())
	cell[_normal_axis] = _start[_normal_axis]
	return cell
