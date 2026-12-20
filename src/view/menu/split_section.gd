class_name SplitSection
extends MenuSection
## What a machine splits, into what and how fast, and whether it is working
## or what it waits for.

var _fluids: FluidSystem


func _init(fluids: FluidSystem) -> void:
	_fluids = fluids


func applies_to(type: BlockType) -> bool:
	return type.fluid != null and type.fluid.process is SplitProcess


func describe(cell: Vector3i, type: BlockType, description: BlockDescription) -> void:
	var process := type.fluid.process as SplitProcess
	description.add_line(["Splits up to ", _rate(process.input_ml_per_tick), " of " + process.input.display_name])
	# "into 20 ml/s of Berry Concentrate and 180 ml/s of Water"
	var parts := PackedStringArray()
	var plain := "into "
	for i in process.products.size():
		parts.append_array([plain, _rate(process.product_ml_per_tick[i])])
		plain = " of " + process.products[i].display_name + (" and " if i < process.products.size() - 1 else "")
	parts.append(plain)
	description.add_line(parts)
	var machine := _fluids.get_machine(cell)
	if machine == null:
		return
	if machine.worked_last_tick:
		description.add_line(["", "Working", ""])
	elif not process.has_input(machine):
		description.add_line(["Waiting for ", process.input.display_name, ""])
	else:
		var full := process.get_full_output(machine)
		description.add_line(["Waiting: ", process.products[maxi(full, 0)].display_name, " is full"])


static func _rate(ml_per_tick: int) -> String:
	return VolumeFormat.text(ml_per_tick * SimulationClock.TICKS_PER_SECOND) + "/s"

