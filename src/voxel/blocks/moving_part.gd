class_name MovingPart
extends Resource
## A part of a block that slides back and forth along a straight track while
## the block is working, like a press plate on its screw. It is drawn apart
## from the world mesh so it can move every frame.

## The part, drawn at its resting position.
@export var model: BlockModel
## How far the part travels from rest at the end of its stroke, in blocks.
@export var travel := Vector3(0, -0.1, 0)
## Seconds for one full stroke out and back.
@export var period := 1.0
