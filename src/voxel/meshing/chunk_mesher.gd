class_name ChunkMesher
extends RefCounted
## Turns one chunk of the world into a mesh by letting each block's
## appearance append its own geometry.

var _world: VoxelWorld
var _textures: BlockTextureArray
var _cube_builder: RoundedCubeBuilder
var _terrain_material: Material
## Cells left out of chunk meshes while an animation draws them.
var visibility: CellVisibility


func _init(world: VoxelWorld, textures: BlockTextureArray, cube_builder: RoundedCubeBuilder,
		terrain_material: Material) -> void:
	_world = world
	_textures = textures
	_cube_builder = cube_builder
	_terrain_material = terrain_material


## The chunk's mesh in chunk-local space, or null if it draws nothing.
func build(coord: Vector3i) -> ArrayMesh:
	var chunk := _world.get_chunk(coord)
	if chunk == null or chunk.is_empty():
		return null
	var context := _new_context()
	var base := coord * ChunkData.SIZE
	var registry := _world.registry
	for y in ChunkData.SIZE:
		for z in ChunkData.SIZE:
			for x in ChunkData.SIZE:
				var local := Vector3i(x, y, z)
				var id := chunk.get_id(local)
				if id == BlockRegistry.AIR:
					continue
				var appearance := registry.get_type(id).appearance
				if appearance == null or (visibility and visibility.is_hidden(base + local)):
					continue
				context.position = base + local
				context.origin = Vector3(local)
				context.state = chunk.get_state(local)
				context.seed = cell_seed(context.position)
				appearance.append_geometry(context)
	return context.batch.build_mesh()


## The block at [param position] on its own, with its cell's minimum corner
## at the origin, or null if it draws nothing.
func build_cell(position: Vector3i) -> ArrayMesh:
	var type := _world.get_block_type(position)
	if type == null or type.appearance == null:
		return null
	var context := _set_up(_new_context(), position)
	type.appearance.append_geometry(context)
	return context.batch.build_mesh()


## [param model] as it would be drawn at [param position], with the cell's
## minimum corner at the origin (for parts drawn apart from the world).
func build_model(model: BlockModel, position: Vector3i) -> ArrayMesh:
	var context := _set_up(_new_context(), position)
	model.build(context)
	return context.batch.build_mesh()


func _new_context() -> BlockMeshContext:
	var context := BlockMeshContext.new()
	context.world = _world
	context.batch = MeshBatch.new()
	context.textures = _textures
	context.cube_builder = _cube_builder
	context.terrain_material = _terrain_material
	return context


func _set_up(context: BlockMeshContext, position: Vector3i) -> BlockMeshContext:
	context.position = position
	context.origin = Vector3.ZERO
	context.state = _world.get_state(position)
	context.seed = cell_seed(position)
	return context


## A stable pseudo-random integer for a cell.
static func cell_seed(position: Vector3i) -> int:
	return (position.x * 73856093) ^ (position.y * 19349663) ^ (position.z * 83492791)
