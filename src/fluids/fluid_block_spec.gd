class_name FluidBlockSpec
extends Resource
## How a block type takes part in fluid networks. Conduits (pipes) join
## every neighbouring conduit and pass fluid along; machines keep their own
## fluid and connect only through their ports (see [FluidPorts]).

## Fluid the block holds when full, in millilitres (each of a machine's
## vessels holds this much).
@export var capacity_ml := 0
## What the machine does each tick (makes or splits fluid); empty for pipes
## and tanks.
@export var process: FluidProcess

@export_group("Ports")
## Whether the block is a conduit: it opens on every side and its fluid
## belongs to the pipe network it is part of.
@export var conduit := false
## The machine's ports, each named by the cell just outside it (as an
## offset from the base cell; for a one-cell machine, the side's direction),
## with the setting it starts with (see [FluidPorts]).
@export var ports: Dictionary[Vector3i, int] = {}
## The most a port moves each tick, in millilitres.
@export var port_rate_ml_per_tick := 50

@export_group("Level display")
## The fluid inside is drawn as a cylinder that rises with the fill level,
## in block-local space. Leave level_top at 0 for blocks that don't show it.
@export var level_radius := 0.0
@export var level_bottom := 0.0
@export var level_top := 0.0

@export_group("Flow display")
## Distance from the block's centre to a window strip along each pipe arm
## that shows the fluid flowing; 0 for blocks without one.
@export var flow_window_offset := 0.0
@export var flow_window_width := 0.09


## The fluids the machine makes, in the order Out ports pick them.
func get_outputs() -> Array[FluidType]:
	if process:
		return process.get_outputs()
	return []


## How many different things its Out ports can send (at least one: a tank
## sends what it holds).
func get_output_count() -> int:
	return maxi(1, get_outputs().size())


func shows_flow() -> bool:
	return flow_window_offset > 0.0


func shows_level() -> bool:
	return level_top > level_bottom and level_radius > 0.0
