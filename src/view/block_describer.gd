class_name BlockDescriber
extends RefCounted
## Turns a block and what it is doing into text for the info panel.

var _world: VoxelWorld
var _fluids: FluidSystem


func _init(world: VoxelWorld, fluids: FluidSystem) -> void:
	_world = world
	_fluids = fluids


## A title line and detail lines for the block at [param cell].
func describe(cell: Vector3i) -> PackedStringArray:
	var type := _world.get_block_type(cell)
	if type == null:
		return PackedStringArray()
	var lines := PackedStringArray([type.display_name])
	if type.fluid == null:
		return lines
	var spec := type.fluid
	var network := _fluids.get_network(cell)
	if spec.production_ml_per_tick > 0:
		var per_second := spec.production_ml_per_tick * SimulationClock.TICKS_PER_SECOND
		var producing := network != null and network.amount_ml < network.capacity_ml
		lines.append("Makes %s/s of %s%s" % [format_volume(per_second), spec.produced_fluid.display_name,
				"" if producing else " (full: nowhere to put it)"])
	var fluid_name := network.fluid.display_name if network and network.fluid else "Empty"
	if spec.shows_level():
		lines.append("%s: %s / %s" % [fluid_name, format_volume(_fluids.get_block_amount_ml(cell)),
				format_volume(spec.capacity_ml)])
	if network:
		lines.append("Network: %s / %s in %d blocks" % [format_volume(network.amount_ml),
				format_volume(network.capacity_ml), network.positions.size()])
	return lines


## "750 ml" or "12.40 L".
static func format_volume(ml: float) -> String:
	if absf(ml) < 1000.0:
		return "%d ml" % roundi(ml)
	return "%.2f L" % (ml / 1000.0)
