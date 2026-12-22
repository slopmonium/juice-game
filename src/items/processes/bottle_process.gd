class_name BottleProcess
extends ItemProcess
## Fills bottles from the machine's own fluid (a bottler): it pours up to
## [member fill_ml_per_tick] into a bottle each tick, and every
## [member ml_per_bottle] makes one of the [member bottles] filled with that
## fluid. It waits while the last bottle has nowhere to go.

## One bottle for each fluid it can fill.
@export var bottles: Array[ItemType] = []
@export var ml_per_bottle := 250
@export var fill_ml_per_tick := 25

enum Wait { NONE, FLUID, NO_BOTTLE, FULL }


func run(machine: ItemMachine) -> bool:
	if waiting_for(machine) != Wait.NONE:
		return false
	if machine.progress == 0:
		machine.making = bottle_for(machine.fluid.fluid)
	var poured := mini(mini(fill_ml_per_tick, machine.fluid.amount_ml), ml_per_bottle - machine.progress)
	machine.fluid.remove(poured)
	machine.progress += poured
	if machine.progress >= ml_per_bottle:
		machine.outbox.append(machine.making)
		machine.progress = 0
		machine.making = null
	return true


## What keeps [param machine] from pouring now, or NONE.
func waiting_for(machine: ItemMachine) -> Wait:
	if not machine.has_outbox_room():
		return Wait.FULL
	var vessel := machine.fluid
	if vessel == null or vessel.amount_ml == 0:
		return Wait.FLUID
	if machine.progress > 0:
		return Wait.NONE if vessel.fluid == machine.making.fluid else Wait.FLUID
	return Wait.NONE if bottle_for(vessel.fluid) else Wait.NO_BOTTLE


## The bottle that holds [param fluid], or null.
func bottle_for(fluid: FluidType) -> ItemType:
	for bottle in bottles:
		if bottle.fluid == fluid:
			return bottle
	return null
