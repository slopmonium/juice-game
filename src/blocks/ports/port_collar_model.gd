class_name PortCollarModel
extends BlockModel
## The fluid ports of a machine, drawn the same on every machine: a teal
## collar on each side set to in, an orange one on each side set to out, and
## a small grey cap on each side that could have a port but is off. Collars
## sit at pipe height, flush with the cell's side, so a pipe's flange meets
## them; a short stub reaches back to the machine's body. On a machine that
## makes several fluids, an Out collar wears a band of the fluid it sends.
## Ports on the upper cells of a tall machine sit on those cells.

@export var material: Material
## How far the machine's body reaches from the cell's centre on its sides,
## where a side collar's stub starts.
@export var body_reach := 0.36
## Height of the top of the body, where a top collar's stub starts, in the
## top cell.
@export var body_top := 0.96
## For machines whose body is lower than the collars (a juicer's tub), a
## bracket runs down from each side collar to this height; 0 for none.
@export var bracket_bottom := 0.0
@export var bracket_color := Palette.YELLOW_DEEP
@export var collar_radius := 0.2
@export var collar_depth := 0.1

const _CENTER := Vector3(0.5, 0.5, 0.5)


func build(context: BlockMeshContext) -> void:
	var surface := context.batch.surface(material)
	var type := context.world.get_block_type(context.position)
	if type == null or type.fluid == null:
		return
	for port in FluidPorts.ports(context.world, context.position):
		var side := Footprints.side_towards(type, port)
		if side.is_empty():
			continue
		var setting := FluidPorts.setting_of(context.world, context.position, port)
		var band := FluidPorts.output_fluid(type.fluid, setting)
		_add_port(surface, context.origin + Vector3(side[0]), Vector3(side[1]), FluidPorts.role_of(setting),
				band.color if band else Color.TRANSPARENT)


func _add_port(s: MeshSurfaceBuffer, origin: Vector3, d: Vector3, role: FluidPorts.Role, band: Color) -> void:
	var center := origin + _CENTER
	var end := center + d * 0.5
	var start := center + d * (body_reach if d.y == 0.0 else body_top - 0.5)
	if bracket_bottom > 0.0 and d.y == 0.0:
		var side := Vector3(d.z, 0.0, d.x).abs() * 0.07
		var lo := end - d * 0.13 - side
		var hi := end - d * 0.015 + side
		lo.y = origin.y + bracket_bottom
		hi.y = center.y - 0.05
		MeshShapes.add_rounded_box(s, lo.min(hi), lo.max(hi), 0.03, bracket_color)
	if role == FluidPorts.Role.OFF:
		MeshShapes.add_cylinder(s, start - d * 0.02, end - d * 0.03, 0.07, Palette.PORT_OFF.darkened(0.2), 12)
		MeshShapes.add_cylinder(s, end - d * 0.035, end, 0.12, Palette.PORT_OFF, 20)
		return
	var color := Palette.PORT_IN if role == FluidPorts.Role.IN else Palette.PORT_OUT
	MeshShapes.add_cylinder(s, start - d * 0.02, end - d * collar_depth, 0.11, color.darkened(0.25), 16)
	MeshShapes.add_cylinder(s, end - d * collar_depth, end, collar_radius, color, 24)
	MeshShapes.add_cylinder(s, end - d * 0.005, end + d * 0.002, collar_radius * 0.65, color.darkened(0.45), 20)
	if band.a > 0.0:
		var middle := end - d * collar_depth * 0.5
		MeshShapes.add_cylinder(s, middle - d * 0.025, middle + d * 0.025, collar_radius + 0.02, band, 24)
