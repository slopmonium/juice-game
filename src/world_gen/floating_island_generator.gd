class_name FloatingIslandGenerator
extends Resource
## Fills a world with the starting island: a square slab of one block type
## with a few decorations standing on it, and the blocks the player starts
## with (a dock).

@export var size := Vector2i(16, 16)
@export var ground_block: StringName = &"grass"
@export var decoration_block: StringName = &"berry_bush"
## Cells on top of the slab (x, z) that get a decoration.
@export var decoration_cells: Array[Vector2i] = []
## Blocks the island starts with, by cell (a dock at its edge).
@export var fixtures: Dictionary[Vector3i, StringName] = {}


func generate(world: VoxelWorld) -> void:
	var ground := world.registry.id_of(ground_block)
	for z in size.y:
		for x in size.x:
			world.set_block(Vector3i(x, 0, z), ground)
	var decoration := world.registry.id_of(decoration_block)
	for cell in decoration_cells:
		world.set_block(Vector3i(cell.x, 1, cell.y), decoration)
	for cell in fixtures:
		world.set_block_named(cell, fixtures[cell])
		Footprints.place_parts(world, cell)


## The middle of the island's top surface.
func get_center() -> Vector3:
	return Vector3(size.x * 0.5, 1.0, size.y * 0.5)
