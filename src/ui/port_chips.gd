class_name PortChips
extends Control
## While a machine's ports are being set, a chip floats beside each side that
## that has a port (a fluid collar or an item hatch), joined to it by a leader line (dashed for sides facing
## away). Chips follow the camera every frame and are named from the
## player's point of view. Tapping a chip switches that side.

## How far a chip sits from its side on screen, in pixels.
const REACH := 74.0
const TOP_REACH := 56.0

var _world: VoxelWorld
var _camera: Camera3D
var _editing: PortEditing
var _chips: Array[PortChip] = []
## Where each chip's leader line starts and whether that side faces the camera.
var _anchors: Array[Vector2] = []
var _facing: Array[bool] = []


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)


func setup(world: VoxelWorld, camera: Camera3D, editing: PortEditing) -> void:
	_world = world
	_camera = camera
	_editing = editing
	editing.changed.connect(_rebuild)
	_rebuild()


func _rebuild() -> void:
	for chip in _chips:
		chip.queue_free()
	_chips.clear()
	visible = _editing.active
	if not visible:
		return
	var base := _editing.get_cell()
	var type := _world.get_block_type(base)
	for port in Ports.ports(_world, base):
		var side := Footprints.side_towards(type, port)
		var layout := Ports.layout_of(type, port)
		if side.is_empty():
			continue
		var chip := PortChip.new(base + side[0], side[1], layout.get_kind_label())
		chip.pressed.connect(func() -> void:
			_show_setting(chip, layout, Ports.cycle(_world, base, port)))
		_show_setting(chip, layout, Ports.setting_of(_world, base, port))
		add_child(chip)
		_chips.append(chip)
	if _chips.is_empty():
		_editing.close()
		return
	_place()


func _show_setting(chip: PortChip, layout: PortLayout, setting: int) -> void:
	chip.show_setting(Ports.role_of(setting), layout.get_setting_name(setting), layout.get_setting_color(setting))


func _process(_delta: float) -> void:
	if visible:
		_place()


## Puts each chip beside its side as the camera now sees it.
func _place() -> void:
	if Ports.ports(_world, _editing.get_cell()).is_empty():
		_editing.close()
		return
	_anchors.clear()
	_facing.clear()
	for chip in _chips:
		var center := Vector3(chip.cell) + Vector3.ONE * 0.5
		var center_on_screen := _camera.unproject_position(center)
		var side := Vector3(chip.face)
		var anchor := center + side * 0.5
		var anchor_on_screen := _camera.unproject_position(anchor)
		var outward := anchor_on_screen - center_on_screen
		if outward.length() < 8.0:
			outward = _camera.unproject_position(anchor + side) - anchor_on_screen
		if outward.length() < 1.0:
			outward = Vector2(1, 1)
		var reach := TOP_REACH if chip.face.y != 0 else REACH
		var spot := anchor_on_screen + outward.normalized() * reach
		chip.side = SideNames.relative(chip.face, _camera.global_basis)
		chip.position = (spot - chip.size * 0.5).round()
		chip.visible = not _camera.is_position_behind(anchor)
		_anchors.append(anchor_on_screen)
		_facing.append(side.dot(_camera.global_position - anchor) > 0.0)
	queue_redraw()


func _draw() -> void:
	for i in _anchors.size():
		if not _chips[i].visible:
			continue
		var from := _anchors[i]
		var to := _chips[i].position + _chips[i].size * 0.5
		if _facing[i]:
			draw_line(from, to, Palette.PAPER, 3.0, true)
		else:
			draw_dashed_line(from, to, Palette.PAPER, 3.0, 5.0)
		draw_circle(from, 6.0, Palette.INK)
		draw_circle(from, 4.0, Palette.PAPER)
