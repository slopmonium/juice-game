extends RefCounted
## Tests for items and coins: item hatches beside fluid ports, bottling,
## belts (direction, spacing, turning), docks shipping for coins, and paying
## for building. Run from run_tests.gd.

const CATALOG := preload("res://content/block_catalog.tres")
const MENU := preload("res://content/build_menu.tres")
const ITEMS := preload("res://content/item_catalog.tres")
const JUICE := preload("res://content/fluids/berry_juice.tres")
const WATER := preload("res://content/fluids/water.tres")
const JUICE_BOTTLE := preload("res://content/items/juice_bottle.tres")
const NORTH := Vector3i(0, 0, -1)
const SOUTH := Vector3i(0, 0, 1)
const EAST := Vector3i(1, 0, 0)
const WEST := Vector3i(-1, 0, 0)
## The bottler of [method _line]; its hatch faces south, onto the first belt.
const BOTTLER := Vector3i(2, 1, 1)

var _check: Callable


func run(check: Callable) -> void:
	_check = check
	_test_bottler_has_both_kinds_of_port()
	_test_pipes_ignore_item_hatches()
	_test_bottler_fills_bottles()
	_test_bottler_waits()
	_test_belts_carry_to_the_dock()
	_test_belts_keep_items_apart_and_wait()
	_test_belts_only_take_from_back_and_sides()
	_test_turning_a_belt()
	_test_belt_facing_when_built()
	_test_closed_hatch_keeps_bottles_in()
	_test_machine_to_machine_hatches()
	_test_removing_a_belt_loses_its_items()
	_test_buying_and_refunds()
	_test_island_starts_with_a_dock()
	_test_bottles_pay_more_when_distilled()


func _item(block: StringName) -> BuildItem:
	for item in MENU.items:
		if item.block == block:
			return item
	return null


## A 12x3 strip of grass; returns [world, fluids, items, builder].
func _setup() -> Array:
	var world := VoxelWorld.new(BlockRegistry.new(CATALOG))
	for z in 3:
		for x in 12:
			world.set_block_named(Vector3i(x, 0, z), &"grass")
	var fluids := FluidSystem.new(world)
	return [world, fluids, ItemSystem.new(world, fluids.get_vessel), BlockBuilder.new(world)]


## A bottler at BOTTLER holding [param juice_ml] of juice, a belt from the
## cell south of it running east for [param belts] cells, then a dock (if
## [param dock]). Returns [world, fluids, items, builder, dock cell].
func _line(juice_ml: int, belts: int, dock := true) -> Array:
	var s := _setup()
	var builder: BlockBuilder = s[3]
	builder.build(_item(&"bottler"), BOTTLER)
	for i in belts:
		builder.build(_item(&"belt"), BOTTLER + SOUTH + EAST * i, EAST)
	var end := BOTTLER + SOUTH + EAST * belts
	if dock:
		builder.build(_item(&"dock"), end)
	if juice_ml > 0:
		(s[1] as FluidSystem).get_vessel(BOTTLER).add(JUICE, juice_ml)
	s.append(end)
	return s


func _ticks(s: Array, count: int) -> void:
	for i in count:
		(s[1] as FluidSystem).tick()
		(s[2] as ItemSystem).tick()


func _on_belts(items: ItemSystem) -> int:
	var count := 0
	for lane in items.get_lanes():
		count += lane.items.size()
	return count


func _test_bottler_has_both_kinds_of_port() -> void:
	var s := _line(0, 0, false)
	var world: VoxelWorld = s[0]
	_check.call(Ports.ports(world, BOTTLER).size() == 4 and FluidPorts.ports(world, BOTTLER).size() == 2
			and ItemPorts.ports(world, BOTTLER).size() == 2, "a bottler has two fluid ports and two item hatches")
	_check.call(FluidPorts.setting_of(world, BOTTLER, WEST) == Ports.Role.IN
			and ItemPorts.setting_of(world, BOTTLER, SOUTH) == Ports.Role.OUT,
			"its fluid comes in from the west and bottles go out to the south")
	_check.call(FluidPorts.setting_of(world, BOTTLER, SOUTH) == Ports.Role.OFF
			and ItemPorts.setting_of(world, BOTTLER, WEST) == Ports.Role.OFF,
			"a hatch is no fluid port, and a collar no hatch")
	Ports.cycle(world, BOTTLER, SOUTH)
	_check.call(ItemPorts.setting_of(world, BOTTLER, SOUTH) == Ports.Role.OFF, "a hatch cycles Off, In, Out")
	var layout := Ports.layout_of(world.get_block_type(BOTTLER), SOUTH)
	_check.call(layout.get_kind_label() == "Items" and layout.get_setting_count() == 3,
			"a hatch's chip names what it moves")


