class_name ItemPorts
## A machine's item ports (hatches): the [Ports] of its [ItemBlockSpec],
## seen on their own. A side with a fluid collar, or no port, is Off as far
## as items go. Conveyors (belts) have no ports.


## The item ports of the machine at [param base].
static func ports(world: VoxelWorld, base: Vector3i) -> Array[Vector3i]:
	var spec := _machine_spec(world, base)
	var result: Array[Vector3i] = []
	if spec:
		result.assign(spec.ports.keys())
	return result


## What the item port of the machine at [param base] named [param port] is set to.
static func setting_of(world: VoxelWorld, base: Vector3i, port: Vector3i) -> int:
	var spec := _machine_spec(world, base)
	if spec == null or not spec.has_port(port):
		return Ports.Role.OFF
	return Ports.setting_of(world, base, port)


## What the side [param face] of [param cell] (any cell of a machine) is set
## to for items.
static func role_at(world: VoxelWorld, cell: Vector3i, face: Vector3i) -> Ports.Role:
	var base := Footprints.base_of(world, cell)
	return Ports.role_of(setting_of(world, base, cell + face - base))


static func count(world: VoxelWorld, base: Vector3i, role: Ports.Role) -> int:
	var result := 0
	for port in ports(world, base):
		if Ports.role_of(setting_of(world, base, port)) == role:
			result += 1
	return result


static func _machine_spec(world: VoxelWorld, base: Vector3i) -> ItemBlockSpec:
	var type := world.get_block_type(base)
	if type == null or type.items == null or type.items.conveyor:
		return null
	return type.items
