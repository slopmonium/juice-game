extends RefCounted
## Tests for fluids: ports, directed flow through pipes, direct links between
## machines, fair sharing and conservation. Run from run_tests.gd.

const CATALOG := preload("res://content/block_catalog.tres")
const MENU := preload("res://content/build_menu.tres")
const JUICE := preload("res://content/fluids/berry_juice.tres")
const EAST := Vector3i(1, 0, 0)
const WEST := Vector3i(-1, 0, 0)

var _check: Callable


func run(check: Callable) -> void:
	_check = check
	_test_fair_shares()
	_test_port_defaults_and_cycling()
	_test_pipes_connect_only_to_ports()
	_test_juicer_alone_fills_itself()
	_test_juicer_fills_tank_through_pipes()
	_test_closing_a_port_stops_the_flow()
	_test_two_juicers_add_up()
	_test_direct_link_between_machines()
	_test_tank_passes_juice_on()
	_test_ports_limit_the_rate()
	_test_tank_holds_exactly_100_litres()
	_test_fluids_never_mix()
	_test_removing_a_pipe_conserves_the_rest()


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


func _ticks(fluids: FluidSystem, count: int) -> void:
	for i in count:
		fluids.tick()


## Everything the world holds, machines and pipes.
func _total(fluids: FluidSystem) -> int:
	var total := 0
	for position in fluids.get_positions():
		if fluids.get_vessel(position):
			total += fluids.get_vessel(position).amount_ml
	for network in fluids.get_networks():
		total += network.amount_ml
	return total


func _test_fair_shares() -> void:
	_check.call(FluidShare.split(9, [5, 5, 5]) == [3, 3, 3], "shares are equal")
	_check.call(FluidShare.split(10, [2, 10, 10]) == [2, 4, 4], "what one can't use goes to the others")
	_check.call(FluidShare.split(5, [10, 10]) == [3, 2], "odd millilitres go to the first taker")
	_check.call(FluidShare.split(50, [3, 4]) == [3, 4], "no one gets more than their limit")
	_check.call(FluidShare.split(7, []) == [], "nothing to share with")


func _test_port_defaults_and_cycling() -> void:
	var s := _setup()
	var world: VoxelWorld = s[0]
	var builder: BlockBuilder = s[2]
	builder.build(_item(&"juicer"), Vector3i(0, 1, 0))
	builder.build(_item(&"tank"), Vector3i(3, 1, 0))
	var juicer := Vector3i(0, 1, 0)
	var tank := Vector3i(3, 1, 0)
	_check.call(FluidPorts.faces(world, juicer).size() == 4, "a juicer has a port on each of its four sides")
	_check.call(FluidPorts.count(world, juicer, FluidPorts.Role.OUT) == 4, "a new juicer's ports are outs")
	_check.call(FluidPorts.faces(world, tank).size() == 5 and FluidPorts.count(world, tank, FluidPorts.Role.IN) == 5,
			"a new tank has five ins: its sides and top")
	_check.call(FluidPorts.role_at(world, tank, Vector3i.DOWN) == FluidPorts.Role.OFF, "a tank has no port underneath")
	_check.call(FluidPorts.cycle(world, tank, EAST) == FluidPorts.Role.OUT, "an in switches to out")
	_check.call(FluidPorts.cycle(world, tank, EAST) == FluidPorts.Role.OFF, "an out switches off")
	_check.call(FluidPorts.cycle(world, tank, EAST) == FluidPorts.Role.IN, "an off port switches to in")
	var changed := [0]
	world.block_changed.connect(func(at: Vector3i) -> void: changed[0] += int(at == tank))
	FluidPorts.set_role(world, tank, WEST, FluidPorts.Role.OUT)
	_check.call(changed[0] == 1, "switching a port re-draws the machine")
	_check.call(FluidPorts.faces(world, Vector3i(5, 0, 0)).is_empty(), "grass has no ports")


func _test_pipes_connect_only_to_ports() -> void:
	var s := _setup()
	var world: VoxelWorld = s[0]
	var builder: BlockBuilder = s[2]
	var tank := Vector3i(5, 1, 0)
	builder.build(_item(&"tank"), tank)
	builder.build(_item(&"pipe"), tank + WEST)
	builder.build(_item(&"pipe"), tank + Vector3i(-2, 0, 0))
	_check.call(FluidConnections.connects(world, tank + WEST, EAST), "a pipe joins a tank's in port")
	_check.call(FluidConnections.connects(world, tank + WEST, WEST), "pipes join each other")
	FluidPorts.set_role(world, tank, WEST, FluidPorts.Role.OFF)
	_check.call(not FluidConnections.connects(world, tank + WEST, EAST), "a pipe doesn't join a side that is off")
	world.set_block_named(Vector3i(5, 1, 1), &"tank")
	_check.call(not FluidConnections.connects(world, tank, Vector3i(0, 0, 1)), "two ins side by side don't connect")
	FluidPorts.set_role(world, tank, Vector3i(0, 0, 1), FluidPorts.Role.OUT)
	_check.call(FluidConnections.connects(world, tank, Vector3i(0, 0, 1)), "an out touching an in connects")


