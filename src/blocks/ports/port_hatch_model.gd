class_name PortHatchModel
extends BlockModel
## The item ports of a machine, drawn the same on every machine: a square
## hatch, teal on a side set to In and orange on one set to Out, with a dark
## opening at belt height; a side that could have one but is off shows a
## small grey square plate. The square tells it apart from a round fluid
## collar; the colour says which way items go.

@export var material: Material
## Height of the middle of the hatch above the cell's floor.
@export var height := 0.29
@export var half_size := 0.17
@export var depth := 0.07
@export var opening_color := Palette.INK


func build(context: BlockMeshContext) -> void:
	var surface := context.batch.surface(material)
	var type := context.world.get_block_type(context.position)
	if type == null or type.items == null:
		return
	for port in ItemPorts.ports(context.world, context.position):
		var side := Footprints.side_towards(type, port)
		if side.is_empty() or side[1].y != 0:
			continue
		var role := Ports.role_of(ItemPorts.setting_of(context.world, context.position, port))
		_add_hatch(surface, context.origin + Vector3(side[0]), Vector3(side[1]), role)


func _add_hatch(s: MeshSurfaceBuffer, origin: Vector3, d: Vector3, role: Ports.Role) -> void:
	var across := Vector3(absf(d.z), 0.0, absf(d.x))
	var face := origin + Vector3(0.5, height, 0.5) + d * 0.5
	if role == Ports.Role.OFF:
		var plate := half_size * 0.62
		_box(s, face - d * 0.03 - across * plate - Vector3.UP * plate, face + across * plate + Vector3.UP * plate,
				Palette.PORT_OFF)
		return
	var color := Palette.PORT_IN if role == Ports.Role.IN else Palette.PORT_OUT
	var h := half_size
	var bar := 0.055
	var back := face - d * depth
	# The frame: four bars round the opening.
	_box(s, back - across * h + Vector3.UP * (h - bar), face + across * h + Vector3.UP * h, color)
	_box(s, back - across * h - Vector3.UP * h, face + across * h - Vector3.UP * (h - bar), color)
	_box(s, back - across * h - Vector3.UP * h, face - across * (h - bar) + Vector3.UP * h, color)
	_box(s, back + across * (h - bar) - Vector3.UP * h, face + across * h + Vector3.UP * h, color)
	# The dark opening, set back in the frame, and a lip to slide over.
	_box(s, back - d * 0.02 - across * (h - bar) - Vector3.UP * (h - bar),
			face - d * 0.035 + across * (h - bar) + Vector3.UP * (h - bar), opening_color)
	_box(s, face - d * 0.01 - across * (h - bar) - Vector3.UP * (h + 0.012),
			face + d * 0.012 + across * (h - bar) - Vector3.UP * (h - bar * 0.6), color.darkened(0.25))


static func _box(s: MeshSurfaceBuffer, a: Vector3, b: Vector3, color: Color) -> void:
	MeshShapes.add_rounded_box(s, a.min(b), a.max(b), 0.012, color, 1)
