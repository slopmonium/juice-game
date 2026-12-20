class_name BlockInfoPanel
extends PanelContainer
## The selected block's menu, on a sticker card: what the block is and does,
## refreshed every tick. A machine with ports has a Ports button that turns
## the card into its ports mode (the chips around the machine do the
## setting); Done, Escape or choosing another block turns it back.

@export var title: Label
@export var body: MenuBody
@export var mode_button: Button
@export var port_summary: Label

var _selection: BlockSelection
var _describer: BlockDescriber
var _editing: PortEditing


func _ready() -> void:
	theme_type_variation = GameTheme.STICKER
	title.theme_type_variation = GameTheme.STICKER_TITLE
	port_summary.theme_type_variation = GameTheme.STICKER_NOTE
	mode_button.theme_type_variation = GameTheme.STICKER_BUTTON
	mode_button.focus_mode = Control.FOCUS_NONE
	mode_button.pressed.connect(_on_mode_pressed)


func bind(selection: BlockSelection, describer: BlockDescriber, clock: SimulationClock,
		editing: PortEditing) -> void:
	_selection = selection
	_describer = describer
	_editing = editing
	selection.changed.connect(_refresh)
	editing.changed.connect(_refresh)
	clock.ticked.connect(func(_tick: int) -> void: _refresh())
	_refresh()


func _unhandled_key_input(event: InputEvent) -> void:
	if _editing and _editing.active and event.is_action_pressed(&"ui_cancel"):
		_editing.close()
		get_viewport().set_input_as_handled()


func _on_mode_pressed() -> void:
	if _editing.active:
		_editing.close()
	else:
		_editing.open()


func _refresh() -> void:
	var description := _describer.describe(_selection.position) if _selection.active else null
	visible = description != null
	if not visible:
		return
	if _editing.active:
		_show_ports_mode(description)
	else:
		_show_menu(description)
	reset_size()


func _show_menu(description: BlockDescription) -> void:
	title.text = description.title
	body.show_lines(description.lines, description.gauges)
	body.visible = not description.lines.is_empty()
	mode_button.visible = description.has_ports
	mode_button.text = "Ports"
	port_summary.visible = description.has_ports
	port_summary.text = description.port_summary


func _show_ports_mode(description: BlockDescription) -> void:
	title.text = description.title + " ports"
	body.show_lines([PackedStringArray(["Tap a side to switch it"]), _cycle_line(description)], [])
	body.visible = true
	mode_button.visible = true
	mode_button.text = "Done"
	port_summary.visible = false


## The settings a side goes through, in order: "Off » In » Out".
static func _cycle_line(description: BlockDescription) -> PackedStringArray:
	var parts := PackedStringArray()
	for i in description.port_settings.size():
		parts.append_array(["" if i == 0 else " » ", description.port_settings[i]])
	return parts
