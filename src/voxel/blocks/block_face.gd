class_name BlockFace
## The six faces of a voxel cell and their directions.

enum { EAST, WEST, TOP, BOTTOM, SOUTH, NORTH }
const COUNT := 6

## Outward direction of each face, indexed by the enum above.
const DIRECTIONS: Array[Vector3i] = [
	Vector3i(1, 0, 0), Vector3i(-1, 0, 0),
	Vector3i(0, 1, 0), Vector3i(0, -1, 0),
	Vector3i(0, 0, 1), Vector3i(0, 0, -1),
]


## The face pointing along +axis (positive) or -axis.
static func from_axis(axis: int, positive: bool) -> int:
	return axis * 2 + (0 if positive else 1)
