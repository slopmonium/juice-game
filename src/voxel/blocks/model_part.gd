class_name ModelPart
extends Resource
## One model inside a [CompositeModel], moved, turned or scaled in the cell.

@export var model: BlockModel
## Applied in block-local space (0..1), e.g. a scale around the cell's floor
## centre to fit a bush inside a machine frame.
@export var transform := Transform3D.IDENTITY
