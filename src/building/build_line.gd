class_name BuildLine
## The straight run of cells a line drag covers.

const MAX_LENGTH := 64


## Cells from [param start] towards [param target], along whichever axis
## of the plane across [param normal_axis] the target is further along.
static func cells(start: Vector3i, target: Vector3i, normal_axis: int) -> Array[Vector3i]:
	var delta := target - start
	delta[normal_axis] = 0
	var axis := 0 if normal_axis != 0 else 1
	for candidate in 3:
		if candidate != normal_axis and absi(delta[candidate]) > absi(delta[axis]):
			axis = candidate
	var step := Vector3i.ZERO
	step[axis] = signi(delta[axis])
	var result: Array[Vector3i] = [start]
	for i in mini(absi(delta[axis]), MAX_LENGTH - 1):
		result.append(start + step * (i + 1))
	return result
