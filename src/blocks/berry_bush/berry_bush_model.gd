class_name BerryBushModel
extends BlockModel
## A round, leafy bush made of a few lumpy foliage clumps covered in small
## leaves, with berries sitting on the outside. Each bush is shaped by its
## cell's seed, so no two look the same, and only the berries still present
## in its [BerryBushState] are drawn.

@export var leaf_material: Material
@export var berry_material: Material

@export_group("Shape")
## Radius of the central clump, as a fraction of a block.
@export var clump_radius := 0.34
@export var side_clumps := 5
@export var leaf_count := 30
@export var berry_radius := 0.058
## Berries drawn when the block has no state (e.g. an inventory preview).
@export var default_berry_count := 7

@export_group("Colours")
@export var clump_top_color := Palette.GREEN_DEEP
@export var clump_bottom_color := Palette.GREEN_DEEP.darkened(0.3)
@export var leaf_color := Palette.GREEN_DEEP.lerp(Palette.GREEN, 0.35)
@export var berry_color := Palette.JUICE
@export var berry_shade_color := Palette.JUICE_DEEP
@export var calyx_color := Palette.GREEN_DEEP.darkened(0.2)

const _UP := Vector3.UP


func build(context: BlockMeshContext) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = context.seed
	var clumps := _layout_clumps(rng)
	var leaves := context.batch.surface(leaf_material)
	for clump in clumps:
		_add_clump(leaves, context.origin, clump, rng)
	_add_leaves(leaves, context.origin, clumps, rng)
	_add_berries(context, clumps, rng)


## Spheres (xyz = centre in the cell, w = radius) that make up the bush.
func _layout_clumps(rng: RandomNumberGenerator) -> Array[Vector4]:
	var clumps: Array[Vector4] = [Vector4(0.5, clump_radius * 0.92, 0.5, clump_radius)]
	var start := rng.randf() * TAU
	for i in side_clumps:
		var angle := start + TAU * i / side_clumps + rng.randf_range(-0.3, 0.3)
		var r := clump_radius * rng.randf_range(0.55, 0.7)
		var distance := clump_radius * rng.randf_range(0.5, 0.65)
		var center := Vector3(0.5 + cos(angle) * distance, r * rng.randf_range(0.85, 1.4), 0.5 + sin(angle) * distance)
		clumps.append(Vector4(center.x, center.y, center.z, r))
	var top := Vector3(0.5 + rng.randf_range(-0.06, 0.06), clump_radius * 1.55, 0.5 + rng.randf_range(-0.06, 0.06))
	clumps.append(Vector4(top.x, top.y, top.z, clump_radius * 0.62))
	return clumps


func _add_clump(surface: MeshSurfaceBuffer, origin: Vector3, clump: Vector4, rng: RandomNumberGenerator) -> void:
	var center := Vector3(clump.x, clump.y, clump.z)
	var radii := Vector3.ONE * clump.w * Vector3(1.0, 0.9, 1.0)
	var tint := rng.randf_range(-0.04, 0.04)
	MeshShapes.add_blob(surface, origin + center, radii, Basis.IDENTITY,
			clump_top_color.lightened(tint), clump_bottom_color, 2,
			MeshShapes.random_lumps(rng, 0.06, 5.0))


## Small leafy puffs on the outside of the clumps, for a bumpy silhouette.
func _add_leaves(surface: MeshSurfaceBuffer, origin: Vector3, clumps: Array[Vector4], rng: RandomNumberGenerator) -> void:
	for i in leaf_count:
		var hit := _random_surface_point(clumps, rng, -0.3)
		if hit.is_empty():
			continue
		var normal: Vector3 = hit[1]
		var size := rng.randf_range(0.06, 0.095)
		var top := leaf_color.lightened(rng.randf_range(-0.06, 0.08))
		MeshShapes.add_blob(surface, origin + hit[0] + normal * size * 0.15, Vector3.ONE * size,
				Basis.IDENTITY, top, clump_bottom_color, 2, MeshShapes.random_lumps(rng, 0.08, 4.0))


func _add_berries(context: BlockMeshContext, clumps: Array[Vector4], rng: RandomNumberGenerator) -> void:
	var state := context.state as BerryBushState
	var count := state.max_berries if state else default_berry_count
	var surface := context.batch.surface(berry_material)
	var placed: Array[Vector3] = []
	# Every slot gets a position, present or not, so picking one berry never
	# moves the others.
	for slot in count:
		var position := Vector3.ZERO
		for attempt in 24:
			var hit := _random_surface_point(clumps, rng, 0.0)
			if hit.is_empty():
				continue
			position = hit[0] + hit[1] * berry_radius * 0.55
			if placed.all(func(other: Vector3) -> bool: return other.distance_to(position) > berry_radius * 2.6):
				break
		placed.append(position)
		var tilt := Basis(Vector3(rng.randf(), 0, rng.randf()).normalized(), rng.randf_range(-0.3, 0.3))
		if state and not state.has_berry(slot):
			continue
		MeshShapes.add_blob(surface, context.origin + position, Vector3.ONE * berry_radius, tilt,
				berry_color, berry_shade_color, 2)
		MeshShapes.add_blob(surface, context.origin + position + tilt * _UP * berry_radius * 0.92,
				Vector3(berry_radius * 0.5, berry_radius * 0.18, berry_radius * 0.5), tilt,
				calyx_color, calyx_color.darkened(0.3), 1)


## A random point on the outer surface of the clumps: [position, normal], or
## [] if the sample was hidden inside another clump. [param min_up] limits
## how far down the normal may point (-1 = anywhere, 0 = upper half only).
func _random_surface_point(clumps: Array[Vector4], rng: RandomNumberGenerator, min_up: float) -> Array:
	var clump := clumps[rng.randi() % clumps.size()]
	var center := Vector3(clump.x, clump.y, clump.z)
	var normal := Vector3(rng.randfn(), rng.randfn(), rng.randfn()).normalized()
	if normal.y < min_up:
		normal.y = -normal.y
	if normal.y < min_up:
		return []
	var point := center + normal * clump.w * 0.97
	if point.y < 0.12:
		return []
	for other in clumps:
		if other != clump and point.distance_to(Vector3(other.x, other.y, other.z)) < other.w * 0.92:
			return []
	return [point, normal]
