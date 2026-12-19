class_name VoxelRaycast
## Finds the first pickable block along a ray by walking the grid cell by
## cell (Amanatides & Woo), testing each block's pick bounds. Needs no
## physics engine.


class Hit:
	## The block that was hit.
	var position: Vector3i
	## Outward normal of the side that was hit (points at the cell in front).
	var normal: Vector3i
	## World-space hit point and distance along the ray.
	var point: Vector3
	var distance: float


static func cast(world: VoxelWorld, origin: Vector3, direction: Vector3, max_distance: float) -> Hit:
	direction = direction.normalized()
	var cell := Vector3i(origin.floor())
	var step := Vector3i(int(signf(direction.x)), int(signf(direction.y)), int(signf(direction.z)))
	var t_max := Vector3.ZERO
	var t_delta := Vector3.ZERO
	for axis in 3:
		if direction[axis] == 0.0:
			t_max[axis] = INF
			t_delta[axis] = INF
		else:
			var boundary := cell[axis] + (1.0 if step[axis] > 0 else 0.0)
			t_max[axis] = (boundary - origin[axis]) / direction[axis]
			t_delta[axis] = absf(1.0 / direction[axis])

	var travelled := 0.0
	while travelled <= max_distance:
		var type := world.get_block_type(cell)
		if type and type.pickable:
			var bounds := AABB(Vector3(cell) + type.pick_bounds.position, type.pick_bounds.size)
			var hit := _intersect(bounds, origin, direction)
			if hit and hit.distance <= max_distance:
				hit.position = cell
				return hit
		var axis := 0 if t_max.x < t_max.y and t_max.x < t_max.z else (1 if t_max.y < t_max.z else 2)
		travelled = t_max[axis]
		t_max[axis] += t_delta[axis]
		cell[axis] += step[axis]
	return null


## Slab test of a ray against a box; null when it misses.
static func _intersect(box: AABB, origin: Vector3, direction: Vector3) -> Hit:
	var t_near := -INF
	var t_far := INF
	var near_axis := 0
	for axis in 3:
		if direction[axis] == 0.0:
			if origin[axis] < box.position[axis] or origin[axis] > box.end[axis]:
				return null
			continue
		var t1 := (box.position[axis] - origin[axis]) / direction[axis]
		var t2 := (box.end[axis] - origin[axis]) / direction[axis]
		if t1 > t2:
			var swap := t1
			t1 = t2
			t2 = swap
		if t1 > t_near:
			t_near = t1
			near_axis = axis
		t_far = minf(t_far, t2)
	if t_near > t_far or t_far < 0.0:
		return null
	var hit := Hit.new()
	hit.distance = maxf(t_near, 0.0)
	hit.point = origin + direction * hit.distance
	hit.normal = Vector3i.ZERO
	hit.normal[near_axis] = -int(signf(direction[near_axis]))
	return hit
