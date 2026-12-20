class_name FluidNetwork
extends RefCounted
## A group of connected fluid blocks sharing one pool. Fluid moves through a
## network instantly, and each block holds a share in proportion to its
## capacity, so tanks fill evenly.

## The fluid in the pool; null while empty and before anything produced.
var fluid: FluidType
var amount_ml := 0
var capacity_ml := 0
var production_ml_per_tick := 0
var produced_fluid: FluidType
var positions: Array[Vector3i] = []


func get_fill_fraction() -> float:
	return float(amount_ml) / capacity_ml if capacity_ml > 0 else 0.0


## Adds one tick of production, as far as there is room.
func produce() -> void:
	if production_ml_per_tick <= 0 or amount_ml >= capacity_ml:
		return
	if fluid == null:
		fluid = produced_fluid
	elif fluid != produced_fluid:
		return  # Never mix fluids.
	amount_ml = mini(capacity_ml, amount_ml + production_ml_per_tick)


## Whether the network is making fluid right now: it has producers and room.
func is_producing() -> bool:
	return production_ml_per_tick > 0 and amount_ml < capacity_ml \
			and (fluid == null or fluid == produced_fluid)
