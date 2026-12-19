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
