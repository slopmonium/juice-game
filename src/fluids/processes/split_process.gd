class_name SplitProcess
extends FluidProcess
## Splits one fluid into its parts (a distillery turning Berry Juice into
## Berry Concentrate and Water). Each tick it takes in up to
## [member input_ml_per_tick] of the input; every time that much has gone in,
## it makes [member product_ml_per_tick] of each product. It only takes
## input while there is room for a whole batch of every product.

@export var input: FluidType
## The most it takes in per tick, and the size of one batch.
@export var input_ml_per_tick := 0
@export var products: Array[FluidType] = []
## Millilitres of each product per batch, in the order of [member products].
@export var product_ml_per_tick: Array[int] = []


func run(machine: FluidMachine) -> bool:
	if not has_input(machine) or get_full_output(machine) >= 0:
		return false
	var taken := mini(machine.input.amount_ml, input_ml_per_tick)
	machine.input.remove(taken)
	machine.progress_ml += taken
	if machine.progress_ml >= input_ml_per_tick:
		machine.progress_ml -= input_ml_per_tick
		for i in products.size():
			machine.outputs[i].add(products[i], product_ml_per_tick[i])
	return true


func get_outputs() -> Array[FluidType]:
	return products


func get_input() -> FluidType:
	return input


## Whether [param machine] holds any input.
func has_input(machine: FluidMachine) -> bool:
	return machine.input.fluid == input and machine.input.amount_ml > 0


## The first product with no room for a batch in [param machine], or -1.
func get_full_output(machine: FluidMachine) -> int:
	for i in products.size():
		var vessel := machine.outputs[i]
		if vessel.get_room_ml() < product_ml_per_tick[i] or not vessel.can_take(products[i]):
			return i
	return -1
