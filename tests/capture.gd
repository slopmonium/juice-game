extends SceneTree
## Renders the main scene and saves screenshots (needs a display; use xvfb-run).
##     godot --path . --script res://tests/capture.gd -- <out dir> [yaw pitch distance]...
## Each view is "yaw,pitch,distance[,x,y,z]" (x,y,z = point to orbit, default island centre).

func _init() -> void:
	var args := OS.get_cmdline_user_args()
	var out_dir: String = args[0]
	var views: Array = args.slice(1)
	if views.is_empty():
		views = ["35,42,30"]
	var main: Node = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	var rig: OrbitCameraRig = main.get_node("CameraRig")
	var i := 0
	for view in views:
		var v: PackedFloat64Array = view.split_floats(",")
		rig.yaw_degrees = v[0]
		rig.pitch_degrees = v[1]
		rig.distance = v[2]
		if v.size() >= 6:
			rig.position = Vector3(v[3], v[4], v[5])
			rig.min_distance = 1.0
		rig._ready()
		for f in 20:
			await process_frame
		var image := root.get_viewport().get_texture().get_image()
		image.save_png(out_dir.path_join("view_%d.png" % i))
		i += 1
	quit(0)
