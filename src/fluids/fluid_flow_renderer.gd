class_name FluidFlowRenderer
extends Node3D
## Draws a window strip along every arm of pipe-like blocks
## ([method FluidBlockSpec.shows_flow]): empty glass, the fluid's colour, or
## bands of fluid sliding along the pipe away from the juicers while the
## network is producing.

## Colour of a window with nothing behind it.
@export var empty_color := Palette.SKY_LIGHT

var _world: VoxelWorld
var _fluids: FluidSystem
var _visibility: CellVisibility
var _motion: MotionSettings
var _node := MeshInstance3D.new()
var _material := ShaderMaterial.new()
var _signature := []
var _dirty := true


func setup(world: VoxelWorld, fluids: FluidSystem, visibility: CellVisibility, motion: MotionSettings) -> void:
	_world = world
	_fluids = fluids
	_visibility = visibility
	_motion = motion
	_material.shader = preload("res://shaders/fluid_flow.gdshader")
	_node.material_override = _material
	_node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_node)
	fluids.networks_changed.connect(_mark_dirty)
	fluids.ticked.connect(_check_signature)
	visibility.changed.connect(func(_cell: Vector3i) -> void: _mark_dirty())
	motion.changed.connect(_apply_motion)
	_apply_motion()


func _apply_motion() -> void:
	_material.set_shader_parameter(&"speed", 0.0 if _motion.reduced else 1.2)


func _mark_dirty() -> void:
	_dirty = true


## Rebuilds only when a network starts or stops producing or gets fluid.
func _check_signature() -> void:
	var signature := []
	for network in _fluids.get_networks():
		signature.append([network.is_producing(), network.fluid])
	if signature != _signature:
		_signature = signature
		_dirty = true


func _process(_delta: float) -> void:
	if _dirty:
		_dirty = false
		_rebuild()


func _rebuild() -> void:
	var distances := FluidFlow.distances(_world, _fluids)
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var any := false
	for position in _fluids.get_positions():
		var spec := FluidConnections.spec_at(_world, position)
		if spec == null or not spec.shows_flow() or _visibility.is_hidden(position):
			continue
		var network := _fluids.get_network(position)
		var color := network.fluid.color if network.fluid and network.amount_ml > 0 else empty_color
		for arm in FluidConnections.arms(_world, position):
			_add_arm(surface, spec, position, arm, color, distances)
			any = true
	_node.mesh = surface.commit() if any else null


func _add_arm(surface: SurfaceTool, spec: FluidBlockSpec, position: Vector3i, arm: Vector3i, color: Color,
		distances: Dictionary[Vector3i, int]) -> void:
	var flowing := distances.has(position)
	var here := float(distances.get(position, 0))
	var there := here
	if flowing and distances.has(position + arm):
		there = here + signf(distances[position + arm] - here) * 0.5
	var center := Vector3(position) + Vector3(0.5, 0.5, 0.5)
	var along := Vector3(arm)
	# Horizontal arms show their window on top; vertical ones on both sides.
	var normals: Array[Vector3] = [Vector3.UP]
	if arm.y != 0:
		normals = [Vector3.BACK, Vector3.FORWARD]
	for normal in normals:
		var across := along.cross(normal).normalized() * spec.flow_window_width * 0.5
		var lift := normal * spec.flow_window_offset
		var a := center + lift
		var b := center + lift + along * (0.5 - 0.09)
		var uv_a := Vector2(here, 1.0 if flowing else 0.0)
		var uv_b := Vector2(lerpf(here, there, (0.5 - 0.09) / 0.5), uv_a.y)
		var corners := [[a - across, uv_a], [a + across, uv_a], [b + across, uv_b], [b - across, uv_b]]
		for i: int in [0, 1, 2, 0, 2, 3]:
			surface.set_color(color)
			surface.set_uv(corners[i][1])
			surface.add_vertex(corners[i][0])
