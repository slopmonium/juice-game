@abstract
class_name MenuSection
extends RefCounted
## One part of a block's menu: the info card shows every section that
## applies to the selected block, in order. A tank's menu is its contents
## and its ports; a juicer's adds what it makes. A new kind of machine gets
## its menu by adding a section here, not by changing the card.


## Whether this section has something to say about blocks of [param type].
@abstract func applies_to(type: BlockType) -> bool


## Adds this section's lines (and gauge, or ports) to [param description].
@abstract func describe(cell: Vector3i, type: BlockType, description: BlockDescription) -> void
