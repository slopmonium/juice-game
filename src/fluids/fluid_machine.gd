class_name FluidMachine
extends RefCounted
## The fluid side of one placed machine: the vessel its In ports fill, the
## vessels its Out ports draw from, and its process. A tank or a juicer has
## one vessel for both; a machine whose process takes fluid in (a
## distillery) keeps it apart from each fluid it makes.

var position: Vector3i
var spec: FluidBlockSpec
## Block id the machine belongs to; a different block in the cell starts empty.
var block_id := -1
## Where In ports put fluid.
var input: FluidVessel
## Where each Out setting takes fluid from, in the order of the spec's outputs.
var outputs: Array[FluidVessel] = []
## Whether the last tick's process ran.
var worked_last_tick := false
## Fluid the process has taken in but not finished with yet, in millilitres.
var progress_ml := 0


func _init(at: Vector3i, block_spec: FluidBlockSpec, id: int) -> void:
	position = at
	spec = block_spec
	block_id = id
	var rate := spec.port_rate_ml_per_tick
	var takes := spec.process.get_input() if spec.process else null
	if takes == null:
		input = FluidVessel.new(spec.capacity_ml, rate)
		outputs = [input]
		return
	input = FluidVessel.new(spec.capacity_ml, rate, takes)
	for fluid in spec.get_outputs():
		outputs.append(FluidVessel.new(spec.capacity_ml, rate, fluid))


## The vessel an Out port with [param setting] draws from.
func output_for(setting: int) -> FluidVessel:
	return outputs[clampi(FluidPorts.output_of(setting), 0, outputs.size() - 1)]


## Every vessel, the input first, each once.
func get_vessels() -> Array[FluidVessel]:
	var result: Array[FluidVessel] = [input]
	for vessel in outputs:
		if vessel != input:
			result.append(vessel)
	return result


## Runs one tick of the machine's process.
func run() -> void:
	worked_last_tick = spec.process != null and spec.process.run(self)
