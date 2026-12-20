class_name MeshShapes
## Small procedural shapes for custom block models: smooth, optionally lumpy
## blobs built from a subdivided icosahedron (no poles, even triangles).

static var _unit_spheres: Dictionary[int, Array] = {}


## Adds a blob to [param surface].
## [param radii]: ellipsoid radii before [param rotation].
## [param lumps]: up to three (direction * frequency, amplitude) pairs as
## Vector4s (xyz = direction * frequency, w = amplitude); see [method random_lumps].
## Colours blend from [param bottom_color] to [param top_color] over the blob's height.
static func add_blob(surface: MeshSurfaceBuffer, center: Vector3, radii: Vector3, rotation: Basis,
		top_color: Color, bottom_color: Color, subdivisions: int = 2,
		lumps: Array[Vector4] = []) -> void:
	var sphere := _unit_sphere(subdivisions)
	var directions: PackedVector3Array = sphere[0]
	var triangles: PackedInt32Array = sphere[1]

	var positions := PackedVector3Array()
	positions.resize(directions.size())
	for i in directions.size():
		var direction := directions[i]
		var scale := 1.0
		for lump in lumps:
			scale += lump.w * sin(direction.dot(Vector3(lump.x, lump.y, lump.z)))
		positions[i] = center + rotation * (direction * radii * scale)

	# Smooth normals from the faces around each vertex.
	var normals := PackedVector3Array()
	normals.resize(positions.size())
	for t in range(0, triangles.size(), 3):
		var a := positions[triangles[t]]
		var face_normal := (positions[triangles[t + 1]] - a).cross(positions[triangles[t + 2]] - a)
		for k in 3:
			normals[triangles[t + k]] += face_normal

	var first := surface.get_vertex_count()
	for i in positions.size():
		var height := clampf(directions[i].y * 0.5 + 0.5, 0.0, 1.0)
		var normal := normals[i].normalized()
		if normal.dot(rotation * directions[i]) < 0.0:
			normal = -normal
		surface.add_vertex(positions[i], normal, bottom_color.lerp(top_color, height))
	for t in range(0, triangles.size(), 3):
		var outward := (rotation * (directions[triangles[t]] + directions[triangles[t + 1]] + directions[triangles[t + 2]]))
		surface.add_triangle(first + triangles[t], first + triangles[t + 1], first + triangles[t + 2], outward)


## Adds a box from [param min_corner] to [param max_corner] with its edges
## and corners rounded by [param radius] (flat colour, smooth normals).
static func add_rounded_box(surface: MeshSurfaceBuffer, min_corner: Vector3, max_corner: Vector3,
		radius: float, color: Color, segments: int = 2) -> void:
	var size := max_corner - min_corner
	radius = minf(radius, minf(size.x, minf(size.y, size.z)) * 0.5 - 0.0001)
	var inner_min := min_corner + Vector3.ONE * radius
	var inner_max := max_corner - Vector3.ONE * radius
	var steps := PackedFloat32Array()
	for k in segments + 1:
		steps.append(radius * tan(k * PI * 0.25 / segments))
	var breaks: Array[PackedFloat32Array] = []
	for axis in 3:
		var points := PackedFloat32Array([min_corner[axis]])
		for k in range(segments - 1, -1, -1):
			points.append(inner_min[axis] - steps[k])
		for k in segments:
			points.append(inner_max[axis] + steps[k])
		points.append(max_corner[axis])
		breaks.append(points)
	for face in 6:
		var normal_axis := face / 2
		var positive := face % 2 == 0
		var u_axis := (normal_axis + 1) % 3
		var v_axis := (normal_axis + 2) % 3
		var outward := Vector3.ZERO
		outward[normal_axis] = 1.0 if positive else -1.0
		var first := surface.get_vertex_count()
		var p := Vector3.ZERO
		p[normal_axis] = max_corner[normal_axis] if positive else min_corner[normal_axis]
		for v in breaks[v_axis]:
			p[v_axis] = v
			for u in breaks[u_axis]:
				p[u_axis] = u
				var c := p.clamp(inner_min, inner_max)
				var n := (p - c).normalized()
				surface.add_vertex(c + n * radius, n, color)
		var row := breaks[u_axis].size()
		for j in breaks[v_axis].size() - 1:
			for i in row - 1:
				var a := first + j * row + i
				surface.add_triangle(a, a + 1, a + row + 1, outward)
				surface.add_triangle(a, a + row + 1, a + row, outward)


