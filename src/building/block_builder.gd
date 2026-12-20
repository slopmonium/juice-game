class_name BlockBuilder
extends RefCounted
## The rules for building and removing blocks. Tools ask it first, then do.

## A block was built at [param cell].
signal built(cell: Vector3i)
## The block at [param cell] is about to be removed (it is still there).
signal removing(cell: Vector3i)
## The block at [param cell] was removed.
signal removed(cell: Vector3i)

var _world: VoxelWorld


func _init(world: VoxelWorld) -> void:
	_world = world


func can_build(item: BuildItem, cell: Vector3i) -> bool:
	return _world.registry.id_of(item.block) >= 0 and item.placement.allows(_world, cell)


## Builds [param item] at [param cell] if allowed. Returns whether it did.
func build(item: BuildItem, cell: Vector3i) -> bool:
	if not can_build(item, cell):
		return false
	_world.set_block_named(cell, item.block)
	built.emit(cell)
	return true


func can_remove(cell: Vector3i) -> bool:
	var type := _world.get_block_type(cell)
	return type != null and type.removable


## Removes the block at [param cell] (leaving what its type says it turns
## into) if allowed. Returns whether it did.
func remove(cell: Vector3i) -> bool:
	if not can_remove(cell):
		return false
	var leaves := _world.get_block_type(cell).removes_to
	removing.emit(cell)
	_world.set_block(cell, _world.registry.id_of(leaves) if leaves != &"" else BlockRegistry.AIR)
	removed.emit(cell)
	return true
