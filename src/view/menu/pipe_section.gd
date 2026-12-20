class_name PipeSection
extends MenuSection
## What a pipe's run carries: the fluid in all its connected pipes, and
## whether it is moving.

var _fluids: FluidSystem


func _init(fluids: FluidSystem) -> void:
	_fluids = fluids


func applies_to(type: BlockType) -> bool:
	return type.fluid != null and type.fluid.conduit


func describe(cell: Vector3i, _type: BlockType, description: BlockDescription) -> void:
	var network := _fluids.get_network(cell)
	if network == null:
		return
	description.add_line(["", "Flowing", ""] if network.is_flowing() else ["Still", "", ""])
	var pipes := network.positions.size()
	var run := " in %d %s" % [pipes, "pipe" if pipes == 1 else "pipes"]
	if network.fluid and network.amount_ml > 0:
		description.add_line([network.fluid.display_name + " ", VolumeFormat.text(network.amount_ml),
				run + ", holds " + VolumeFormat.text(network.capacity_ml)])
	else:
		description.add_line(["Empty", "", run + ", holds " + VolumeFormat.text(network.capacity_ml)])
	description.add_gauge(network.get_fill_fraction(), network.fluid.color if network.fluid else Color.WHITE)
