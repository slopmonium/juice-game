class_name ItemMachine
extends RefCounted
## The item side of one placed machine: the items that came in, the items
## it made that wait to go out, and its process.

var position: Vector3i
var spec: ItemBlockSpec
## Block id the machine belongs to; a different block in the cell starts empty.
var block_id := -1
## Items taken in through In hatches, oldest first.
var inbox: Array[ItemType] = []
## Items made, waiting to leave through Out hatches, oldest first.
var outbox: Array[ItemType] = []
## Items the last tick shipped away (a dock's), for the item system to report.
var shipped: Array[ItemType] = []
## How many items it has shipped in all, and what they were worth (a dock's).
var shipped_count := 0
var shipped_value := 0
## What the process has started on but not finished (millilitres in a bottle).
var progress := 0
## The item being made, while [member progress] is above 0.
var making: ItemType
## The vessel of the machine's fluid side, if it has one; set every tick.
var fluid: FluidVessel
## Whether the last tick's process ran.
var worked_last_tick := false


func _init(at: Vector3i, block_spec: ItemBlockSpec, id: int) -> void:
	position = at
	spec = block_spec
	block_id = id


## Whether an item of [param type] arriving at an In hatch would be taken.
func can_take(type: ItemType) -> bool:
	return inbox.size() < spec.inbox_capacity and spec.process != null and spec.process.accepts(type)


func has_outbox_room() -> bool:
	return outbox.size() < spec.outbox_capacity


func run() -> void:
	worked_last_tick = spec.process != null and spec.process.run(self)
