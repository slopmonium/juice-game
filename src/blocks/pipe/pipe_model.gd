class_name PipeModel
extends BlockModel
## A pipe that grows an arm towards every neighbouring fluid block (pipes,
## tanks, juicers), with a joint in the middle and a flange where it meets
## the next block. A pipe with nothing to join runs straight through.

@export var material: Material
@export var radius := 0.13
@export var flange_radius := 0.17
@export var pipe_color := Color("b3c0cc")
@export var flange_color := Color("7b8b9c")

const _CENTER := Vector3(0.5, 0.5, 0.5)


func build(context: BlockMeshContext) -> void:
	var surface := context.batch.surface(material)
	var arms: Array[Vector3i] = []
	for direction in BlockFace.DIRECTIONS:
		if FluidConnections.connects(context.world, context.position, direction):
			arms.append(direction)
	if arms.is_empty():
		arms = [Vector3i.RIGHT, Vector3i.LEFT]
	elif arms.size() == 1:
		arms.append(-arms[0])  # A lone end runs straight through its cell.

	var center := context.origin + _CENTER
	var straight := arms.size() == 2 and arms[0] == -arms[1]
	for arm in arms:
		var direction := Vector3(arm)
		var end := center + direction * 0.5
		MeshShapes.add_cylinder(surface, center, end, radius, pipe_color, 16, false, false)
		MeshShapes.add_cylinder(surface, end - direction * 0.07, end, flange_radius, flange_color, 16)
	if not straight:
		MeshShapes.add_blob(surface, center, Vector3.ONE * radius * 1.25, Basis.IDENTITY,
				pipe_color, pipe_color.darkened(0.1), 2)
