extends RefCounted
## Tests for how the game shows things: the info card's words, juice flow,
## hidden cells, gliding blocks and parts, and the tool tray.

const CATALOG := preload("res://content/block_catalog.tres")
const MENU := preload("res://content/build_menu.tres")
const TERRAIN := preload("res://content/materials/terrain.tres")

var _check: Callable
var _tree: SceneTree


func run(check: Callable, tree: SceneTree) -> void:
	_check = check
	_tree = tree
	_test_volumes()
	_test_descriptions()
	_test_distillery_menu()
	_test_port_editing()
	_test_side_names()
	_test_flow_runs_away_from_juicers()
	_test_pipe_arms()
	_test_cell_visibility()
	await _test_scene_motion()
	await _test_reduced_motion()


func _item(block: StringName) -> BuildItem:
	for item in MENU.items:
		if item.block == block:
			return item
	return null


## A strip of grass with a bush at x = 0; returns [world, fluids, builder].
func _setup() -> Array:
	var world := VoxelWorld.new(BlockRegistry.new(CATALOG))
	for x in 12:
		world.set_block_named(Vector3i(x, 0, 0), &"grass")
	world.set_block_named(Vector3i(0, 1, 0), &"berry_bush")
	return [world, FluidSystem.new(world), BlockBuilder.new(world)]


func _test_volumes() -> void:
	var f := VolumeFormat.text
	_check.call(f.call(750.0) == "750 ml" and f.call(47780.0) == "47.78 L" and f.call(200900.0) == "200.9 L"
			and f.call(100000.0) == "100 L", "volumes use ml under a litre and at most two decimals")


func _test_descriptions() -> void:
	var s := _setup()
	var world: VoxelWorld = s[0]
	var fluids: FluidSystem = s[1]
	var builder: BlockBuilder = s[2]
	builder.build(_item(&"juicer"), Vector3i(0, 1, 0))
	builder.build(_item(&"pipe"), Vector3i(1, 1, 0))
	builder.build(_item(&"tank"), Vector3i(3, 1, 0))
	var describer := BlockDescriber.standard(world, fluids)
	var tank := describer.describe(Vector3i(3, 1, 0))
	_check.call(tank.title == "Tank" and tank.plain_lines()[0] == "Empty, holds 100 L" and tank.gauges[0].fraction == 0.0 and tank.gauges[0].after_line == 1,
			"an empty tank's menu says how much it holds, with a gauge")
	_check.call(tank.lines[0][1] == "100 L", "amounts are the emphasized parts of a line")
	_check.call(tank.port_summary == "5 in · 0 out" and tank.has_ports,
			"a tank's menu sums up its ports and offers to set them")
	_check.call(describer.describe(Vector3i(3, 0, 0)).lines.is_empty()
			and not describer.describe(Vector3i(3, 0, 0)).has_ports, "grass has a name and nothing else")
	_check.call(describer.describe(Vector3i(3, 5, 0)) == null, "air has nothing to say")
	for i in 5:
		fluids.tick()
	var juicer := describer.describe(Vector3i(0, 1, 0)).plain_lines()
	_check.call(juicer[0] == "Makes 40 ml/s of Berry Juice" and juicer[1] == "Working"
			and juicer[2].ends_with("100 ml") and describer.describe(Vector3i(0, 1, 0)).port_summary == "0 in · 4 out",
			"a juicer's menu shows its rate, whether it is working, its contents and its ports: %s" % [juicer])
	var pipe := describer.describe(Vector3i(1, 1, 0))
	_check.call(pipe.plain_lines()[1].ends_with(" in 1 pipe, holds 100 ml") and not pipe.has_ports
			and pipe.gauges.size() == 1, "a pipe's menu shows what its run carries, and has no ports: %s" % [pipe.plain_lines()])
	for face in FluidPorts.ports(world, Vector3i(0, 1, 0)):
		FluidPorts.set_setting(world, Vector3i(0, 1, 0), face, FluidPorts.Role.OFF)
	for i in 60:
		fluids.tick()
	_check.call(describer.describe(Vector3i(0, 1, 0)).plain_lines()[1] == "Waiting: no side is set to Out",
			"a full juicer with no outputs says why it waits")


func _test_distillery_menu() -> void:
	var s := _setup()
	var world: VoxelWorld = s[0]
	var fluids: FluidSystem = s[1]
	var builder: BlockBuilder = s[2]
	var at := Vector3i(6, 1, 0)
	builder.build(_item(&"distillery"), at)
	var describer := BlockDescriber.standard(world, fluids)
	fluids.get_machine(at).input.add(preload("res://content/fluids/berry_juice.tres"), 500)
	fluids.tick()
	var menu := describer.describe(at + Vector3i.UP)
	var lines := menu.plain_lines()
	_check.call(menu.title == "Distillery" and lines[0] == "Splits up to 200 ml/s of Berry Juice"
			and lines[1] == "into 20 ml/s of Berry Concentrate and 180 ml/s of Water" and lines[2] == "Working",
			"a distillery's menu says what it splits into, and that it works: %s" % [lines])
	_check.call(menu.lines[1][1] == "20 ml/s" and menu.lines[1][3] == "180 ml/s", "both rates are emphasized")
	_check.call(lines.slice(3) == PackedStringArray(["Berry Juice 490 ml of 1 L", "Berry Concentrate 1 ml of 1 L",
			"Water 9 ml of 1 L"]) and menu.gauges.size() == 3 and menu.gauges[2].after_line == 6,
			"it shows each thing it holds with its own gauge: %s" % [lines.slice(3)])
	_check.call(menu.port_summary == "1 in · 2 out"
			and menu.port_settings == PackedStringArray(["Off", "In", "Concentrate", "Water"]),
			"its ports row and ports mode name the products")
	fluids.get_machine(at).input.remove(490)
	fluids.tick()
	fluids.tick()
	_check.call(describer.describe(at).plain_lines()[2] == "Waiting for Berry Juice", "an empty distillery says what it waits for")


