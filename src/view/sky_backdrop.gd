class_name SkyBackdrop
extends ColorRect
## The sky behind the island: a vertical gradient, drawn on a canvas layer
## that the 3D world renders over.

var _material := ShaderMaterial.new()


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_material.shader = preload("res://shaders/sky_gradient.gdshader")
	_material.set_shader_parameter(&"top_color", Palette.SKY)
	_material.set_shader_parameter(&"bottom_color", Palette.SKY_LIGHT)
	material = _material
