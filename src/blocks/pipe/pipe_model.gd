class_name PipeModel
extends BlockModel
## A lilac pipe, as on the Pipe icon: an arm towards every neighbouring fluid
## block, a deep-lilac flange where it meets the next block, and a round
## joint where arms meet at an angle. The window showing the fluid inside is
## drawn separately ([FluidFlowRenderer]).

@export var material: Material
@export var radius := 0.14
@export var flange_radius := 0.19
@export var flange_length := 0.08
@export var pipe_color := Palette.LILAC
@export var flange_color := Palette.LILAC_DEEP

const _CENTER := Vector3(0.5, 0.5, 0.5)


func build(context: BlockMeshContext) -> void:
	var surface := context.batch.surface(material)
	var arms := FluidConnections.arms(context.world, context.position)
	var center := context.origin + _CENTER
	var straight := arms.size() == 2 and arms[0] == -arms[1]
	for arm in arms:
		var direction := Vector3(arm)
		var end := center + direction * 0.5
		MeshShapes.add_cylinder(surface, center, end, radius, pipe_color, 16, false, false)
		MeshShapes.add_cylinder(surface, end - direction * flange_length, end, flange_radius, flange_color, 16)
	if not straight:
		MeshShapes.add_blob(surface, center, Vector3.ONE * radius * 1.22, Basis.IDENTITY,
				pipe_color, pipe_color.darkened(0.08), 2)
