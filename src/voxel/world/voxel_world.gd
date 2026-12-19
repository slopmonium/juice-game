class_name VoxelWorld
extends RefCounted
## The block grid: which block is in every cell, plus per-block state.
## Knows nothing about rendering; listeners react to [signal block_changed].

## A block was placed, removed, or its state changed.
signal block_changed(position: Vector3i)

var registry: BlockRegistry
var _chunks: Dictionary[Vector3i, ChunkData] = {}


func _init(block_registry: BlockRegistry) -> void:
	registry = block_registry


static func chunk_coord_of(position: Vector3i) -> Vector3i:
	return Vector3i(
		floori(position.x / float(ChunkData.SIZE)),
		floori(position.y / float(ChunkData.SIZE)),
		floori(position.z / float(ChunkData.SIZE)))


static func local_of(position: Vector3i) -> Vector3i:
	return Vector3i(
		posmod(position.x, ChunkData.SIZE),
		posmod(position.y, ChunkData.SIZE),
		posmod(position.z, ChunkData.SIZE))


func get_block(position: Vector3i) -> int:
	var chunk: ChunkData = _chunks.get(chunk_coord_of(position))
	return chunk.get_id(local_of(position)) if chunk else BlockRegistry.AIR


func get_block_type(position: Vector3i) -> BlockType:
	return registry.get_type(get_block(position))


func get_state(position: Vector3i) -> BlockState:
	var chunk: ChunkData = _chunks.get(chunk_coord_of(position))
	return chunk.get_state(local_of(position)) if chunk else null


func is_occluding(position: Vector3i) -> bool:
	return registry.is_occluding(get_block(position))


## Places a block (or air) and gives it fresh state from its type.
func set_block(position: Vector3i, id: int) -> void:
	var coord := chunk_coord_of(position)
	var chunk: ChunkData = _chunks.get(coord)
	if chunk == null:
		if id == BlockRegistry.AIR:
			return
		chunk = ChunkData.new()
		_chunks[coord] = chunk
	var local := local_of(position)
	var old_state := chunk.get_state(local)
	if old_state:
		old_state.changed.disconnect(_on_state_changed.bind(position))
	chunk.set_id(local, id)
	var state := registry.get_type(id).create_state() if id != BlockRegistry.AIR else null
	chunk.set_state(local, state)
	if state:
		state.changed.connect(_on_state_changed.bind(position))
	block_changed.emit(position)


func set_block_named(position: Vector3i, name: StringName) -> void:
	var id := registry.id_of(name)
	assert(id >= 0, "Unknown block %s." % name)
	set_block(position, id)


func get_chunk(coord: Vector3i) -> ChunkData:
	return _chunks.get(coord)


func get_chunk_coords() -> Array[Vector3i]:
	return _chunks.keys()


func _on_state_changed(position: Vector3i) -> void:
	block_changed.emit(position)
