class_name FluidSystem
extends RefCounted
## Runs the fluids of a [VoxelWorld]. Every machine keeps its own fluid in
## the [FluidVessel]s of its [FluidMachine]; connected pipes form
## [FluidNetwork]s that carry fluid from machines' out ports to other
## machines' in ports. Amounts are whole millilitres, so nothing drifts.
## Machines are found by their base cell; any cell of a big machine works
## for lookups.
##
## Networks are rebuilt lazily after blocks or ports change. A machine keeps
## its fluid while it stays in place; pipes keep their share of their old
## network's fluid; a removed block's fluid is lost with it.

## The set of networks changed (blocks added, removed or reconnected).
signal networks_changed
## A tick of production and flow has run.
signal ticked

var _world: VoxelWorld
var _machines: Dictionary[Vector3i, FluidMachine] = {}
## Every pipe and its block id when it joined.
var _conduit_ids: Dictionary[Vector3i, int] = {}
var _network_at: Dictionary[Vector3i, FluidNetwork] = {}
var _networks: Array[FluidNetwork] = []
var _pending: Dictionary[Vector3i, bool] = {}


func _init(world: VoxelWorld) -> void:
	_world = world
	world.block_changed.connect(_on_block_changed)
	for coord in world.get_chunk_coords():
		var base := coord * ChunkData.SIZE
		for y in ChunkData.SIZE:
			for z in ChunkData.SIZE:
				for x in ChunkData.SIZE:
					var position := base + Vector3i(x, y, z)
					if _own_spec(position):
						_pending[position] = true


## Runs one tick: machines run their processes, then every network moves
## some fluid.
func tick() -> void:
	_rebuild_if_needed()
	for machine in _machines.values():
		machine.run()
	for network in _networks:
		network.transfer()
	ticked.emit()


func get_networks() -> Array[FluidNetwork]:
	_rebuild_if_needed()
	return _networks


## The network of the pipe at [param position], or null (machines belong to
## no network: they keep their own fluid).
func get_network(position: Vector3i) -> FluidNetwork:
	_rebuild_if_needed()
	return _network_at.get(position)


## The machine filling [param position], or null.
func get_machine(position: Vector3i) -> FluidMachine:
	_rebuild_if_needed()
	return _machines.get(Footprints.base_of(_world, position))


## The vessel the In ports of the machine at [param position] fill (a tank's
## or juicer's only one), or null.
func get_vessel(position: Vector3i) -> FluidVessel:
	var machine := get_machine(position)
	return machine.input if machine else null


## Whether the machine at [param position] did its work in the last tick.
func is_working(position: Vector3i) -> bool:
	var machine := get_machine(position)
	return machine != null and machine.worked_last_tick


## The fluid held by one block: a machine's own, or a pipe's share of its
## network's.
func get_block_amount_ml(position: Vector3i) -> float:
	var vessel := get_vessel(position)
	if vessel:
		return vessel.amount_ml
	var network := get_network(position)
	if network == null or network.capacity_ml == 0:
		return 0.0
	return float(network.amount_ml) * _conduit_capacity(position) / network.capacity_ml


func get_block_capacity_ml(position: Vector3i) -> int:
	var vessel := get_vessel(position)
	if vessel:
		return vessel.get_capacity_ml()
	return _conduit_capacity(position) if _conduit_ids.has(position) else 0


## What fluid one block holds, or null.
func get_block_fluid(position: Vector3i) -> FluidType:
	var vessel := get_vessel(position)
	if vessel:
		return vessel.fluid
	var network := get_network(position)
	return network.fluid if network else null


## Positions of every fluid block (machines by their base cell).
func get_positions() -> Array[Vector3i]:
	_rebuild_if_needed()
	var result: Array[Vector3i] = _machines.keys()
	result.append_array(_conduit_ids.keys())
	return result


func _conduit_capacity(position: Vector3i) -> int:
	var spec := FluidConnections.spec_at(_world, position)
	return spec.capacity_ml if spec else 0


func _on_block_changed(position: Vector3i) -> void:
	if _machines.has(position) or _conduit_ids.has(position) or _own_spec(position):
		_pending[position] = true


## The fluid spec of the block in [param position] itself (none for parts).
func _own_spec(position: Vector3i) -> FluidBlockSpec:
	var type := _world.get_block_type(position)
	return type.fluid if type else null


