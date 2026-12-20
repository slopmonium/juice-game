class_name MenuBody
extends VBoxContainer
## The middle of a menu card: lines of text with fill gauges between them,
## each gauge under the line it measures. Reuses its labels and gauges while
## the card's layout stays the same, so refreshing every tick is cheap.

const _EMPHASIS := "[b][color=#%s]%s[/color][/b]"


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_theme_constant_override(&"separation", 6)


## Shows [param lines] (alternating plain and emphasized parts) with
## [param gauges] placed after the lines they follow.
func show_lines(lines: Array[PackedStringArray], gauges: Array[BlockDescription.Gauge]) -> void:
	var pieces: Array = []  # Strings of card text and Gauges, top to bottom.
	var next_line := 0
	for gauge in gauges:
		_add_text(pieces, lines.slice(next_line, gauge.after_line))
		pieces.append(gauge)
		next_line = gauge.after_line
	_add_text(pieces, lines.slice(next_line))
	_match_children(pieces)
	for i in pieces.size():
		var piece: Variant = pieces[i]
		if piece is BlockDescription.Gauge:
			var gauge := get_child(i) as FillGauge
			gauge.fraction = piece.fraction
			gauge.color = piece.color
		else:
			(get_child(i) as RichTextLabel).text = piece


## A line's parts, alternating plain and emphasized, as card text.
static func line_text(parts: PackedStringArray) -> String:
	var line := ""
	for i in parts.size():
		var part := parts[i].replace("[", "[lb]")
		line += part if i % 2 == 0 else _EMPHASIS % [Palette.INK.to_html(false), part]
	return line


static func _add_text(pieces: Array, lines: Array[PackedStringArray]) -> void:
	if lines.is_empty():
		return
	var text := PackedStringArray()
	for parts in lines:
		text.append(line_text(parts))
	pieces.append("\n".join(text))


## Makes the children a label or a gauge for each piece, keeping those
## that already fit.
func _match_children(pieces: Array) -> void:
	for i in pieces.size():
		var wants_gauge: bool = pieces[i] is BlockDescription.Gauge
		var child := get_child(i) if i < get_child_count() else null
		if child and (child is FillGauge) == wants_gauge:
			continue
		var made: Control = FillGauge.new() if wants_gauge else _new_label()
		if child:
			child.queue_free()
			remove_child(child)
		add_child(made)
		move_child(made, i)
	while get_child_count() > pieces.size():
		var extra := get_child(get_child_count() - 1)
		remove_child(extra)
		extra.queue_free()


static func _new_label() -> RichTextLabel:
	var label := RichTextLabel.new()
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.bbcode_enabled = true
	label.fit_content = true
	label.scroll_active = false
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return label
