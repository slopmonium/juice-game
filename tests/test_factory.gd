extends RefCounted
## Tests for the factory: simulation clock, building rules, pipe shapes and
## the build tools end to end. Fluids are tested in test_fluids.gd. Run from
## run_tests.gd.

const CATALOG := preload("res://content/block_catalog.tres")
const MENU := preload("res://content/build_menu.tres")
const TERRAIN := preload("res://content/materials/terrain.tres")

var _check: Callable
var _tree: SceneTree


func run(check: Callable, tree: SceneTree) -> void:
	_check = check
	_tree = tree
	_test_clock()
	_test_building_rules()
	_test_tall_blocks()
	_test_build_line()
	_test_pipe_arms_follow_neighbours()
	await _test_tools_end_to_end()


func _item(block: StringName) -> BuildItem:
	for item in MENU.items:
		if item.block == block:
			return item
	return null


## A 12x1 strip of grass with a bush at x = 0; returns [world, fluids, builder].
func _setup() -> Array:
	var world := VoxelWorld.new(BlockRegistry.new(CATALOG))
	for x in 12:
		world.set_block_named(Vector3i(x, 0, 0), &"grass")
	world.set_block_named(Vector3i(0, 1, 0), &"berry_bush")
	return [world, FluidSystem.new(world), BlockBuilder.new(world)]


func _test_clock() -> void:
	var clock := SimulationClock.new()
	var ticks := [0]
	clock.ticked.connect(func(_t: int) -> void: ticks[0] += 1)
	clock._process(1.0 / 20.0 + 0.0001)
	_check.call(ticks[0] == 1, "1/20 s of real time is one tick")
	clock._process(0.25)
	_check.call(ticks[0] == 6, "a quarter second is five more ticks")
	clock._process(10.0)
	_check.call(ticks[0] == 6 + clock.max_ticks_per_frame, "a long stall catches up a limited number of ticks")
	clock.advance(3)
	_check.call(clock.tick == ticks[0] and ticks[0] == 9 + clock.max_ticks_per_frame, "advance runs ticks at once")
	clock.free()


func _test_building_rules() -> void:
	var s := _setup()
	var world: VoxelWorld = s[0]
	var builder: BlockBuilder = s[2]
	_check.call(not builder.can_build(_item(&"juicer"), Vector3i(3, 1, 0)), "a juicer needs a bush")
	_check.call(not builder.can_build(_item(&"juicer"), Vector3i(3, 0, 0)), "a juicer can't replace grass")
	_check.call(not builder.can_build(_item(&"tank"), Vector3i(0, 1, 0)), "a tank can't go where a bush is")
	_check.call(not builder.can_build(_item(&"pipe"), Vector3i(3, 0, 0)), "a pipe can't go inside the ground")
	_check.call(builder.can_build(_item(&"pipe"), Vector3i(3, 1, 0)), "a pipe can go on the grass")
	_check.call(not builder.can_remove(Vector3i(3, 0, 0)), "the island can't be removed")
	_check.call(not builder.can_remove(Vector3i(0, 1, 0)), "bushes can't be removed")
	builder.build(_item(&"juicer"), Vector3i(0, 1, 0))
	_check.call(world.get_block_type(Vector3i(0, 1, 0)).id == &"juicer", "building a juicer replaces the bush")
	builder.remove(Vector3i(0, 1, 0))
	_check.call(world.get_block_type(Vector3i(0, 1, 0)).id == &"berry_bush", "removing a juicer gives the bush back")
	var hit := VoxelRaycast.cast(world, Vector3(5.5, 5, 0.5), Vector3.DOWN, 10)
	_check.call(_item(&"pipe").placement.target_cell(hit) == Vector3i(5, 1, 0), "pipes go in front of the face pointed at")
	hit = VoxelRaycast.cast(world, Vector3(0.5, 5, 0.5), Vector3.DOWN, 10)
	_check.call(_item(&"juicer").placement.target_cell(hit) == Vector3i(0, 1, 0), "juicers go in the bush pointed at")


func _test_tall_blocks() -> void:
	var s := _setup()
	var world: VoxelWorld = s[0]
	var builder: BlockBuilder = s[2]
	var at := Vector3i(4, 1, 0)
	var item := _item(&"distillery")
	world.set_block_named(at + Vector3i(0, 1, 0), &"grass")
	_check.call(not builder.can_build(item, at), "a tall block needs all its cells free")
	world.set_block(at + Vector3i(0, 1, 0), BlockRegistry.AIR)
	_check.call(builder.build(item, at), "a distillery builds with room above it")
	var top := at + Vector3i.UP
	_check.call(world.get_block_type(top).id == Footprints.PART and Footprints.base_of(world, top) == at,
			"its upper cell holds a part that points to it")
	_check.call(Footprints.size_at(world, top) == Vector3i(1, 2, 1), "either cell knows the whole block's size")
	_check.call(builder.can_build(_item(&"tank"), top + Vector3i.UP) and not builder.can_build(_item(&"tank"), top),
			"you can build on top of it but not into it")
	var removed := []
	builder.removed.connect(func(cell: Vector3i) -> void: removed.append(cell))
	_check.call(builder.remove(top), "removing its upper cell removes it")
	_check.call(world.get_block(at) == BlockRegistry.AIR and world.get_block(top) == BlockRegistry.AIR
			and removed == [at], "both cells empty, and the removal names its base")


