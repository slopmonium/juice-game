class_name ToolTray
extends PanelContainer
## The toolbar: a toy-box tray holding one key per tool (Look, then every
## item of the build menu, then Remove) above a rail whose carriage glides to
## the selected tool. One tool is always selected.

signal inspect_selected
signal build_selected(item: BuildItem)
signal remove_selected

@export var menu: BuildMenu
@export var inspect_icon: Texture2D
@export var remove_icon: Texture2D

var motion: MotionSettings:
	set(value):
		motion = value
		_rail.motion = value
		for key in _keys:
			key.motion = value

var _group := ButtonGroup.new()
var _keys: Array[ToolKey] = []
var _row := HBoxContainer.new()
var _rail := ToolRail.new()


func _ready() -> void:
	theme_type_variation = GameTheme.TRAY
	var column := VBoxContainer.new()
	column.add_theme_constant_override(&"separation", 4)
	_row.add_theme_constant_override(&"separation", 8)
	column.add_child(_row)
	column.add_child(_rail)
	add_child(column)
	var look := _add_key("Look", inspect_icon, inspect_selected.emit)
	for item in menu.items:
		_add_key(item.display_name, item.icon, build_selected.emit.bind(item)).price = item.price
	_add_key("Remove", remove_icon, remove_selected.emit)
	look.set_pressed_no_signal(true)


## Keeps the build keys' price tags up to date with [param wallet].
func bind_wallet(wallet: Wallet) -> void:
	var update := func(_delta := 0) -> void:
		for key in _keys:
			key.affordable = key.price < 0 or wallet.can_afford(key.price)
	wallet.changed.connect(update)
	update.call()


## The key for the tool named [param label] ("Look", "Pipe", ...).
func get_key(label: String) -> ToolKey:
	for key in _keys:
		if key.caption == label:
			return key
	return null


func get_rail() -> ToolRail:
	return _rail


func _process(_delta: float) -> void:
	var selected := _group.get_pressed_button() as Control
	if selected:
		_rail.target_x = selected.get_global_rect().get_center().x - _rail.get_global_rect().position.x


func _add_key(label: String, icon_texture: Texture2D, on_selected: Callable) -> ToolKey:
	var key := ToolKey.new(label, icon_texture)
	key.button_group = _group
	key.motion = motion
	key.toggled.connect(func(on: bool) -> void:
		if on:
			on_selected.call())
	_row.add_child(key)
	_keys.append(key)
	return key
