class_name BottleSection
extends MenuSection
## What a bottler fills and how fast, whether it is filling or what it
## waits for, and the bottle it has started (with a gauge).

var _items: ItemSystem


func _init(items: ItemSystem) -> void:
	_items = items


func applies_to(type: BlockType) -> bool:
	return type.items != null and type.items.process is BottleProcess


func describe(cell: Vector3i, type: BlockType, description: BlockDescription) -> void:
	var process := type.items.process as BottleProcess
	var per_second := float(process.fill_ml_per_tick * SimulationClock.TICKS_PER_SECOND) / process.ml_per_bottle
	description.add_line(["Fills up to ", "%s bottles/s" % _number(per_second),
			", " + VolumeFormat.text(process.ml_per_bottle) + " each"])
	var machine := _items.get_machine(cell)
	if machine == null:
		return
	match process.waiting_for(machine):
		BottleProcess.Wait.NONE:
			description.add_line(["", "Working", ""])
		BottleProcess.Wait.FLUID:
			description.add_line(["Waiting for ", "fluid", ""])
		BottleProcess.Wait.NO_BOTTLE:
			description.add_line(["Waiting: no bottle holds ", machine.fluid.fluid.display_name, ""])
		BottleProcess.Wait.FULL:
			description.add_line(["Waiting: ", "bottles", " have nowhere to go"])
	if machine.making:
		description.add_line(["Filling a ", machine.making.display_name, ""])
		description.add_gauge(float(machine.progress) / process.ml_per_bottle, machine.making.fluid.color)


static func _number(value: float) -> String:
	return ("%.1f" % value).rstrip("0").rstrip(".")
