class_name StripeBackdrop
extends ColorRect
## The sky behind the island: the style guide's drifting diagonal stripes,
## drawn on a canvas layer that the 3D world renders over.

## Width of one band at 100% screen scale, in pixels.
@export var band_width := 40.0
## Bands per second the stripes drift while motion is on.
@export var drift := 1.0 / 9.0

var _material := ShaderMaterial.new()


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_material.shader = preload("res://shaders/stripes.gdshader")
	_material.set_shader_parameter(&"band_color", Palette.SKY)
	_material.set_shader_parameter(&"gap_color", Palette.SKY_LIGHT)
	_material.set_shader_parameter(&"band_width", band_width * maxf(DisplayServer.screen_get_scale(), 1.0))
	material = _material
	set_moving(true)


## Starts or stops the drift (stopped for players who ask for less motion).
func set_moving(moving: bool) -> void:
	_material.set_shader_parameter(&"drift", drift if moving else 0.0)
