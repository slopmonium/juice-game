class_name ModelAppearance
extends BlockAppearance
## A block drawn by a custom [BlockModel] instead of a cube.

@export var model: BlockModel


func append_geometry(context: BlockMeshContext) -> void:
	if model:
		model.build(context)