func _test_port_editing() -> void:
	var selection := BlockSelection.new()
	var editing := PortEditing.new(selection)
	editing.open()
	_check.call(not editing.active, "ports mode needs a selected machine")
	selection.select(Vector3i(2, 1, 0))
	editing.open()
	_check.call(editing.active and editing.get_cell() == Vector3i(2, 1, 0), "the Ports button opens ports mode")
	selection.select(Vector3i(3, 1, 0))
	_check.call(not editing.active, "choosing another block goes back to its menu")
	editing.open()
	selection.clear()
	_check.call(not editing.active, "clearing the selection closes ports mode")


func _test_side_names() -> void:
	# A camera south of the block (looking north, -z) sees its +z side as the front.
	var looking_north := Basis.IDENTITY
	var names := [Vector3i(0, 0, 1), Vector3i(1, 0, 0), Vector3i(0, 0, -1), Vector3i(-1, 0, 0), Vector3i(0, 1, 0)].map(
			func(face: Vector3i) -> String: return SideNames.relative(face, looking_north))
	_check.call(names == ["Front", "Right", "Back", "Left", "Top"], "sides are named from the camera: %s" % [names])
	var turned := Basis(Vector3.UP, PI * 0.5)
	_check.call(SideNames.relative(Vector3i(1, 0, 0), turned) == "Front", "turning the camera renames the sides")


func _test_flow_runs_away_from_juicers() -> void:
	var s := _setup()
	var world: VoxelWorld = s[0]
	var fluids: FluidSystem = s[1]
	var builder: BlockBuilder = s[2]
	builder.build(_item(&"juicer"), Vector3i(0, 1, 0))
	for x in range(1, 4):
		builder.build(_item(&"pipe"), Vector3i(x, 1, 0))
	builder.build(_item(&"tank"), Vector3i(4, 1, 0))
	_check.call(FluidFlow.distances(world, fluids).is_empty(), "nothing flows before the first tick")
	for i in 3:
		fluids.tick()
	var distances := FluidFlow.distances(world, fluids)
	_check.call(distances.get(Vector3i(1, 1, 0)) == 0 and distances.get(Vector3i(3, 1, 0)) == 2
			and not distances.has(Vector3i(4, 1, 0)), "flow distances grow along the pipes away from the juicer's out")
	builder.build(_item(&"pipe"), Vector3i(7, 1, 0))
	fluids.tick()
	_check.call(not FluidFlow.distances(world, fluids).has(Vector3i(7, 1, 0)), "nothing flows in pipes no out feeds")
	builder.remove(Vector3i(4, 1, 0))
	for i in 400:
		fluids.tick()
	_check.call(not fluids.is_working(Vector3i(0, 1, 0)) and FluidFlow.distances(world, fluids).is_empty(),
			"nothing flows once the pipes and juicer are full")


func _test_pipe_arms() -> void:
	var s := _setup()
	var world: VoxelWorld = s[0]
	var builder: BlockBuilder = s[2]
	builder.build(_item(&"pipe"), Vector3i(5, 1, 0))
	_check.call(FluidConnections.arms(world, Vector3i(5, 1, 0)) == [Vector3i.RIGHT, Vector3i.LEFT],
			"a lone pipe runs along x")
	builder.build(_item(&"tank"), Vector3i(6, 1, 0))
	builder.build(_item(&"pipe"), Vector3i(6, 2, 0))
	_check.call(FluidConnections.arms(world, Vector3i(6, 2, 0)) == [Vector3i.DOWN, Vector3i.UP],
			"a pipe with one neighbour runs straight through towards it")
	builder.build(_item(&"tank"), Vector3i(4, 2, 0))
	_check.call(not FluidConnections.arms(world, Vector3i(5, 1, 0)).has(Vector3i.UP),
			"a pipe doesn't reach up into a tank's bottom, which has no port")


