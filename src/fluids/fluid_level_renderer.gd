class_name FluidLevelRenderer
extends Node3D
## Draws the fluid inside blocks that show their level (tanks) as a cylinder
## that rises and falls with the block's share of its network.

## How quickly the drawn level follows the real one; higher is snappier.
@export var smoothing := 10.0

var _fluids: FluidSystem
var _world: VoxelWorld
var _visibility: CellVisibility
var _motion: MotionSettings
var _levels: Dictionary[Vector3i, MeshInstance3D] = {}
var _targets: Dictionary[Vector3i, float] = {}
var _materials: Dictionary[FluidType, StandardMaterial3D] = {}
var _mesh := CylinderMesh.new()


func show_fluids(world: VoxelWorld, fluids: FluidSystem, visibility: CellVisibility = null,
		motion: MotionSettings = null) -> void:
	_world = world
	_fluids = fluids
	_visibility = visibility
	_motion = motion
	_mesh.top_radius = 1.0
	_mesh.bottom_radius = 1.0
	_mesh.height = 1.0
	_mesh.radial_segments = 32
	_mesh.rings = 1
	fluids.networks_changed.connect(_sync_blocks)
	fluids.ticked.connect(_update_targets)
	_sync_blocks()


func _process(delta: float) -> void:
	var weight := 1.0 if _motion and _motion.reduced else 1.0 - exp(-smoothing * delta)
	for position in _levels:
		var node := _levels[position]
		var fill := lerpf(node.get_meta(&"fill", 0.0), _targets.get(position, 0.0), weight)
		node.set_meta(&"fill", fill)
		_place(node, position, fill)


func _sync_blocks() -> void:
	var wanted: Dictionary[Vector3i, bool] = {}
	for position in _fluids.get_positions():
		if FluidConnections.spec_at(_world, position).shows_level():
			wanted[position] = true
	for position in _levels.keys():
		if not wanted.has(position):
			_levels[position].queue_free()
			_levels.erase(position)
			_targets.erase(position)
	for position in wanted:
		if not _levels.has(position):
			var node := MeshInstance3D.new()
			node.mesh = _mesh
			node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(node)
			_levels[position] = node
	_update_targets()


func _update_targets() -> void:
	for position in _levels:
		var capacity := _fluids.get_block_capacity_ml(position)
		_targets[position] = _fluids.get_block_amount_ml(position) / capacity if capacity > 0 else 0.0
		var network := _fluids.get_network(position)
		if network and network.fluid:
			_levels[position].material_override = _material_for(network.fluid)


func _place(node: MeshInstance3D, position: Vector3i, fill: float) -> void:
	var spec := FluidConnections.spec_at(_world, position)
	if spec == null or not spec.shows_level():
		node.visible = false  # Removed; dropped at the next network rebuild.
		return
	var height := (spec.level_top - spec.level_bottom) * fill
	node.visible = height > 0.002 and not (_visibility and _visibility.is_hidden(position))
	node.position = Vector3(position) + Vector3(0.5, spec.level_bottom + height * 0.5, 0.5)
	node.scale = Vector3(spec.level_radius, maxf(height, 0.001), spec.level_radius)


func _material_for(fluid: FluidType) -> StandardMaterial3D:
	if not _materials.has(fluid):
		var material := StandardMaterial3D.new()
		material.albedo_color = fluid.color
		material.roughness = 0.35
		material.metallic_specular = 0.4
		_materials[fluid] = material
	return _materials[fluid]
