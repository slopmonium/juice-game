class_name ContentsSection
extends MenuSection
## How full a machine is: its fluid, the amount and the limit, and a gauge.

var _fluids: FluidSystem


func _init(fluids: FluidSystem) -> void:
	_fluids = fluids


func applies_to(type: BlockType) -> bool:
	return type.fluid != null and not type.fluid.conduit and type.fluid.capacity_ml > 0


func describe(cell: Vector3i, type: BlockType, description: BlockDescription) -> void:
	var capacity := type.fluid.capacity_ml
	var amount := _fluids.get_block_amount_ml(cell)
	var fluid := _fluids.get_block_fluid(cell)
	if fluid and amount > 0.0:
		description.add_line([fluid.display_name + " ", VolumeFormat.text(amount), " of " + VolumeFormat.text(capacity)])
		description.gauge_color = fluid.color
	else:
		description.add_line(["Empty, holds ", VolumeFormat.text(capacity), ""])
	description.gauge = amount / capacity
