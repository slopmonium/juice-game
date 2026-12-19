@abstract class_name BlockState
extends Resource
## Mutable state of one placed block (e.g. how many berries a bush has left).
##
## Subclasses call [method Resource.emit_changed] whenever something that
## affects the block's appearance changes; the world then re-meshes it.


## Called once on the per-block copy, right after it is duplicated from the
## block type's template.
func initialize() -> void:
	pass
