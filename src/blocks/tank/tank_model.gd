class_name TankModel
extends BlockModel
## A glass tank, as on the Tank icon: a butter-yellow base and lid with a
## knob, around a clear glass cylinder. The fluid inside is drawn separately
## ([FluidLevelRenderer]), so filling the tank doesn't rebuild the terrain.

@export var body_material: Material
@export var glass_material: Material
@export var cap_color := Palette.BUTTER_DEEP
@export var band_color := Palette.BUTTER
@export var glass_color := Color(Palette.SKY_LIGHT, 0.45)
@export var glass_radius := 0.36
@export var cap_radius := 0.42
@export var bottom := 0.12
@export var top := 0.86


func build(context: BlockMeshContext) -> void:
	var body := context.batch.surface(body_material)
	var c := context.origin + Vector3(0.5, 0.0, 0.5)
	var up := Vector3.UP
	# Base and lid: a deep-butter disc with a lighter band where it holds the glass.
	MeshShapes.add_cylinder(body, c, c + up * (bottom - 0.03), cap_radius, cap_color, 32)
	MeshShapes.add_cylinder(body, c + up * (bottom - 0.035), c + up * bottom, glass_radius + 0.03, band_color, 32)
	MeshShapes.add_cylinder(body, c + up * top, c + up * (top + 0.035), glass_radius + 0.03, band_color, 32)
	MeshShapes.add_cylinder(body, c + up * (top + 0.03), c + up * 0.96, cap_radius - 0.02, cap_color, 32)
	MeshShapes.add_blob(body, c + up * 0.975, Vector3(0.09, 0.045, 0.09), Basis.IDENTITY, band_color, cap_color, 1)
	MeshShapes.add_cylinder(context.batch.surface(glass_material), c + up * bottom, c + up * top,
			glass_radius, glass_color, 32, false, false)
