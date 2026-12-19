@abstract class_name BlockAppearance
extends Resource
## How a block type is turned into geometry. Each appearance kind (textured
## cube, custom model, ...) appends its own triangles for one block, so new
## kinds can be added without touching the mesher.


## Appends this block's geometry. See [BlockMeshContext] for what is available.
@abstract func append_geometry(context: BlockMeshContext) -> void


## Textures this appearance needs in the shared block texture array.
func get_textures() -> Array[Texture2D]:
	return []
