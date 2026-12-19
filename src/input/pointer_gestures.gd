class_name PointerGestures
extends Node
## Turns mouse and touch input into a few device-independent gestures:
## a one-pointer press / drag / release, two-finger pinch, and wheel zoom.
## Touches are handled directly (mouse emulation from touch is off in the
## project settings), so a tap never arrives twice.

signal pressed(position: Vector2)
signal dragged(position: Vector2, relative: Vector2)
signal released(position: Vector2)
## The pointer gesture was interrupted (e.g. a second finger touched down).
signal cancelled
## [param factor] > 1 when the fingers move apart.
signal pinched(factor: float, center: Vector2)
## Mouse wheel steps; positive is towards the user (zoom out).
signal scrolled(steps: float, position: Vector2)

var _mouse_down := false
var _touches: Dictionary[int, Vector2] = {}
var _drag_touch := -1


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		_on_mouse_button(event)
	elif event is InputEventMouseMotion and _mouse_down:
		dragged.emit(event.position, event.relative)
	elif event is InputEventScreenTouch:
		_on_touch(event)
	elif event is InputEventScreenDrag:
		_on_touch_drag(event)
	elif event is InputEventMagnifyGesture:
		pinched.emit(event.factor, event.position)
	else:
		return
	get_viewport().set_input_as_handled()


func _on_mouse_button(event: InputEventMouseButton) -> void:
	match event.button_index:
		MOUSE_BUTTON_LEFT:
			_mouse_down = event.pressed
			if event.pressed:
				pressed.emit(event.position)
			else:
				released.emit(event.position)
		MOUSE_BUTTON_WHEEL_UP:
			if event.pressed:
				scrolled.emit(-maxf(event.factor, 1.0), event.position)
		MOUSE_BUTTON_WHEEL_DOWN:
			if event.pressed:
				scrolled.emit(maxf(event.factor, 1.0), event.position)


func _on_touch(event: InputEventScreenTouch) -> void:
	if event.pressed:
		_touches[event.index] = event.position
		if _touches.size() == 1:
			_drag_touch = event.index
			pressed.emit(event.position)
		elif _drag_touch >= 0:
			_drag_touch = -1
			cancelled.emit()
	else:
		_touches.erase(event.index)
		if event.index == _drag_touch:
			_drag_touch = -1
			released.emit(event.position)


func _on_touch_drag(event: InputEventScreenDrag) -> void:
	if not _touches.has(event.index):
		return
	if _touches.size() == 2:
		var other_index: int = _touches.keys()[0] if _touches.keys()[0] != event.index else _touches.keys()[1]
		var other := _touches[other_index]
		var before := _touches[event.index].distance_to(other)
		var after := event.position.distance_to(other)
		if before > 1.0 and after > 1.0:
			pinched.emit(after / before, (event.position + other) * 0.5)
	_touches[event.index] = event.position
	if event.index == _drag_touch:
		dragged.emit(event.position, event.relative)
