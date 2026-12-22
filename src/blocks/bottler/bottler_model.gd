class_name BottlerModel
extends BlockModel
## A bottler, as on the Bottler icon: a yellow stand with four posts round a
## bottle on a cream turntable, under a glass reservoir with a yellow lid.
## The fluid in the reservoir is drawn by [FluidLevelRenderer]; the filling
## nozzle that works above the bottle is a moving part ([BottlerNozzleModel]).

@export var body_material: Material
@export var glass_material: Material
@export var stand_color := Palette.YELLOW
@export var trim_color := Palette.YELLOW_DEEP
@export var table_color := Palette.CREAM
@export var bottle_color := Color(Palette.SKY_LIGHT, 1.0)
@export var glass_color := Color(Palette.SKY_LIGHT, 0.45)
@export var reservoir_radius := 0.3
## Heights, in blocks from the floor of the cell.
@export var deck_top := 0.56
@export var reservoir_top := 0.9


func build(context: BlockMeshContext) -> void:
	var body := context.batch.surface(body_material)
	var o := context.origin
	var c := o + Vector3(0.5, 0.0, 0.5)
	var up := Vector3.UP
	# Plinth and the posts at the corners.
	MeshShapes.add_rounded_box(body, o + Vector3(0.07, 0.0, 0.07), o + Vector3(0.93, 0.1, 0.93), 0.04, trim_color)
	for corner: Vector2 in [Vector2(0.1, 0.1), Vector2(0.76, 0.1), Vector2(0.1, 0.76), Vector2(0.76, 0.76)]:
		MeshShapes.add_rounded_box(body, o + Vector3(corner.x, 0.09, corner.y),
				o + Vector3(corner.x + 0.14, deck_top - 0.04, corner.y + 0.14), 0.035, stand_color)
	# The deck the reservoir stands on.
	MeshShapes.add_rounded_box(body, o + Vector3(0.08, deck_top - 0.07, 0.08), o + Vector3(0.92, deck_top, 0.92),
			0.035, trim_color)
	# The turntable and the empty bottle on it.
	MeshShapes.add_cylinder(body, c + up * 0.1, c + up * 0.13, 0.19, table_color, 28)
	MeshShapes.add_cylinder(body, c + up * 0.13, c + up * 0.27, 0.075, bottle_color, 20)
	MeshShapes.add_blob(body, c + up * 0.27, Vector3(0.075, 0.04, 0.075), Basis.IDENTITY, bottle_color, bottle_color, 1)
	MeshShapes.add_cylinder(body, c + up * 0.28, c + up * 0.34, 0.032, bottle_color, 12)
	# Reservoir: glass between two yellow bands, then the lid and its knob.
	MeshShapes.add_cylinder(body, c + up * deck_top, c + up * (deck_top + 0.03), reservoir_radius + 0.03, stand_color, 32)
	MeshShapes.add_cylinder(context.batch.surface(glass_material), c + up * (deck_top + 0.03), c + up * reservoir_top,
			reservoir_radius, glass_color, 32, false, false)
	MeshShapes.add_cylinder(body, c + up * reservoir_top, c + up * (reservoir_top + 0.035), reservoir_radius + 0.03,
			stand_color, 32)
	MeshShapes.add_cylinder(body, c + up * (reservoir_top + 0.03), c + up * 0.96, reservoir_radius - 0.03, trim_color, 32)
	MeshShapes.add_blob(body, c + up * 0.97, Vector3(0.08, 0.04, 0.08), Basis.IDENTITY, stand_color, trim_color, 1)
