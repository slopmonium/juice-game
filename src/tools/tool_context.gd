class_name ToolContext
extends RefCounted
## What tools work with: the world, building rules, the camera (for drags),
## the highlight boxes and the selection.

var world: VoxelWorld
var builder: BlockBuilder
var camera: Camera3D
var highlighter: CellHighlighter
var selection: BlockSelection
