class_name BlockBuilder
extends RefCounted
## The rules for building and removing blocks. Tools ask it first, then do.
## A block bigger than one cell needs all its cells free, and building or
## removing it fills or empties them all (see [Footprints]). Signals name
## the block's base cell.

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
	var id := _world.registry.id_of(item.block)
	if id < 0 or not item.placement.allows(_world, cell):
		return false
	for offset in Footprints.offsets(_world.registry.get_type(id)):
		if offset != Vector3i.ZERO and _world.get_block(cell + offset) != BlockRegistry.AIR:
			return false
	return true


## Builds [param item] at [param cell] if allowed, pointing it along
## [param facing] if it is a block that runs one way. Returns whether it did.
func build(item: BuildItem, cell: Vector3i, facing := Vector3i.ZERO) -> bool:
	if not can_build(item, cell):
		return false
	_world.set_block_named(cell, item.block)
	Footprints.place_parts(_world, cell)
	var state := _world.get_state(cell) as FacingState
	if state:
		state.set_facing(facing)
	built.emit(cell)
	return true


## Whether [param cell] holds a block that [param item] builds and that can
## be turned (a belt tapped with the Belt tool).
func can_turn(item: BuildItem, cell: Vector3i) -> bool:
	return item.directional and _world.get_block(cell) == _world.registry.id_of(item.block) \
			and _world.get_state(cell) is FacingState


## Turns the block at [param cell] a quarter turn if [param item] can.
func turn(item: BuildItem, cell: Vector3i) -> bool:
	if not can_turn(item, cell):
		return false
	(_world.get_state(cell) as FacingState).turn()
	return true


## Whether the block filling [param cell] (any of its cells) can be removed.
func can_remove(cell: Vector3i) -> bool:
	var type := Footprints.type_at(_world, cell)
	return type != null and type.removable


## Removes the block filling [param cell] (leaving what its type says it
## turns into) if allowed. Returns whether it did.
func remove(cell: Vector3i) -> bool:
	if not can_remove(cell):
		return false
	var base := Footprints.base_of(_world, cell)
	var leaves := _world.get_block_type(base).removes_to
	removing.emit(base)
	Footprints.clear_parts(_world, base)
	_world.set_block(base, _world.registry.id_of(leaves) if leaves != &"" else BlockRegistry.AIR)
	removed.emit(base)
	return true
