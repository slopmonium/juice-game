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
