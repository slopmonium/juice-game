class_name ToolContext
extends RefCounted
## What tools work with: the world, building rules, buying and refunding
## blocks, the camera (for drags), the highlight boxes and the selection.

var world: VoxelWorld
var builder: BlockBuilder
var purchases: Purchases
var camera: Camera3D
var highlighter: CellHighlighter
var selection: BlockSelection
