class_name ProduceProcess
extends FluidProcess
## Makes a fluid from nothing, as far as there is room (a juicer pressing
## its bush).

@export var fluid: FluidType
@export var ml_per_tick := 0


func run(machine: FluidMachine) -> bool:
	var vessel := machine.outputs[0]
	if ml_per_tick <= 0 or not vessel.can_take(fluid):
		return false
	vessel.add(fluid, mini(ml_per_tick, vessel.get_room_ml()))
	return true


func get_outputs() -> Array[FluidType]:
	return [fluid]
