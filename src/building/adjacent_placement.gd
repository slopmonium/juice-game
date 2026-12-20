class_name AdjacentPlacement
extends PlacementRule
## Builds in the empty cell in front of the face the player points at.


func target_cell(hit: VoxelRaycast.Hit) -> Vector3i:
	return hit.position + hit.normal


func allows(world: VoxelWorld, cell: Vector3i) -> bool:
	return world.get_block(cell) == BlockRegistry.AIR
