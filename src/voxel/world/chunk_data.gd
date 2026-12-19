class_name ChunkData
extends RefCounted
## Block ids and per-block state of one SIZE^3 cube of the world.

const SIZE := 16
const VOLUME := SIZE * SIZE * SIZE

var _ids := PackedInt32Array()
var _states: Dictionary[int, BlockState] = {}
var _block_count := 0


func _init() -> void:
	_ids.resize(VOLUME)


static func index_of(local: Vector3i) -> int:
	return local.x + SIZE * (local.z + SIZE * local.y)


func get_id(local: Vector3i) -> int:
	return _ids[index_of(local)]


func set_id(local: Vector3i, id: int) -> void:
	var i := index_of(local)
	if (_ids[i] == 0) != (id == 0):
		_block_count += 1 if id != 0 else -1
	_ids[i] = id


func get_state(local: Vector3i) -> BlockState:
	return _states.get(index_of(local))


func set_state(local: Vector3i, state: BlockState) -> void:
	if state == null:
		_states.erase(index_of(local))
	else:
		_states[index_of(local)] = state


func is_empty() -> bool:
	return _block_count == 0
