class_name ToolKey
extends Button
## A tool in the tray: a chunky plastic key with an icon over a one-word
## label. Pressing slides it straight down onto its lip; selecting turns its
## face butter-yellow. Both move smoothly, like a well-oiled machine.

const SIZE := Vector2(76, 76)
const LIP := 5.0
const ICON_SIZE := 44.0

var caption := ""
var key_icon: Texture2D
var motion: MotionSettings

var _held := false
var _depth := 0.0
var _selected_amount := 0.0
var _face := StyleBoxFlat.new()
var _lip := StyleBoxFlat.new()


func _init(label: String, icon_texture: Texture2D) -> void:
	name = label
	caption = label
	key_icon = icon_texture
	tooltip_text = label
	toggle_mode = true
	flat = true
	focus_mode = Control.FOCUS_NONE
	custom_minimum_size = SIZE + Vector2(0, LIP)
	for box in [_face, _lip]:
		box.set_corner_radius_all(20)
		box.anti_aliasing_size = 1.0
	button_down.connect(func() -> void: _held = true)
	button_up.connect(func() -> void: _held = false)


func _process(delta: float) -> void:
	var still := motion != null and motion.reduced
	var depth_target := 1.0 if _held else 0.0
	var selected_target := 1.0 if button_pressed else 0.0
	var depth := _approach(_depth, depth_target, 40.0, delta, still)
	var selected := _approach(_selected_amount, selected_target, 18.0, delta, still)
	if depth != _depth or selected != _selected_amount:
		_depth = depth
		_selected_amount = selected
		queue_redraw()


func _draw() -> void:
	var offset := _depth * (LIP - 1.0)
	_lip.bg_color = Palette.TRAY_LIP.lerp(Palette.BUTTER_DEEP, _selected_amount)
	_face.bg_color = Palette.CREAM.lerp(Palette.BUTTER, _selected_amount)
	draw_style_box(_lip, Rect2(Vector2(0, LIP), SIZE))
	draw_style_box(_face, Rect2(Vector2(0, offset), SIZE))
	if key_icon:
		var icon_rect := Rect2(Vector2((SIZE.x - ICON_SIZE) * 0.5, 7 + offset), Vector2.ONE * ICON_SIZE)
		draw_texture_rect(key_icon, icon_rect, false)
	var font := GameTheme.font(800)
	var width := font.get_string_size(caption, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x
	draw_string(font, Vector2((SIZE.x - width) * 0.5, 66 + offset), caption, HORIZONTAL_ALIGNMENT_LEFT,
			-1, 13, Palette.INK)


static func _approach(value: float, target: float, rate: float, delta: float, snap: bool) -> float:
	if snap or absf(target - value) < 0.002:
		return target
	return lerpf(value, target, 1.0 - exp(-rate * delta))
