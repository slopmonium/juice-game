@abstract class_name PlacementRule
extends Resource
## Where a build item goes when the player points at a block, and whether
## it may go there.


## The cell the item would occupy when the pointer is on [param hit].
@abstract func target_cell(hit: VoxelRaycast.Hit) -> Vector3i


## Whether the item may be built at [param cell].
@abstract func allows(world: VoxelWorld, cell: Vector3i) -> bool
