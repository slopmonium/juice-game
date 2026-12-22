class_name PortState
extends BlockState
## The port settings a player has chosen for one placed machine, for all
## its ports (fluid collars and item hatches alike). Ports the player never
## touched keep their block type's starting setting.

var _settings: Dictionary[Vector3i, int] = {}


func get_setting(port: Vector3i, default: int) -> int:
	return _settings.get(port, default)


func set_setting(port: Vector3i, setting: int) -> void:
	if _settings.get(port, -1) == setting:
		return
	_settings[port] = setting
	emit_changed()
