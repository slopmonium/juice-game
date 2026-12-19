class_name VoxelPicker
extends RefCounted
## Finds the block under a screen position, as seen through a camera.

var max_distance := 500.0
var _world: VoxelWorld
var _camera: Camera3D


func _init(world: VoxelWorld, camera: Camera3D) -> void:
	_world = world
	_camera = camera


## The block under [param screen_position], or null for empty space.
func pick(screen_position: Vector2) -> VoxelRaycast.Hit:
	var origin := _camera.project_ray_origin(screen_position)
	var direction := _camera.project_ray_normal(screen_position)
	return VoxelRaycast.cast(_world, origin, direction, max_distance)
