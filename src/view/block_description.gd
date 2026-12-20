class_name BlockDescription
extends RefCounted
## What the info card says about a block: a title, a few lines, and how full
## it is if it fills. Each line is a list of parts that alternate plain and
## emphasized text, starting with plain ("Makes ", "40 ml/s", " of Berry Juice").

var title := ""
var lines: Array[PackedStringArray] = []
## How full the block is, 0 to 1, or below 0 for blocks that don't fill.
var gauge := -1.0
var gauge_color := Color.WHITE


func add_line(parts: PackedStringArray) -> void:
	lines.append(parts)


## The lines as plain text.
func plain_lines() -> PackedStringArray:
	var result := PackedStringArray()
	for parts in lines:
		result.append("".join(parts))
	return result
