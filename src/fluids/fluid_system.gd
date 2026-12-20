class_name FluidSystem
extends RefCounted
## Runs the fluid networks of a [VoxelWorld]: finds which fluid blocks are
## connected, keeps each network's pool, and adds production every tick.
## Amounts are whole millilitres, so nothing drifts.
##
## Networks are rebuilt lazily after blocks change. Fluid is conserved:
## each block's share moves into whatever network it ends up in, and a
## removed block's share is lost with it.

## The set of networks changed (blocks added, removed or reconnected).
signal networks_changed
## A tick of production has run.
signal ticked

var _world: VoxelWorld
## Every fluid block: its capacity and block id when it joined.
var _capacity_at: Dictionary[Vector3i, int] = {}
var _id_at: Dictionary[Vector3i, int] = {}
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
					if FluidConnections.spec_at(world, position):
						_pending[position] = true


## Runs one tick of every network.
func tick() -> void:
	_rebuild_if_needed()
	for network in _networks:
		network.produce()
	ticked.emit()


func get_networks() -> Array[FluidNetwork]:
	_rebuild_if_needed()
	return _networks


## The network of the fluid block at [param position], or null.
func get_network(position: Vector3i) -> FluidNetwork:
	_rebuild_if_needed()
	return _network_at.get(position)


## Whether the network of the block at [param position] is making fluid.
func is_producing(position: Vector3i) -> bool:
	var network := get_network(position)
	return network != null and network.is_producing()


## The fluid held by one block: its share of its network's pool.
func get_block_amount_ml(position: Vector3i) -> float:
	var network := get_network(position)
	if network == null or network.capacity_ml == 0:
		return 0.0
	return float(network.amount_ml) * _capacity_at[position] / network.capacity_ml


func get_block_capacity_ml(position: Vector3i) -> int:
	_rebuild_if_needed()
	return _capacity_at.get(position, 0)


## Positions of every fluid block.
func get_positions() -> Array[Vector3i]:
	_rebuild_if_needed()
	return _network_at.keys()


func _on_block_changed(position: Vector3i) -> void:
	if _capacity_at.has(position) or FluidConnections.spec_at(_world, position):
		_pending[position] = true


func _rebuild_if_needed() -> void:
	if _pending.is_empty():
		return
	# What every existing block holds now.
	var shares: Dictionary[Vector3i, float] = {}
	var fluids: Dictionary[Vector3i, FluidType] = {}
	for position in _network_at:
		var network := _network_at[position]
		if network.capacity_ml > 0:
			shares[position] = float(network.amount_ml) * _capacity_at[position] / network.capacity_ml
		fluids[position] = network.fluid
	# Apply the block changes. A replaced block starts empty.
	for position in _pending:
		var id := _world.get_block(position)
		var spec := FluidConnections.spec_at(_world, position)
		if spec == null:
			_capacity_at.erase(position)
			_id_at.erase(position)
		elif _id_at.get(position, -1) != id:
			_capacity_at[position] = spec.capacity_ml
			_id_at[position] = id
			shares.erase(position)
			fluids.erase(position)
	_pending.clear()
	_build_networks(shares, fluids)
	networks_changed.emit()


func _build_networks(shares: Dictionary[Vector3i, float], fluids: Dictionary[Vector3i, FluidType]) -> void:
	_networks.clear()
	_network_at.clear()
	for start in _capacity_at:
		if _network_at.has(start):
			continue
		var network := FluidNetwork.new()
		var total := 0.0
		var queue: Array[Vector3i] = [start]
		_network_at[start] = network
		while not queue.is_empty():
			var position: Vector3i = queue.pop_back()
			network.positions.append(position)
			network.capacity_ml += _capacity_at[position]
			total += shares.get(position, 0.0)
			if shares.get(position, 0.0) > 0.0 and network.fluid == null:
				network.fluid = fluids.get(position)
			var spec := FluidConnections.spec_at(_world, position)
			network.production_ml_per_tick += spec.production_ml_per_tick
			if spec.produced_fluid and network.produced_fluid == null:
				network.produced_fluid = spec.produced_fluid
			for direction in BlockFace.DIRECTIONS:
				var next := position + direction
				if _capacity_at.has(next) and not _network_at.has(next) \
						and FluidConnections.connects(_world, position, direction) \
						and _compatible(network, next, shares, fluids):
					_network_at[next] = network
					queue.append(next)
		network.amount_ml = mini(roundi(total), network.capacity_ml)
		_networks.append(network)


## Blocks holding different fluids don't join one network.
func _compatible(network: FluidNetwork, position: Vector3i, shares: Dictionary[Vector3i, float],
		fluids: Dictionary[Vector3i, FluidType]) -> bool:
	if network.fluid == null or shares.get(position, 0.0) <= 0.0:
		return true
	return fluids.get(position) == network.fluid
