class_name PortsSection
extends MenuSection
## How a machine's ports are set, and the way into setting them: every
## machine with ports (fluid collars, item hatches or both) gets the same
## Ports button on its card.

var _world: VoxelWorld


func _init(world: VoxelWorld) -> void:
	_world = world


func applies_to(type: BlockType) -> bool:
	return not type.get_port_layouts().is_empty()


func describe(cell: Vector3i, type: BlockType, description: BlockDescription) -> void:
	var inputs := Ports.count(_world, cell, Ports.Role.IN)
	var outputs := Ports.count(_world, cell, Ports.Role.OUT)
	description.port_summary = "%d in · %d out" % [inputs, outputs]
	description.has_ports = true
	# The settings of the kind of port with the most of them.
	var widest: PortLayout = null
	for layout in type.get_port_layouts():
		if widest == null or layout.get_setting_count() > widest.get_setting_count():
			widest = layout
	for setting in widest.get_setting_count():
		description.port_settings.append(widest.get_setting_name(setting))
