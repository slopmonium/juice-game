class_name BuildToolbar
extends HBoxContainer
## The row of tool buttons: Look, then every item of the build menu, then
## Remove. One is always selected.

signal inspect_selected
signal build_selected(item: BuildItem)
signal remove_selected

@export var menu: BuildMenu
@export var inspect_icon: Texture2D
@export var remove_icon: Texture2D
@export var button_size := Vector2(92, 92)

var _group := ButtonGroup.new()


func _ready() -> void:
	var look := _add_button("Look", inspect_icon, inspect_selected.emit)
	for item in menu.items:
		_add_button(item.display_name, item.icon, build_selected.emit.bind(item))
	_add_button("Remove", remove_icon, remove_selected.emit)
	look.set_pressed_no_signal(true)


func _add_button(label: String, icon: Texture2D, on_selected: Callable) -> Button:
	var button := Button.new()
	button.name = label
	button.text = label
	button.icon = icon
	button.toggle_mode = true
	button.button_group = _group
	button.focus_mode = Control.FOCUS_NONE
	button.expand_icon = true
	button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	button.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
	button.custom_minimum_size = button_size
	button.toggled.connect(func(on: bool) -> void:
		if on:
			on_selected.call())
	add_child(button)
	return button
