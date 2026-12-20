class_name ToolRail
extends Control
## The track along the bottom of the tool tray, with a butter-yellow carriage
## that glides along it to sit under the selected tool.

const CARRIAGE_SIZE := Vector2(34, 8)

var motion: MotionSettings
## Where the carriage is heading: the centre of the selected key, in the
## rail's own coordinates.
var target_x := -1.0

var _x := -1.0
var _groove := StyleBoxFlat.new()
var _carriage := StyleBoxFlat.new()


func _init() -> void:
	custom_minimum_size = Vector2(0, 14)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_groove.bg_color = Palette.TRAY_LIP
	_groove.set_corner_radius_all(3)
	_carriage.bg_color = Palette.BUTTER_DEEP
	_carriage.set_corner_radius_all(4)
	for box in [_groove, _carriage]:
		box.anti_aliasing_size = 1.0


## Where the carriage is now.
func get_carriage_x() -> float:
	return _x


func _process(delta: float) -> void:
	if target_x < 0.0:
		return
	var x := target_x
	if _x >= 0.0 and not (motion and motion.reduced):
		x = lerpf(_x, target_x, 1.0 - exp(-14.0 * delta))
		if absf(x - target_x) < 0.25:
			x = target_x
	if x != _x:
		_x = x
		queue_redraw()


func _draw() -> void:
	var middle := size.y * 0.5
	draw_style_box(_groove, Rect2(Vector2(4, middle - 3), Vector2(size.x - 8, 6)))
	if _x >= 0.0:
		draw_style_box(_carriage, Rect2(Vector2(_x - CARRIAGE_SIZE.x * 0.5, middle - CARRIAGE_SIZE.y * 0.5), CARRIAGE_SIZE))
