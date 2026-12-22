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
## Coins it costs to build one; removing it gives them back.
@export var price := 0
## Whether the block runs one way (a belt): it faces the way a line is
## dragged (or away from the camera when tapped), and tapping one already
## built with this item turns it a quarter turn instead of building.
@export var directional := false
