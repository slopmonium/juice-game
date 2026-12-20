class_name BuildItem
extends Resource
## One entry of the build menu: which block it builds and how it is placed.

@export var display_name: String
@export var icon: Texture2D
## The block type id this item builds.
@export var block: StringName
@export var placement: PlacementRule
## Whether dragging lays a straight line of this item (pipes).
@export var drag_builds_line := false
