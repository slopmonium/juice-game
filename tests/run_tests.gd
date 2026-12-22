extends SceneTree
## Headless tests. Run:
##     godot --headless --path . --script res://tests/run_tests.gd
## Exits with 1 if any check fails.

const CATALOG := preload("res://content/block_catalog.tres")
const TERRAIN := preload("res://content/materials/terrain.tres")

var _failures := 0
var _checks := 0


func _init() -> void:
	_test_registry()
	_test_world_storage()
	_test_single_cube_is_closed()
	_test_rounded_meshes_have_no_holes()
	_test_neighbouring_cubes_merge()
	_test_covered_grass_shows_dirt_sides()
	_test_berry_removal()
	_test_raycast()
	await _test_drag_on_empty_space_orbits()
	preload("res://tests/test_fluids.gd").new().run(_check)
	preload("res://tests/test_items.gd").new().run(_check)
	await preload("res://tests/test_factory.gd").new().run(_check, self)
	await preload("res://tests/test_presentation.gd").new().run(_check, self)
	print("%d checks, %d failed" % [_checks, _failures])
	if _failures == 0:
		print("ALL TESTS PASSED")
	quit(1 if _failures else 0)


func _check(condition: bool, message: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
		printerr("FAIL: " + message)


func _new_world() -> VoxelWorld:
	return VoxelWorld.new(BlockRegistry.new(CATALOG))


func _mesher(world: VoxelWorld) -> ChunkMesher:
	return ChunkMesher.new(world, BlockTextureArray.new(world.registry), RoundedCubeBuilder.new(0.16, 3), TERRAIN)


func _terrain_arrays(world: VoxelWorld, coord := Vector3i.ZERO) -> Array:
	var mesh := _mesher(world).build(coord)
	for i in mesh.get_surface_count():
		if mesh.surface_get_material(i) == TERRAIN:
			return mesh.surface_get_arrays(i)
	return []


# --- Tests -----------------------------------------------------------------

func _test_registry() -> void:
	var registry := BlockRegistry.new(CATALOG)
	_check(registry.id_of(&"grass") == 1, "grass gets id 1")
	_check(registry.id_of(&"berry_bush") == 2, "berry bush gets id 2")
	_check(registry.id_of(&"nope") == -1, "unknown names give -1")
	_check(registry.get_type(BlockRegistry.AIR) == null, "air has no type")
	_check(registry.is_occluding(1), "grass occludes")
	_check(not registry.is_occluding(2), "bushes don't occlude")
	_check(registry.get_type(2).appearance is ModelAppearance, "the bush is a custom model")


func _test_world_storage() -> void:
	var world := _new_world()
	var changes: Array[Vector3i] = []
	world.block_changed.connect(func(p: Vector3i) -> void: changes.append(p))
	for p in [Vector3i(0, 0, 0), Vector3i(-1, -1, -1), Vector3i(15, 16, -17), Vector3i(-33, 5, 40)]:
		world.set_block_named(p, &"grass")
		_check(world.get_block(p) == 1, "block stored at %s" % p)
	_check(world.get_block(Vector3i(1, 0, 0)) == BlockRegistry.AIR, "unset cells are air")
	_check(changes.size() == 4, "every placement is announced")
	world.set_block_named(Vector3i(2, 0, 2), &"berry_bush")
	_check(world.get_state(Vector3i(2, 0, 2)) is BerryBushState, "bushes get their own state")
	world.set_block(Vector3i(2, 0, 2), BlockRegistry.AIR)
	_check(world.get_state(Vector3i(2, 0, 2)) == null, "removing a block drops its state")


func _test_single_cube_is_closed() -> void:
	var world := _new_world()
	world.set_block_named(Vector3i(4, 4, 4), &"grass")
	var arrays := _terrain_arrays(world)
	_check(_open_edges(arrays).is_empty(), "a lone rounded cube is watertight")
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var center := Vector3(4.5, 4.5, 4.5)
	var corner_distance := 0.0
	for v in vertices:
		corner_distance = maxf(corner_distance, v.distance_to(center))
	_check(corner_distance < Vector3(0.5, 0.5, 0.5).length() - 0.03, "cube corners are rounded off")
	var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	var outward := true
	for i in vertices.size():
		outward = outward and normals[i].dot(vertices[i] - center) > 0.0
	_check(outward, "normals point outwards")
	_check(_triangles_face_outward(arrays, center), "triangles are wound to face outwards")


func _test_rounded_meshes_have_no_holes() -> void:
	# Steps, an L shape (concave outline corner), an overhang and a diagonal pair.
	var world := _new_world()
	for x in 6:
		for z in 6:
			if x < 3 or z < 3:
				world.set_block_named(Vector3i(x + 2, 2, z + 2), &"grass")
	world.set_block_named(Vector3i(3, 3, 3), &"grass")
	world.set_block_named(Vector3i(4, 3, 3), &"grass")
	world.set_block_named(Vector3i(4, 3, 4), &"grass")
	world.set_block_named(Vector3i(4, 4, 4), &"grass")
	world.set_block_named(Vector3i(5, 4, 4), &"grass")
	world.set_block_named(Vector3i(10, 2, 10), &"grass")
	world.set_block_named(Vector3i(11, 3, 11), &"grass")
	var open := _open_edges(_terrain_arrays(world))
	_check(open.is_empty(), "rounded terrain has no holes (%d open edges, e.g. %s)" % [open.size(), open.slice(0, 3)])


func _test_neighbouring_cubes_merge() -> void:
	var world := _new_world()
	for x in 3:
		world.set_block_named(Vector3i(x, 0, 0), &"grass")
	var arrays := _terrain_arrays(world)
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	# At the shared side x = 1 the top stays flat: no rounding between blocks.
	var flat := true
	for i in vertices.size():
		if is_equal_approx(vertices[i].x, 1.0) and vertices[i].y > 0.99 and vertices[i].z > 0.2 and vertices[i].z < 0.8:
			flat = flat and normals[i].dot(Vector3.UP) > 0.999
	_check(flat, "touching cubes join without a groove")
	var east_faces := 0
	for n in normals:
		if n.dot(Vector3.RIGHT) > 0.999:
			east_faces += 1
	_check(east_faces > 0, "the outer east face exists")
	_check(_open_edges(arrays).is_empty(), "a row of cubes is watertight")


func _test_covered_grass_shows_dirt_sides() -> void:
	var world := _new_world()
	var appearance: CubeAppearance = world.registry.get_type(1).appearance
	var textures := BlockTextureArray.new(world.registry)
	var side_layer := textures.layer_of(appearance.side)
	var dirt_layer := textures.layer_of(appearance.side_when_covered)
	_check(side_layer != dirt_layer, "grass sides and covered sides use different textures")
	world.set_block_named(Vector3i(0, 0, 0), &"grass")
	world.set_block_named(Vector3i(0, 1, 0), &"grass")
	var arrays := _terrain_arrays(world)
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	var layers: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV2]
	var lower_ok := true
	var upper_ok := true
	for i in vertices.size():
		if normals[i].dot(Vector3.RIGHT) > 0.999:
			if vertices[i].y < 0.9:
				lower_ok = lower_ok and int(layers[i].x) == dirt_layer
			elif vertices[i].y > 1.1:
				upper_ok = upper_ok and int(layers[i].x) == side_layer
	_check(lower_ok, "a covered grass block has dirt sides")
	_check(upper_ok, "the grass block on top keeps its grass sides")


