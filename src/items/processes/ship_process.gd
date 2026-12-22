class_name ShipProcess
extends ItemProcess
## Ships away whatever comes in (a dock), one item a tick; the item system
## reports each shipment, and the game pays its value.


func run(machine: ItemMachine) -> bool:
	if machine.inbox.is_empty():
		return false
	var item: ItemType = machine.inbox.pop_front()
	machine.shipped.append(item)
	machine.shipped_count += 1
	machine.shipped_value += item.value
	return true


func accepts(type: ItemType) -> bool:
	return type != null
