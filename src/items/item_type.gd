class_name ItemType
extends Resource
## One kind of thing that rides belts and gets shipped (a bottle of Water).
## Pure data.

@export var id: StringName
@export var display_name: String
## A short name for tight spaces.
@export var short_name: String
## Coins it earns when shipped from a dock.
@export var value := 0
## The fluid it is filled with, for items a bottler makes; empty for others.
@export var fluid: FluidType
## How it looks on a belt, drawn around the middle of its floor (0, 0, 0)
## and about a fifth of a block across.
@export var model: BlockModel


func get_short_name() -> String:
	return short_name if short_name != "" else display_name
