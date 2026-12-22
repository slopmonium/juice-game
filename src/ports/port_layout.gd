class_name PortLayout
extends Resource
## One kind of port a block type has (fluid collars, item hatches): where
## they are, what each starts as, and what a port of this kind can be set
## to. A side has at most one port, of one kind. [Ports] works on every
## layout of a block the same way; each kind's own rules live in its
## subclass ([FluidBlockSpec], [ItemBlockSpec]).

## The ports, each named by the cell just outside it (as an offset from the
## block's base cell; for a one-cell block, the side's direction), with the
## setting it starts with: 0 Off, 1 In, 2 and on Out (see [Ports]).
@export var ports: Dictionary[Vector3i, int] = {}


func has_port(port: Vector3i) -> bool:
	return ports.has(port)


## How many settings a port of this kind cycles through.
func get_setting_count() -> int:
	return Ports.Role.OUT + 1


## A setting as the player reads it: "Off", "In", "Out".
func get_setting_name(setting: int) -> String:
	return ["Off", "In", "Out"][mini(setting, Ports.Role.OUT)]


## The colour of what an Out setting sends, where the port can send several
## things; transparent otherwise.
func get_setting_color(_setting: int) -> Color:
	return Color.TRANSPARENT


## The word that names what this kind of port moves, shown before In and Out
## on its chips ("Items"); empty for fluid, the first kind.
func get_kind_label() -> String:
	return ""
