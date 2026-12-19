@abstract class_name BlockModel
extends Resource
## Base for custom block models (bushes, machines, conveyors, ...).
##
## A model appends triangles to [member BlockMeshContext.batch], one surface
## per material, positioned at [member BlockMeshContext.origin]. It can read
## the block's [member BlockMeshContext.state] to change with the block (e.g.
## berries disappear when picked), and [member BlockMeshContext.seed] to vary
## randomly but stably between blocks.


@abstract func build(context: BlockMeshContext) -> void
