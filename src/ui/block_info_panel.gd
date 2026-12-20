class_name BlockInfoPanel
extends PanelContainer
## The sticker card the Look tool shows: what the selected block is and
## does, refreshed every tick.

@export var title: Label
@export var details: RichTextLabel
@export var gauge: FillGauge

var _selection: BlockSelection
var _describer: BlockDescriber


func _ready() -> void:
	theme_type_variation = GameTheme.STICKER
	title.theme_type_variation = GameTheme.STICKER_TITLE


func bind(selection: BlockSelection, describer: BlockDescriber, clock: SimulationClock) -> void:
	_selection = selection
	_describer = describer
	selection.changed.connect(_refresh)
	clock.ticked.connect(func(_tick: int) -> void: _refresh())
	_refresh()


func _refresh() -> void:
	var description := _describer.describe(_selection.position) if _selection.active else null
	visible = description != null
	if not visible:
		return
	title.text = description.title
	var text := PackedStringArray()
	for parts in description.lines:
		var line := ""
		for i in parts.size():
			var part := parts[i].replace("[", "[lb]")
			line += part if i % 2 == 0 else "[b][color=#%s]%s[/color][/b]" % [Palette.INK.to_html(false), part]
		text.append(line)
	details.text = "\n".join(text)
	details.visible = not text.is_empty()
	gauge.visible = description.gauge >= 0.0
	gauge.fraction = maxf(description.gauge, 0.0)
	gauge.color = description.gauge_color
	reset_size()
