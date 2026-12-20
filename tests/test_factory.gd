extends RefCounted
## Tests for the factory: simulation clock, fluid networks, building rules
## and the build tools end to end. Run from run_tests.gd.

const CATALOG := preload("res://content/block_catalog.tres")
const MENU := preload("res://content/build_menu.tres")
const TERRAIN := preload("res://content/materials/terrain.tres")

var _check: Callable
var _tree: SceneTree


func run(check: Callable, tree: SceneTree) -> void:
	_check = check
	_tree = tree
	_test_clock()
	_test_juicer_alone_fills_its_buffer()
	_test_juicer_fills_tank_through_pipes()
	_test_two_juicers_add_up()
	_test_tank_holds_100_litres()
	_test_splitting_a_network_conserves_fluid()
	_test_building_rules()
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


func _test_juicer_alone_fills_its_buffer() -> void:
	var s := _setup()
	var world: VoxelWorld = s[0]
	var fluids: FluidSystem = s[1]
	var builder: BlockBuilder = s[2]
	_check.call(builder.build(_item(&"juicer"), Vector3i(0, 1, 0)), "a juicer goes on a bush")
	for i in 10:
		fluids.tick()
	_check.call(fluids.get_network(Vector3i(0, 1, 0)).amount_ml == 20, "a juicer makes 2 ml per tick")
	for i in 100:
		fluids.tick()
	var network := fluids.get_network(Vector3i(0, 1, 0))
	_check.call(network.amount_ml == 100 and network.capacity_ml == 100, "a lone juicer stops when its 100 ml buffer is full")
	var text := "\n".join(BlockDescriber.new(world, fluids).describe(Vector3i(0, 1, 0)).plain_lines())
	_check.call(text.contains("Makes 40 ml/s of Berry Juice") and text.contains("Waiting: the network is full"),
			"the juicer says it is full: " + text)


func _test_juicer_fills_tank_through_pipes() -> void:
	var s := _setup()
	var world: VoxelWorld = s[0]
	var fluids: FluidSystem = s[1]
	var builder: BlockBuilder = s[2]
	builder.build(_item(&"juicer"), Vector3i(0, 1, 0))
	for x in range(1, 4):
		builder.build(_item(&"pipe"), Vector3i(x, 1, 0))
	builder.build(_item(&"tank"), Vector3i(4, 1, 0))
	for i in 1000:
		fluids.tick()
	var network := fluids.get_network(Vector3i(4, 1, 0))
	_check.call(network == fluids.get_network(Vector3i(0, 1, 0)), "juicer, pipes and tank form one network")
	_check.call(network.amount_ml == 2000, "1000 ticks make 2 L (got %d ml)" % network.amount_ml)
	_check.call(network.fluid.id == &"berry_juice", "the network holds berry juice")
	var expected := 2000.0 * 100000.0 / (100000 + 300 + 100)
	_check.call(absf(fluids.get_block_amount_ml(Vector3i(4, 1, 0)) - expected) < 0.01, "the tank holds its share by capacity")
	var description := BlockDescriber.new(world, fluids).describe(Vector3i(4, 1, 0))
	var text := "\n".join(description.plain_lines())
	_check.call(text.contains("Berry Juice 1.99 L of 100 L"), "the tank shows its contents: " + text)
	_check.call(absf(description.gauge - 0.0199) < 0.0001 and description.gauge_color.is_equal_approx(Palette.JUICE),
			"the tank's gauge shows how full it is in the juice's colour")
	_check.call(text.contains("Network 2 L of 100.4 L in 5 blocks"), "the tank shows its network: " + text)


func _test_two_juicers_add_up() -> void:
	var s := _setup()
	var world: VoxelWorld = s[0]
	var fluids: FluidSystem = s[1]
	var builder: BlockBuilder = s[2]
	world.set_block_named(Vector3i(2, 1, 0), &"berry_bush")
	builder.build(_item(&"juicer"), Vector3i(0, 1, 0))
	builder.build(_item(&"juicer"), Vector3i(2, 1, 0))
	builder.build(_item(&"pipe"), Vector3i(1, 1, 0))
	builder.build(_item(&"tank"), Vector3i(3, 1, 0))
	for i in 20:
		fluids.tick()
	_check.call(fluids.get_network(Vector3i(3, 1, 0)).amount_ml == 80, "two juicers make 4 ml per tick")


func _test_tank_holds_100_litres() -> void:
	var s := _setup()
	var fluids: FluidSystem = s[1]
	var builder: BlockBuilder = s[2]
	builder.build(_item(&"tank"), Vector3i(5, 1, 0))
	_check.call(fluids.get_block_capacity_ml(Vector3i(5, 1, 0)) == 100000, "a tank holds 100 L")
	builder.build(_item(&"juicer"), Vector3i(0, 1, 0))
	for x in range(1, 5):
		builder.build(_item(&"pipe"), Vector3i(x, 1, 0))
	for i in 60000:
		fluids.tick()
	var network := fluids.get_network(Vector3i(5, 1, 0))
	_check.call(network.amount_ml == network.capacity_ml and network.capacity_ml == 100500, "the network fills up and stops at its capacity")
	_check.call(is_equal_approx(fluids.get_block_amount_ml(Vector3i(5, 1, 0)), 100000.0), "a full tank holds exactly 100 L")


func _test_splitting_a_network_conserves_fluid() -> void:
	var s := _setup()
	var fluids: FluidSystem = s[1]
	var builder: BlockBuilder = s[2]
	builder.build(_item(&"tank"), Vector3i(1, 1, 0))
	builder.build(_item(&"pipe"), Vector3i(2, 1, 0))
	builder.build(_item(&"tank"), Vector3i(3, 1, 0))
	builder.build(_item(&"juicer"), Vector3i(0, 1, 0))
	for i in 5000:
		fluids.tick()
	var before := fluids.get_network(Vector3i(1, 1, 0)).amount_ml
	var pipe_share := fluids.get_block_amount_ml(Vector3i(2, 1, 0))
	_check.call(builder.remove(Vector3i(2, 1, 0)), "pipes can be removed")
	var left := fluids.get_network(Vector3i(1, 1, 0))
	var right := fluids.get_network(Vector3i(3, 1, 0))
	_check.call(left != right, "removing the pipe splits the network")
	_check.call(absi(left.amount_ml + right.amount_ml - roundi(before - pipe_share)) <= 1,
			"each side keeps what it held; only the pipe's share is gone")
	_check.call(right.production_ml_per_tick == 0 and left.production_ml_per_tick == 2, "only the juicer's side keeps producing")
	builder.build(_item(&"pipe"), Vector3i(2, 1, 0))
	_check.call(absi(fluids.get_network(Vector3i(1, 1, 0)).amount_ml - (left.amount_ml + right.amount_ml)) <= 1,
			"reconnecting merges the pools")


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
