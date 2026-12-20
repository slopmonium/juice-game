class_name BlockInfoPanel
extends PanelContainer
## The selected block's menu, on a sticker card: what the block is and does,
## refreshed every tick. A machine with ports has a Ports button that turns
## the card into its ports mode (the chips around the machine do the
## setting); Done, Escape or choosing another block turns it back.

@export var title: Label
@export var details: RichTextLabel
@export var gauge: FillGauge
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
	var text := PackedStringArray()
	for parts in description.lines:
		text.append(_line(parts))
	details.text = "\n".join(text)
	details.visible = not text.is_empty()
	gauge.visible = description.gauge >= 0.0
	gauge.fraction = maxf(description.gauge, 0.0)
	gauge.color = description.gauge_color
	mode_button.visible = description.has_ports
	mode_button.text = "Ports"
	port_summary.visible = description.has_ports
	port_summary.text = description.port_summary


func _show_ports_mode(description: BlockDescription) -> void:
	title.text = description.title + " ports"
	details.text = "Tap a side to switch it\n" + _line(["", "Off", " » ", "In", " » ", "Out"])
	details.visible = true
	gauge.visible = false
	mode_button.visible = true
	mode_button.text = "Done"
	port_summary.visible = false


## A line's parts, alternating plain and emphasized, as card text.
static func _line(parts: PackedStringArray) -> String:
	var line := ""
	for i in parts.size():
		var part := parts[i].replace("[", "[lb]")
		line += part if i % 2 == 0 else "[b][color=#%s]%s[/color][/b]" % [Palette.INK.to_html(false), part]
	return line
