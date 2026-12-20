class_name ReplacePlacement
extends PlacementRule
## Builds in place of one particular block (e.g. a juicer replaces the
## berry bush it is built around).

@export var replaces: StringName


func target_cell(hit: VoxelRaycast.Hit) -> Vector3i:
	return hit.position


func allows(world: VoxelWorld, cell: Vector3i) -> bool:
	var type := world.get_block_type(cell)
	return type != null and type.id == replaces
