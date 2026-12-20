class_name Footprints
## Blocks bigger than one cell. A block type's [member BlockType.footprint_size]
## is a box of cells with the block's own cell (its base) at the lowest
## corner; the other cells hold part blocks that point back to the base, so
## picking, selecting or removing any of them acts on the whole block.

## The block type that fills the other cells of a big block.
const PART := &"part"


## The cells, as offsets from the base, that a block of [param type] fills.
static func offsets(type: BlockType) -> Array[Vector3i]:
	var result: Array[Vector3i] = []
	var size := type.footprint_size if type else Vector3i.ONE
	for y in size.y:
		for z in size.z:
			for x in size.x:
				result.append(Vector3i(x, y, z))
	return result


## The base of the block that fills [param cell]: the cell itself, unless it
## holds a part.
static func base_of(world: VoxelWorld, cell: Vector3i) -> Vector3i:
	var part := world.get_state(cell) as PartState
	return part.base if part else cell


## Whether [param cell] holds a part of a bigger block.
static func is_part(world: VoxelWorld, cell: Vector3i) -> bool:
	return world.get_state(cell) is PartState


## The type of the block that fills [param cell], part or not.
static func type_at(world: VoxelWorld, cell: Vector3i) -> BlockType:
	return world.get_block_type(base_of(world, cell))


## The size of the whole block that fills [param cell], in cells.
static func size_at(world: VoxelWorld, cell: Vector3i) -> Vector3i:
	var type := type_at(world, cell)
	return type.footprint_size if type else Vector3i.ONE


## Fills the other cells of the block at [param base] with parts.
static func place_parts(world: VoxelWorld, base: Vector3i) -> void:
	var type := world.get_block_type(base)
	for offset in offsets(type):
		if offset != Vector3i.ZERO:
			world.set_block_named(base + offset, PART)
			(world.get_state(base + offset) as PartState).base = base


## Empties the other cells of the block at [param base].
static func clear_parts(world: VoxelWorld, base: Vector3i) -> void:
	for offset in offsets(world.get_block_type(base)):
		if offset != Vector3i.ZERO and is_part(world, base + offset):
			world.set_block(base + offset, BlockRegistry.AIR)


## For a cell just outside a block of [param type], given as an offset from
## its base: the block's cell it touches (as an offset) and the side of that
## cell facing it. Returns [inside offset, outward direction], or [] if the
## cell touches none of the block's sides.
static func side_towards(type: BlockType, outside: Vector3i) -> Array:
	var size := type.footprint_size if type else Vector3i.ONE
	var inside := outside.clamp(Vector3i.ZERO, size - Vector3i.ONE)
	var face := outside - inside
	if absi(face.x) + absi(face.y) + absi(face.z) != 1:
		return []
	return [inside, face]
