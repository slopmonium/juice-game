class_name FluidPorts
## The rules for a machine's fluid ports: which sides can have one, what
## each is set to (off, in or out), and how a player switches them.
##
## A block type's [FluidBlockSpec] lists the sides that can have a port and
## what they start as; the player's changes live in the block's
## [FluidPortState]. Conduits (pipes) have no ports: they open on every side.

enum Role { OFF, IN, OUT }


## The sides of the block at [param position] that can have a port, as
## outward directions. Empty for conduits and blocks without fluid.
static func faces(world: VoxelWorld, position: Vector3i) -> Array[Vector3i]:
	var type := world.get_block_type(position)
	if type == null or type.fluid == null or type.fluid.conduit:
		return []
	return type.fluid.port_faces


## What the side of the block at [param position] facing [param face] is set to.
static func role_at(world: VoxelWorld, position: Vector3i, face: Vector3i) -> Role:
	var type := world.get_block_type(position)
	if type == null or type.fluid == null or not type.fluid.port_faces.has(face):
		return Role.OFF
	var state := world.get_state(position) as FluidPortState
	return state.get_role(face, type.fluid.default_port_role) if state else type.fluid.default_port_role


## Sets the side of the block at [param position] facing [param face]; does
## nothing for a side that can't have a port.
static func set_role(world: VoxelWorld, position: Vector3i, face: Vector3i, role: Role) -> void:
	var state := world.get_state(position) as FluidPortState
	if state and faces(world, position).has(face):
		state.set_role(face, role)


## Moves a side on to its next setting: off, then in, then out, then off.
static func cycle(world: VoxelWorld, position: Vector3i, face: Vector3i) -> Role:
	var next := next_role(role_at(world, position, face))
	set_role(world, position, face, next)
	return next


static func next_role(role: Role) -> Role:
	return (role + 1) % Role.size() as Role


## How many of the block's ports are set to [param role].
static func count(world: VoxelWorld, position: Vector3i, role: Role) -> int:
	var result := 0
	for face in faces(world, position):
		if role_at(world, position, face) == role:
			result += 1
	return result
