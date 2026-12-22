class_name DockModel
extends BlockModel
## A shipping dock, as on the Dock icon: a clay-brown shipping crate on a
## deck, with a yellow funnel on top where bottles drop in, yellow corner
## bands, and a mast with a life ring flying a red pennant. Its hatches are
## drawn by [PortHatchModel].

@export var material: Material
@export var deck_color := Palette.CLAY_DEEP
@export var crate_color := Palette.CLAY
@export var band_color := Palette.YELLOW
@export var inside_color := Palette.INK
@export var mast_color := Palette.CREAM
@export var flag_color := Palette.JUICE
@export var crate_top := 0.6


func build(context: BlockMeshContext) -> void:
	var s := context.batch.surface(material)
	var o := context.origin
	MeshShapes.add_rounded_box(s, o + Vector3(0.03, 0.0, 0.03), o + Vector3(0.97, 0.08, 0.97), 0.03, deck_color)
	# The crate: planked walls round a dark opening.
	MeshShapes.add_rounded_box(s, o + Vector3(0.1, 0.07, 0.1), o + Vector3(0.9, crate_top, 0.9), 0.04, crate_color)
	for y: float in [0.24, 0.42]:
		MeshShapes.add_rounded_box(s, o + Vector3(0.095, y, 0.095), o + Vector3(0.905, y + 0.018, 0.905), 0.006,
				crate_color.darkened(0.14), 1)
	# The funnel bottles drop into.
	var c := o + Vector3(0.5, crate_top, 0.5)
	MeshShapes.add_cylinder(s, c - Vector3.UP * 0.01, c + Vector3.UP * 0.07, 0.2, band_color, 24)
	MeshShapes.add_cylinder(s, c + Vector3.UP * 0.07, c + Vector3.UP * 0.075, 0.14, inside_color, 24)
	# Yellow bands on the corners and round the rim.
	for corner: Vector2 in [Vector2(0.08, 0.08), Vector2(0.8, 0.08), Vector2(0.08, 0.8), Vector2(0.8, 0.8)]:
		MeshShapes.add_rounded_box(s, o + Vector3(corner.x, 0.07, corner.y),
				o + Vector3(corner.x + 0.12, crate_top + 0.03, corner.y + 0.12), 0.03, band_color)
	for rim: Array in [[Vector3(0.1, 0, 0.08), Vector3(0.9, 0, 0.18)], [Vector3(0.1, 0, 0.82), Vector3(0.9, 0, 0.92)],
			[Vector3(0.08, 0, 0.1), Vector3(0.18, 0, 0.9)], [Vector3(0.82, 0, 0.1), Vector3(0.92, 0, 0.9)]]:
		MeshShapes.add_rounded_box(s, o + rim[0] + Vector3.UP * (crate_top - 0.02), o + rim[1] + Vector3.UP * (crate_top + 0.03),
				0.02, band_color)
	# Mast, life ring and pennant.
	var foot := o + Vector3(0.86, crate_top + 0.02, 0.14)
	MeshShapes.add_cylinder(s, foot, foot + Vector3.UP * 0.5, 0.028, mast_color, 10)
	MeshShapes.add_blob(s, foot + Vector3.UP * 0.51, Vector3.ONE * 0.04, Basis.IDENTITY, band_color, band_color, 1)
	_add_life_ring(s, foot + Vector3(-0.045, 0.2, 0.045))
	var top := foot + Vector3.UP * 0.48
	var flag := PackedVector3Array([top, top + Vector3(-0.3, -0.07, 0.08), top + Vector3(0, -0.16, 0)])
	for normal: Vector3 in [Vector3(0.24, 0, 0.97).normalized(), -Vector3(0.24, 0, 0.97).normalized()]:
		var first := s.add_vertex(flag[0], normal, flag_color)
		s.add_vertex(flag[1], normal, flag_color)
		s.add_vertex(flag[2], normal, flag_color)
		s.add_triangle(first, first + 1, first + 2, normal)


## A red and white ring hanging on the mast, facing out from the corner.
func _add_life_ring(s: MeshSurfaceBuffer, center: Vector3) -> void:
	var right := Vector3(1, 0, 1).normalized()
	var radius := 0.1
	var segments := 16
	for k in segments:
		var a0 := TAU * k / segments
		var a1 := TAU * (k + 1) / segments
		var color := flag_color if (k / 2) % 2 == 0 else Palette.PAPER
		MeshShapes.add_cylinder(s, center + (right * cos(a0) + Vector3.UP * sin(a0)) * radius,
				center + (right * cos(a1) + Vector3.UP * sin(a1)) * radius, 0.032, color, 8, false, false)
