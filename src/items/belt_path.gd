class_name BeltPath
## Where an item on a belt is, for drawing: it rides from the edge it came
## on by, through the middle of the belt, to the front edge, on the belt's top.

## Height of a belt's top above its cell's floor.
const SURFACE := 0.16


## The point on the belt at [param position] that an item [param progress]
## steps along (see [BeltLane]) is at, having come on from [param from] and
## heading for [param facing].
static func point(position: Vector3i, from: Vector3i, facing: Vector3i, progress: int) -> Vector3:
	var middle := Vector3(position) + Vector3(0.5, SURFACE, 0.5)
	var t := clampf(float(progress) / BeltLane.LENGTH, 0.0, 1.0)
	if t < 0.5:
		return (middle + Vector3(from) * 0.5).lerp(middle, t * 2.0)
	return middle.lerp(middle + Vector3(facing) * 0.5, t * 2.0 - 1.0)
