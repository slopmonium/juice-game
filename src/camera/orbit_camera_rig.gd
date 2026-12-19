class_name OrbitCameraRig
extends Node3D
## Pivot that keeps its [member camera] orbiting around this node's position.
## Yaw is free; pitch and distance are limited. Changes ease in smoothly.

@export var camera: Camera3D
@export var yaw_degrees := 35.0
@export_range(-89.0, 89.0) var pitch_degrees := 42.0
@export_range(-89.0, 89.0) var min_pitch_degrees := 20.0
@export_range(-89.0, 89.0) var max_pitch_degrees := 80.0
@export var distance := 30.0
@export var min_distance := 12.0
@export var max_distance := 60.0
## How quickly the view catches up with input; higher is snappier.
@export var smoothing := 14.0

var _yaw := 0.0
var _pitch := 0.0
var _distance := 0.0


func _ready() -> void:
	pitch_degrees = clampf(pitch_degrees, min_pitch_degrees, max_pitch_degrees)
	distance = clampf(distance, min_distance, max_distance)
	_yaw = yaw_degrees
	_pitch = pitch_degrees
	_distance = distance
	_apply()


## Turns the view: x spins around the pivot, y tilts up or down (degrees).
func orbit(degrees: Vector2) -> void:
	yaw_degrees -= degrees.x
	pitch_degrees = clampf(pitch_degrees + degrees.y, min_pitch_degrees, max_pitch_degrees)


## Multiplies the camera distance (below 1 zooms in).
func zoom(factor: float) -> void:
	distance = clampf(distance * factor, min_distance, max_distance)


func _process(delta: float) -> void:
	var weight := 1.0 - exp(-smoothing * delta)
	_yaw = lerpf(_yaw, yaw_degrees, weight)
	_pitch = lerpf(_pitch, pitch_degrees, weight)
	_distance = lerpf(_distance, distance, weight)
	_apply()


func _apply() -> void:
	rotation = Vector3(deg_to_rad(-_pitch), deg_to_rad(_yaw), 0.0)
	if camera:
		camera.position = Vector3(0.0, 0.0, _distance)
		camera.rotation = Vector3.ZERO
