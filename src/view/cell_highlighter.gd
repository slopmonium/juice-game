class_name CellHighlighter
extends Node3D
## Draws see-through boxes with solid edges over cells: a preview of where
## something will be built (or why it can't), what will be removed, or what is
## selected. The edges show through blocks, so a box is never hidden. A box
## can span several cells, for blocks bigger than one.

enum Style { VALID, INVALID, REMOVE, SELECTED }

## Fill and edge colours of each style, from the style guide's BuildPreview.
const _FILLS := {
	Style.VALID: Color(Palette.PAPER, 0.3),
	Style.INVALID: Color(Palette.DANGER, 0.3),
	Style.REMOVE: Color(Palette.DANGER_SOFT, 0.6),
	Style.SELECTED: Color(Palette.YELLOW, 0.25),
}
const _EDGES := {
	Style.VALID: Palette.PAPER,
	Style.INVALID: Palette.DANGER,
	Style.REMOVE: Palette.DANGER,
	Style.SELECTED: Palette.YELLOW_DEEP,
}
## Styles whose edges are dashed, so they differ by more than colour.
const _DASHED := [Style.INVALID]
## How much a box sticks out past its cells.
const _BOX_MARGIN := 0.06
const _EDGE_THICKNESS := 0.05
## How quickly boxes glide to a new cell; higher is snappier.
@export var glide_rate := 22.0

var motion: MotionSettings

var _pool: Array[MeshInstance3D] = []
var _fills: Dictionary[int, StandardMaterial3D] = {}
var _edges: Dictionary[int, StandardMaterial3D] = {}
## Box, frame and dashed-frame meshes for each box size, made when first needed.
var _meshes: Dictionary[Vector3i, Array] = {}
var _targets: Array[Vector3] = []


func _ready() -> void:
	for style: int in _FILLS:
		_fills[style] = _material(_FILLS[style], false)
		_edges[style] = _material(_EDGES[style], true)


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


## Shows one box per cell; [param styles] has one [enum Style] per cell, and
## [param sizes] how many cells each box spans from its cell (one by default).
func show_cells(cells: Array[Vector3i], styles: Array[int], sizes: Array[Vector3i] = []) -> void:
	while _pool.size() < cells.size():
		var node := MeshInstance3D.new()
		node.visible = false
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var edges := MeshInstance3D.new()
		edges.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		node.add_child(edges)
		add_child(node)
		_pool.append(node)
		_targets.append(Vector3.ZERO)
	for i in _pool.size():
		var node := _pool[i]
		var was_visible := node.visible
		node.visible = i < cells.size()
		if node.visible:
			var size: Vector3i = sizes[i] if i < sizes.size() else Vector3i.ONE
			var meshes := _meshes_for(size)
			_targets[i] = Vector3(cells[i]) + Vector3(size) * 0.5
			if not was_visible or node.mesh != meshes[0]:
				node.position = _targets[i]  # A new box appears in place.
			node.mesh = meshes[0]
			node.material_override = _fills[styles[i]]
			var edges := node.get_child(0) as MeshInstance3D
			edges.material_override = _edges[styles[i]]
			edges.mesh = meshes[2] if styles[i] in _DASHED else meshes[1]


func _process(delta: float) -> void:
	var weight := 1.0 if motion and motion.reduced else 1.0 - exp(-glide_rate * delta)
	for i in _pool.size():
		if _pool[i].visible:
			_pool[i].position = _pool[i].position.lerp(_targets[i], weight)


func show_cell(cell: Vector3i, style: int, size := Vector3i.ONE) -> void:
	show_cells([cell], [style], [size])


## [box, frame, dashed frame] for a box spanning [param size] cells.
func _meshes_for(size: Vector3i) -> Array:
	if not _meshes.has(size):
		var box := BoxMesh.new()
		box.size = Vector3(size) + Vector3.ONE * _BOX_MARGIN
		_meshes[size] = [box, _frame_mesh(box.size, _EDGE_THICKNESS, 1),
				_frame_mesh(box.size, _EDGE_THICKNESS, 4)]
	return _meshes[size]


func clear() -> void:
	for node in _pool:
		node.visible = false


## The 12 edges of a box of [param size] centred on the origin, as thin
## bars, each cut into [param dashes] dashes per block of length (1 for
## solid edges).
static func _frame_mesh(size: Vector3, thickness: float, dashes_per_block: int) -> ArrayMesh:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var h := size * 0.5
	var t := thickness * 0.5
	for axis in 3:
		for corner in 4:
			var a := (axis + 1) % 3
			var b := (axis + 2) % 3
			var center := Vector3.ZERO
			center[a] = h[a] if corner & 1 else -h[a]
			center[b] = h[b] if corner & 2 else -h[b]
			var length := size[axis] + thickness
			var dashes := 1 if dashes_per_block == 1 else maxi(1, roundi(dashes_per_block * size[axis]))
			var step := length / (dashes * 2 - 1)
			for dash in dashes:
				var lo := center - Vector3(t, t, t)
				var hi := center + Vector3(t, t, t)
				lo[axis] = -h[axis] - t + dash * 2 * step
				hi[axis] = lo[axis] + step
				_add_box(surface, lo, hi)
	return surface.commit()


static func _add_box(surface: SurfaceTool, lo: Vector3, hi: Vector3) -> void:
	var p := func(i: int) -> Vector3:
		return Vector3(hi.x if i & 1 else lo.x, hi.y if i & 2 else lo.y, hi.z if i & 4 else lo.z)
	# Each face as two triangles; the edge material draws both sides.
	for face: Array in [[0, 2, 3, 1], [4, 5, 7, 6], [0, 1, 5, 4], [2, 6, 7, 3], [0, 4, 6, 2], [1, 3, 7, 5]]:
		for i: int in [0, 1, 2, 0, 2, 3]:
			surface.add_vertex(p.call(face[i]))