func _rebuild_if_needed() -> void:
	if _pending.is_empty():
		return
	# What every pipe holds now.
	var shares: Dictionary[Vector3i, float] = {}
	var fluids: Dictionary[Vector3i, FluidType] = {}
	for position in _network_at:
		var network := _network_at[position]
		if network.capacity_ml > 0:
			shares[position] = float(network.amount_ml) * _conduit_capacity(position) / network.capacity_ml
		fluids[position] = network.fluid
	# Apply the block changes. A replaced block starts empty.
	for position in _pending:
		var id := _world.get_block(position)
		var spec := _own_spec(position)
		if spec == null or spec.conduit:
			_machines.erase(position)
		if spec == null or not spec.conduit:
			_conduit_ids.erase(position)
		if spec == null:
			continue
		if spec.conduit and _conduit_ids.get(position, -1) != id:
			_conduit_ids[position] = id
			shares.erase(position)
			fluids.erase(position)
		elif not spec.conduit and (not _machines.has(position) or _machines[position].block_id != id):
			_machines[position] = FluidMachine.new(position, spec, id)
	_pending.clear()
	_build_networks(shares, fluids)
	networks_changed.emit()


func _build_networks(shares: Dictionary[Vector3i, float], fluids: Dictionary[Vector3i, FluidType]) -> void:
	_networks.clear()
	_network_at.clear()
	for start in _conduit_ids:
		if not _network_at.has(start):
			_networks.append(_build_pipe_network(start, shares, fluids))
	for position in _machines:
		_link_machines(position)


## Gathers the pipes connected to [param start] and the ports they touch.
func _build_pipe_network(start: Vector3i, shares: Dictionary[Vector3i, float],
		fluids: Dictionary[Vector3i, FluidType]) -> FluidNetwork:
	var network := FluidNetwork.new()
	var total := 0.0
	var queue: Array[Vector3i] = [start]
	_network_at[start] = network
	while not queue.is_empty():
		var position: Vector3i = queue.pop_back()
		network.positions.append(position)
		network.capacity_ml += _conduit_capacity(position)
		total += shares.get(position, 0.0)
		if shares.get(position, 0.0) > 0.0 and network.fluid == null:
			network.fluid = fluids.get(position)
		for direction in BlockFace.DIRECTIONS:
			var next := position + direction
			if not FluidConnections.connects(_world, position, direction):
				continue
			var machine: FluidMachine = _machines.get(Footprints.base_of(_world, next))
			if machine:
				var setting := FluidPorts.setting_at(_world, next, -direction)
				match FluidPorts.role_of(setting):
					FluidPorts.Role.OUT:
						network.add_source(machine.output_for(setting))
					FluidPorts.Role.IN:
						network.add_sink(machine.input)
			elif _conduit_ids.has(next) and not _network_at.has(next) \
					and _compatible(network, next, shares, fluids):
				_network_at[next] = network
				queue.append(next)
	network.amount_ml = mini(roundi(total), network.capacity_ml)
	if network.amount_ml == 0:
		network.fluid = null
	return network


## Adds a direct network for every out port of the machine at [param base]
## that touches another machine's in port.
func _link_machines(base: Vector3i) -> void:
	var machine := _machines[base]
	var type := _world.get_block_type(base)
	for port in FluidPorts.ports(_world, base):
		var setting := FluidPorts.setting_of(_world, base, port)
		var side := Footprints.side_towards(type, port)
		var other: FluidMachine = _machines.get(Footprints.base_of(_world, base + port))
		if FluidPorts.role_of(setting) != FluidPorts.Role.OUT or side.is_empty() or other == null:
			continue
		if FluidConnections.connects(_world, base + side[0], side[1]):
			var link := FluidNetwork.new()
			link.add_source(machine.output_for(setting))
			link.add_sink(other.input)
			_networks.append(link)


## Pipes holding different fluids don't join one network.
func _compatible(network: FluidNetwork, position: Vector3i, shares: Dictionary[Vector3i, float],
		fluids: Dictionary[Vector3i, FluidType]) -> bool:
	if network.fluid == null or shares.get(position, 0.0) <= 0.0:
		return true
	return fluids.get(position) == network.fluid
