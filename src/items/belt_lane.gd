class_name BeltLane
extends RefCounted
## The items riding one belt, front (furthest along) first. Each item is
## somewhere between where it came on (0) and the belt's front edge
## ([constant LENGTH]); items keep at least [constant GAP] apart, and the
## front one waits at the edge until the next belt or machine takes it.

## Steps along one belt; an item moves [constant SPEED] steps a tick.
const LENGTH := 20
const SPEED := 1
## The least distance between two items, in steps.
const GAP := 7


## One item on a belt. It stays the same object as it moves from belt to
## belt, so views can follow it.
class Item:
	extends RefCounted
	var type: ItemType
	## Steps from where it came onto this belt.
	var progress := 0
	## The side of this belt it came on from, as a direction out of the cell.
	var entered_from := Vector3i.ZERO
	## The last tick it moved, so it moves once a tick even when it changes belt.
	var moved_tick := -1

	func _init(item_type: ItemType) -> void:
		type = item_type


var position: Vector3i
## Block id the lane belongs to; a different block in the cell starts empty.
var block_id := -1
## The way the belt carries items.
var facing := Vector3i(0, 0, -1)
var items: Array[Item] = []


func _init(at: Vector3i, id: int) -> void:
	position = at
	block_id = id


## Whether an item coming from the side [param from] (a direction out of the
## cell) would be taken now: never from the front, and only with room at the back.
func can_take_from(from: Vector3i) -> bool:
	return from != facing and (items.is_empty() or items.back().progress >= GAP)


## Puts [param item] on at the back, coming from the side [param from].
func take(item: Item, from: Vector3i, tick: int) -> void:
	item.progress = 0
	item.entered_from = from
	item.moved_tick = tick
	items.append(item)


## Moves every item that hasn't moved this tick along, as far as the one
## ahead allows.
func advance(tick: int) -> void:
	for i in items.size():
		var item := items[i]
		if item.moved_tick == tick:
			continue
		item.moved_tick = tick
		var limit := LENGTH if i == 0 else items[i - 1].progress - GAP
		item.progress = maxi(item.progress, mini(item.progress + SPEED, limit))


## The front item if it is at the edge, ready to leave; else null.
func get_leaving() -> Item:
	return items[0] if not items.is_empty() and items[0].progress >= LENGTH else null
