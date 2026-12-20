class_name BlockDescriber
extends RefCounted
## Turns a block and what it is doing into the words on the info card, in
## the style guide's voice: the thing, then the amount, then the limit.

var _world: VoxelWorld
var _fluids: FluidSystem


func _init(world: VoxelWorld, fluids: FluidSystem) -> void:
	_world = world
	_fluids = fluids


## What to say about the block at [param cell], or null for air.
func describe(cell: Vector3i) -> BlockDescription:
	var type := _world.get_block_type(cell)
	if type == null:
		return null
	var description := BlockDescription.new()
	description.title = type.display_name
	if type.fluid == null:
		return description
	var spec := type.fluid
	var network := _fluids.get_network(cell)
	if spec.production_ml_per_tick > 0:
		var per_second := spec.production_ml_per_tick * SimulationClock.TICKS_PER_SECOND
		description.add_line(["Makes ", format_volume(per_second) + "/s", " of " + spec.produced_fluid.display_name])
		if network and not network.is_producing():
			description.add_line(["Waiting: the network is ", "full", ""])
	if spec.shows_level():
		var amount := _fluids.get_block_amount_ml(cell)
		if network and network.fluid and amount > 0.0:
			description.add_line([network.fluid.display_name + " ", format_volume(amount),
					" of " + format_volume(spec.capacity_ml)])
			description.gauge_color = network.fluid.color
		else:
			description.add_line(["Empty, holds ", format_volume(spec.capacity_ml), ""])
		description.gauge = amount / spec.capacity_ml
	if network:
		var blocks := network.positions.size()
		description.add_line(["Network ", format_volume(network.amount_ml), " of %s in %d %s" % [
				format_volume(network.capacity_ml), blocks, "block" if blocks == 1 else "blocks"]])
	return description


## "750 ml" under a litre; litres with at most two decimals above:
## "47.78 L", "200.9 L", "100 L".
static func format_volume(ml: float) -> String:
	if absf(ml) < 1000.0:
		return "%d ml" % roundi(ml)
	var litres := "%.2f" % (ml / 1000.0)
	litres = litres.rstrip("0").rstrip(".")
	return litres + " L"
