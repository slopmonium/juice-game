class_name ChunkMesher
extends RefCounted
## Turns one chunk of the world into a mesh by letting each block's
## appearance append its own geometry.

var _world: VoxelWorld
var _textures: BlockTextureArray
var _cube_builder: RoundedCubeBuilder
var _terrain_material: Material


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
	var context := BlockMeshContext.new()
	context.world = _world
	context.batch = MeshBatch.new()
	context.textures = _textures
	context.cube_builder = _cube_builder
	context.terrain_material = _terrain_material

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
				if appearance == null:
					continue
				context.position = base + local
				context.origin = Vector3(local)
				context.state = chunk.get_state(local)
				context.seed = cell_seed(context.position)
				appearance.append_geometry(context)
	return context.batch.build_mesh()


## A stable pseudo-random integer for a cell.
static func cell_seed(position: Vector3i) -> int:
	return (position.x * 73856093) ^ (position.y * 19349663) ^ (position.z * 83492791)
