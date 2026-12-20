class_name FillGauge
extends Control
## A pill that fills with a fluid's colour: a sky-light track and fill, both
## outlined in ink.

var fraction := 0.0:
	set(value):
		fraction = clampf(value, 0.0, 1.0)
		queue_redraw()
var color := Palette.JUICE:
	set(value):
		color = value
		queue_redraw()

var _track := StyleBoxFlat.new()
var _fill := StyleBoxFlat.new()


func _init() -> void:
	custom_minimum_size = Vector2(0, 14)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	for box in [_track, _fill]:
		box.set_corner_radius_all(7)
		box.border_color = Palette.INK
		box.set_border_width_all(2)
		box.anti_aliasing_size = 1.0
	_track.bg_color = Palette.SKY_LIGHT


func _draw() -> void:
	draw_style_box(_track, Rect2(Vector2.ZERO, size))
	if fraction > 0.0:
		_fill.bg_color = color
		draw_style_box(_fill, Rect2(Vector2.ZERO, Vector2(maxf(size.y, size.x * fraction), size.y)))
