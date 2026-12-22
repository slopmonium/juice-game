class_name SimulationClock
extends Node
## Fixed-rate game time: emits [signal ticked] TICKS_PER_SECOND times a
## second of real time, whatever the frame rate. All game rules (fluid
## production and so on) run on ticks, so they don't depend on rendering.

signal ticked(tick: int)

const TICKS_PER_SECOND := 20
const SECONDS_PER_TICK := 1.0 / TICKS_PER_SECOND

## After a long stall (e.g. a background tab) the clock catches up at most
## this many ticks in one frame and drops the rest.
@export var max_ticks_per_frame := 10
@export var paused := false

## Ticks since the game started.
var tick := 0
var _accumulator := 0.0


func _process(delta: float) -> void:
	if paused:
		return
	_accumulator += delta
	var steps := 0
	while _accumulator >= SECONDS_PER_TICK and steps < max_ticks_per_frame:
		_accumulator -= SECONDS_PER_TICK
		steps += 1
		_step()
	if steps == max_ticks_per_frame:
		_accumulator = 0.0


## How far real time is between the last tick and the next, 0 to 1, so views
## can draw moving things between their tick positions.
func get_tick_fraction() -> float:
	return clampf(_accumulator / SECONDS_PER_TICK, 0.0, 1.0)


## Runs [param count] ticks immediately (for tests and tools).
func advance(count: int) -> void:
	for i in count:
		_step()


func _step() -> void:
	tick += 1
	ticked.emit(tick)