func _test_berry_removal() -> void:
	var world := _new_world()
	var pos := Vector3i(1, 1, 1)
	world.set_block_named(Vector3i(1, 0, 1), &"grass")
	world.set_block_named(pos, &"berry_bush")
	var state := world.get_state(pos) as BerryBushState
	_check(state.get_berry_count() == 7, "a new bush has all its berries")

	var model: BerryBushModel = world.get_block_type(pos).appearance.model
	var before := _surface_vertices(_mesher(world).build(Vector3i.ZERO), model.berry_material)
	var announced := []
	world.block_changed.connect(func(p: Vector3i) -> void: announced.append(p))
	var slot := state.pick_berry()
	_check(slot >= 0 and state.get_berry_count() == 6, "picking removes one berry")
	_check(announced == [pos], "picking a berry announces the bush changed")
	var after := _surface_vertices(_mesher(world).build(Vector3i.ZERO), model.berry_material)
	_check(after.size() < before.size(), "the picked berry is no longer drawn")
	var kept := true
	for v in after:
		kept = kept and before.has(v)
	_check(kept, "the other berries stay where they were")

	while state.pick_berry() >= 0:
		pass
	_check(state.get_berry_count() == 0 and state.pick_berry() == -1, "an empty bush has nothing to pick")
	_check(not state.remove_berry(0), "removing a missing berry fails")
	var mesh := _mesher(world).build(Vector3i.ZERO)
	_check(_surface_vertices(mesh, model.berry_material).is_empty(), "a picked-clean bush shows no berries")
	_check(not _surface_vertices(mesh, model.leaf_material).is_empty(), "the leaves stay")
	state.regrow()
	_check(state.get_berry_count() == 7, "regrow puts every berry back")


