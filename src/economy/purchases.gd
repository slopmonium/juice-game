class_name Purchases
extends RefCounted
## Building for coins: what tools build and remove through. A block costs
## its build item's price, and removing it gives back what was paid for it
## (nothing for blocks the island started with). The building rules
## themselves stay with the [BlockBuilder].

var _builder: BlockBuilder
var _wallet: Wallet
var _world: VoxelWorld
## What was paid for each block still standing, by its base cell.
var _paid: Dictionary[Vector3i, int] = {}


func _init(world: VoxelWorld, builder: BlockBuilder, wallet: Wallet) -> void:
	_world = world
	_builder = builder
	_wallet = wallet


## Whether [param item] can be built at [param cell] and paid for, after
## [param planned] coins already set aside (for the earlier cells of a line).
func can_build(item: BuildItem, cell: Vector3i, planned := 0) -> bool:
	return _builder.can_build(item, cell) and can_afford(item, planned)


func can_afford(item: BuildItem, planned := 0) -> bool:
	return _wallet.can_afford(planned + item.price)


## Builds and pays for [param item] at [param cell], facing
## [param facing] if it runs one way. Returns whether it did.
func build(item: BuildItem, cell: Vector3i, facing := Vector3i.ZERO) -> bool:
	if not can_build(item, cell) or not _builder.build(item, cell, facing):
		return false
	_wallet.spend(item.price)
	_paid[cell] = item.price
	return true


func can_remove(cell: Vector3i) -> bool:
	return _builder.can_remove(cell)


## Removes the block filling [param cell] and refunds what was paid for it.
func remove(cell: Vector3i) -> bool:
	var base := Footprints.base_of(_world, cell)
	if not _builder.remove(cell):
		return false
	_wallet.earn(_paid.get(base, 0))
	_paid.erase(base)
	return true


## What removing the block filling [param cell] would give back.
func refund_of(cell: Vector3i) -> int:
	return _paid.get(Footprints.base_of(_world, cell), 0)