## Adds a cylinder from [param from] to [param to]. Ends are capped unless
## told otherwise (an end hidden inside something else needs no cap).
static func add_cylinder(surface: MeshSurfaceBuffer, from: Vector3, to: Vector3, radius: float,
		color: Color, segments: int = 16, cap_from := true, cap_to := true) -> void:
	var axis := (to - from).normalized()
	var side := axis.cross(Vector3.UP if absf(axis.y) < 0.9 else Vector3.RIGHT).normalized()
	var other := axis.cross(side)
	var first := surface.get_vertex_count()
	for i in segments:
		var angle := TAU * i / segments
		var n := side * cos(angle) + other * sin(angle)
		surface.add_vertex(from + n * radius, n, color)
		surface.add_vertex(to + n * radius, n, color)
	for i in segments:
		var a := first + i * 2
		var b := first + ((i + 1) % segments) * 2
		var outward := side * cos(TAU * (i + 0.5) / segments) + other * sin(TAU * (i + 0.5) / segments)
		surface.add_triangle(a, b, b + 1, outward)
		surface.add_triangle(a, b + 1, a + 1, outward)
	for cap in [[cap_from, from, -axis], [cap_to, to, axis]]:
		if not cap[0]:
			continue
		var center: Vector3 = cap[1]
		var n: Vector3 = cap[2]
		var hub := surface.add_vertex(center, n, color)
		var ring := surface.get_vertex_count()
		for i in segments:
			var angle := TAU * i / segments
			surface.add_vertex(center + (side * cos(angle) + other * sin(angle)) * radius, n, color)
		for i in segments:
			surface.add_triangle(hub, ring + i, ring + (i + 1) % segments, n)


## Three random lumps for [method add_blob].
static func random_lumps(rng: RandomNumberGenerator, amplitude: float, frequency: float) -> Array[Vector4]:
	var lumps: Array[Vector4] = []
	for i in 3:
		var direction := Vector3(rng.randf_range(-1, 1), rng.randf_range(-1, 1), rng.randf_range(-1, 1)).normalized()
		direction *= frequency * rng.randf_range(0.7, 1.3)
		lumps.append(Vector4(direction.x, direction.y, direction.z, amplitude * rng.randf_range(0.5, 1.0)))
	return lumps


## [directions: PackedVector3Array, triangles: PackedInt32Array], cached.
static func _unit_sphere(subdivisions: int) -> Array:
	if _unit_spheres.has(subdivisions):
		return _unit_spheres[subdivisions]
	var t := (1.0 + sqrt(5.0)) / 2.0
	var points := PackedVector3Array([
		Vector3(-1, t, 0), Vector3(1, t, 0), Vector3(-1, -t, 0), Vector3(1, -t, 0),
		Vector3(0, -1, t), Vector3(0, 1, t), Vector3(0, -1, -t), Vector3(0, 1, -t),
		Vector3(t, 0, -1), Vector3(t, 0, 1), Vector3(-t, 0, -1), Vector3(-t, 0, 1)])
	for i in points.size():
		points[i] = points[i].normalized()
	var triangles := PackedInt32Array([
		0, 11, 5, 0, 5, 1, 0, 1, 7, 0, 7, 10, 0, 10, 11, 1, 5, 9, 5, 11, 4, 11, 10, 2, 10, 7, 6, 7, 1, 8,
		3, 9, 4, 3, 4, 2, 3, 2, 6, 3, 6, 8, 3, 8, 9, 4, 9, 5, 2, 4, 11, 6, 2, 10, 8, 6, 7, 9, 8, 1])
	for level in subdivisions:
		var midpoints := {}
		var next := PackedInt32Array()
		for f in range(0, triangles.size(), 3):
			var corners := [triangles[f], triangles[f + 1], triangles[f + 2]]
			var mids := []
			for e in 3:
				var a: int = corners[e]
				var b: int = corners[(e + 1) % 3]
				var key := Vector2i(mini(a, b), maxi(a, b))
				if not midpoints.has(key):
					midpoints[key] = points.size()
					points.append(((points[a] + points[b]) * 0.5).normalized())
				mids.append(midpoints[key])
			next.append_array([corners[0], mids[0], mids[2], corners[1], mids[1], mids[0],
					corners[2], mids[2], mids[1], mids[0], mids[1], mids[2]])
		triangles = next
	_unit_spheres[subdivisions] = [points, triangles]
	return _unit_spheres[subdivisions]
