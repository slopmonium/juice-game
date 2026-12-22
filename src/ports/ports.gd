class_name Ports
## The rules every port follows, whatever it moves: where a machine's ports
## are, what each is set to, and how a player switches them. A port is named
## by the cell just outside it, as an offset from the machine's base cell. A
## setting is Off, In or Out; a port that can send one of several things has
## one Out setting per thing, numbered on from [enum Role] OUT.
##
## A block type lists its ports in its [PortLayout]s (one per kind); the
## player's changes live in the block's [PortState]. [FluidPorts] and
## [ItemPorts] add what each kind means.

enum Role { OFF, IN, OUT }


## The port layouts of [param type] (none for air).
static func layouts(type: BlockType) -> Array[PortLayout]:
	return type.get_port_layouts() if type else ([] as Array[PortLayout])


## The layout that has the port [param port] of a block of [param type], or null.
static func layout_of(type: BlockType, port: Vector3i) -> PortLayout:
	for layout in layouts(type):
		if layout.has_port(port):
			return layout
	return null


## Every port of the machine at [param base], of every kind.
static func ports(world: VoxelWorld, base: Vector3i) -> Array[Vector3i]:
	var result: Array[Vector3i] = []
	for layout in layouts(world.get_block_type(base)):
		result.append_array(layout.ports.keys())
	return result


## What the port of the machine at [param base] named [param port] is set to.
static func setting_of(world: VoxelWorld, base: Vector3i, port: Vector3i) -> int:
	var layout := layout_of(world.get_block_type(base), port)
	if layout == null:
		return Role.OFF
	var state := world.get_state(base) as PortState
	return state.get_setting(port, layout.ports[port]) if state else layout.ports[port]


static func role_of(setting: int) -> Role:
	return mini(setting, Role.OUT) as Role


## Which of a machine's outputs an Out setting sends.
static func output_of(setting: int) -> int:
	return maxi(setting - Role.OUT, 0)


## Sets a port; does nothing for a port the machine doesn't have.
static func set_setting(world: VoxelWorld, base: Vector3i, port: Vector3i, setting: int) -> void:
	var state := world.get_state(base) as PortState
	if state and layout_of(world.get_block_type(base), port):
		state.set_setting(port, setting)


## Moves a port on to its next setting: Off, In, then each Out, then Off.
static func cycle(world: VoxelWorld, base: Vector3i, port: Vector3i) -> int:
	var layout := layout_of(world.get_block_type(base), port)
	if layout == null:
		return Role.OFF
	var next := (setting_of(world, base, port) + 1) % layout.get_setting_count()
	set_setting(world, base, port, next)
	return next


## How many of the machine's ports, of every kind, are set to [param role].
static func count(world: VoxelWorld, base: Vector3i, role: Role) -> int:
	var result := 0
	for port in ports(world, base):
		if role_of(setting_of(world, base, port)) == role:
			result += 1
	return result
