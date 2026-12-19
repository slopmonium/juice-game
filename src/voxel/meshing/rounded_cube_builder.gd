class_name RoundedCubeBuilder
extends RefCounted
## Builds cube blocks whose edges and corners are rounded where they are
## exposed to air, so touching cubes merge into one smooth surface and only
## the outline of a group of blocks is rounded.
##
## How it works: every exposed face is a grid in block-local 0..1 space. Each
## grid point p is pulled onto a rounded box: c = clamp(p, inner_min,
## inner_max) and the point becomes c + normalize(p - c) * radius. The inner
## box is shrunk by the radius only on sides that are exposed, so a face that
## touches another cube stays flat right up to the shared edge. Grid lines
## inside the rounded bands are spaced evenly in angle, and two neighbouring
## faces split each rounded edge at 45 degrees, so their vertices line up.
##
## Where a rounded edge runs into a solid neighbour that doesn't continue it
## (a concave corner of an outline), a small flat cap closes the gap.
##
## Vertex data: UV = face texture coordinates, UV2.x = texture array layer,
## COLOR.r = ambient occlusion (1 = open).

## Corner positions on a face grid, as (u, v) signs, in quad order.
const _CORNERS: Array[Vector2i] = [Vector2i(-1, -1), Vector2i(1, -1), Vector2i(1, 1), Vector2i(-1, 1)]

var radius: float
var arc_segments: int
## radius * tan(angle) for angles 0..45 degrees in arc_segments steps.
var _band_offsets := PackedFloat32Array()


## [param edge_radius]: fraction of a block (0..0.5). [param segments]: grid
## lines per half of a rounded edge (each face covers 45 degrees of it).
func _init(edge_radius: float = 0.15, segments: int = 3) -> void:
	radius = clampf(edge_radius, 0.0, 0.49)
	arc_segments = maxi(segments, 1)
	for k in arc_segments + 1:
		_band_offsets.append(radius * tan(k * PI * 0.25 / arc_segments))


func add_cube(context: BlockMeshContext, layers: PackedInt32Array) -> void:
	var exposed: Array[bool] = []
	var any_exposed := false
	for face in BlockFace.COUNT:
		var open := not context.is_occluding(BlockFace.DIRECTIONS[face])
		exposed.append(open)
		any_exposed = any_exposed or open
	if not any_exposed:
		return

	var inner_min := Vector3.ZERO
	var inner_max := Vector3.ONE
	var breaks: Array[PackedFloat32Array] = []
	for axis in 3:
		if radius > 0.0 and exposed[BlockFace.from_axis(axis, false)]:
			inner_min[axis] = radius
		if radius > 0.0 and exposed[BlockFace.from_axis(axis, true)]:
			inner_max[axis] = 1.0 - radius
		breaks.append(_breakpoints(inner_min[axis] > 0.0, inner_max[axis] < 1.0))

	var surface := context.terrain_surface()
	for face in BlockFace.COUNT:
		if exposed[face]:
			_add_face(context, surface, face, layers[face], breaks, inner_min, inner_max)
	if radius > 0.0:
		_add_end_caps(context, surface, exposed, layers)


## Grid line positions along one axis: 0 and 1, plus the rounded bands.
func _breakpoints(round_min: bool, round_max: bool) -> PackedFloat32Array:
	var points := PackedFloat32Array([0.0])
	if round_min:
		for k in range(arc_segments - 1, -1, -1):
			points.append(radius - _band_offsets[k])
	if round_max:
		for k in arc_segments:
			points.append(1.0 - radius + _band_offsets[k])
	points.append(1.0)
	return points


func _add_face(context: BlockMeshContext, surface: MeshSurfaceBuffer, face: int, layer: int,
		breaks: Array[PackedFloat32Array], inner_min: Vector3, inner_max: Vector3) -> void:
	var normal_axis := face / 2
	var positive := face % 2 == 0
	var u_axis := (normal_axis + 1) % 3
	var v_axis := (normal_axis + 2) % 3
	var u_breaks := breaks[u_axis]
	var v_breaks := breaks[v_axis]
	var corner_ao := _face_corner_ao(context, face, u_axis, v_axis)
	var outward := Vector3(BlockFace.DIRECTIONS[face])
	var layer_uv := Vector2(layer, 0.0)

	var first := surface.get_vertex_count()
	var p := Vector3.ZERO
	p[normal_axis] = 1.0 if positive else 0.0
	for v in v_breaks:
		p[v_axis] = v
		for u in u_breaks:
			p[u_axis] = u
			var c := p.clamp(inner_min, inner_max)
			var normal := (p - c).normalized()
			var ao := lerpf(lerpf(corner_ao[0], corner_ao[1], u), lerpf(corner_ao[3], corner_ao[2], u), v)
			surface.add_vertex(context.origin + c + normal * radius, normal, Color(ao, ao, ao),
					_face_uv(face, p), layer_uv, true)

	var row := u_breaks.size()
	for j in v_breaks.size() - 1:
		for i in row - 1:
			var a := first + j * row + i
			var b := a + 1
			var d := a + row
			var e := d + 1
			# Split along the diagonal that keeps the occlusion gradient smooth.
			if surface.colors[a].r + surface.colors[e].r >= surface.colors[b].r + surface.colors[d].r:
				surface.add_triangle(a, b, e, outward)
				surface.add_triangle(a, e, d, outward)
			else:
				surface.add_triangle(a, b, d, outward)
				surface.add_triangle(b, e, d, outward)


