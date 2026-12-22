class_name ItemSystem
extends RefCounted
## Runs the items of a [VoxelWorld]. Machines keep their items in their
## [ItemMachine]; belts carry items on their [BeltLane], one way. Each tick
## machines run their processes, put what they made out of their Out
## hatches, then every belt moves its items on: into the next belt, or into
## the machine its front faces if that side is an In hatch. A machine's Out
## hatch that touches another machine's In hatch passes items straight over.
## Machines and belts are found by their base cell.
##
## A machine or belt keeps its items while it stays in place (a belt keeps
## them when turned); a removed block's items are lost with it.

## [param item] was shipped away by the machine at [param at] (a dock).
signal shipped(item: ItemType, at: Vector3i)
## A tick of making, moving and shipping has run.
signal ticked

var _world: VoxelWorld
var _fluid_at: Callable
var _machines: Dictionary[Vector3i, ItemMachine] = {}
var _lanes: Dictionary[Vector3i, BeltLane] = {}
var _pending: Dictionary[Vector3i, bool] = {}
var _tick := 0


## [param fluid_at] gives the [FluidVessel] of the machine at a cell, or
## null; machines that make items from fluid (bottlers) draw on it.
func _init(world: VoxelWorld, fluid_at: Callable = Callable()) -> void:
	_world = world
	_fluid_at = fluid_at
	world.block_changed.connect(_on_block_changed)
	for coord in world.get_chunk_coords():
		var base := coord * ChunkData.SIZE
		for y in ChunkData.SIZE:
			for z in ChunkData.SIZE:
				for x in ChunkData.SIZE:
					var position := base + Vector3i(x, y, z)
					if _own_spec(position):
						_pending[position] = true


func tick() -> void:
	_rebuild_if_needed()
	_tick += 1
	for machine in _machines.values():
		machine.fluid = _fluid_at.call(machine.position) if _fluid_at.is_valid() else null
		machine.run()
		for item in machine.shipped:
			shipped.emit(item, machine.position)
		machine.shipped.clear()
	for machine in _machines.values():
		_send_out(machine)
	for lane in _lanes.values():
		lane.advance(_tick)
		var leaving: BeltLane.Item = lane.get_leaving()
		if leaving and _offer(lane.position + lane.facing, -lane.facing, leaving):
			lane.items.pop_front()
	ticked.emit()


## The machine filling [param position], or null.
func get_machine(position: Vector3i) -> ItemMachine:
	_rebuild_if_needed()
	return _machines.get(Footprints.base_of(_world, position))


## The belt at [param position], or null.
func get_lane(position: Vector3i) -> BeltLane:
	_rebuild_if_needed()
	return _lanes.get(position)


func get_lanes() -> Array[BeltLane]:
	_rebuild_if_needed()
	return _lanes.values()


## Whether the machine at [param position] did its work in the last tick.
func is_working(position: Vector3i) -> bool:
	var machine := get_machine(position)
	return machine != null and machine.worked_last_tick


## Puts each Out hatch's next item out, one per hatch a tick.
func _send_out(machine: ItemMachine) -> void:
	var type := _world.get_block_type(machine.position)
	for port in ItemPorts.ports(_world, machine.position):
		if machine.outbox.is_empty():
			return
		if Ports.role_of(ItemPorts.setting_of(_world, machine.position, port)) != Ports.Role.OUT:
			continue
		var side := Footprints.side_towards(type, port)
		if not side.is_empty() and _offer(machine.position + port, -side[1], BeltLane.Item.new(machine.outbox[0])):
			machine.outbox.pop_front()


## Hands [param item] to whatever is at [param cell], coming from its side
## [param from]. Returns whether it was taken.
func _offer(cell: Vector3i, from: Vector3i, item: BeltLane.Item) -> bool:
	var lane: BeltLane = _lanes.get(cell)
	if lane:
		if not lane.can_take_from(from):
			return false
		lane.take(item, from, _tick)
		return true
	var machine: ItemMachine = _machines.get(Footprints.base_of(_world, cell))
	if machine == null or ItemPorts.role_at(_world, cell, from) != Ports.Role.IN or not machine.can_take(item.type):
		return false
	machine.inbox.append(item.type)
	return true


func _on_block_changed(position: Vector3i) -> void:
	if _machines.has(position) or _lanes.has(position) or _own_spec(position):
		_pending[position] = true


func _own_spec(position: Vector3i) -> ItemBlockSpec:
	var type := _world.get_block_type(position)
	return type.items if type else null


func _rebuild_if_needed() -> void:
	for position in _pending:
		var id := _world.get_block(position)
		var spec := _own_spec(position)
		if spec == null or spec.conveyor:
			_machines.erase(position)
		if spec == null or not spec.conveyor:
			_lanes.erase(position)
		if spec == null:
			continue
		if spec.conveyor:
			if not _lanes.has(position) or _lanes[position].block_id != id:
				_lanes[position] = BeltLane.new(position, id)
			var facing := _world.get_state(position) as FacingState
			if facing:
				_lanes[position].facing = facing.facing
		elif not _machines.has(position) or _machines[position].block_id != id:
			_machines[position] = ItemMachine.new(position, spec, id)
	_pending.clear()