func _test_juicer_alone_fills_itself() -> void:
	var s := _setup()
	var fluids: FluidSystem = s[1]
	var builder: BlockBuilder = s[2]
	var juicer := Vector3i(0, 1, 0)
	_check.call(builder.build(_item(&"juicer"), juicer), "a juicer goes on a bush")
	_ticks(fluids, 10)
	_check.call(fluids.get_vessel(juicer).amount_ml == 20 and fluids.is_working(juicer), "a juicer makes 2 ml per tick into itself")
	_ticks(fluids, 100)
	_check.call(fluids.get_vessel(juicer).amount_ml == 100 and not fluids.is_working(juicer),
			"a juicer with nowhere to send its juice stops when its 100 ml are full")
	_check.call(fluids.get_network(juicer) == null, "a machine belongs to no network itself")


func _test_juicer_fills_tank_through_pipes() -> void:
	var s := _setup()
	var fluids: FluidSystem = s[1]
	var builder: BlockBuilder = s[2]
	builder.build(_item(&"juicer"), Vector3i(0, 1, 0))
	for x in range(1, 4):
		builder.build(_item(&"pipe"), Vector3i(x, 1, 0))
	var tank := Vector3i(4, 1, 0)
	builder.build(_item(&"tank"), tank)
	_ticks(fluids, 1000)
	var network := fluids.get_network(Vector3i(2, 1, 0))
	_check.call(network.sources.size() == 1 and network.sinks.size() == 1, "the pipes run from the juicer's out to the tank's in")
	_check.call(_total(fluids) == 2000, "1000 ticks make 2 L, all of it somewhere (got %d ml)" % _total(fluids))
	_check.call(fluids.get_vessel(tank).amount_ml == 1998 and network.amount_ml == 2,
			"juice reaches the tank a tick after it leaves the juicer (tank %d ml)" % fluids.get_vessel(tank).amount_ml)
	_check.call(fluids.get_block_fluid(tank) == JUICE, "the tank holds berry juice")
	_check.call(network.is_flowing() and fluids.is_working(Vector3i(0, 1, 0)), "the juice is flowing and the juicer working")


func _test_closing_a_port_stops_the_flow() -> void:
	var s := _setup()
	var world: VoxelWorld = s[0]
	var fluids: FluidSystem = s[1]
	var builder: BlockBuilder = s[2]
	builder.build(_item(&"juicer"), Vector3i(0, 1, 0))
	builder.build(_item(&"pipe"), Vector3i(1, 1, 0))
	builder.build(_item(&"tank"), Vector3i(2, 1, 0))
	FluidPorts.set_role(world, Vector3i(2, 1, 0), WEST, FluidPorts.Role.OFF)
	_ticks(fluids, 300)
	_check.call(fluids.get_vessel(Vector3i(2, 1, 0)).amount_ml == 0, "a tank whose side is off takes nothing")
	_check.call(fluids.get_vessel(Vector3i(0, 1, 0)).amount_ml == 100 and fluids.get_network(Vector3i(1, 1, 0)).amount_ml == 100,
			"the juicer and the pipe fill up and stop")
	FluidPorts.set_role(world, Vector3i(2, 1, 0), WEST, FluidPorts.Role.IN)
	_ticks(fluids, 2)
	_check.call(fluids.get_vessel(Vector3i(2, 1, 0)).amount_ml > 0, "opening the port lets the juice in")


func _test_two_juicers_add_up() -> void:
	var s := _setup()
	var world: VoxelWorld = s[0]
	var fluids: FluidSystem = s[1]
	var builder: BlockBuilder = s[2]
	world.set_block_named(Vector3i(2, 1, 0), &"berry_bush")
	builder.build(_item(&"juicer"), Vector3i(0, 1, 0))
	builder.build(_item(&"juicer"), Vector3i(2, 1, 0))
	builder.build(_item(&"pipe"), Vector3i(1, 1, 0))
	builder.build(_item(&"pipe"), Vector3i(1, 1, 1))
	world.set_block_named(Vector3i(1, 0, 1), &"grass")
	builder.build(_item(&"tank"), Vector3i(1, 1, 2))
	_ticks(fluids, 21)
	_check.call(fluids.get_vessel(Vector3i(1, 1, 2)).amount_ml == 80, "two juicers make 4 ml per tick (tank %d ml)"
			% fluids.get_vessel(Vector3i(1, 1, 2)).amount_ml)


