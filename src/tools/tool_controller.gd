class_name ToolController
extends Node
## Holds the active [WorldTool] and feeds it the pointer events that start
## on blocks. The toolbar chooses the tool.

@export var pointer: WorldPointerController

var context: ToolContext
var active_tool: WorldTool


func _ready() -> void:
	pointer.block_pressed.connect(func(hit: VoxelRaycast.Hit, at: Vector2) -> void: active_tool.press(hit, at))
	pointer.block_dragged.connect(func(at: Vector2) -> void: active_tool.drag(at))
	pointer.block_released.connect(func(at: Vector2, tap: bool) -> void: active_tool.release(at, tap))
	pointer.block_cancelled.connect(func() -> void: active_tool.cancel())
	pointer.empty_tapped.connect(func() -> void: active_tool.tap_empty())
	pointer.hovered.connect(func(hit: VoxelRaycast.Hit) -> void: active_tool.hover(hit))


## Starts with [param tool_context]; the inspect tool is active until the
## toolbar picks another.
func setup(tool_context: ToolContext) -> void:
	context = tool_context
	use_tool(InspectTool.new())


func use_tool(tool: WorldTool) -> void:
	if active_tool:
		active_tool.deactivate()
	tool.context = context
	active_tool = tool
	tool.activate()
