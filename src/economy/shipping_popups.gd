class_name ShippingPopups
extends Control
## A "+5" with a coin floats up from a dock each time it ships something,
## so the player sees where coins come from. Shipments from one dock close
## together add up on one popup.

const RISE := 46.0
const LIFE := 1.1
## Shipments this soon after a dock's last popup add to it.
const JOIN := 0.35

var _camera: Camera3D
var _coin: Texture2D
var _motion: MotionSettings
var _popups: Array[_Popup] = []


class _Popup:
	var cell: Vector3i
	var amount := 0
	var age := 0.0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)


func setup(items: ItemSystem, camera: Camera3D, coin: Texture2D, motion: MotionSettings = null) -> void:
	_camera = camera
	_coin = coin
	_motion = motion
	items.shipped.connect(_on_shipped)


func _on_shipped(item: ItemType, at: Vector3i) -> void:
	for popup in _popups:
		if popup.cell == at and popup.age < JOIN:
			popup.amount += item.value
			return
	var popup := _Popup.new()
	popup.cell = at
	popup.amount = item.value
	_popups.append(popup)


func _process(delta: float) -> void:
	for popup in _popups:
		popup.age += delta
	_popups = _popups.filter(func(p: _Popup) -> bool: return p.age < LIFE)
	queue_redraw()


func _draw() -> void:
	var font := GameTheme.font(900)
	for popup in _popups:
		var anchor := Vector3(popup.cell) + Vector3(0.5, 1.1, 0.5)
		if _camera.is_position_behind(anchor):
			continue
		var t := popup.age / LIFE
		var lift := 0.0 if _motion and _motion.reduced else RISE * (1.0 - pow(1.0 - t, 3.0))
		var fade := clampf((1.0 - t) * 3.0, 0.0, 1.0)
		var text := "+%d" % popup.amount
		var width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x
		var at := _camera.unproject_position(anchor) - Vector2((width + 26.0) * 0.5, lift)
		draw_texture_rect(_coin, Rect2(at + Vector2(0, -19), Vector2(22, 22)), false, Color(1, 1, 1, fade))
		var baseline := at + Vector2(26, 0)
		draw_string_outline(font, baseline, text, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, 7, Color(Palette.PAPER, fade))
		draw_string(font, baseline, text, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color(Palette.INK, fade))
