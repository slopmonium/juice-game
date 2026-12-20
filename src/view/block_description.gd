class_name BlockDescription
extends RefCounted
## What a block's menu (the info card) says about it: a title, a few lines,
## how full it is if it fills (the gauge sits under the last line), and its
## ports if it has any. Each line is a list of parts that alternate plain and
## emphasized text, starting with plain ("Makes ", "40 ml/s", " of Berry Juice").

var title := ""
var lines: Array[PackedStringArray] = []
## How full the block is, 0 to 1, or below 0 for blocks that don't fill.
var gauge := -1.0
var gauge_color := Color.WHITE
## Whether the block has ports the player can set (the card's Ports button).
var has_ports := false
## How the ports are set, shown beside the Ports button: "2 in · 1 out".
var port_summary := ""


func add_line(parts: PackedStringArray) -> void:
	lines.append(parts)


## The lines as plain text.
func plain_lines() -> PackedStringArray:
	var result := PackedStringArray()
	for parts in lines:
		result.append("".join(parts))
	return result
