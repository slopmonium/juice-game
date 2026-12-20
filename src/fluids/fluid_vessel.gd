class_name FluidVessel
extends RefCounted
## The fluid one machine (a juicer, a tank) holds itself. Machines make fluid
## into their own vessel and pass it on through their ports.

var position: Vector3i
var spec: FluidBlockSpec
## Block id the vessel belongs to; a different block in the cell starts empty.
var block_id := -1
## The fluid inside; null while empty.
var fluid: FluidType
var amount_ml := 0
## Whether the last tick made fluid (a juicer with room to fill).
var worked_last_tick := false


func _init(at: Vector3i, block_spec: FluidBlockSpec, id: int) -> void:
	position = at
	spec = block_spec
	block_id = id


func get_capacity_ml() -> int:
	return spec.capacity_ml


func get_room_ml() -> int:
	return spec.capacity_ml - amount_ml


## Whether some of [param other] would fit: never two fluids at once.
func can_take(other: FluidType) -> bool:
	return other != null and get_room_ml() > 0 and (amount_ml == 0 or fluid == other)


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


## Runs one tick of production into the vessel, as far as there is room.
func produce() -> void:
	worked_last_tick = false
	if spec.production_ml_per_tick <= 0 or not can_take(spec.produced_fluid):
		return
	add(spec.produced_fluid, mini(spec.production_ml_per_tick, get_room_ml()))
	worked_last_tick = true


## The most this vessel can move through [param ports] ports in one tick.
func get_port_limit_ml(ports: int) -> int:
	return spec.port_rate_ml_per_tick * ports
