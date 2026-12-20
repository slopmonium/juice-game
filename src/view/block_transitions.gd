class_name BlockTransitions
extends Node3D
## Moves built and removed blocks along a straight vertical track, like a
## well-oiled machine: a new block glides down into its cell and settles
## with no bounce; a removed block glides up out of it and shrinks away.
## While a block glides, its cell is hidden from the world mesh and the
## block (with any moving part, at rest) is drawn here instead.

## Seconds for a block to glide into place.
@export var build_time := 0.32
## Seconds for a removed block to glide away.
@export var remove_time := 0.26
## How far above its cell a new block starts, in blocks.
@export var rise := 0.7
## Extra delay for each further block started in the same frame, so a line
## of pipes slides in one after another.
@export var stagger := 0.035

var _world: VoxelWorld
var _mesher: ChunkMesher
var _visibility: CellVisibility
var _motion: MotionSettings
var _glides: Array[_Glide] = []
var _started_this_frame := 0


class _Glide:
	var cell: Vector3i
	var node: Node3D
	var arriving: bool
	var delay: float
	var time := 0.0
	var duration: float
	var needs_mesh: bool


func setup(world: VoxelWorld, mesher: ChunkMesher, visibility: CellVisibility, motion: MotionSettings,
		builder: BlockBuilder) -> void:
	_world = world
	_mesher = mesher
	_visibility = visibility
	_motion = motion
	builder.built.connect(_on_built)
	builder.removing.connect(_on_removing)


## Whether any block is gliding.
func is_busy() -> bool:
	return not _glides.is_empty()


func _on_built(cell: Vector3i) -> void:
	_finish_glides_at(cell)
	if _motion.reduced:
		return
	var glide := _start(cell, true, build_time)
	# The mesh is made once this frame's building is done, so a pipe laid in
	# a line already has its arms to the pipes built after it.
	glide.needs_mesh = true
	_visibility.hide(cell)


func _on_removing(cell: Vector3i) -> void:
	_finish_glides_at(cell)
	if _motion.reduced:
		return
	var glide := _start(cell, false, remove_time)
	_fill(glide)


func _start(cell: Vector3i, arriving: bool, duration: float) -> _Glide:
	var glide := _Glide.new()
	glide.cell = cell
	glide.arriving = arriving
	glide.duration = duration
	glide.delay = _started_this_frame * stagger
	_started_this_frame += 1
	glide.node = Node3D.new()
	glide.node.position = Vector3(cell)
	glide.node.visible = false
	add_child(glide.node)
	_glides.append(glide)
	return glide


## Draws the cell's block (and its moving part at rest) into the glide.
func _fill(glide: _Glide) -> void:
	glide.needs_mesh = false
	var meshes: Array[Mesh] = [_mesher.build_cell(glide.cell)]
	var type := _world.get_block_type(glide.cell)
	if type and type.moving_part and type.moving_part.model:
		meshes.append(_mesher.build_model(type.moving_part.model, glide.cell))
	for mesh in meshes:
		if mesh:
			var instance := MeshInstance3D.new()
			instance.mesh = mesh
			glide.node.add_child(instance)


func _process(delta: float) -> void:
	_started_this_frame = 0
	for glide in _glides.duplicate():
		if glide.needs_mesh:
			_fill(glide)
		if glide.delay > 0.0:
			glide.delay -= delta
			continue
		glide.time += delta
		var t := clampf(glide.time / glide.duration, 0.0, 1.0)
		_pose(glide, t)
		if t >= 1.0:
			_finish(glide)


func _pose(glide: _Glide, t: float) -> void:
	glide.node.visible = true
	var base := Vector3(glide.cell)
	if glide.arriving:
		glide.node.position = base + Vector3.UP * rise * (1.0 - ease_in_out(t))
		return
	# Leaving: rises, and shrinks about its centre over the second half.
	var k := ease_in_out(t)
	var size := 1.0 - smoothstep(0.4, 1.0, t)
	glide.node.scale = Vector3.ONE * maxf(size, 0.001)
	glide.node.position = base + Vector3.UP * rise * k + Vector3(0.5, 0.5, 0.5) * (1.0 - size)


func _finish(glide: _Glide) -> void:
	_glides.erase(glide)
	glide.node.queue_free()
	if glide.arriving:
		_visibility.reveal(glide.cell)


func _finish_glides_at(cell: Vector3i) -> void:
	for glide in _glides.duplicate():
		if glide.cell == cell:
			_finish(glide)


## Smooth start and stop, no overshoot.
static func ease_in_out(t: float) -> float:
	return t * t * (3.0 - 2.0 * t)
