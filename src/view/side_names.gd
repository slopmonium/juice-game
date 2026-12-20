class_name SideNames
## Names a block's side as the player sees it from the camera: the side
## facing them is the Front, then Right, Back, Left, and Top and Bottom.


static func relative(face: Vector3i, camera_basis: Basis) -> String:
	if face.y != 0:
		return "Top" if face.y > 0 else "Bottom"
	var toward := Vector3(camera_basis.z.x, 0.0, camera_basis.z.z).normalized()
	var right := Vector3(camera_basis.x.x, 0.0, camera_basis.x.z).normalized()
	var side := Vector3(face)
	var front := side.dot(toward)
	var across := side.dot(right)
	if absf(front) >= absf(across):
		return "Front" if front > 0.0 else "Back"
	return "Right" if across > 0.0 else "Left"
