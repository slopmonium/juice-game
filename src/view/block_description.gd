class_name BlockDescription
extends RefCounted
## What a block's menu (the info card) says about it: a title, a few lines,
## gauges for what it holds (each under the line it follows), and its ports
## if it has any. Each line is a list of parts that alternate plain and
## emphasized text, starting with plain ("Makes ", "40 ml/s", " of Berry Juice").


## A pill that shows how full something is.
class Gauge:
	extends RefCounted
	## How many lines come before it.
	var after_line := 0
	## How full, 0 to 1.
	var fraction := 0.0
	var color := Color.WHITE


var title := ""
var lines: Array[PackedStringArray] = []
var gauges: Array[Gauge] = []
## Whether the block has ports the player can set (the card's Ports button).
var has_ports := false
## How the ports are set, shown beside the Ports button: "2 in · 1 out".
var port_summary := ""
## What a side can be set to, in the order tapping goes through them.
var port_settings := PackedStringArray()


func add_line(parts: PackedStringArray) -> void:
	lines.append(parts)


## Adds a gauge under the last line added.
func add_gauge(fraction: float, color: Color) -> void:
	var gauge := Gauge.new()
	gauge.after_line = lines.size()
	gauge.fraction = clampf(fraction, 0.0, 1.0)
	gauge.color = color
	gauges.append(gauge)


## The lines as plain text.
func plain_lines() -> PackedStringArray:
	var result := PackedStringArray()
	for parts in lines:
		result.append("".join(parts))
	return result
