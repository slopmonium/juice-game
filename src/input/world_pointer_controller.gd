class_name WorldPointerController
extends Node
## Decides what pointer gestures do in the world view: dragging that starts
## on empty space orbits the camera; pressing a block is reported through
## [signal block_pressed] for gameplay (selection, harvesting, ...) to use.
## Pinch and wheel always zoom.

signal block_pressed(hit: VoxelRaycast.Hit)

@export var gestures: PointerGestures
@export var camera_rig: OrbitCameraRig
## Degrees the view turns per pixel dragged.
@export var degrees_per_pixel := 0.3
## Zoom factor per mouse-wheel step.
@export var wheel_zoom_step := 1.1

## Set by whoever builds the world; without one, every press orbits.
var picker: VoxelPicker

var _orbiting := false


func _ready() -> void:
	gestures.pressed.connect(_on_pressed)
	gestures.dragged.connect(_on_dragged)
	gestures.released.connect(_on_released)
	gestures.cancelled.connect(_on_released.bind(Vector2.ZERO))
	gestures.pinched.connect(_on_pinched)
	gestures.scrolled.connect(_on_scrolled)


func _on_pressed(position: Vector2) -> void:
	var hit := picker.pick(position) if picker else null
	_orbiting = hit == null
	if hit:
		block_pressed.emit(hit)


func _on_dragged(_position: Vector2, relative: Vector2) -> void:
	if _orbiting:
		camera_rig.orbit(relative * degrees_per_pixel)


func _on_released(_position: Vector2) -> void:
	_orbiting = false


func _on_pinched(factor: float, _center: Vector2) -> void:
	camera_rig.zoom(1.0 / factor)


func _on_scrolled(steps: float, _position: Vector2) -> void:
	camera_rig.zoom(pow(wheel_zoom_step, steps))
