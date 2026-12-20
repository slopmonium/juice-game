class_name FluidType
extends Resource
## A kind of fluid, e.g. berry juice.

@export var id: StringName
@export var display_name: String
## Colour used to draw the fluid in tanks.
@export var color := Color.WHITE
## A shorter name where space is tight, such as on a port chip ("Concentrate"
## for Berry Concentrate); empty to use the display name.
@export var short_name := ""


func get_short_name() -> String:
	return short_name if short_name != "" else display_name
