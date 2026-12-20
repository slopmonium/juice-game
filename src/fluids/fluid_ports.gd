class_name FluidPorts
## The rules for a machine's fluid ports: where they are, what each is set
## to, and how a player switches them.
##
## A port is named by the cell just outside it, as an offset from the
## machine's base cell: for a one-cell machine that is simply the side's
## direction, and for a tall machine (Vector3i(0, 2, 0)) is the top of its
## upper cell. A port's setting is Off, In, or Out; a machine that makes
## more than one fluid has one Out setting per fluid (Out Concentrate, Out
## Water), numbered on from [enum Role] OUT.
##
## A block type's [FluidBlockSpec] lists its ports and their starting
## settings; the player's changes live in the block's [FluidPortState].
## Conduits (pipes) have no ports: they open on every side.

enum Role { OFF, IN, OUT }


## The ports of the machine at [param base].
static func ports(world: VoxelWorld, base: Vector3i) -> Array[Vector3i]:
	var spec := _machine_spec(world, base)
	var result: Array[Vector3i] = []
	if spec:
		result.assign(spec.ports.keys())
	return result


## What the port of the machine at [param base] named [param port] is set to.
static func setting_of(world: VoxelWorld, base: Vector3i, port: Vector3i) -> int:
	var spec := _machine_spec(world, base)
	if spec == null or not spec.ports.has(port):
		return Role.OFF
	var state := world.get_state(base) as FluidPortState
	return state.get_setting(port, spec.ports[port]) if state else spec.ports[port]


## What the side [param face] of [param cell] is set to; [param cell] may be
## any cell of a machine.
static func setting_at(world: VoxelWorld, cell: Vector3i, face: Vector3i) -> int:
	var base := Footprints.base_of(world, cell)
	return setting_of(world, base, cell + face - base)


static func role_at(world: VoxelWorld, cell: Vector3i, face: Vector3i) -> Role:
	return role_of(setting_at(world, cell, face))


static func role_of(setting: int) -> Role:
	return mini(setting, Role.OUT) as Role


## Which of the machine's outputs an Out setting sends.
static func output_of(setting: int) -> int:
	return maxi(setting - Role.OUT, 0)


## How many settings a port of a machine with [param spec] cycles through.
static func setting_count(spec: FluidBlockSpec) -> int:
	return Role.OUT + spec.get_output_count()


## Sets a port; does nothing for a port the machine doesn't have.
static func set_setting(world: VoxelWorld, base: Vector3i, port: Vector3i, setting: int) -> void:
	var state := world.get_state(base) as FluidPortState
	if state and ports(world, base).has(port):
		state.set_setting(port, setting)


## Moves a port on to its next setting: Off, In, then each Out, then Off.
static func cycle(world: VoxelWorld, base: Vector3i, port: Vector3i) -> int:
	var spec := _machine_spec(world, base)
	if spec == null:
		return Role.OFF
	var next := (setting_of(world, base, port) + 1) % setting_count(spec)
	set_setting(world, base, port, next)
	return next


## How many of the machine's ports are set to [param role].
static func count(world: VoxelWorld, base: Vector3i, role: Role) -> int:
	var result := 0
	for port in ports(world, base):
		if role_of(setting_of(world, base, port)) == role:
			result += 1
	return result


## A setting as the player reads it: "Off", "In", "Out", or the fluid an Out
## sends on a machine that makes several ("Concentrate").
static func setting_name(spec: FluidBlockSpec, setting: int) -> String:
	if setting < Role.OUT:
		return ["Off", "In"][setting]
	var fluid := output_fluid(spec, setting)
	return fluid.get_short_name() if fluid else "Out"


## The fluid an Out setting picks on a machine that makes several, else null.
static func output_fluid(spec: FluidBlockSpec, setting: int) -> FluidType:
	var outputs := spec.get_outputs()
	if setting < Role.OUT or outputs.size() < 2:
		return null
	return outputs[clampi(output_of(setting), 0, outputs.size() - 1)]


static func _machine_spec(world: VoxelWorld, base: Vector3i) -> FluidBlockSpec:
	var type := world.get_block_type(base)
	if type == null or type.fluid == null or type.fluid.conduit:
		return null
	return type.fluid