## Ambient occlusion at the four corners of a face (in _CORNERS order), from
## the cells in front of the face: 1 is fully open, 0 is a closed corner.
func _face_corner_ao(context: BlockMeshContext, face: int, u_axis: int, v_axis: int) -> PackedFloat32Array:
	var front := BlockFace.DIRECTIONS[face]
	var result := PackedFloat32Array()
	for corner in _CORNERS:
		var du := Vector3i.ZERO
		du[u_axis] = corner.x
		var dv := Vector3i.ZERO
		dv[v_axis] = corner.y
		var side_u := context.is_occluding(front + du)
		var side_v := context.is_occluding(front + dv)
		var diagonal := context.is_occluding(front + du + dv)
		var level := 0 if side_u and side_v else 3 - int(side_u) - int(side_v) - int(diagonal)
		result.append(level / 3.0)
	return result


## Texture coordinates of an unrounded face point. Sides map the top of the
## block to v = 0, so the top of a side texture meets the top face.
static func _face_uv(face: int, p: Vector3) -> Vector2:
	match face:
		BlockFace.EAST:
			return Vector2(1.0 - p.z, 1.0 - p.y)
		BlockFace.WEST:
			return Vector2(p.z, 1.0 - p.y)
		BlockFace.SOUTH:
			return Vector2(p.x, 1.0 - p.y)
		BlockFace.NORTH:
			return Vector2(1.0 - p.x, 1.0 - p.y)
		BlockFace.TOP:
			return Vector2(p.x, p.z)
	return Vector2(p.x, 1.0 - p.z)


## Closes the open end of a rounded edge where it meets a solid neighbour that
## doesn't round the same edge (a concave corner in the outline).
func _add_end_caps(context: BlockMeshContext, surface: MeshSurfaceBuffer,
		exposed: Array[bool], layers: PackedInt32Array) -> void:
	for n_axis in 3:
		for a_axis in range(n_axis + 1, 3):
			var b_axis := 3 - n_axis - a_axis
			for n_positive in [true, false]:
				for a_positive in [true, false]:
					if not (exposed[BlockFace.from_axis(n_axis, n_positive)]
							and exposed[BlockFace.from_axis(a_axis, a_positive)]):
						continue
					for b_positive in [true, false]:
						var b_face := BlockFace.from_axis(b_axis, b_positive)
						if exposed[b_face]:
							continue  # The edge ends in a rounded corner instead.
						var across := BlockFace.DIRECTIONS[b_face]
						var n_dir := BlockFace.DIRECTIONS[BlockFace.from_axis(n_axis, n_positive)]
						var a_dir := BlockFace.DIRECTIONS[BlockFace.from_axis(a_axis, a_positive)]
						if not context.is_occluding(across + n_dir) and not context.is_occluding(across + a_dir):
							continue  # The neighbour continues the same rounded edge.
						_add_cap(context, surface, b_face, layers[b_face], Vector3(n_dir), Vector3(a_dir))


## A flat fan in the plane of [param b_face] between the sharp corner and the
## arc of the rounded edge between the faces along [param n_dir] and [param a_dir].
func _add_cap(context: BlockMeshContext, surface: MeshSurfaceBuffer, b_face: int, layer: int,
		n_dir: Vector3, a_dir: Vector3) -> void:
	var b_dir := Vector3(BlockFace.DIRECTIONS[b_face])
	var outward := -b_dir
	var center := Vector3.ONE * 0.5 + b_dir * 0.5   # Centre of the cap's plane.
	var corner := center + (n_dir + a_dir) * 0.5
	var arc_center := corner - (n_dir + a_dir) * radius
	var layer_uv := Vector2(layer, 0.0)
	var white := Color.WHITE

	var hub := surface.add_vertex(context.origin + corner, outward, white, _face_uv(b_face, corner), layer_uv, true)
	var steps := arc_segments * 2
	var previous := -1
	for k in steps + 1:
		var angle := k * PI * 0.5 / steps
		var point := arc_center + (n_dir * cos(angle) + a_dir * sin(angle)) * radius
		var index := surface.add_vertex(context.origin + point, outward, white, _face_uv(b_face, point), layer_uv, true)
		if previous >= 0:
			surface.add_triangle(hub, previous, index, outward)
		previous = index