func _test_pipes_ignore_item_hatches() -> void:
	var s := _line(0, 0, false)
	var builder: BlockBuilder = s[3]
	builder.build(_item(&"pipe"), BOTTLER + SOUTH)
	builder.build(_item(&"pipe"), BOTTLER + WEST)
	_check.call(not FluidConnections.connects(s[0], BOTTLER + SOUTH, NORTH), "a pipe doesn't join an item hatch")
	_check.call(FluidConnections.connects(s[0], BOTTLER + WEST, EAST), "a pipe joins the bottler's fluid port")


func _test_bottler_fills_bottles() -> void:
	var s := _line(1000, 0, false)
	var items: ItemSystem = s[2]
	_ticks(s, 9)
	var machine := items.get_machine(BOTTLER)
	_check.call(machine.outbox.is_empty() and machine.progress == 225 and machine.making == JUICE_BOTTLE,
			"a bottle fills 25 ml a tick")
	_ticks(s, 1)
	_check.call(machine.outbox == [JUICE_BOTTLE] and machine.progress == 0, "every 250 ml makes a Bottle of Berry Juice")
	_check.call((s[1] as FluidSystem).get_vessel(BOTTLER).amount_ml == 750, "the juice is used up")
	_check.call(items.is_working(BOTTLER), "a filling bottler is working")


func _test_bottler_waits() -> void:
	var s := _line(0, 0, false)
	var items: ItemSystem = s[2]
	var process := (s[0] as VoxelWorld).get_block_type(BOTTLER).items.process as BottleProcess
	_ticks(s, 1)
	var machine := items.get_machine(BOTTLER)
	_check.call(process.waiting_for(machine) == BottleProcess.Wait.FLUID and not items.is_working(BOTTLER),
			"an empty bottler waits for fluid")
	(s[1] as FluidSystem).get_vessel(BOTTLER).add(JUICE, 1000)
	_ticks(s, 30)
	_check.call(machine.outbox.size() == 2 and process.waiting_for(machine) == BottleProcess.Wait.FULL,
			"with nowhere for bottles to go it stops when two are waiting")
	var odd := FluidType.new()
	var other := _line(0, 0, false)
	(other[1] as FluidSystem).get_vessel(BOTTLER).add(odd, 500)
	_ticks(other, 1)
	_check.call(process.waiting_for((other[2] as ItemSystem).get_machine(BOTTLER)) == BottleProcess.Wait.NO_BOTTLE,
			"a fluid without a bottle waits")


func _test_belts_carry_to_the_dock() -> void:
	var s := _line(500, 3)
	var items: ItemSystem = s[2]
	var shipped: Array[ItemType] = []
	var places: Array[Vector3i] = []
	items.shipped.connect(func(item: ItemType, at: Vector3i) -> void:
		places.append(at)
		shipped.append(item))
	_ticks(s, 11)
	_check.call(_on_belts(items) == 1, "the first bottle goes out onto the belt")
	_ticks(s, 100)
	_check.call(shipped == [JUICE_BOTTLE, JUICE_BOTTLE], "both bottles ride the belts into the dock")
	_check.call(places == [s[4], s[4]], "the dock reports where it shipped them")
	var dock := items.get_machine(s[4])
	_check.call(dock.shipped_count == 2 and dock.shipped_value == 10, "the dock counts what it shipped")


