class_name PortsSection
extends MenuSection
## How a machine's ports are set, and the way into setting them: every
## machine with ports gets the same Ports button on its card.

var _world: VoxelWorld


func _init(world: VoxelWorld) -> void:
	_world = world


func applies_to(type: BlockType) -> bool:
	return type.fluid != null and not type.fluid.conduit and not type.fluid.ports.is_empty()


func describe(cell: Vector3i, type: BlockType, description: BlockDescription) -> void:
	var inputs := FluidPorts.count(_world, cell, FluidPorts.Role.IN)
	var outputs := FluidPorts.count(_world, cell, FluidPorts.Role.OUT)
	description.port_summary = "%d in · %d out" % [inputs, outputs]
	description.has_ports = true
	for setting in FluidPorts.setting_count(type.fluid):
		description.port_settings.append(FluidPorts.setting_name(type.fluid, setting))
