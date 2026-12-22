class_name BottleModel
extends BlockModel
## A bottle of fluid, as it rides a belt: a body the colour of what's
## inside, with a white label band and a light shine, a pale glass neck and a
## yellow cap. Drawn around the middle of its floor.

@export var material: Material
@export var fluid_color := Palette.JUICE
@export var glass_color := Palette.SKY_LIGHT
@export var label_color := Palette.PAPER
@export var cap_color := Palette.YELLOW
@export var radius := 0.1


func build(context: BlockMeshContext) -> void:
	var s := context.batch.surface(material)
	var c := context.origin
	var up := Vector3.UP
	var r := radius
	MeshShapes.add_cylinder(s, c, c + up * 0.2, r, fluid_color, 20)
	MeshShapes.add_cylinder(s, c + up * 0.07, c + up * 0.14, r + 0.004, label_color, 20, false, false)
	MeshShapes.add_blob(s, c + up * 0.2, Vector3(r, r * 0.55, r), Basis.IDENTITY, glass_color, fluid_color, 1)
	MeshShapes.add_cylinder(s, c + up * 0.24, c + up * 0.32, r * 0.42, glass_color, 12)
	MeshShapes.add_cylinder(s, c + up * 0.315, c + up * 0.355, r * 0.5, cap_color, 12)
