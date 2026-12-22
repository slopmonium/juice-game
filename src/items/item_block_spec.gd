class_name ItemBlockSpec
extends PortLayout
## How a block type takes part in moving items. A conveyor (a belt) carries
## items one way, towards its [FacingState]; a machine keeps the items it
## takes in and makes, and passes them through its item ports (hatches; its
## [member PortLayout.ports]). See [ItemSystem].

## Whether the block is a conveyor: it takes items from its back and sides
## and carries them out of its front.
@export var conveyor := false
## What the machine does each tick (fills bottles, ships them); empty for
## conveyors.
@export var process: ItemProcess
## How many items a machine holds that came in, waiting for its process.
@export var inbox_capacity := 2
## How many items a machine holds that it made, waiting to go out.
@export var outbox_capacity := 2


func get_kind_label() -> String:
	return "Items"
