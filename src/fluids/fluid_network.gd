class_name FluidNetwork
extends RefCounted
## Connected pipes and the machine ports that open onto them. Each tick the
## pipes pass what they hold to the machines whose in ports touch them, then
## take more from the machines whose out ports touch them. An out port that
## touches an in port directly makes a network with no pipes, which passes
## fluid straight across.

## The fluid in the pipes; null while they are empty.
var fluid: FluidType
var amount_ml := 0
## What the pipes hold together; 0 for a direct link between two machines.
var capacity_ml := 0
## The pipes, in no particular order.
var positions: Array[Vector3i] = []
## Machines feeding the network, with how many out ports each has onto it.
var sources: Dictionary[FluidVessel, int] = {}
## Machines the network feeds, with how many in ports each has onto it.
var sinks: Dictionary[FluidVessel, int] = {}
## Millilitres the last tick moved in or out.
var moved_ml := 0


func add_source(vessel: FluidVessel) -> void:
	sources[vessel] = sources.get(vessel, 0) + 1


func add_sink(vessel: FluidVessel) -> void:
	sinks[vessel] = sinks.get(vessel, 0) + 1


func get_fill_fraction() -> float:
	return float(amount_ml) / capacity_ml if capacity_ml > 0 else 0.0


## Whether fluid moved through the network in the last tick.
func is_flowing() -> bool:
	return moved_ml > 0


## Runs one tick of flow.
func transfer() -> void:
	moved_ml = 0
	if capacity_ml == 0:
		_pass_straight_across()
		return
	if amount_ml > 0:
		var given := _give(fluid, amount_ml)
		amount_ml -= given
		moved_ml += given
		if amount_ml == 0:
			fluid = null
	var kind := fluid if amount_ml > 0 else _first_source_fluid()
	var taken := _take(kind, capacity_ml - amount_ml)
	if taken > 0:
		fluid = kind
		amount_ml += taken
		moved_ml += taken


func _pass_straight_across() -> void:
	var kind := _first_source_fluid()
	if kind == null:
		return
	var room := FluidShare.sum(_sink_limits(kind)[1])
	var taken := _take(kind, room)
	_give(kind, taken)
	moved_ml = taken


## Gives up to [param ml] of [param kind] to the sinks; returns what they took.
func _give(kind: FluidType, ml: int) -> int:
	var takers := _sink_limits(kind)
	var parts := FluidShare.split(ml, takers[1])
	var vessels: Array = takers[0]
	for i in parts.size():
		(vessels[i] as FluidVessel).add(kind, parts[i])
	return FluidShare.sum(parts)


## Takes up to [param ml] of [param kind] from the sources; returns what it got.
func _take(kind: FluidType, ml: int) -> int:
	if kind == null or ml <= 0:
		return 0
	var givers: Array[FluidVessel] = []
	var limits: Array[int] = []
	for vessel in sources:
		if vessel.fluid == kind and vessel.amount_ml > 0:
			givers.append(vessel)
			limits.append(mini(vessel.amount_ml, vessel.get_port_limit_ml(sources[vessel])))
	var parts := FluidShare.split(ml, limits)
	for i in parts.size():
		givers[i].remove(parts[i])
	return FluidShare.sum(parts)


## The sinks that can take [param kind] and how much each can take this
## tick. A machine never takes back from a network it feeds.
func _sink_limits(kind: FluidType) -> Array:
	var vessels: Array[FluidVessel] = []
	var limits: Array[int] = []
	for vessel in sinks:
		if not sources.has(vessel) and vessel.can_take(kind):
			vessels.append(vessel)
			limits.append(mini(vessel.get_room_ml(), vessel.get_port_limit_ml(sinks[vessel])))
	return [vessels, limits]


func _first_source_fluid() -> FluidType:
	for vessel in sources:
		if vessel.amount_ml > 0:
			return vessel.fluid
	return null
