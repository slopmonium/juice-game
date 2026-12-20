class_name JuicerFrameModel
extends BlockModel
## The wooden press around a bush: a tray catching the juice, four corner
## posts, a press plate on top with a screw and wheel, and a spout.

@export var material: Material
@export var wood_color := Color("c08a55")
@export var dark_wood_color := Color("8d5b34")
@export var metal_color := Color("a9b4bf")
@export var juice_color := Color("d6334f")


func build(context: BlockMeshContext) -> void:
	var s := context.batch.surface(material)
	var o := context.origin
	# Tray with a puddle of juice.
	MeshShapes.add_rounded_box(s, o + Vector3(0.03, 0.0, 0.03), o + Vector3(0.97, 0.09, 0.97), 0.04, dark_wood_color)
	MeshShapes.add_rounded_box(s, o + Vector3(0.1, 0.07, 0.1), o + Vector3(0.9, 0.095, 0.9), 0.02, juice_color)
	# Corner posts.
	for corner in [Vector2(0.06, 0.06), Vector2(0.84, 0.06), Vector2(0.06, 0.84), Vector2(0.84, 0.84)]:
		MeshShapes.add_rounded_box(s, o + Vector3(corner.x, 0.05, corner.y),
				o + Vector3(corner.x + 0.1, 0.9, corner.y + 0.1), 0.03, wood_color)
	# Press plate, screw and wheel.
	MeshShapes.add_rounded_box(s, o + Vector3(0.03, 0.84, 0.03), o + Vector3(0.97, 0.93, 0.97), 0.035, wood_color)
	MeshShapes.add_cylinder(s, o + Vector3(0.5, 0.93, 0.5), o + Vector3(0.5, 1.0, 0.5), 0.045, metal_color, 12, false)
	MeshShapes.add_cylinder(s, o + Vector3(0.5, 0.965, 0.5), o + Vector3(0.5, 0.99, 0.5), 0.16, dark_wood_color, 16)
	# Spout on the front of the tray.
	MeshShapes.add_cylinder(s, o + Vector3(0.5, 0.05, 0.96), o + Vector3(0.5, 0.05, 1.0), 0.05, metal_color, 12, false)
