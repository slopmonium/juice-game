class_name BlockDescriber
extends RefCounted
## Builds a block's menu: its name, then what each [MenuSection] that
## applies to it has to say, in order.

var _world: VoxelWorld
var _sections: Array[MenuSection]


func _init(world: VoxelWorld, sections: Array[MenuSection]) -> void:
	_world = world
	_sections = sections


## The menu sections for a game with fluids: what a machine makes, what it
## holds, what a pipe carries, then its ports.
static func standard(world: VoxelWorld, fluids: FluidSystem) -> BlockDescriber:
	return BlockDescriber.new(world, [ProductionSection.new(world, fluids), ContentsSection.new(fluids),
			PipeSection.new(fluids), PortsSection.new(world)])


## What to say about the block at [param cell], or null for air.
func describe(cell: Vector3i) -> BlockDescription:
	var type := _world.get_block_type(cell)
	if type == null:
		return null
	var description := BlockDescription.new()
	description.title = type.display_name
	for section in _sections:
		if section.applies_to(type):
			section.describe(cell, type, description)
	return description
