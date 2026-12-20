class_name CellHighlighter
extends Node3D
## Draws see-through boxes with solid edges over cells: a preview of where
## something will be built (or why it can't), what will be removed, or what is
## selected. The edges show through blocks, so a box is never hidden.

enum Style { VALID, INVALID, REMOVE, SELECTED }

## Fill colour of each style; its edges use the same colour, opaque.
const _COLORS := {
	Style.VALID: Color(1.0, 1.0, 1.0, 0.3),
	Style.INVALID: Color(1.0, 0.3, 0.25, 0.35),
	Style.REMOVE: Color(1.0, 0.4, 0.2, 0.4),
	Style.SELECTED: Color(1.0, 0.85, 0.3, 0.25),
}
const _BOX_SIZE := 1.06
const _EDGE_THICKNESS := 0.05

var _pool: Array[MeshInstance3D] = []
var _fills: Dictionary[int, StandardMaterial3D] = {}
var _edges: Dictionary[int, StandardMaterial3D] = {}
var _mesh := BoxMesh.new()
var _frame := _frame_mesh(_BOX_SIZE, _EDGE_THICKNESS)


func _ready() -> void:
	_mesh.size = Vector3.ONE * _BOX_SIZE
	for style: int in _COLORS:
		var color: Color = _COLORS[style]
		_fills[style] = _material(color, false)
		_edges[style] = _material(Color(color, 1.0), true)


func _material(color: Color, on_top: bool) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.albedo_color = color
	material.no_depth_test = on_top
	material.render_priority = 1 if on_top else 0
	if on_top:
		material.cull_mode = BaseMaterial3D.CULL_DISABLED
	return material


## Shows one box per cell; [param styles] has one [enum Style] per cell.
func show_cells(cells: Array[Vector3i], styles: Array[int]) -> void:
	while _pool.size() < cells.size():
		var node := MeshInstance3D.new()
		node.mesh = _mesh
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var edges := MeshInstance3D.new()
		edges.mesh = _frame
		edges.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		node.add_child(edges)
		add_child(node)
		_pool.append(node)
	for i in _pool.size():
		var node := _pool[i]
		node.visible = i < cells.size()
		if node.visible:
			node.position = Vector3(cells[i]) + Vector3.ONE * 0.5
			node.material_override = _fills[styles[i]]
			(node.get_child(0) as MeshInstance3D).material_override = _edges[styles[i]]


func show_cell(cell: Vector3i, style: int) -> void:
	show_cells([cell], [style])


func clear() -> void:
	for node in _pool:
		node.visible = false


## The 12 edges of a cube of [param size] centred on the origin, as thin bars.
static func _frame_mesh(size: float, thickness: float) -> ArrayMesh:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var h := size * 0.5
	var t := thickness * 0.5
	for axis in 3:
		for corner in 4:
			var a := (axis + 1) % 3
			var b := (axis + 2) % 3
			var center := Vector3.ZERO
			center[a] = h if corner & 1 else -h
			center[b] = h if corner & 2 else -h
			var half := Vector3(t, t, t)
			half[axis] = h + t
			_add_box(surface, center - half, center + half)
	return surface.commit()


static func _add_box(surface: SurfaceTool, lo: Vector3, hi: Vector3) -> void:
	var p := func(i: int) -> Vector3:
		return Vector3(hi.x if i & 1 else lo.x, hi.y if i & 2 else lo.y, hi.z if i & 4 else lo.z)
	# Each face as two triangles; the edge material draws both sides.
	for face: Array in [[0, 2, 3, 1], [4, 5, 7, 6], [0, 1, 5, 4], [2, 6, 7, 3], [0, 4, 6, 2], [1, 3, 7, 5]]:
		for i: int in [0, 1, 2, 0, 2, 3]:
			surface.add_vertex(p.call(face[i]))
