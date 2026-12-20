class_name FluidPortState
extends BlockState
## The port settings a player has chosen for one placed machine. Sides the
## player never touched keep their block type's default.

var _roles: Dictionary[Vector3i, int] = {}


func get_role(face: Vector3i, default: FluidPorts.Role) -> FluidPorts.Role:
	return _roles.get(face, default)


func set_role(face: Vector3i, role: FluidPorts.Role) -> void:
	if _roles.get(face, -1) == role:
		return
	_roles[face] = role
	emit_changed()