func _test_cell_visibility() -> void:
	var visibility := CellVisibility.new()
	var cell := Vector3i(1, 2, 3)
	visibility.hide(cell)
	visibility.hide(cell)
	visibility.reveal(cell)
	_check.call(visibility.is_hidden(cell), "hiding nests")
	visibility.reveal(cell)
	_check.call(not visibility.is_hidden(cell), "a cell shows again after every hide is revealed")
	var s := _setup()
	var world: VoxelWorld = s[0]
	var mesher := ChunkMesher.new(world, BlockTextureArray.new(world.registry), RoundedCubeBuilder.new(), TERRAIN)
	mesher.visibility = visibility
	var full := _vertices(mesher.build(Vector3i.ZERO))
	visibility.hide(Vector3i(0, 1, 0))
	_check.call(_vertices(mesher.build(Vector3i.ZERO)) < full, "the world mesh leaves hidden cells out")
	_check.call(_vertices(mesher.build_cell(Vector3i(0, 1, 0))) > 0, "a hidden cell can still be meshed on its own")


func _vertices(mesh: ArrayMesh) -> int:
	var count := 0
	for i in mesh.get_surface_count():
		count += mesh.surface_get_array_len(i)
	return count


func _test_scene_motion() -> void:
	var main: Node = load("res://scenes/main.tscn").instantiate()
	main.motion.reduced = false
	_tree.root.add_child(main)
	await _tree.process_frame
	var world: VoxelWorld = main.world
	var builder: BlockBuilder = main.get_node("ToolController").context.builder
	var transitions: BlockTransitions = main.get_node("Transitions")
	var machines: MachineAnimator = main.get_node("Machines")
	var renderer: VoxelWorldRenderer = main.get_node("World")
	var visibility: CellVisibility = renderer.mesher.visibility

	builder.build(_item(&"juicer"), Vector3i(3, 1, 4))
	_check.call(visibility.is_hidden(Vector3i(3, 1, 4)) and transitions.is_busy(),
			"a new block is hidden from the world while it glides in")
	await _tree.create_timer(0.6).timeout
	_check.call(not visibility.is_hidden(Vector3i(3, 1, 4)) and not transitions.is_busy(),
			"a block joins the world once it has glided into place")
	_check.call(machines.get_stroke(Vector3i(3, 1, 4)) > 0.0, "a working juicer's press moves")

	builder.remove(Vector3i(3, 1, 4))
	_check.call(transitions.is_busy() and not visibility.is_hidden(Vector3i(3, 1, 4)),
			"a removed block glides away while the bush comes back at once")
	await _tree.create_timer(0.5).timeout
	_check.call(not transitions.is_busy(), "a removed block's glide ends")

	builder.build(_item(&"juicer"), Vector3i(4, 1, 5))
	main.get_node("SimulationClock").advance(60)
	await _tree.create_timer(2.0).timeout
	_check.call(machines.get_stroke(Vector3i(4, 1, 5)) == 0.0, "a full juicer finishes its stroke and rests")

	var tray: ToolTray = main.get_node("UI/Toolbar")
	tray.get_key("Remove").button_pressed = true
	await _tree.create_timer(0.8).timeout
	var key_center := tray.get_key("Remove").get_global_rect().get_center().x
	var rail := tray.get_rail()
	_check.call(absf(rail.get_global_rect().position.x + rail.get_carriage_x() - key_center) < 1.0,
			"the tray's carriage glides under the selected tool")

	var highlighter: CellHighlighter = main.get_node("Highlighter")
	highlighter.show_cell(Vector3i(1, 1, 1), CellHighlighter.Style.VALID)
	highlighter.show_cell(Vector3i(5, 1, 1), CellHighlighter.Style.VALID)
	await _tree.process_frame  # Emitted just before _process runs.
	await _tree.process_frame
	var box := highlighter.get_child(0) as Node3D
	_check.call(box.position.x > 1.5 and box.position.x < 5.5, "the preview box glides between cells")
	main.queue_free()
	await _tree.process_frame


func _test_reduced_motion() -> void:
	var main: Node = load("res://scenes/main.tscn").instantiate()
	main.motion.reduced = true
	_tree.root.add_child(main)
	await _tree.process_frame
	var builder: BlockBuilder = main.get_node("ToolController").context.builder
	var transitions: BlockTransitions = main.get_node("Transitions")
	var visibility: CellVisibility = (main.get_node("World") as VoxelWorldRenderer).mesher.visibility
	builder.build(_item(&"juicer"), Vector3i(3, 1, 4))
	_check.call(not transitions.is_busy() and not visibility.is_hidden(Vector3i(3, 1, 4)),
			"with reduced motion a block simply appears")
	await _tree.create_timer(0.3).timeout
	_check.call((main.get_node("Machines") as MachineAnimator).get_stroke(Vector3i(3, 1, 4)) == 0.0,
			"with reduced motion presses stay still")
	var highlighter: CellHighlighter = main.get_node("Highlighter")
	highlighter.show_cell(Vector3i(1, 1, 1), CellHighlighter.Style.VALID)
	highlighter.show_cell(Vector3i(5, 1, 1), CellHighlighter.Style.VALID)
	await _tree.process_frame  # Emitted just before _process runs.
	await _tree.process_frame
	_check.call(is_equal_approx((highlighter.get_child(0) as Node3D).position.x, 5.5),
			"with reduced motion the preview box jumps")
	main.queue_free()
	await _tree.process_frame
