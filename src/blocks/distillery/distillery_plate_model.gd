class_name DistilleryPlateModel
extends BlockModel
## The moving part of a distillery: a blue plate on a deep-blue rod inside
## the glass column, drawn at its highest (resting) position.

@export var material: Material
@export var plate_color := Palette.BLUE
@export var rod_color := Palette.BLUE_DEEP
@export var plate_radius := 0.22
## Height of the plate at rest, in blocks from the bottom of the base cell.
@export var plate_height := 1.56
@export var rod_top := 1.72


func build(context: BlockMeshContext) -> void:
	var s := context.batch.surface(material)
	var c := context.origin + Vector3(0.5, 0.0, 0.5)
	MeshShapes.add_cylinder(s, c + Vector3.UP * plate_height, c + Vector3.UP * (plate_height + 0.05), plate_radius, plate_color, 28)
	MeshShapes.add_cylinder(s, c + Vector3.UP * (plate_height + 0.05), c + Vector3.UP * rod_top, 0.035, rod_color, 12, false, false)