func _test_direct_link_between_machines() -> void:
	var s := _setup()
	var fluids: FluidSystem = s[1]
	var builder: BlockBuilder = s[2]
	builder.build(_item(&"juicer"), Vector3i(0, 1, 0))
	builder.build(_item(&"tank"), Vector3i(1, 1, 0))
	_ticks(fluids, 100)
	_check.call(fluids.get_vessel(Vector3i(1, 1, 0)).amount_ml == 200 and fluids.get_vessel(Vector3i(0, 1, 0)).amount_ml == 0,
			"a juicer's out touching a tank's in fills it directly")


func _test_tank_passes_juice_on() -> void:
	var s := _setup()
	var world: VoxelWorld = s[0]
	var fluids: FluidSystem = s[1]
	var builder: BlockBuilder = s[2]
	builder.build(_item(&"juicer"), Vector3i(0, 1, 0))
	builder.build(_item(&"tank"), Vector3i(1, 1, 0))
	builder.build(_item(&"pipe"), Vector3i(2, 1, 0))
	builder.build(_item(&"tank"), Vector3i(3, 1, 0))
	FluidPorts.set_role(world, Vector3i(1, 1, 0), EAST, FluidPorts.Role.OUT)
	_ticks(fluids, 500)
	_check.call(fluids.get_vessel(Vector3i(3, 1, 0)).amount_ml > 900, "a tank with an out passes juice on to the next tank")
	_check.call(_total(fluids) == 1000, "nothing is lost on the way (%d ml)" % _total(fluids))


func _test_ports_limit_the_rate() -> void:
	var s := _setup()
	var world: VoxelWorld = s[0]
	var fluids: FluidSystem = s[1]
	var builder: BlockBuilder = s[2]
	builder.build(_item(&"tank"), Vector3i(1, 1, 0))
	builder.build(_item(&"pipe"), Vector3i(2, 1, 0))
	builder.build(_item(&"tank"), Vector3i(3, 1, 0))
	FluidPorts.set_role(world, Vector3i(1, 1, 0), EAST, FluidPorts.Role.OUT)
	fluids.get_vessel(Vector3i(1, 1, 0)).add(JUICE, 10000)
	_ticks(fluids, 3)
	_check.call(fluids.get_vessel(Vector3i(3, 1, 0)).amount_ml == 100,
			"a port moves at most 50 ml a tick (got %d ml in 2 ticks of delivery)" % fluids.get_vessel(Vector3i(3, 1, 0)).amount_ml)


func _test_tank_holds_exactly_100_litres() -> void:
	var s := _setup()
	var fluids: FluidSystem = s[1]
	var builder: BlockBuilder = s[2]
	var tank := Vector3i(1, 1, 0)
	builder.build(_item(&"juicer"), Vector3i(0, 1, 0))
	builder.build(_item(&"tank"), tank)
	_check.call(fluids.get_block_capacity_ml(tank) == 100000, "a tank holds 100 L")
	fluids.get_vessel(tank).add(JUICE, 99990)
	_ticks(fluids, 20)
	_check.call(fluids.get_vessel(tank).amount_ml == 100000, "a full tank holds exactly 100 L")
	_check.call(fluids.get_vessel(Vector3i(0, 1, 0)).amount_ml > 0, "the juicer keeps what the tank can't take")


func _test_fluids_never_mix() -> void:
	var s := _setup()
	var fluids: FluidSystem = s[1]
	var builder: BlockBuilder = s[2]
	var water := FluidType.new()
	water.id = &"water"
	builder.build(_item(&"juicer"), Vector3i(0, 1, 0))
	builder.build(_item(&"tank"), Vector3i(1, 1, 0))
	fluids.get_vessel(Vector3i(1, 1, 0)).add(water, 500)
	_ticks(fluids, 50)
	_check.call(fluids.get_block_fluid(Vector3i(1, 1, 0)) == water and fluids.get_vessel(Vector3i(1, 1, 0)).amount_ml == 500,
			"a tank of water takes no juice")


func _test_removing_a_pipe_conserves_the_rest() -> void:
	var s := _setup()
	var fluids: FluidSystem = s[1]
	var builder: BlockBuilder = s[2]
	builder.build(_item(&"juicer"), Vector3i(0, 1, 0))
	builder.build(_item(&"pipe"), Vector3i(1, 1, 0))
	builder.build(_item(&"pipe"), Vector3i(2, 1, 0))
	builder.build(_item(&"tank"), Vector3i(3, 1, 0))
	_ticks(fluids, 400)
	var in_tank := fluids.get_vessel(Vector3i(3, 1, 0)).amount_ml
	var before := _total(fluids)
	var pipe_share := roundi(fluids.get_block_amount_ml(Vector3i(2, 1, 0)))
	_check.call(builder.remove(Vector3i(2, 1, 0)), "pipes can be removed")
	_check.call(fluids.get_vessel(Vector3i(3, 1, 0)).amount_ml == in_tank, "the tank keeps all it held")
	_check.call(absi(_total(fluids) - (before - pipe_share)) <= 1, "only the removed pipe's share is gone")
