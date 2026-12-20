class_name ContentsSection
extends MenuSection
## What a machine holds: for each of its vessels, the fluid, the amount and
## the limit, with a gauge. A distillery shows its juice, then each fluid it
## makes.

var _fluids: FluidSystem


func _init(fluids: FluidSystem) -> void:
	_fluids = fluids


func applies_to(type: BlockType) -> bool:
	return type.fluid != null and not type.fluid.conduit and type.fluid.capacity_ml > 0


func describe(cell: Vector3i, _type: BlockType, description: BlockDescription) -> void:
	var machine := _fluids.get_machine(cell)
	if machine == null:
		return
	for vessel in machine.get_vessels():
		var capacity := vessel.get_capacity_ml()
		var named := vessel.fluid if vessel.amount_ml > 0 else vessel.accepts
		if named:
			description.add_line([named.display_name + " ", VolumeFormat.text(vessel.amount_ml),
					" of " + VolumeFormat.text(capacity)])
		else:
			description.add_line(["Empty, holds ", VolumeFormat.text(capacity), ""])
		description.add_gauge(float(vessel.amount_ml) / capacity, named.color if named else Color.WHITE)
