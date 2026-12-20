class_name FluidConnections
## The rule for which neighbouring blocks share fluid. Used by the fluid
## simulation and by models that draw connections (pipes).


static func spec_at(world: VoxelWorld, position: Vector3i) -> FluidBlockSpec:
	var type := world.get_block_type(position)
	return type.fluid if type else null


## Whether the fluid blocks at [param position] and the next cell along
## [param direction] are connected. Any two neighbouring fluid blocks are.
static func connects(world: VoxelWorld, position: Vector3i, direction: Vector3i) -> bool:
	return spec_at(world, position) != null and spec_at(world, position + direction) != null


## The directions a pipe-like block at [param position] runs in: towards each
## connected neighbour. A block with nothing to join runs straight along x,
## and a lone end runs straight through its cell.
static func arms(world: VoxelWorld, position: Vector3i) -> Array[Vector3i]:
	var result: Array[Vector3i] = []
	for direction in BlockFace.DIRECTIONS:
		if connects(world, position, direction):
			result.append(direction)
	if result.is_empty():
		result = [Vector3i.RIGHT, Vector3i.LEFT]
	elif result.size() == 1:
		result.append(-result[0])
	return result
