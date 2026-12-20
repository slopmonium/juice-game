class_name WorldPointerController
extends Node
## Decides what pointer gestures do in the world view: a press on empty
## space orbits the camera when dragged; a press on a block is passed on
## (block_* signals) for tools to use. Pinch and wheel always zoom.

## A press started on a block.
signal block_pressed(hit: VoxelRaycast.Hit, screen_position: Vector2)
## The pointer moved while a press that started on a block is held.
signal block_dragged(screen_position: Vector2)
## A press that started on a block ended. [param tap]: it barely moved.
signal block_released(screen_position: Vector2, tap: bool)
## A press that started on a block was interrupted.
signal block_cancelled
## Empty space was tapped (pressed and released without dragging).
signal empty_tapped
## The mouse moved over a block (or over empty space, with null).
signal hovered(hit: VoxelRaycast.Hit)

enum _Mode { NONE, ORBIT, BLOCK }

@export var gestures: PointerGestures
@export var camera_rig: OrbitCameraRig
## Degrees the view turns per pixel dragged.
@export var degrees_per_pixel := 0.3
## Zoom factor per mouse-wheel step.
@export var wheel_zoom_step := 1.1
## A press that moves less than this many pixels counts as a tap.
@export var tap_slop := 12.0

## Set by whoever builds the world; without one, every press orbits.
var picker: VoxelPicker

var _mode := _Mode.NONE
var _press_position := Vector2.ZERO
var _moved := false


func _ready() -> void:
	gestures.pressed.connect(_on_pressed)
	gestures.dragged.connect(_on_dragged)
	gestures.released.connect(_on_released)
	gestures.cancelled.connect(_on_cancelled)
	gestures.pinched.connect(_on_pinched)
	gestures.scrolled.connect(_on_scrolled)
	gestures.hovered.connect(_on_hovered)


func _on_pressed(position: Vector2) -> void:
	var hit := picker.pick(position) if picker else null
	_press_position = position
	_moved = false
	_mode = _Mode.BLOCK if hit else _Mode.ORBIT
	if hit:
		block_pressed.emit(hit, position)


func _on_dragged(position: Vector2, relative: Vector2) -> void:
	if position.distance_to(_press_position) > tap_slop:
		_moved = true
	match _mode:
		_Mode.ORBIT:
			camera_rig.orbit(relative * degrees_per_pixel)
		_Mode.BLOCK:
			block_dragged.emit(position)


func _on_released(position: Vector2) -> void:
	match _mode:
		_Mode.ORBIT:
			if not _moved:
				empty_tapped.emit()
		_Mode.BLOCK:
			block_released.emit(position, not _moved)
	_mode = _Mode.NONE


func _on_cancelled() -> void:
	if _mode == _Mode.BLOCK:
		block_cancelled.emit()
	_mode = _Mode.NONE


func _on_pinched(factor: float, _center: Vector2) -> void:
	camera_rig.zoom(1.0 / factor)


func _on_scrolled(steps: float, _position: Vector2) -> void:
	camera_rig.zoom(pow(wheel_zoom_step, steps))


func _on_hovered(position: Vector2) -> void:
	if _mode == _Mode.NONE:
		hovered.emit(picker.pick(position) if picker else null)
