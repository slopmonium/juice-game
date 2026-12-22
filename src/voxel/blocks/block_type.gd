class_name BlockType
extends Resource
## Static definition of one kind of block: how it looks, how it interacts with
## its neighbours and whether it carries per-block state. Pure data.
##
## Add a new block by creating a BlockType resource and listing it in the
## BlockCatalog. Its look comes from [member appearance], which can be a plain
## textured cube (CubeAppearance) or any custom model (ModelAppearance).

## Stable, unique name used by code and save files, e.g. &"grass".
@export var id: StringName
@export var display_name: String
## How the block is drawn.
@export var appearance: BlockAppearance
## Whether this block completely hides neighbouring cube faces that touch it.
## Full cubes occlude; models such as bushes do not.
@export var occludes: bool = true
## Whether pointer rays stop at this block.
@export var pickable: bool = true
## Block-local box (0..1 is the full cell) that pointer rays test against.
@export var pick_bounds: AABB = AABB(Vector3.ZERO, Vector3.ONE)
## How many cells the block fills along x, y and z, from its own cell
## upwards and outwards; the other cells hold part blocks (see [Footprints]).
@export var footprint_size := Vector3i.ONE
## Optional template for per-block runtime state, copied for every placed
## block. Leave empty for blocks without state.
@export var state_template: BlockState
## How the block takes part in fluid networks (pipes, tanks, producers);
## empty for blocks that have nothing to do with fluids.
@export var fluid: FluidBlockSpec
## How the block takes part in moving items (belts, bottlers, docks); empty
## for blocks that have nothing to do with items.
@export var items: ItemBlockSpec

## A part that slides along a track while the block works (a juicer's press).
@export var moving_part: MovingPart
@export_group("Building")
## Whether the player can remove this block with the Remove tool.
@export var removable := false
## What a removed block turns into (e.g. a juicer gives its bush back);
## empty for air.
@export var removes_to: StringName


## Every kind of port the block has: its fluid ports, then its item ports.
func get_port_layouts() -> Array[PortLayout]:
	var result: Array[PortLayout] = []
	for layout: PortLayout in [fluid, items]:
		if layout and not layout.ports.is_empty():
			result.append(layout)
	return result


## Returns fresh state for a newly placed block, or null if it has none.
func create_state() -> BlockState:
	if state_template == null:
		return null
	var state := state_template.duplicate(true) as BlockState
	state.initialize()
	return state
