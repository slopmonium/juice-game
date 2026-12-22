class_name ShipSection
extends MenuSection
## What a dock pays for each kind of item, and what it has shipped so far.

var _items: ItemSystem
var _catalog: ItemCatalog


func _init(items: ItemSystem, catalog: ItemCatalog) -> void:
	_items = items
	_catalog = catalog


func applies_to(type: BlockType) -> bool:
	return type.items != null and type.items.process is ShipProcess


func describe(cell: Vector3i, _type: BlockType, description: BlockDescription) -> void:
	description.add_line(["Ships what comes in for ", "coins", ""])
	# "Water 1 · Juice 5 · Concentrate 60"
	var prices := PackedStringArray()
	for i in _catalog.items.size():
		var item := _catalog.items[i]
		prices.append_array([" · " if i > 0 else "", "%s %d" % [item.get_short_name(), item.value]])
	description.add_line(prices)
	var machine := _items.get_machine(cell)
	if machine == null or machine.shipped_count == 0:
		description.add_line(["Nothing shipped yet", "", ""])
		return
	var count := machine.shipped_count
	description.add_line(["Shipped ", "%d %s" % [count, "item" if count == 1 else "items"],
			" for %d coins" % machine.shipped_value])
