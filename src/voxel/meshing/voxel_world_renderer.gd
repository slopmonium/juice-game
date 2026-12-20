class_name VoxelWorldRenderer
extends Node3D
## Shows a [VoxelWorld]: one MeshInstance3D per chunk, rebuilt (once per
## frame at most) when blocks in or next to the chunk change.

## Material for every cube block. Its shader samples the block texture array
## through the [code]block_textures[/code] parameter, which is set here.
@export var terrain_material: ShaderMaterial
## How round exposed cube edges are, as a fraction of a block.
@export_range(0.0, 0.45, 0.01) var edge_radius := 0.16
## Grid lines per half of each rounded edge; more is smoother.
@export_range(1, 8) var edge_segments := 3

var _world: VoxelWorld
var _mesher: ChunkMesher
## Builds block meshes the way the world is drawn; other views use it too.
var mesher: ChunkMesher:
	get:
		return _mesher
var _chunk_nodes: Dictionary[Vector3i, MeshInstance3D] = {}
var _dirty: Dictionary[Vector3i, bool] = {}


## Starts showing [param world], building every chunk now. Cells hidden in
## [param visibility] are left out until revealed.
func show_world(world: VoxelWorld, visibility: CellVisibility = null) -> void:
	_world = world
	var textures := BlockTextureArray.new(world.registry)
	terrain_material.set_shader_parameter(&"block_textures", textures.texture_array)
	_mesher = ChunkMesher.new(world, textures, RoundedCubeBuilder.new(edge_radius, edge_segments),
			terrain_material)
	_mesher.visibility = visibility
	if visibility:
		visibility.changed.connect(func(cell: Vector3i) -> void: _dirty[VoxelWorld.chunk_coord_of(cell)] = true)
	world.block_changed.connect(_on_block_changed)
	for coord in world.get_chunk_coords():
		_rebuild(coord)


func _process(_delta: float) -> void:
	if _dirty.is_empty():
		return
	for coord in _dirty:
		_rebuild(coord)
	_dirty.clear()


func _on_block_changed(position: Vector3i) -> void:
	# A block shapes its neighbours' faces, occlusion and caps, so every chunk
	# touching its 3x3x3 neighbourhood may change.
	for dy in [-1, 0, 1]:
		for dz in [-1, 0, 1]:
			for dx in [-1, 0, 1]:
				_dirty[VoxelWorld.chunk_coord_of(position + Vector3i(dx, dy, dz))] = true


func _rebuild(coord: Vector3i) -> void:
	var mesh := _mesher.build(coord)
	var node: MeshInstance3D = _chunk_nodes.get(coord)
	if mesh == null:
		if node:
			node.queue_free()
			_chunk_nodes.erase(coord)
		return
	if node == null:
		node = MeshInstance3D.new()
		node.name = "Chunk_%d_%d_%d" % [coord.x, coord.y, coord.z]
		node.position = Vector3(coord * ChunkData.SIZE)
		add_child(node)
		_chunk_nodes[coord] = node
	node.mesh = mesh
