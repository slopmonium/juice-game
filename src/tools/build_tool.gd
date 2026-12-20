class_name BuildTool
extends WorldTool
## Builds the selected [BuildItem]: tap a block face to build there, or for
## line items (pipes) press and drag to lay a straight run. A preview shows
## each cell in green where it can be built and red where it can't.

var item: BuildItem

var _pressed := false
var _start := Vector3i.ZERO
var _normal_axis := 1
var _cells: Array[Vector3i] = []


func _init(build_item: BuildItem) -> void:
	item = build_item


func hover(hit: VoxelRaycast.Hit) -> void:
	if _pressed:
		return
	if hit == null:
		context.highlighter.clear()
	else:
		_preview([item.placement.target_cell(hit)])


func press(hit: VoxelRaycast.Hit, _screen_position: Vector2) -> void:
	_pressed = true
	_start = item.placement.target_cell(hit)
	_normal_axis = 0 if hit.normal.x != 0 else (1 if hit.normal.y != 0 else 2)
	_preview([_start])


func drag(screen_position: Vector2) -> void:
	if not _pressed or not item.drag_builds_line:
		return
	var target: Variant = _cell_on_build_plane(screen_position)
	if target != null:
		_preview(BuildLine.cells(_start, target, _normal_axis))


func release(_screen_position: Vector2, tap: bool) -> void:
	if _pressed and (tap or item.drag_builds_line):
		for cell in _cells:
			context.builder.build(item, cell)
	_pressed = false
	_cells.clear()
	context.highlighter.clear()


func cancel() -> void:
	_pressed = false
	_cells.clear()
	super()


func _preview(cells: Array[Vector3i]) -> void:
	_cells = cells
	var styles: Array[int] = []
	var sizes: Array[Vector3i] = []
	var id := context.world.registry.id_of(item.block)
	var type := context.world.registry.get_type(id) if id > 0 else null
	for cell in cells:
		styles.append(CellHighlighter.Style.VALID if context.builder.can_build(item, cell)
				else CellHighlighter.Style.INVALID)
		sizes.append(type.footprint_size if type else Vector3i.ONE)
	context.highlighter.show_cells(cells, styles, sizes)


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
