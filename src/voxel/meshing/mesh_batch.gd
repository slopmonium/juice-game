class_name MeshBatch
extends RefCounted
## Collects geometry grouped by material and builds one ArrayMesh from it.

var _surfaces: Dictionary[Material, MeshSurfaceBuffer] = {}


## The buffer for a material, created on first use.
func surface(material: Material) -> MeshSurfaceBuffer:
	var buffer: MeshSurfaceBuffer = _surfaces.get(material)
	if buffer == null:
		buffer = MeshSurfaceBuffer.new()
		_surfaces[material] = buffer
	return buffer


## How many vertices each surface holds now, for [method transform_since].
func mark() -> Dictionary[Material, int]:
	var counts: Dictionary[Material, int] = {}
	for material in _surfaces:
		counts[material] = _surfaces[material].get_vertex_count()
	return counts


## Moves every vertex added since [param since] by [param transform], applied
## around [param pivot] (so a model built in a cell can be scaled in place).
func transform_since(since: Dictionary[Material, int], transform: Transform3D, pivot: Vector3) -> void:
	var normal_basis := transform.basis.inverse().transposed()
	for material in _surfaces:
		var buffer := _surfaces[material]
		for i in range(since.get(material, 0), buffer.get_vertex_count()):
			buffer.vertices[i] = pivot + transform * (buffer.vertices[i] - pivot)
			buffer.normals[i] = (normal_basis * buffer.normals[i]).normalized()


## The finished mesh, or null if nothing was added.
func build_mesh() -> ArrayMesh:
	var mesh := ArrayMesh.new()
	for material in _surfaces:
		var buffer := _surfaces[material]
		if buffer.indices.is_empty():
			continue
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, buffer.to_arrays())
		mesh.surface_set_material(mesh.get_surface_count() - 1, material)
	return mesh if mesh.get_surface_count() > 0 else null
