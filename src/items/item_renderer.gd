class_name ItemRenderer
extends Node3D
## Draws the items riding belts. Each tick it works out where every item
## is; every frame it draws them part way from where they were at the last
## tick, so they glide smoothly whatever the frame rate. One multimesh per
## kind of item keeps it cheap.

var _items: ItemSystem
var _clock: SimulationClock
var _mesher: ChunkMesher
var _visibility: CellVisibility
## Each item's position at the previous tick and at the latest one.
var _from: Dictionary[BeltLane.Item, Vector3] = {}
var _to: Dictionary[BeltLane.Item, Vector3] = {}
var _drawers: Dictionary[ItemType, MultiMeshInstance3D] = {}


func setup(items: ItemSystem, clock: SimulationClock, mesher: ChunkMesher, visibility: CellVisibility = null) -> void:
	_items = items
	_clock = clock
	_mesher = mesher
	_visibility = visibility
	items.ticked.connect(_on_ticked)
	_on_ticked()


## Where [param item] is drawn now, or null if it isn't on a belt.
func get_drawn_position(item: BeltLane.Item) -> Variant:
	if not _to.has(item):
		return null
	return _from[item].lerp(_to[item], _clock.get_tick_fraction() if _clock else 1.0)


func _on_ticked() -> void:
	var from: Dictionary[BeltLane.Item, Vector3] = {}
	var to: Dictionary[BeltLane.Item, Vector3] = {}
	for lane in _items.get_lanes():
		for item in lane.items:
			var at := BeltPath.point(lane.position, item.entered_from, lane.facing, item.progress)
			to[item] = at
			from[item] = _to.get(item, at)
	_from = from
	_to = to


func _process(_delta: float) -> void:
	if _items == null:
		return
	var placed: Dictionary[ItemType, Array] = {}
	for item in _to:
		var at: Vector3 = get_drawn_position(item)
		if _visibility and _visibility.is_hidden(Vector3i(at.floor())):
			continue
		if not placed.has(item.type):
			placed[item.type] = []
		placed[item.type].append(at)
	for type in _drawers:
		if not placed.has(type):
			_drawers[type].multimesh.visible_instance_count = 0
	for type in placed:
		var points: Array = placed[type]
		var multimesh := _drawer(type).multimesh
		if multimesh.instance_count < points.size():
			multimesh.instance_count = points.size() * 2
		multimesh.visible_instance_count = points.size()
		for i in points.size():
			multimesh.set_instance_transform(i, Transform3D(Basis.IDENTITY, points[i]))


func _drawer(type: ItemType) -> MultiMeshInstance3D:
	if not _drawers.has(type):
		var multimesh := MultiMesh.new()
		multimesh.transform_format = MultiMesh.TRANSFORM_3D
		multimesh.mesh = _mesher.build_model(type.model, Vector3i.ZERO)
		multimesh.instance_count = 16
		multimesh.visible_instance_count = 0
		var node := MultiMeshInstance3D.new()
		node.multimesh = multimesh
		add_child(node)
		_drawers[type] = node
	return _drawers[type]
