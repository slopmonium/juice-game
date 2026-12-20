@abstract class_name WorldTool
extends RefCounted
## Something the pointer does to the world while selected in the toolbar
## (inspect, build, remove). Gets pointer events that start on a block;
## presses on empty space orbit the camera instead.

var context: ToolContext


func activate() -> void:
	pass


func deactivate() -> void:
	context.highlighter.clear()


## The mouse moved over [param hit] (null over empty space). Desktop only.
func hover(_hit: VoxelRaycast.Hit) -> void:
	pass


func press(_hit: VoxelRaycast.Hit, _screen_position: Vector2) -> void:
	pass


func drag(_screen_position: Vector2) -> void:
	pass


## The press ended; [param tap] is true if the pointer barely moved.
func release(_screen_position: Vector2, _tap: bool) -> void:
	pass


## The gesture was interrupted (e.g. a second finger touched down).
func cancel() -> void:
	context.highlighter.clear()


## Empty space was tapped.
func tap_empty() -> void:
	pass
