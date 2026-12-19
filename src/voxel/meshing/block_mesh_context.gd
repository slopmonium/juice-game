class_name BlockMeshContext
extends RefCounted
## Everything a [BlockAppearance] needs to build one block's geometry.
## The chunk mesher reuses one context and updates the per-block fields.

# Shared for the whole chunk.
var world: VoxelWorld
var batch: MeshBatch
var textures: BlockTextureArray
var cube_builder: RoundedCubeBuilder
var terrain_material: Material

# Per block.
## World cell of the block.
var position: Vector3i
## Mesh-local position of the cell's minimum corner.
var origin: Vector3
## The block's state, or null.
var state: BlockState
## Stable pseudo-random number for this cell, for per-block variation.
var seed: int


## The surface every cube block is drawn into.
func terrain_surface() -> MeshSurfaceBuffer:
	return batch.surface(terrain_material)


## Whether the cell at [param offset] from this block hides cube faces.
func is_occluding(offset: Vector3i) -> bool:
	return world.is_occluding(position + offset)
