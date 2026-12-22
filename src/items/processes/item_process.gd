@abstract class_name ItemProcess
extends Resource
## What a machine does with items each tick: make them (a bottler), ship
## them (a dock). The machine's [ItemBlockSpec] holds one.


## Runs one tick on [param machine]; returns whether it did any work.
@abstract func run(machine: ItemMachine) -> bool


## Whether the machine takes items of [param type] in through its In hatches.
func accepts(_type: ItemType) -> bool:
	return false
