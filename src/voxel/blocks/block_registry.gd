class_name BlockRegistry
extends RefCounted
## Maps block types to compact numeric ids for voxel storage. Id 0 is air.

const AIR := 0

var _types: Array[BlockType] = [null]
var _ids_by_name: Dictionary[StringName, int] = {}


func _init(catalog: BlockCatalog) -> void:
	for type in catalog.blocks:
		assert(type != null and type.id != &"", "Every catalog entry needs an id.")
		assert(not _ids_by_name.has(type.id), "Duplicate block id %s." % type.id)
		_ids_by_name[type.id] = _types.size()
		_types.append(type)


## The numeric id of a block type name, or -1 if unknown.
func id_of(name: StringName) -> int:
	return _ids_by_name.get(name, -1)


## The block type for a numeric id; null for air.
func get_type(id: int) -> BlockType:
	return _types[id]


func get_count() -> int:
	return _types.size()


func is_occluding(id: int) -> bool:
	return id != AIR and _types[id].occludes


## Every block type except air.
func get_types() -> Array[BlockType]:
	return _types.slice(1)
