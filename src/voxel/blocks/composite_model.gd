class_name CompositeModel
extends BlockModel
## A model made of other models, each with its own placement in the cell.
## For example a juicer is a smaller berry bush inside a press frame.

@export var parts: Array[ModelPart] = []


func build(context: BlockMeshContext) -> void:
	for part in parts:
		if part == null or part.model == null:
			continue
		var mark := context.batch.mark()
		part.model.build(context)
		if part.transform != Transform3D.IDENTITY:
			context.batch.transform_since(mark, part.transform, context.origin)
