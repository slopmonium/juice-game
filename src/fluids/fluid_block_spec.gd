class_name FluidBlockSpec
extends Resource
## How a block type takes part in fluid networks. Every block with a spec
## joins any neighbouring block with one, forming a network whose blocks
## share one pool of fluid.

## Fluid the block holds when full, in millilitres.
@export var capacity_ml := 0
## Fluid the block adds to its network every tick (0 for pipes and tanks).
@export var production_ml_per_tick := 0
@export var produced_fluid: FluidType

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
