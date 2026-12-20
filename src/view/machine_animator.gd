class_name MachineAnimator
extends Node3D
## Runs the moving parts of blocks (a juicer's press): each slides smoothly
## along its track while its block works, finishes its stroke when the block
## stops, and rests at the top.

var _world: VoxelWorld
var _mesher: ChunkMesher
var _visibility: CellVisibility
var _motion: MotionSettings
var _is_working: Callable
var _parts: Dictionary[Vector3i, MeshInstance3D] = {}
var _phase: Dictionary[Vector3i, float] = {}
var _meshes: Dictionary[BlockType, Mesh] = {}


## [param is_working] answers whether the block at a cell is working now.
func setup(world: VoxelWorld, mesher: ChunkMesher, visibility: CellVisibility, motion: MotionSettings,
		is_working: Callable) -> void:
	_world = world
	_mesher = mesher
	_visibility = visibility
	_motion = motion
	_is_working = is_working
	world.block_changed.connect(_sync)
	for coord in world.get_chunk_coords():
		var base := coord * ChunkData.SIZE
		for y in ChunkData.SIZE:
			for z in ChunkData.SIZE:
				for x in ChunkData.SIZE:
					_sync(base + Vector3i(x, y, z))


## How far through its stroke the part at [param cell] is (0 = at rest).
func get_stroke(cell: Vector3i) -> float:
	return _stroke(_phase.get(cell, 0.0))


func _sync(cell: Vector3i) -> void:
	var type := _world.get_block_type(cell)
	var wanted := type != null and type.moving_part != null and type.moving_part.model != null
	if _parts.has(cell) and (not wanted or _parts[cell].get_meta(&"type") != type):
		_parts[cell].queue_free()
		_parts.erase(cell)
		_phase.erase(cell)
	if wanted and not _parts.has(cell):
		var node := MeshInstance3D.new()
		node.mesh = _mesh_for(type, cell)
		node.set_meta(&"type", type)
		node.position = Vector3(cell)
		add_child(node)
		_parts[cell] = node
		_phase[cell] = 0.0


func _mesh_for(type: BlockType, cell: Vector3i) -> Mesh:
	if not _meshes.has(type):
		_meshes[type] = _mesher.build_model(type.moving_part.model, cell)
	return _meshes[type]


func _process(delta: float) -> void:
	for cell in _parts:
		var node := _parts[cell]
		var part: MovingPart = (node.get_meta(&"type") as BlockType).moving_part
		var phase := _phase[cell]
		var working: bool = not _motion.reduced and _is_working.call(cell)
		if working or not is_zero_approx(fposmod(phase, 1.0)):
			var next := phase + delta / maxf(part.period, 0.01)
			if not working and floorf(next) > floorf(phase):
				next = floorf(next)  # Finished the stroke: rest at the top.
			phase = next
		if _motion.reduced:
			phase = 0.0
		_phase[cell] = phase
		node.position = Vector3(cell) + part.travel * _stroke(phase)
		node.visible = not _visibility.is_hidden(cell)


## 0 at rest, 1 at the far end of the track, easing smoothly both ways.
static func _stroke(phase: float) -> float:
	return 0.5 - 0.5 * cos(TAU * phase)
