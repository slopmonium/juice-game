class_name Facings
## Level directions for blocks that run one way.


## The side direction (x or z) closest to where [param camera] looks.
static func away_from(camera: Camera3D) -> Vector3i:
	var forward := -camera.global_basis.z
	if absf(forward.x) > absf(forward.z):
		return Vector3i(1 if forward.x > 0.0 else -1, 0, 0)
	return Vector3i(0, 0, -1 if forward.z < 0.0 else 1)
