class_name TankModel
extends BlockModel
## A glass tank: metal base and lid joined by four posts around a glass
## cylinder. The fluid inside is drawn separately ([FluidLevelRenderer]),
## so filling the tank doesn't rebuild the terrain mesh.

@export var metal_material: Material
@export var glass_material: Material
@export var metal_color := Color("9aa8b6")
@export var rim_color := Color("6f7e8e")
@export var glass_color := Color(0.85, 0.95, 1.0, 0.22)
@export var glass_radius := 0.37
@export var bottom := 0.1
@export var top := 0.88


func build(context: BlockMeshContext) -> void:
	var metal := context.batch.surface(metal_material)
	var o := context.origin
	var c := o + Vector3(0.5, 0.0, 0.5)
	MeshShapes.add_cylinder(metal, c, c + Vector3(0, bottom, 0), 0.43, metal_color, 24)
	MeshShapes.add_cylinder(metal, c + Vector3(0, bottom - 0.02, 0), c + Vector3(0, bottom + 0.02, 0), glass_radius + 0.025, rim_color, 24)
	MeshShapes.add_cylinder(metal, c + Vector3(0, top, 0), c + Vector3(0, 0.97, 0), 0.43, metal_color, 24)
	MeshShapes.add_cylinder(metal, c + Vector3(0, top - 0.02, 0), c + Vector3(0, top + 0.02, 0), glass_radius + 0.025, rim_color, 24)
	MeshShapes.add_blob(metal, c + Vector3(0, 0.99, 0), Vector3(0.08, 0.05, 0.08), Basis.IDENTITY, rim_color, rim_color, 1)
	for i in 4:
		var angle := PI * 0.25 + i * PI * 0.5
		var post := c + Vector3(cos(angle), 0, sin(angle)) * 0.41
		MeshShapes.add_cylinder(metal, post + Vector3(0, bottom, 0), post + Vector3(0, top, 0), 0.03, rim_color, 8, false, false)
	MeshShapes.add_cylinder(context.batch.surface(glass_material), c + Vector3(0, bottom, 0),
			c + Vector3(0, top, 0), glass_radius, glass_color, 32, false, false)
