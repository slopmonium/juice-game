class_name FluidPorts
## A machine's fluid ports: the [Ports] of its [FluidBlockSpec], seen on
## their own. A side that has an item hatch, or no port, is Off as far as
## fluid goes, so pipes never join it. Conduits (pipes) have no ports: they
## open on every side.


## The fluid ports of the machine at [param base].
static func ports(world: VoxelWorld, base: Vector3i) -> Array[Vector3i]:
	var spec := _machine_spec(world, base)
	var result: Array[Vector3i] = []
	if spec:
		result.assign(spec.ports.keys())
	return result


## What the fluid port of the machine at [param base] named [param port] is
## set to; Off if it has no fluid port there.
static func setting_of(world: VoxelWorld, base: Vector3i, port: Vector3i) -> int:
	var spec := _machine_spec(world, base)
	if spec == null or not spec.has_port(port):
		return Ports.Role.OFF
	return Ports.setting_of(world, base, port)


## What the side [param face] of [param cell] is set to for fluid;
## [param cell] may be any cell of a machine.
static func setting_at(world: VoxelWorld, cell: Vector3i, face: Vector3i) -> int:
	var base := Footprints.base_of(world, cell)
	return setting_of(world, base, cell + face - base)


static func role_at(world: VoxelWorld, cell: Vector3i, face: Vector3i) -> Ports.Role:
	return Ports.role_of(setting_at(world, cell, face))


## Sets a fluid port (see [method Ports.set_setting]).
static func set_setting(world: VoxelWorld, base: Vector3i, port: Vector3i, setting: int) -> void:
	if _machine_spec(world, base) and _machine_spec(world, base).has_port(port):
		Ports.set_setting(world, base, port, setting)


## Moves a fluid port on to its next setting (see [method Ports.cycle]).
static func cycle(world: VoxelWorld, base: Vector3i, port: Vector3i) -> int:
	return Ports.cycle(world, base, port) if setting_count_at(world, base) > 0 else Ports.Role.OFF


## How many settings the machine's fluid ports cycle through; 0 if it has none.
static func setting_count_at(world: VoxelWorld, base: Vector3i) -> int:
	var spec := _machine_spec(world, base)
	return spec.get_setting_count() if spec else 0


## How many of the machine's fluid ports are set to [param role].
static func count(world: VoxelWorld, base: Vector3i, role: Ports.Role) -> int:
	var result := 0
	for port in ports(world, base):
		if Ports.role_of(setting_of(world, base, port)) == role:
			result += 1
	return result


## The fluid an Out setting picks on a machine that makes several, else null.
static func output_fluid(spec: FluidBlockSpec, setting: int) -> FluidType:
	var outputs := spec.get_outputs()
	if setting < Ports.Role.OUT or outputs.size() < 2:
		return null
	return outputs[clampi(Ports.output_of(setting), 0, outputs.size() - 1)]


static func _machine_spec(world: VoxelWorld, base: Vector3i) -> FluidBlockSpec:
	var type := world.get_block_type(base)
	if type == null or type.fluid == null or type.fluid.conduit:
		return null
	return type.fluid
