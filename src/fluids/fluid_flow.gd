class_name FluidFlow
## Which way fluid runs through each network: away from the blocks that make
## it. Fluid in a network flows only while it is producing.


## For every block of a producing network, its distance in blocks from the
## nearest producer in that network.
static func distances(world: VoxelWorld, fluids: FluidSystem) -> Dictionary[Vector3i, int]:
	var result: Dictionary[Vector3i, int] = {}
	for network in fluids.get_networks():
		if not network.is_producing():
			continue
		var members: Dictionary[Vector3i, bool] = {}
		var queue: Array[Vector3i] = []
		for position in network.positions:
			members[position] = true
			if FluidConnections.spec_at(world, position).production_ml_per_tick > 0:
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
