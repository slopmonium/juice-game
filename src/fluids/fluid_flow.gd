class_name FluidFlow
## Which way fluid runs through each network: away from the machines' out
## ports that feed it. Fluid in a network flows only while it is moving.


## For every pipe of a flowing network, its distance in blocks from the
## nearest pipe that an out port feeds.
static func distances(world: VoxelWorld, fluids: FluidSystem) -> Dictionary[Vector3i, int]:
	var result: Dictionary[Vector3i, int] = {}
	for network in fluids.get_networks():
		if not network.is_flowing() or network.positions.is_empty():
			continue
		var members: Dictionary[Vector3i, bool] = {}
		var queue: Array[Vector3i] = []
		for position in network.positions:
			members[position] = true
			if _is_fed(world, position):
				result[position] = 0
				queue.append(position)
		var head := 0
		while head < queue.size():
			var position := queue[head]
			head += 1
			for direction in BlockFace.DIRECTIONS:
				var next := position + direction
				if members.has(next) and not result.has(next):
					result[next] = result[position] + 1
					queue.append(next)
	return result


## Whether a machine's out port opens onto the pipe at [param position].
static func _is_fed(world: VoxelWorld, position: Vector3i) -> bool:
	for direction in BlockFace.DIRECTIONS:
		if FluidPorts.role_at(world, position + direction, -direction) == FluidPorts.Role.OUT \
				and FluidConnections.connects(world, position, direction):
			return true
	return false