func _test_belts_keep_items_apart_and_wait() -> void:
	var s := _line(5000, 1, false)
	var items: ItemSystem = s[2]
	_ticks(s, 200)
	var lane := items.get_lane(BOTTLER + SOUTH)
	_check.call(lane.items.size() == 3, "a blocked belt fills up, three bottles to a belt")
	_check.call(lane.items[0].progress == BeltLane.LENGTH, "the front one waits at the edge")
	var apart := true
	for i in range(1, lane.items.size()):
		apart = apart and lane.items[i - 1].progress - lane.items[i].progress >= BeltLane.GAP
	_check.call(apart, "bottles keep their distance")


func _test_belts_only_take_from_back_and_sides() -> void:
	var lane := BeltLane.new(Vector3i.ZERO, 1)
	lane.facing = EAST
	_check.call(lane.can_take_from(WEST) and lane.can_take_from(NORTH), "a belt takes from its back and sides")
	_check.call(not lane.can_take_from(EAST), "a belt never takes from its front")
	lane.take(BeltLane.Item.new(JUICE_BOTTLE), WEST, 0)
	_check.call(not lane.can_take_from(WEST), "a belt with a bottle at its back has no room")
	# Two belts facing each other pass nothing.
	var s := _setup()
	var builder: BlockBuilder = s[3]
	var items: ItemSystem = s[2]
	builder.build(_item(&"belt"), Vector3i(3, 1, 0), EAST)
	builder.build(_item(&"belt"), Vector3i(4, 1, 0), WEST)
	items.get_lane(Vector3i(3, 1, 0)).take(BeltLane.Item.new(JUICE_BOTTLE), WEST, 0)
	_ticks(s, 60)
	_check.call(items.get_lane(Vector3i(3, 1, 0)).items.size() == 1, "belts head to head stop the bottle")


func _test_turning_a_belt() -> void:
	var s := _line(0, 1, false)
	var world: VoxelWorld = s[0]
	var builder: BlockBuilder = s[3]
	var items: ItemSystem = s[2]
	var belt := BOTTLER + SOUTH
	items.get_lane(belt).take(BeltLane.Item.new(JUICE_BOTTLE), WEST, 0)
	_check.call(builder.can_turn(_item(&"belt"), belt) and not builder.can_turn(_item(&"pipe"), belt)
			and not builder.can_turn(_item(&"belt"), BOTTLER), "only the Belt tool turns belts")
	builder.turn(_item(&"belt"), belt)
	_check.call((world.get_state(belt) as FacingState).facing == SOUTH, "a belt turns a quarter turn clockwise")
	_check.call(items.get_lane(belt).facing == SOUTH and items.get_lane(belt).items.size() == 1,
			"a turned belt keeps its bottles and carries them the new way")
	for i in 3:
		builder.turn(_item(&"belt"), belt)
	_check.call((world.get_state(belt) as FacingState).facing == EAST, "four turns bring it back")


func _test_belt_facing_when_built() -> void:
	var s := _setup()
	var builder: BlockBuilder = s[3]
	builder.build(_item(&"belt"), Vector3i(1, 1, 0), WEST)
	builder.build(_item(&"belt"), Vector3i(2, 1, 0))
	_check.call((s[0].get_state(Vector3i(1, 1, 0)) as FacingState).facing == WEST, "a belt faces the way it was laid")
	_check.call((s[0].get_state(Vector3i(2, 1, 0)) as FacingState).facing == NORTH, "a belt laid without a way faces north")


func _test_closed_hatch_keeps_bottles_in() -> void:
	var s := _line(1000, 2)
	Ports.set_setting(s[0], BOTTLER, SOUTH, Ports.Role.OFF)
	_ticks(s, 60)
	_check.call(_on_belts(s[2]) == 0 and (s[2] as ItemSystem).get_machine(BOTTLER).outbox.size() == 2,
			"bottles never leave by a closed hatch")
	Ports.set_setting(s[0], BOTTLER, SOUTH, Ports.Role.IN)
	_ticks(s, 10)
	_check.call(_on_belts(s[2]) == 0, "nor by an In hatch")


func _test_machine_to_machine_hatches() -> void:
	var s := _line(500, 0)
	var shipped := [0]
	(s[2] as ItemSystem).shipped.connect(func(item: ItemType, _at: Vector3i) -> void: shipped[0] += item.value)
	_ticks(s, 30)
	_check.call(shipped[0] == 10, "a bottler's Out hatch against a dock's In hatch ships straight away")


