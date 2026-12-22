class_name BottlerNozzleModel
extends BlockModel
## The moving part of a bottler: a blue filling nozzle hanging under the
## deck, drawn at its highest (resting) position above the bottle's neck.

@export var material: Material
@export var nozzle_color := Palette.BLUE
@export var tip_color := Palette.BLUE_DEEP
## Height of the nozzle's tip at rest.
@export var tip := 0.4


func build(context: BlockMeshContext) -> void:
	var s := context.batch.surface(material)
	var c := context.origin + Vector3(0.5, 0.0, 0.5)
	MeshShapes.add_cylinder(s, c + Vector3.UP * (tip + 0.05), c + Vector3.UP * 0.5, 0.05, nozzle_color, 14)
	MeshShapes.add_cylinder(s, c + Vector3.UP * tip, c + Vector3.UP * (tip + 0.06), 0.028, tip_color, 12)
