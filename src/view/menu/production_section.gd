class_name ProductionSection
extends MenuSection
## What a machine makes and how fast, and whether it is working or why not.

var _world: VoxelWorld
var _fluids: FluidSystem


func _init(world: VoxelWorld, fluids: FluidSystem) -> void:
	_world = world
	_fluids = fluids


func applies_to(type: BlockType) -> bool:
	return type.fluid != null and type.fluid.production_ml_per_tick > 0


func describe(cell: Vector3i, type: BlockType, description: BlockDescription) -> void:
	var spec := type.fluid
	var per_second := spec.production_ml_per_tick * SimulationClock.TICKS_PER_SECOND
	description.add_line(["Makes ", VolumeFormat.text(per_second) + "/s", " of " + spec.produced_fluid.display_name])
	if _fluids.is_working(cell):
		description.add_line(["", "Working", ""])
	elif FluidPorts.count(_world, cell, FluidPorts.Role.OUT) == 0:
		description.add_line(["Waiting: no side is set to ", "Out", ""])
	else:
		description.add_line(["Waiting: ", "full", ", nothing is taking it"])
