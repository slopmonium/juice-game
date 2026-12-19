class_name MeshSurfaceBuffer
extends RefCounted
## Vertex and index arrays for one mesh surface (one material), filled in by
## builders and turned into an ArrayMesh surface by [MeshBatch].

var vertices := PackedVector3Array()
var normals := PackedVector3Array()
var colors := PackedColorArray()
var uvs := PackedVector2Array()
var uv2s := PackedVector2Array()
var indices := PackedInt32Array()


func get_vertex_count() -> int:
	return vertices.size()


## Adds a vertex and returns its index. UVs are optional; a surface must use
## them for all of its vertices or none.
func add_vertex(position: Vector3, normal: Vector3, color := Color.WHITE,
		uv := Vector2.ZERO, uv2 := Vector2.ZERO, with_uvs := false) -> int:
	vertices.append(position)
	normals.append(normal)
	colors.append(color)
	if with_uvs:
		uvs.append(uv)
		uv2s.append(uv2)
	return vertices.size() - 1


## Adds a triangle whose front side faces [param outward], whatever order the
## indices are given in.
func add_triangle(a: int, b: int, c: int, outward: Vector3) -> void:
	var cross := (vertices[b] - vertices[a]).cross(vertices[c] - vertices[a])
	# Godot draws clockwise triangles as front faces.
	if cross.dot(outward) > 0.0:
		indices.append_array([a, c, b])
	else:
		indices.append_array([a, b, c])


func to_arrays() -> Array:
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_COLOR] = colors
	if uvs.size() == vertices.size():
		arrays[Mesh.ARRAY_TEX_UV] = uvs
		arrays[Mesh.ARRAY_TEX_UV2] = uv2s
	arrays[Mesh.ARRAY_INDEX] = indices
	return arrays
