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
