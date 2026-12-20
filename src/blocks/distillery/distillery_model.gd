class_name DistilleryModel
extends BlockModel
## A distillery two blocks tall, as on the Distillery icon: a yellow plinth,
## a wide glass drum below (where the juice waits; its level is drawn by
## [FluidLevelRenderer]), a narrower glass column above wrapped in a blue
## condenser coil, and a rounded yellow cap. The plate that works inside the
## column is a separate moving part ([DistilleryPlateModel]).

@export var body_material: Material
@export var glass_material: Material
@export var cap_color := Palette.YELLOW_DEEP
@export var band_color := Palette.YELLOW
@export var coil_color := Palette.BLUE
@export var coil_shade := Palette.BLUE_DEEP
@export var glass_color := Color(Palette.SKY_LIGHT, 0.45)
@export var drum_radius := 0.34
@export var column_radius := 0.27
## Heights, in blocks from the bottom of the base cell.
@export var drum_bottom := 0.12
@export var drum_top := 0.88
@export var column_bottom := 1.0
@export var column_top := 1.68


func build(context: BlockMeshContext) -> void:
	var body := context.batch.surface(body_material)
	var glass := context.batch.surface(glass_material)
	var c := context.origin + Vector3(0.5, 0.0, 0.5)
	var up := Vector3.UP
	# Plinth, and the bands that hold the drum.
	MeshShapes.add_rounded_box(body, context.origin + Vector3(0.1, 0.0, 0.1), context.origin + Vector3(0.9, 0.1, 0.9),
			0.05, cap_color)
	MeshShapes.add_cylinder(body, c + up * 0.09, c + up * drum_bottom, drum_radius + 0.03, band_color, 32)
	MeshShapes.add_cylinder(glass, c + up * drum_bottom, c + up * drum_top, drum_radius, glass_color, 32, false, false)
	MeshShapes.add_cylinder(body, c + up * drum_top, c + up * (drum_top + 0.04), drum_radius + 0.03, band_color, 32)
	# The shoulder between drum and column.
	MeshShapes.add_cylinder(body, c + up * (drum_top + 0.035), c + up * column_bottom, drum_radius + 0.05, cap_color, 32)
	MeshShapes.add_cylinder(glass, c + up * column_bottom, c + up * column_top, column_radius, glass_color, 32, false, false)
	MeshShapes.add_cylinder(body, c + up * column_top, c + up * (column_top + 0.04), column_radius + 0.03, band_color, 32)
	# Cap: a deep-yellow disc under a rounded yellow dome.
	var cap := column_top + 0.035
	MeshShapes.add_cylinder(body, c + up * cap, c + up * (cap + 0.08), column_radius + 0.07, cap_color, 32)
	MeshShapes.add_blob(body, c + up * (cap + 0.08), Vector3(column_radius, 0.15, column_radius), Basis.IDENTITY,
			band_color, cap_color, 2)
	_add_coil(body, c)


## Three blue rings around the column, joined by a pipe running down its
## back corner, away from the ports.
func _add_coil(s: MeshSurfaceBuffer, c: Vector3) -> void:
	var rise := column_top - column_bottom
	for i in 3:
		var y := column_bottom + rise * (0.2 + 0.3 * i)
		for k in 24:
			var a0 := TAU * k / 24.0
			var a1 := TAU * (k + 1) / 24.0
			var r := column_radius + 0.035
			MeshShapes.add_cylinder(s, c + Vector3(cos(a0) * r, y, sin(a0) * r), c + Vector3(cos(a1) * r, y, sin(a1) * r),
					0.03, coil_color, 8, false, false)
	var corner := Vector3(-1, 0, -1).normalized() * (column_radius + 0.06)
	MeshShapes.add_cylinder(s, c + corner + Vector3.UP * (column_bottom - 0.02), c + corner + Vector3.UP * (column_top + 0.06),
			0.04, coil_shade, 12)
