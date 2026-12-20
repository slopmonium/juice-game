class_name BlockInfoPanel
extends PanelContainer
## Shows what the selected block is and does, refreshed every tick.

@export var title: Label
@export var details: Label

var _selection: BlockSelection
var _describer: BlockDescriber


func bind(selection: BlockSelection, describer: BlockDescriber, clock: SimulationClock) -> void:
	_selection = selection
	_describer = describer
	selection.changed.connect(_refresh)
	clock.ticked.connect(func(_tick: int) -> void: _refresh())
	_refresh()


func _refresh() -> void:
	visible = _selection.active
	if not visible:
		return
	var lines := _describer.describe(_selection.position)
	title.text = lines[0] if lines.size() > 0 else ""
	details.text = "\n".join(lines.slice(1))
	details.visible = lines.size() > 1
