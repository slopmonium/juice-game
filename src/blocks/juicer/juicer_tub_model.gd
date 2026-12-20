class_name JuicerTubModel
extends BlockModel
## The still part of a juicer, as on the Juicer icon: a butter-yellow tub with
## a deeper band round its foot and a juice window on every side, a pool of
## juice in the top where the bush sits, and two posts holding a crossbar
## that the press screw runs through. The press itself moves, so it is a
## separate model ([JuicerPressModel]).

@export var material: Material
@export var body_color := Palette.BUTTER
@export var shade_color := Palette.BUTTER_DEEP
@export var window_color := Palette.CREAM
@export var juice_color := Palette.JUICE
@export var tub_height := 0.38


func build(context: BlockMeshContext) -> void:
	var s := context.batch.surface(material)
	var o := context.origin
	var h := tub_height
	MeshShapes.add_rounded_box(s, o + Vector3(0.055, 0.0, 0.055), o + Vector3(0.945, 0.13, 0.945), 0.06, shade_color)
	MeshShapes.add_rounded_box(s, o + Vector3(0.06, 0.07, 0.06), o + Vector3(0.94, h, 0.94), 0.1, body_color)
	MeshShapes.add_rounded_box(s, o + Vector3(0.13, h - 0.05, 0.13), o + Vector3(0.87, h + 0.012, 0.87), 0.03, juice_color)
	for side in 4:
		_add_window(s, o, side)
	# Posts and crossbar.
	for x: float in [0.06, 0.84]:
		MeshShapes.add_rounded_box(s, o + Vector3(x, h - 0.04, 0.43), o + Vector3(x + 0.1, 0.98, 0.57), 0.04, shade_color)
	MeshShapes.add_rounded_box(s, o + Vector3(0.06, 0.9, 0.42), o + Vector3(0.94, 0.99, 0.58), 0.04, body_color)


## A cream pill on one side of the tub, half full of juice.
func _add_window(s: MeshSurfaceBuffer, o: Vector3, side: int) -> void:
	var basis := Basis(Vector3.UP, side * PI * 0.5)
	var pivot := o + Vector3(0.5, 0.0, 0.5)
	var place := func(p: Vector3) -> Vector3: return pivot + basis * (p - Vector3(0.5, 0.0, 0.5))
	var lo: Vector3 = place.call(Vector3(0.24, 0.14, 0.93))
	var hi: Vector3 = place.call(Vector3(0.76, 0.3, 0.952))
	MeshShapes.add_rounded_box(s, lo.min(hi), lo.max(hi), 0.07, window_color)
	lo = place.call(Vector3(0.265, 0.152, 0.94))
	hi = place.call(Vector3(0.735, 0.22, 0.958))
	MeshShapes.add_rounded_box(s, lo.min(hi), lo.max(hi), 0.035, juice_color)
