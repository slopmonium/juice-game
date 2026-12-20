class_name JuicerPressModel
extends BlockModel
## The moving part of a juicer: a lilac press plate on a deep-lilac screw,
## with a lilac handle on top, drawn at its highest (resting) position.

@export var material: Material
@export var plate_color := Palette.LILAC
@export var screw_color := Palette.LILAC_DEEP
@export var handle_color := Palette.LILAC
## Height of the bottom of the plate at rest.
@export var plate_bottom := 0.84


func build(context: BlockMeshContext) -> void:
	var s := context.batch.surface(material)
	var o := context.origin
	var b := plate_bottom
	MeshShapes.add_rounded_box(s, o + Vector3(0.2, b, 0.2), o + Vector3(0.8, b + 0.055, 0.8), 0.025, plate_color)
	MeshShapes.add_cylinder(s, o + Vector3(0.5, b + 0.05, 0.5), o + Vector3(0.5, b + 0.22, 0.5), 0.045, screw_color, 12, false, false)
	MeshShapes.add_rounded_box(s, o + Vector3(0.28, b + 0.2, 0.45), o + Vector3(0.72, b + 0.27, 0.55), 0.035, handle_color)