func _test_build_line() -> void:
	var line := BuildLine.cells(Vector3i(2, 1, 2), Vector3i(6, 1, 3), 1)
	_check.call(line == [Vector3i(2, 1, 2), Vector3i(3, 1, 2), Vector3i(4, 1, 2), Vector3i(5, 1, 2), Vector3i(6, 1, 2)],
			"a drag lays a line along its longer direction")
	line = BuildLine.cells(Vector3i(2, 1, 2), Vector3i(1, 1, -1), 1)
	_check.call(line == [Vector3i(2, 1, 2), Vector3i(2, 1, 1), Vector3i(2, 1, 0), Vector3i(2, 1, -1)], "lines go backwards too")
	line = BuildLine.cells(Vector3i(0, 1, 0), Vector3i(0, 4, 0), 0)
	_check.call(line.size() == 4 and line[3] == Vector3i(0, 4, 0), "lines on a side face can go up")
	_check.call(BuildLine.cells(Vector3i.ZERO, Vector3i(500, 0, 0), 1).size() == BuildLine.MAX_LENGTH, "lines have a maximum length")


func _test_pipe_arms_follow_neighbours() -> void:
	var s := _setup()
	var world: VoxelWorld = s[0]
	var builder: BlockBuilder = s[2]
	var mesher := ChunkMesher.new(world, BlockTextureArray.new(world.registry), RoundedCubeBuilder.new(), TERRAIN)
	var cell := Vector3i(5, 1, 0)
	builder.build(_item(&"pipe"), cell)
	var bounds := _machine_bounds_in(mesher.build(Vector3i.ZERO), cell)
	_check.call(bounds.size.x > 0.99 and bounds.size.z < 0.5, "a lone pipe runs straight along x")
	world.set_block_named(cell + Vector3i(0, 0, -1), &"tank")
	world.set_block_named(cell + Vector3i(1, 0, 0), &"tank")
	bounds = _machine_bounds_in(mesher.build(Vector3i.ZERO), cell)
	_check.call(bounds.position.z < 0.01 and bounds.end.x > 5.99, "a pipe reaches the tanks to its north and east")
	_check.call(bounds.position.x > 5.2 and bounds.end.z < 0.8, "a pipe has no arms where nothing connects")


## Bounds of the machine geometry that lies inside one cell.
func _machine_bounds_in(mesh: ArrayMesh, cell: Vector3i) -> AABB:
	var machine := preload("res://content/materials/machine.tres")
	var box := AABB(Vector3(cell), Vector3.ONE).grow(0.001)
	var bounds := AABB()
	var first := true
	for i in mesh.get_surface_count():
		if mesh.surface_get_material(i) != machine:
			continue
		for v: Vector3 in mesh.surface_get_arrays(i)[Mesh.ARRAY_VERTEX]:
			if not box.has_point(v):
				continue
			bounds = AABB(v, Vector3.ZERO) if first else bounds.expand(v)
			first = false
	return bounds


func _test_tools_end_to_end() -> void:
	var main: Node = load("res://scenes/main.tscn").instantiate()
	_tree.root.add_child(main)
	await _tree.process_frame
	var world: VoxelWorld = main.world
	var clock: SimulationClock = main.get_node("SimulationClock")
	clock.paused = true
	var pointer: WorldPointerController = main.get_node("PointerController")
	var toolbar: ToolTray = main.get_node("UI/Toolbar")
	var panel: BlockInfoPanel = main.get_node("UI/InfoPanel")
	var camera: Camera3D = main.get_node("CameraRig").camera
	var top := func(x: int, z: int) -> Vector2: return camera.unproject_position(Vector3(x + 0.5, 1.0, z + 0.5))
	var tap := func(at: Vector2) -> void:
		pointer._on_pressed(at)
		pointer._on_released(at)

	for label in ["Look", "Juicer", "Pipe", "Tank", "Remove"]:
		_check.call(toolbar.get_key(label) != null, "the tool tray has a %s key" % label)
	(toolbar.get_key("Pipe")).button_pressed = true
	pointer._on_pressed(top.call(2, 8))
	for x in range(3, 7):
		pointer._on_dragged(top.call(x, 8), Vector2(20, 0))
	pointer._on_released(top.call(6, 8))
	var pipes := 0
	for x in range(2, 7):
		pipes += int(world.get_block_type(Vector3i(x, 1, 8)).id == &"pipe")
	_check.call(pipes == 5, "dragging with the pipe tool lays a line of pipes (%d of 5)" % pipes)

	(toolbar.get_key("Tank")).button_pressed = true
	tap.call(top.call(7, 8))
	_check.call(world.get_block_type(Vector3i(7, 1, 8)).id == &"tank", "tapping with the tank tool builds a tank")

	(toolbar.get_key("Juicer")).button_pressed = true
	tap.call(camera.unproject_position(Vector3(11.5, 1.4, 3.5)))
	_check.call(world.get_block_type(Vector3i(11, 1, 3)).id == &"juicer", "tapping a bush with the juicer tool builds a juicer")

	(toolbar.get_key("Remove")).button_pressed = true
	tap.call(camera.unproject_position(Vector3(11.5, 0.6, 3.5)))
	_check.call(world.get_block_type(Vector3i(11, 1, 3)).id == &"berry_bush", "tapping a juicer with the remove tool gives the bush back")

	(toolbar.get_key("Look")).button_pressed = true
	tap.call(camera.unproject_position(Vector3(7.5, 1.5, 8.5)))
	await _tree.process_frame
	_check.call(panel.visible and panel.title.text == "Tank", "tapping a tank with the look tool shows its info")
	pointer._on_pressed(Vector2(5, 5))
	pointer._on_released(Vector2(5, 5))
	_check.call(not panel.visible, "tapping empty space hides the info")
	main.queue_free()
