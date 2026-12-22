class_name BeltSection
extends MenuSection
## What a belt is carrying, and how to turn it.

var _items: ItemSystem


func _init(items: ItemSystem) -> void:
	_items = items


func applies_to(type: BlockType) -> bool:
	return type.items != null and type.items.conveyor


func describe(cell: Vector3i, _type: BlockType, description: BlockDescription) -> void:
	description.add_line(["Carries items the way its ", "arrow", " points"])
	var lane := _items.get_lane(cell)
	if lane == null or lane.items.is_empty():
		description.add_line(["Empty", "", ""])
	else:
		var names := PackedStringArray()
		for item in lane.items:
			names.append(item.type.get_short_name())
		description.add_line(["Carrying ", ", ".join(names), ""])
	description.add_line(["Tap it with the ", "Belt", " tool to turn it"])
