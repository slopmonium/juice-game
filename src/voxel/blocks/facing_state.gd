class_name FacingState
extends BlockState
## Which way a block points, for blocks that run one way (a belt carries
## items towards its facing). Always level: one of the four sides.

@export var facing := Vector3i(0, 0, -1)


func set_facing(direction: Vector3i) -> void:
	direction.y = 0
	if direction == Vector3i.ZERO or direction == facing:
		return
	facing = direction
	emit_changed()


## Turns a quarter turn clockwise, as seen from above.
func turn() -> void:
	set_facing(Vector3i(-facing.z, 0, facing.x))
