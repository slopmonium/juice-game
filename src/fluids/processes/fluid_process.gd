@abstract class_name FluidProcess
extends Resource
## What a machine does with fluid each tick: make it (a juicer), split it (a
## distillery). The machine's [FluidBlockSpec] holds one; machines without
## one (tanks) only store.


## Runs one tick on [param machine]; returns whether it did any work.
@abstract func run(machine: FluidMachine) -> bool


## The fluids the process makes, in the order Out ports pick them.
func get_outputs() -> Array[FluidType]:
	return []


## The fluid the process takes in, or null if it takes none. A machine whose
## process takes fluid in keeps it in its own vessel, apart from each output.
func get_input() -> FluidType:
	return null
