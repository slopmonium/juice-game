class_name Wallet
extends RefCounted
## The player's coins: earned by shipping, spent on building.

## The number of coins changed by [param delta] (negative when spent).
signal changed(delta: int)

var coins := 0


func _init(starting_coins := 0) -> void:
	coins = starting_coins


func can_afford(price: int) -> bool:
	return price <= coins


func earn(amount: int) -> void:
	if amount > 0:
		coins += amount
		changed.emit(amount)


## Takes [param amount] if there is enough; returns whether it did.
func spend(amount: int) -> bool:
	if amount < 0 or amount > coins:
		return false
	if amount > 0:
		coins -= amount
		changed.emit(-amount)
	return true
