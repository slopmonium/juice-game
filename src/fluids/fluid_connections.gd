class_name FluidConnections
## The rule for which neighbouring blocks share fluid. Used by the fluid
## simulation and by models that draw connections (pipes).


## The fluid spec of the block filling [param position] (a part of a big
## machine gives the machine's).
static func spec_at(world: VoxelWorld, position: Vector3i) -> FluidBlockSpec:
	var type := Footprints.type_at(world, position)
	return type.fluid if type else null


## Whether the fluid blocks at [param position] and the next cell along
## [param direction] are connected: two conduits always are; a conduit and a
## machine are where the machine has a port (in or out) on that side; two
## machines are where an out port meets an in port.
static func connects(world: VoxelWorld, position: Vector3i, direction: Vector3i) -> bool:
	var here := spec_at(world, position)
	var there := spec_at(world, position + direction)
	if here == null or there == null:
		return false
	if Footprints.base_of(world, position) == Footprints.base_of(world, position + direction):
		return false  # Two cells of one machine.
	if here.conduit and there.conduit:
		return true
	var leaving := FluidPorts.role_at(world, position, direction)
	var arriving := FluidPorts.role_at(world, position + direction, -direction)
	if here.conduit:
		return arriving != FluidPorts.Role.OFF
	if there.conduit:
		return leaving != FluidPorts.Role.OFF
	return (leaving == FluidPorts.Role.OUT and arriving == FluidPorts.Role.IN) \
			or (leaving == FluidPorts.Role.IN and arriving == FluidPorts.Role.OUT)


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