func _test_raycast() -> void:
	var world := _new_world()
	for x in 4:
		for z in 4:
			world.set_block_named(Vector3i(x, 0, z), &"grass")
	world.set_block_named(Vector3i(2, 1, 2), &"berry_bush")
	var hit := VoxelRaycast.cast(world, Vector3(1.5, 10, 1.5), Vector3.DOWN, 100)
	_check(hit != null and hit.position == Vector3i(1, 0, 1) and hit.normal == Vector3i.UP, "ray from above hits the top face")
	hit = VoxelRaycast.cast(world, Vector3(2.5, 10, 2.5), Vector3.DOWN, 100)
	_check(hit != null and hit.position == Vector3i(2, 1, 2), "ray hits the bush standing on the grass")
	hit = VoxelRaycast.cast(world, Vector3(-5, 0.5, 0.5), Vector3.RIGHT, 100)
	_check(hit != null and hit.position == Vector3i(0, 0, 0) and hit.normal == Vector3i.LEFT, "ray from the side hits the side face")
	_check(VoxelRaycast.cast(world, Vector3(1.5, 10, 1.5), Vector3.UP, 100) == null, "ray into the sky misses")
	_check(VoxelRaycast.cast(world, Vector3(1.5, 10, 1.5), Vector3.DOWN, 5) == null, "max distance is respected")


func _test_drag_on_empty_space_orbits() -> void:
	var main: Node = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	var rig: OrbitCameraRig = main.get_node("CameraRig")
	var controller: WorldPointerController = main.get_node("PointerController")
	var camera := rig.camera
	var island_point := camera.unproject_position(rig.global_position)

	var pressed_blocks := []
	controller.block_pressed.connect(func(h: VoxelRaycast.Hit, _at: Vector2) -> void: pressed_blocks.append(h))
	var yaw := rig.yaw_degrees
	controller._on_pressed(island_point)
	controller._on_dragged(island_point, Vector2(40, 0))
	_check(is_equal_approx(rig.yaw_degrees, yaw), "dragging that starts on the island doesn't orbit")
	_check(pressed_blocks.size() == 1, "pressing the island reports the block")
	controller._on_released(island_point)

	controller._on_pressed(Vector2(5, 5))
	controller._on_dragged(Vector2(45, 25), Vector2(40, 20))
	controller._on_released(Vector2(45, 25))
	_check(not is_equal_approx(rig.yaw_degrees, yaw), "dragging empty space orbits")
	_check(pressed_blocks.size() == 1, "pressing empty space reports no block")

	rig.orbit(Vector2(0, 1000))
	_check(rig.pitch_degrees <= rig.max_pitch_degrees, "pitch is limited from above")
	rig.orbit(Vector2(0, -1000))
	_check(rig.pitch_degrees >= rig.min_pitch_degrees, "pitch is limited from below")
	rig.zoom(0.001)
	_check(rig.distance >= rig.min_distance, "zoom is limited")
	main.queue_free()


# --- Mesh helpers ------------------------------------------------------------

func _surface_vertices(mesh: ArrayMesh, material: Material) -> PackedVector3Array:
	if mesh:
		for i in mesh.get_surface_count():
			if mesh.surface_get_material(i) == material:
				return mesh.surface_get_arrays(i)[Mesh.ARRAY_VERTEX]
	return PackedVector3Array()


func _key(v: Vector3) -> Vector3i:
	return Vector3i((v * 10000.0).round())


## Edges used by one triangle only that no other edge covers (T-junctions,
## where a long edge meets several short ones, are not holes).
func _open_edges(arrays: Array) -> Array:
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	var counts := {}
	var segments := []
	for t in range(0, indices.size(), 3):
		for e in 3:
			var a := _key(vertices[indices[t + e]])
			var b := _key(vertices[indices[t + (e + 1) % 3]])
			if a == b:
				continue
			var edge := [a, b] if [a.x, a.y, a.z] < [b.x, b.y, b.z] else [b, a]
			counts[edge] = counts.get(edge, 0) + 1
			segments.append(edge)
	var open := []
	for edge in counts:
		if counts[edge] != 1:
			continue
		var middle := Vector3(edge[0] + edge[1]) * 0.5
		var covered := false
		for other in segments:
			if other == edge:
				continue
			var p := Vector3(other[0])
			var q := Vector3(other[1])
			var closest := Geometry3D.get_closest_point_to_segment(middle, p, q)
			if closest.distance_to(middle) < 2.0 and middle.distance_to(p) > 2.0 and middle.distance_to(q) > 2.0:
				covered = true
				break
		if not covered:
			open.append(Vector3(edge[0]) / 10000.0)
	return open


func _triangles_face_outward(arrays: Array, center: Vector3) -> bool:
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	for t in range(0, indices.size(), 3):
		var a := vertices[indices[t]]
		var b := vertices[indices[t + 1]]
		var c := vertices[indices[t + 2]]
		var cross := (b - a).cross(c - a)
		if cross.length() < 1e-9:
			continue
		# Godot's front faces are clockwise, so the cross product points inwards.
		if cross.dot((a + b + c) / 3.0 - center) > 0.0:
			return false
	return true
