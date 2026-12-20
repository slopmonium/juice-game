class_name FluidVessel
extends RefCounted
## One container of fluid inside a machine: a tank's whole inside, or one of
## a distillery's chambers. It holds one fluid at a time, never two, and can
## be limited to a single kind of fluid.

## The fluid inside; null while empty.
var fluid: FluidType
var amount_ml := 0
var capacity_ml := 0
## The most one port moves in or out each tick, in millilitres.
var port_rate_ml_per_tick := 0
## The only fluid it takes, or null for any.
var accepts: FluidType


func _init(capacity: int, port_rate: int, only: FluidType = null) -> void:
	capacity_ml = capacity
	port_rate_ml_per_tick = port_rate
	accepts = only


func get_capacity_ml() -> int:
	return capacity_ml


func get_room_ml() -> int:
	return capacity_ml - amount_ml


## Whether some of [param other] would fit: never two fluids at once, and
## never one it doesn't take.
func can_take(other: FluidType) -> bool:
	return other != null and (accepts == null or other == accepts) and get_room_ml() > 0 \
			and (amount_ml == 0 or fluid == other)


func add(other: FluidType, ml: int) -> void:
	if ml <= 0:
		return
	assert(amount_ml == 0 or fluid == other, "A vessel never mixes fluids.")
	fluid = other
	amount_ml += ml


func remove(ml: int) -> void:
	amount_ml -= ml
	if amount_ml <= 0:
		amount_ml = 0
		fluid = null


## The most this vessel can move through [param ports] ports in one tick.
func get_port_limit_ml(ports: int) -> int:
	return port_rate_ml_per_tick * ports
