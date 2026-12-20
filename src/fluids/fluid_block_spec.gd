class_name FluidBlockSpec
extends Resource
## How a block type takes part in fluid networks. Conduits (pipes) join
## every neighbouring conduit and pass fluid along; machines keep their own
## fluid and connect only through their ports (see [FluidPorts]).

## Fluid the block holds when full, in millilitres.
@export var capacity_ml := 0
## Fluid the block adds to its network every tick (0 for pipes and tanks).
@export var production_ml_per_tick := 0
@export var produced_fluid: FluidType

@export_group("Ports")
## Whether the block is a conduit: it opens on every side and its fluid
## belongs to the pipe network it is part of.
@export var conduit := false
## Sides of a machine that can have a port, as outward directions.
@export var port_faces: Array[Vector3i] = []
## What those sides start as when the machine is placed.
@export var default_port_role := FluidPorts.Role.OFF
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


func shows_flow() -> bool:
	return flow_window_offset > 0.0


func shows_level() -> bool:
	return level_top > level_bottom and level_radius > 0.0
