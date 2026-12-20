class_name PortChips
extends Control
## While a machine's ports are being set, a chip floats beside each side that
## can have a port, joined to it by a leader line (dashed for sides facing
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
	var cell := _editing.get_cell()
	for face in FluidPorts.faces(_world, cell):
		var chip := PortChip.new(face)
		chip.role = FluidPorts.role_at(_world, cell, face)
		chip.pressed.connect(func() -> void: chip.role = FluidPorts.cycle(_world, cell, face))
		add_child(chip)
		_chips.append(chip)
	if _chips.is_empty():
		_editing.close()
		return
	_place()


func _process(_delta: float) -> void:
	if visible:
		_place()


## Puts each chip beside its side as the camera now sees it.
func _place() -> void:
	var cell := _editing.get_cell()
	if FluidPorts.faces(_world, cell).is_empty():
		_editing.close()
		return
	var center := Vector3(cell) + Vector3.ONE * 0.5
	var center_on_screen := _camera.unproject_position(center)
	_anchors.clear()
	_facing.clear()
	for chip in _chips:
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