func _test_removing_a_belt_loses_its_items() -> void:
	var s := _line(5000, 2, false)
	_ticks(s, 120)
	var before := _on_belts(s[2])
	(s[3] as BlockBuilder).build(_item(&"belt"), Vector3i(9, 1, 0), EAST)
	_check.call(_on_belts(s[2]) == before, "building elsewhere leaves bottles where they are")
	var world: VoxelWorld = s[0]
	var last := BOTTLER + SOUTH + EAST
	var on_last := (s[2] as ItemSystem).get_lane(last).items.size()
	world.set_block(last, BlockRegistry.AIR)
	_check.call(_on_belts(s[2]) == before - on_last and (s[2] as ItemSystem).get_lane(last) == null,
			"a removed belt's bottles go with it")


func _test_buying_and_refunds() -> void:
	var s := _setup()
	var world: VoxelWorld = s[0]
	var builder: BlockBuilder = s[3]
	var wallet := Wallet.new(60)
	var shop := Purchases.new(world, builder, wallet)
	var bottler := _item(&"bottler")
	var belt := _item(&"belt")
	_check.call(bottler.price == 50 and belt.price == 1 and _item(&"dock").price == 30
			and _item(&"juicer").price == 25 and _item(&"distillery").price == 120, "items have their prices")
	_check.call(shop.build(bottler, Vector3i(2, 1, 1)) and wallet.coins == 10, "building pays its price")
	_check.call(not shop.can_build(_item(&"tank"), Vector3i(5, 1, 1)) and not shop.build(_item(&"tank"), Vector3i(5, 1, 1)),
			"a block that costs more than the coins left can't be built")
	_check.call(world.get_block(Vector3i(5, 1, 1)) == BlockRegistry.AIR and wallet.coins == 10, "and nothing is paid")
	_check.call(shop.can_build(belt, Vector3i(5, 1, 1), 9) and not shop.can_build(belt, Vector3i(5, 1, 1), 10),
			"a line's later cells count what its earlier ones cost")
	_check.call(shop.refund_of(Vector3i(2, 1, 1)) == 50, "a block's refund is what was paid")
	_check.call(shop.remove(Vector3i(2, 1, 1)) and wallet.coins == 60, "removing gives back all it cost")
	world.set_block_named(Vector3i(7, 1, 1), &"dock")
	_check.call(shop.remove(Vector3i(7, 1, 1)) and wallet.coins == 60, "a block that was never bought gives nothing back")
	var changes: Array[int] = []
	wallet.changed.connect(func(delta: int) -> void: changes.append(delta))
	wallet.earn(5)
	wallet.spend(3)
	_check.call(changes == [5, -3] and not wallet.spend(100) and wallet.coins == 62, "the wallet reports every change")


func _test_island_starts_with_a_dock() -> void:
	var main_scene := load("res://scenes/main.tscn") as PackedScene
	var state := main_scene.get_state()
	var island: FloatingIslandGenerator = null
	for i in state.get_node_property_count(0):
		if state.get_node_property_name(0, i) == &"island":
			island = state.get_node_property_value(0, i)
	var world := VoxelWorld.new(BlockRegistry.new(CATALOG))
	island.generate(world)
	var docks := 0
	for cell in island.fixtures:
		if world.get_block_type(cell).id == &"dock" and world.get_block_type(cell + Vector3i.DOWN).id == &"grass":
			docks += 1
	_check.call(docks == 1, "the island starts with a dock standing on it")


func _test_bottles_pay_more_when_distilled() -> void:
	var values := {}
	for item in ITEMS.items:
		values[item.id] = item.value
		_check.call(item.fluid != null and item.model != null, "%s is a bottle with a look" % item.display_name)
	# 250 ml of juice splits into 25 ml of concentrate and 225 ml of water.
	var distilled: float = values[&"concentrate_bottle"] * 0.1 + values[&"water_bottle"] * 0.9
	_check.call(distilled > values[&"juice_bottle"], "distilling juice before bottling pays more")
