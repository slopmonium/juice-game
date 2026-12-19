class_name CubeAppearance
extends BlockAppearance
## A full cube with one texture per face group. Edges exposed to air are
## rounded by the mesher, and touching cubes merge into one smooth surface.

@export var top: Texture2D
@export var bottom: Texture2D
## Used for all four sides unless a per-side override is set.
@export var side: Texture2D
## Optional: used for all four sides while another cube sits on top (e.g.
## grass shows plain dirt on its sides when covered).
@export var side_when_covered: Texture2D
@export_group("Per-side overrides")
@export var north: Texture2D  ## -Z
@export var south: Texture2D  ## +Z
@export var east: Texture2D   ## +X
@export var west: Texture2D   ## -X


## The texture for a face direction (see [BlockFace]). [param covered]: a
## cube sits on top of this one.
func texture_for_face(face: int, covered := false) -> Texture2D:
	if covered and side_when_covered and face != BlockFace.TOP and face != BlockFace.BOTTOM:
		return side_when_covered
	match face:
		BlockFace.TOP:
			return top
		BlockFace.BOTTOM:
			return bottom
		BlockFace.NORTH:
			return north if north else side
		BlockFace.SOUTH:
			return south if south else side
		BlockFace.EAST:
			return east if east else side
		BlockFace.WEST:
			return west if west else side
	return side


func get_textures() -> Array[Texture2D]:
	var textures: Array[Texture2D] = []
	for face in BlockFace.COUNT:
		for covered in [false, true]:
			var texture := texture_for_face(face, covered)
			if texture and not textures.has(texture):
				textures.append(texture)
	return textures


func append_geometry(context: BlockMeshContext) -> void:
	var covered := context.is_occluding(BlockFace.DIRECTIONS[BlockFace.TOP])
	context.cube_builder.add_cube(context, context.textures.face_layers(self, covered))
