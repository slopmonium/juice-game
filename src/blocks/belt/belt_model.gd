class_name BeltModel
extends BlockModel
## A conveyor belt, as on the Belt icon: a dark belt between two yellow side
## rails on short legs, with cream chevrons pointing the way it carries
## (its [FacingState]). Items ride on top, drawn by [ItemRenderer].

@export var material: Material
@export var rail_color := Palette.YELLOW
@export var leg_color := Palette.YELLOW_DEEP
@export var belt_color := Palette.INK.lightened(0.12)
@export var roller_color := Palette.INK_MUTED
@export var chevron_color := Palette.CREAM.darkened(0.12)
## Height of the belt's top, where items ride.
@export var surface := 0.16

const _HALF_WIDTH := 0.3


func build(context: BlockMeshContext) -> void:
	var s := context.batch.surface(material)
	var state := context.state as FacingState
	var along := Vector3(state.facing) if state else Vector3.FORWARD
	var side := Vector3(-along.z, 0.0, along.x)
	var c := context.origin + Vector3(0.5, 0.0, 0.5)
	var w := _HALF_WIDTH
	# Legs, the belt and its rollers.
	for u: float in [-0.34, 0.34]:
		for v: float in [-1.0, 1.0]:
			_box(s, c + along * (u - 0.04) + side * (v * w - 0.035), c + along * (u + 0.04) + side * (v * w + 0.035)
					+ Vector3.UP * 0.08, leg_color)
	_box(s, c - along * 0.5 - side * (w - 0.03) + Vector3.UP * 0.07,
			c + along * 0.5 + side * (w - 0.03) + Vector3.UP * surface, belt_color)
	for u: float in [-0.42, 0.42]:
		var a := c + along * u - side * (w - 0.03) + Vector3.UP * (surface - 0.045)
		MeshShapes.add_cylinder(s, a, a + side * (2.0 * w - 0.06), 0.04, roller_color, 12)
	# Rails.
	for v: float in [-1.0, 1.0]:
		_box(s, c - along * 0.5 + side * v * (w - 0.02) + Vector3.UP * 0.06,
				c + along * 0.5 + side * v * (w + 0.035) + Vector3.UP * (surface + 0.035), rail_color)
	# A chevron pointing the way it carries.
	_add_chevron(s, c - along * 0.1 + Vector3.UP * (surface + 0.004), along, side)


## A flat ">" on the belt pointing along [param along].
func _add_chevron(s: MeshSurfaceBuffer, tip_base: Vector3, along: Vector3, side: Vector3) -> void:
	var length := 0.12
	var reach := 0.15
	var thick := 0.055
	for v: float in [-1.0, 1.0]:
		var tip := tip_base + along * length
		var outer := tip_base + side * v * reach
		var a := tip
		var b := outer
		var c := outer + along * thick
		var d := tip + along * thick
		var first := s.add_vertex(a, Vector3.UP, chevron_color)
		s.add_vertex(b, Vector3.UP, chevron_color)
		s.add_vertex(c, Vector3.UP, chevron_color)
		s.add_vertex(d, Vector3.UP, chevron_color)
		s.add_triangle(first, first + 1, first + 2, Vector3.UP)
		s.add_triangle(first, first + 2, first + 3, Vector3.UP)


static func _box(s: MeshSurfaceBuffer, a: Vector3, b: Vector3, color: Color) -> void:
	MeshShapes.add_rounded_box(s, a.min(b), a.max(b), 0.02, color, 1)
